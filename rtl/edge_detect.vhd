library ieee;
use ieee.std_logic_1164.all;

entity edge_detect is
    port (
        clk       : in  std_logic;
        btn_clean : in  std_logic;
        btn_pulse : out std_logic
    );
end entity;

architecture rtl of edge_detect is
    signal prev : std_logic := '0';
begin

    process(clk)
    begin
        if rising_edge(clk) then
            prev <= btn_clean;
        end if;
    end process;

    btn_pulse <= btn_clean and not prev;

end architecture;
