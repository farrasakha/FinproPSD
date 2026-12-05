#include <stdio.h>
#include "xil_io.h"
#include "xuartps_hw.h"
#include "sleep.h"
#include "pet_regs.h"
#include "display.h"

#ifndef STDIN_BASEADDRESS
#define STDIN_BASEADDRESS 0xE0001000
#endif

#define HISTORY_ROWS 10

static void read_pet(pet_state_t *s)
{
    u32 status = Xil_In32(PET_BASEADDR + REG_STATUS);
    u32 state  = Xil_In32(PET_BASEADDR + REG_STATE);

    s->fullness  = status & 0x7F;
    s->happiness = (status >> 8) & 0x7F;
    s->energy    = (status >> 16) & 0x7F;
    s->health    = (status >> 24) & 0x7F;

    s->phase  = state & 0x3;
    s->sick   = (state >> 2) & 0x1;
    s->mood   = (state >> 3) & 0x3;
    s->stage  = (state >> 5) & 0x3;
    s->paused = (state >> 7) & 0x1;
    s->fast   = (state >> 8) & 0x1;

    s->age_days = Xil_In32(PET_BASEADDR + REG_AGE) & 0xFFFF;
}

static void send_cmd(u32 cmd)
{
    Xil_Out32(PET_BASEADDR + REG_CMD, cmd);
}

static int read_history(pet_sample_t *out, int max)
{
    u32 info  = Xil_In32(PET_BASEADDR + REG_HIST_INFO);
    int index = info & 0x1FF;
    int full  = (info >> 9) & 0x1;
    int count = full ? HIST_DEPTH : index;
    int i;

    if (count > max) {
        count = max;
    }

    for (i = 0; i < count; i++) {
        int addr = (index - 1 - i + HIST_DEPTH) % HIST_DEPTH;
        u32 data;

        Xil_Out32(PET_BASEADDR + REG_HIST_ADDR, addr);
        data = Xil_In32(PET_BASEADDR + REG_HIST_DATA);

        out[i].fullness  = data & 0x7F;
        out[i].happiness = (data >> 8) & 0x7F;
        out[i].energy    = (data >> 16) & 0x7F;
        out[i].health    = (data >> 24) & 0x7F;
    }
    return count;
}

static void read_name(char *name, int max)
{
    int len = 0;

    printf("\033[H\033[J  Masukkan nama peliharaan: ");
    while (1) {
        char c = XUartPs_RecvByte(STDIN_BASEADDRESS);

        if (c == '\r' || c == '\n') {
            break;
        }
        if ((c == 8 || c == 127) && len > 0) {
            len--;
            printf("\b \b");
        } else if (c >= 32 && c < 127 && len < max - 1) {
            name[len++] = c;
            printf("%c", c);
        }
    }
    if (len == 0) {
        name[len++] = 'P';
        name[len++] = 'e';
        name[len++] = 't';
    }
    name[len] = '\0';
}

int main(void)
{
    char name[16];
    pet_state_t pet;
    pet_sample_t history[HISTORY_ROWS];
    int show_history = 0;

    read_name(name, sizeof(name));

    while (1) {
        if (XUartPs_IsReceiveData(STDIN_BASEADDRESS)) {
            char c = XUartPs_RecvByte(STDIN_BASEADDRESS);

            switch (c) {
            case 'f': send_cmd(CMD_FEED);  break;
            case 'p': send_cmd(CMD_PLAY);  break;
            case 's': send_cmd(CMD_SLEEP); break;
            case 'h': send_cmd(CMD_HEAL);  break;
            case 'g': show_history = !show_history; break;
            default: break;
            }
        }

        read_pet(&pet);
        draw_screen(&pet, name);

        if (show_history) {
            int count = read_history(history, HISTORY_ROWS);
            draw_history(history, count);
        }

        usleep(200000);
    }

    return 0;
}
