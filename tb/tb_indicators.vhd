library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pet_pkg.all;

-- flags_unit + led_rgb_driver
entity tb_indicators is
end entity;

architecture sim of tb_indicators is
    signal fullness, happiness, energy, health : stat_t := to_unsigned(100, 7);
    signal phase : std_logic_vector(1 downto 0) := PHASE_AWAKE;
    signal crit  : std_logic_vector(3 downto 0);
    signal sick  : std_logic;
    signal mood  : std_logic_vector(1 downto 0);
    signal led   : std_logic_vector(3 downto 0);
    signal rgb   : std_logic_vector(2 downto 0);
begin

    flags : entity work.flags_unit
        port map (fullness => fullness, happiness => happiness, energy => energy,
                  health => health, crit => crit, sick => sick, mood => mood);

    drv : entity work.led_rgb_driver
        port map (phase => phase, mood => mood, crit => crit, led => led, rgb => rgb);

    process
    begin
        wait for 10 ns;
        assert mood = MOOD_HAPPY report "all 100 should be HAPPY" severity error;
        assert led = "0000" report "no LED should be on" severity error;
        assert rgb = "010" report "HAPPY should be green" severity error;

        energy <= to_unsigned(50, 7);
        wait for 10 ns;
        assert mood = MOOD_NORMAL report "lowest 50 should be NORMAL" severity error;
        assert rgb = "011" report "NORMAL should be cyan" severity error;

        fullness <= to_unsigned(10, 7);
        health   <= to_unsigned(20, 7);
        wait for 10 ns;
        assert mood = MOOD_SAD report "lowest 10 should be SAD" severity error;
        assert sick = '1' report "health 20 should be sick" severity error;
        assert led = "1001" report "LD0 and LD3 should be on" severity error;
        assert rgb = "100" report "SAD should be red" severity error;

        phase <= PHASE_SLEEP;
        wait for 10 ns;
        assert rgb = "001" report "SLEEP should be blue" severity error;

        phase <= PHASE_EGG;
        wait for 10 ns;
        assert rgb = "110" report "EGG should be yellow" severity error;

        phase <= PHASE_GONE;
        wait for 10 ns;
        assert rgb = "000" and led = "0000" report "GONE should turn everything off" severity error;

        report "tb_indicators finished";
        wait;
    end process;

end architecture;
