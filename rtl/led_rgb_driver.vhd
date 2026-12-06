library ieee;
use ieee.std_logic_1164.all;
use work.pet_pkg.all;

entity led_rgb_driver is
    port (
        phase : in  std_logic_vector(1 downto 0);
        mood  : in  std_logic_vector(1 downto 0);
        crit  : in  std_logic_vector(3 downto 0);
        led   : out std_logic_vector(3 downto 0);
        rgb   : out std_logic_vector(2 downto 0)   -- (2)=R (1)=G (0)=B
    );
end entity;

architecture rtl of led_rgb_driver is
begin

    led <= "0000" when phase = PHASE_GONE else crit;

    rgb <= "110" when phase = PHASE_EGG   else
           "001" when phase = PHASE_SLEEP else
           "000" when phase = PHASE_GONE  else
           "100" when mood  = MOOD_SAD    else
           "011" when mood  = MOOD_NORMAL else
           "010";

end architecture;
