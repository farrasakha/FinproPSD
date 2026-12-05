#ifndef PET_REGS_H
#define PET_REGS_H

#include "xparameters.h"

/* Check this against the Address Editor in Vivado */
#ifndef PET_BASEADDR
#define PET_BASEADDR 0x43C00000
#endif

#define REG_STATUS    0x00
#define REG_STATE     0x04
#define REG_AGE       0x08
#define REG_CMD       0x0C
#define REG_HIST_ADDR 0x10
#define REG_HIST_DATA 0x14
#define REG_HIST_INFO 0x18

#define CMD_FEED  0x1
#define CMD_PLAY  0x2
#define CMD_SLEEP 0x4
#define CMD_HEAL  0x8

#define HIST_DEPTH 360

#endif
