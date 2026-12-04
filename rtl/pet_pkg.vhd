library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package pet_pkg is

    subtype stat_t is unsigned(6 downto 0);

    constant PHASE_EGG   : std_logic_vector(1 downto 0) := "00";
    constant PHASE_AWAKE : std_logic_vector(1 downto 0) := "01";
    constant PHASE_SLEEP : std_logic_vector(1 downto 0) := "10";
    constant PHASE_GONE  : std_logic_vector(1 downto 0) := "11";

    constant MOOD_SAD    : std_logic_vector(1 downto 0) := "00";
    constant MOOD_NORMAL : std_logic_vector(1 downto 0) := "01";
    constant MOOD_HAPPY  : std_logic_vector(1 downto 0) := "10";

    constant STAGE_EGG   : std_logic_vector(1 downto 0) := "00";
    constant STAGE_BABY  : std_logic_vector(1 downto 0) := "01";
    constant STAGE_TEEN  : std_logic_vector(1 downto 0) := "10";
    constant STAGE_ADULT : std_logic_vector(1 downto 0) := "11";

    constant STAT_MAX : integer := 100;

    constant INIT_FULLNESS  : integer := 80;
    constant INIT_HAPPINESS : integer := 80;
    constant INIT_ENERGY    : integer := 100;
    constant INIT_HEALTH    : integer := 100;

    -- thresholds
    constant CRIT_LEVEL   : integer := 30;
    constant HAPPY_LEVEL  : integer := 70;
    constant DANGER_LEVEL : integer := 20;

    -- decay periods in ticks
    constant FULLNESS_PERIOD  : integer := 3;
    constant HAPPINESS_PERIOD : integer := 4;
    constant ENERGY_PERIOD    : integer := 5;
    constant HEALTH_PERIOD    : integer := 2;

    -- action effects
    constant FEED_GAIN      : integer := 30;
    constant PLAY_GAIN      : integer := 20;
    constant PLAY_COST      : integer := 10;
    constant SICK_PLAY_COST : integer := 5;
    constant HEAL_GAIN      : integer := 30;
    constant SLEEP_GAIN     : integer := 2;

    constant HATCH_TICKS : integer := 10;
    constant DAY_TICKS   : integer := 60;
    constant TEEN_DAY    : integer := 2;
    constant ADULT_DAY   : integer := 5;

    function clamp(v : integer) return stat_t;

end package;

package body pet_pkg is

    function clamp(v : integer) return stat_t is
    begin
        if v > STAT_MAX then
            return to_unsigned(STAT_MAX, 7);
        elsif v < 0 then
            return to_unsigned(0, 7);
        else
            return to_unsigned(v, 7);
        end if;
    end function;

end package body;
