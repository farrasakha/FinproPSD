library ieee;
use ieee.std_logic_1164.all;

entity tick_gen is
    generic (
        CLK_FREQ : integer := 100_000_000
    );
    port (
        clk   : in  std_logic;
        rst   : in  std_logic;
        fast  : in  std_logic;
        pause : in  std_logic;
        tick  : out std_logic
    );
end entity;

architecture rtl of tick_gen is
    constant NORMAL_LIMIT : integer := CLK_FREQ - 1;
    constant FAST_LIMIT   : integer := CLK_FREQ / 10 - 1;

    signal count : integer range 0 to NORMAL_LIMIT := 0;
begin

    process(clk)
        variable limit : integer range 0 to NORMAL_LIMIT;
    begin
        if rising_edge(clk) then
            tick <= '0';

            if fast = '1' then
                limit := FAST_LIMIT;
            else
                limit := NORMAL_LIMIT;
            end if;

            if rst = '1' then
                count <= 0;
            elsif pause = '0' then
                if count >= limit then
                    count <= 0;
                    tick  <= '1';
                else
                    count <= count + 1;
                end if;
            end if;
        end if;
    end process;

end architecture;
