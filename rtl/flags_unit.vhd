library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pet_pkg.all;

entity flags_unit is
    port (
        fullness  : in  stat_t;
        happiness : in  stat_t;
        energy    : in  stat_t;
        health    : in  stat_t;
        crit      : out std_logic_vector(3 downto 0);
        sick      : out std_logic;
        mood      : out std_logic_vector(1 downto 0)
    );
end entity;

architecture rtl of flags_unit is
    signal min_a, min_b, min_all : stat_t;
begin

    min_a   <= fullness when fullness < happiness else happiness;
    min_b   <= energy   when energy   < health    else health;
    min_all <= min_a    when min_a    < min_b     else min_b;

    mood <= MOOD_SAD    when min_all < CRIT_LEVEL else
            MOOD_NORMAL when min_all < HAPPY_LEVEL else
            MOOD_HAPPY;

    crit(0) <= '1' when fullness  < CRIT_LEVEL else '0';
    crit(1) <= '1' when happiness < CRIT_LEVEL else '0';
    crit(2) <= '1' when energy    < CRIT_LEVEL else '0';
    crit(3) <= '1' when health    < CRIT_LEVEL else '0';

    sick <= '1' when health < CRIT_LEVEL else '0';

end architecture;
