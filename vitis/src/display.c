#include <stdio.h>
#include "display.h"

static const char *art_egg[4] = {
    "    ____    ",
    "   /    \\   ",
    "  |  ..  |  ",
    "   \\____/   "
};

static const char *art_baby[4] = {
    "            ",
    "   /\\_/\\    ",
    "  ( o.o )   ",
    "   (   )    "
};

static const char *art_teen[4] = {
    "   /\\_/\\    ",
    "  ( ^.^ )   ",
    "  /(   )\\   ",
    "   \"   \"    "
};

static const char *art_adult[4] = {
    "  /\\___/\\   ",
    " (  ^_^  )  ",
    " /(     )\\  ",
    "  (_)-(_)   "
};

static const char *art_sleep[4] = {
    "   /\\_/\\  z ",
    "  ( -.- ) Z ",
    "   (   )    ",
    "            "
};

static const char *art_sick[4] = {
    "   /\\_/\\    ",
    "  ( x.x )   ",
    "   (   )~   ",
    "            "
};

static const char *art_gone[4] = {
    "            ",
    "   . . .    ",
    "  (kosong)  ",
    "            "
};

static const char *phase_name[4] = { "TELUR", "BANGUN", "TIDUR", "KABUR" };
static const char *mood_name[3]  = { "SEDIH", "NORMAL", "SENANG" };
static const char *stage_name[4] = { "Telur", "Bayi", "Remaja", "Dewasa" };

static const char **pick_art(const pet_state_t *s)
{
    if (s->phase == PHASE_GONE)  return art_gone;
    if (s->phase == PHASE_EGG)   return art_egg;
    if (s->phase == PHASE_SLEEP) return art_sleep;
    if (s->sick)                 return art_sick;
    if (s->stage == STAGE_ADULT) return art_adult;
    if (s->stage == STAGE_TEEN)  return art_teen;
    return art_baby;
}

static void draw_bar(const char *label, int value)
{
    int filled = value / 10;
    int i;

    printf("  %-10s [", label);
    for (i = 0; i < 10; i++) {
        printf(i < filled ? "#" : "-");
    }
    printf("] %3d%s\r\n", value, value < 30 ? "  <- perlu diurus" : "");
}

void draw_screen(const pet_state_t *s, const char *name)
{
    const char **art = pick_art(s);
    const char *mood = (s->phase == PHASE_AWAKE || s->phase == PHASE_SLEEP)
                       ? mood_name[s->mood % 3] : "-";

    printf("\033[H\033[J");
    printf("  ===== FPGA PET : '%s' =====\r\n", name);
    printf("  Umur : %d hari   Tahap: %s\r\n\r\n", s->age_days, stage_name[s->stage & 3]);

    printf("  %s   Fase : %s\r\n", art[0], phase_name[s->phase & 3]);
    printf("  %s   Mood : %s\r\n", art[1], mood);
    printf("  %s   Sakit: %s\r\n", art[2], s->sick ? "YA" : "TIDAK");
    printf("  %s   %s%s\r\n\r\n", art[3], s->paused ? "[PAUSE] " : "", s->fast ? "[CEPAT x10]" : "");

    draw_bar("Kenyang", s->fullness);
    draw_bar("Senang", s->happiness);
    draw_bar("Energi", s->energy);
    draw_bar("Kesehatan", s->health);

    if (s->phase == PHASE_GONE) {
        printf("\r\n  Peliharaan kabur! Naikkan lalu turunkan SW0 untuk mulai lagi.\r\n");
    }

    printf("\r\n  [BTN0/f] Makan  [BTN1/p] Main  [BTN2/s] Tidur  [BTN3/h] Obat  [g] Riwayat\r\n");
}

void draw_history(const pet_sample_t *samples, int count)
{
    int i;

    printf("\r\n  Riwayat (sampel terbaru di atas, 1 sampel = 10 detik)\r\n");
    printf("  No  Kenyang  Senang  Energi  Kesehatan\r\n");
    for (i = 0; i < count; i++) {
        printf("  %2d  %7d  %6d  %6d  %9d\r\n", i + 1,
               samples[i].fullness, samples[i].happiness,
               samples[i].energy, samples[i].health);
    }
    if (count == 0) {
        printf("  (belum ada data)\r\n");
    }
}
