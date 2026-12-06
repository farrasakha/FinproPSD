library ieee;
use ieee.std_logic_1164.all;

entity debouncer is
    generic (
        DEBOUNCE_CYCLES : integer := 1_000_000
    );
    port (
        clk       : in  std_logic;
        btn_in    : in  std_logic;
        btn_clean : out std_logic
    );
end entity;

architecture rtl of debouncer is
    signal sync0, sync1 : std_logic := '0';
    signal clean        : std_logic := '0';
    signal count        : integer range 0 to DEBOUNCE_CYCLES - 1 := 0;
begin

    process(clk)
    begin
        if rising_edge(clk) then
            sync0 <= btn_in;
            sync1 <= sync0;

            if sync1 /= clean then
                if count = DEBOUNCE_CYCLES - 1 then
                    clean <= sync1;
                    count <= 0;
                else
                    count <= count + 1;
                end if;
            else
                count <= 0;
            end if;
        end if;
    end process;

    btn_clean <= clean;

end architecture;
