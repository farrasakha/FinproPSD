/* Run the terminal display on a laptop with fake data:
 *   gcc -I../src ../src/display.c mock_main.c -o mock
 *   ./mock
 */
#include <stdio.h>
#include <unistd.h>
#include "display.h"

int main(void)
{
    pet_state_t pet = { 80, 80, 100, 100, PHASE_EGG, 0, MOOD_HAPPY, STAGE_EGG, 0, 0, 0 };
    pet_sample_t history[3] = { { 60, 70, 50, 90 }, { 63, 71, 51, 90 }, { 66, 72, 52, 90 } };
    int step;

    for (step = 0; step < 40; step++) {
        if (step == 3) {
            pet.phase = PHASE_AWAKE;
            pet.stage = STAGE_BABY;
        }
        if (step > 3) {
            pet.fullness  -= 2;
            pet.happiness -= 1;
            pet.energy    -= 1;
        }
        if (pet.fullness < 20) {
            pet.health -= 4;
        }
        pet.sick = pet.health < 30;
        pet.mood = pet.fullness < 30 ? MOOD_SAD : (pet.fullness < 70 ? MOOD_NORMAL : MOOD_HAPPY);
        pet.age_days = step / 6;
        pet.stage = pet.phase == PHASE_EGG ? STAGE_EGG : (pet.age_days >= 5 ? STAGE_ADULT :
                    (pet.age_days >= 2 ? STAGE_TEEN : STAGE_BABY));
        if (pet.health <= 0) {
            pet.health = 0;
            pet.phase = PHASE_GONE;
        }

        draw_screen(&pet, "Bito");
        draw_history(history, 3);
        fflush(stdout);
        usleep(300000);
    }
    return 0;
}
