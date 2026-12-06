#ifndef DISPLAY_H
#define DISPLAY_H

#define PHASE_EGG   0
#define PHASE_AWAKE 1
#define PHASE_SLEEP 2
#define PHASE_GONE  3

#define MOOD_SAD    0
#define MOOD_NORMAL 1
#define MOOD_HAPPY  2

#define STAGE_EGG   0
#define STAGE_BABY  1
#define STAGE_TEEN  2
#define STAGE_ADULT 3

typedef struct {
    int fullness;
    int happiness;
    int energy;
    int health;
    int phase;
    int sick;
    int mood;
    int stage;
    int paused;
    int fast;
    int age_days;
} pet_state_t;

typedef struct {
    int fullness;
    int happiness;
    int energy;
    int health;
} pet_sample_t;

void draw_screen(const pet_state_t *s, const char *name);
void draw_history(const pet_sample_t *samples, int count);

#endif
