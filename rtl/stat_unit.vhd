library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pet_pkg.all;

entity stat_unit is
    port (
        clk       : in  std_logic;
        rst       : in  std_logic;
        tick      : in  std_logic;
        stats_run : in  std_logic;
        sleeping  : in  std_logic;
        feed_ok   : in  std_logic;
        play_ok   : in  std_logic;
        heal_ok   : in  std_logic;
        fullness  : out stat_t;
        happiness : out stat_t;
        energy    : out stat_t;
        health    : out stat_t
    );
end entity;

architecture rtl of stat_unit is
    signal full_r   : stat_t := to_unsigned(INIT_FULLNESS, 7);
    signal happy_r  : stat_t := to_unsigned(INIT_HAPPINESS, 7);
    signal energy_r : stat_t := to_unsigned(INIT_ENERGY, 7);
    signal health_r : stat_t := to_unsigned(INIT_HEALTH, 7);

    signal full_cnt   : integer range 0 to FULLNESS_PERIOD - 1 := 0;
    signal happy_cnt  : integer range 0 to HAPPINESS_PERIOD - 1 := 0;
    signal energy_cnt : integer range 0 to ENERGY_PERIOD - 1 := 0;
    signal health_cnt : integer range 0 to HEALTH_PERIOD - 1 := 0;
begin

    process(clk)
        variable f, h, e, hp : integer range -64 to 255;
    begin
        if rising_edge(clk) then
            if rst = '1' then
                full_r     <= to_unsigned(INIT_FULLNESS, 7);
                happy_r    <= to_unsigned(INIT_HAPPINESS, 7);
                energy_r   <= to_unsigned(INIT_ENERGY, 7);
                health_r   <= to_unsigned(INIT_HEALTH, 7);
                full_cnt   <= 0;
                happy_cnt  <= 0;
                energy_cnt <= 0;
                health_cnt <= 0;
            else
                f  := to_integer(full_r);
                h  := to_integer(happy_r);
                e  := to_integer(energy_r);
                hp := to_integer(health_r);

                if tick = '1' and stats_run = '1' then
                    if full_cnt = FULLNESS_PERIOD - 1 then
                        full_cnt <= 0;
                        f := f - 1;
                    else
                        full_cnt <= full_cnt + 1;
                    end if;

                    if happy_cnt = HAPPINESS_PERIOD - 1 then
                        happy_cnt <= 0;
                        h := h - 1;
                    else
                        happy_cnt <= happy_cnt + 1;
                    end if;

                    if sleeping = '1' then
                        e := e + SLEEP_GAIN;
                    elsif energy_cnt = ENERGY_PERIOD - 1 then
                        energy_cnt <= 0;
                        e := e - 1;
                    else
                        energy_cnt <= energy_cnt + 1;
                    end if;

                    if full_r < DANGER_LEVEL or happy_r < DANGER_LEVEL then
                        if health_cnt = HEALTH_PERIOD - 1 then
                            health_cnt <= 0;
                            hp := hp - 1;
                        else
                            health_cnt <= health_cnt + 1;
                        end if;
                    end if;
                end if;

                if feed_ok = '1' then
                    f := f + FEED_GAIN;
                end if;

                if play_ok = '1' then
                    h := h + PLAY_GAIN;
                    e := e - PLAY_COST;
                    if health_r < CRIT_LEVEL then
                        hp := hp - SICK_PLAY_COST;
                    end if;
                end if;

                if heal_ok = '1' then
                    hp := hp + HEAL_GAIN;
                end if;

                full_r   <= clamp(f);
                happy_r  <= clamp(h);
                energy_r <= clamp(e);
                health_r <= clamp(hp);
            end if;
        end if;
    end process;

    fullness  <= full_r;
    happiness <= happy_r;
    energy    <= energy_r;
    health    <= health_r;

end architecture;
