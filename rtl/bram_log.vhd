library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity bram_log is
    generic (
        DEPTH        : integer := 360;
        SAMPLE_TICKS : integer := 10
    );
    port (
        clk      : in  std_logic;
        rst      : in  std_logic;
        tick     : in  std_logic;
        run      : in  std_logic;
        din      : in  std_logic_vector(31 downto 0);
        rd_addr  : in  unsigned(8 downto 0);
        rd_data  : out std_logic_vector(31 downto 0);
        wr_index : out unsigned(8 downto 0);
        full     : out std_logic
    );
end entity;

architecture rtl of bram_log is
    type ram_t is array (0 to DEPTH - 1) of std_logic_vector(31 downto 0);
    signal ram : ram_t := (others => (others => '0'));

    signal sample_cnt : integer range 0 to SAMPLE_TICKS - 1 := 0;
    signal wr_addr    : integer range 0 to DEPTH - 1 := 0;
    signal full_r     : std_logic := '0';
begin

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                sample_cnt <= 0;
                wr_addr    <= 0;
                full_r     <= '0';
            elsif tick = '1' and run = '1' then
                if sample_cnt = SAMPLE_TICKS - 1 then
                    sample_cnt   <= 0;
                    ram(wr_addr) <= din;
                    if wr_addr = DEPTH - 1 then
                        wr_addr <= 0;
                        full_r  <= '1';
                    else
                        wr_addr <= wr_addr + 1;
                    end if;
                else
                    sample_cnt <= sample_cnt + 1;
                end if;
            end if;

            if to_integer(rd_addr) < DEPTH then
                rd_data <= ram(to_integer(rd_addr));
            else
                rd_data <= (others => '0');
            end if;
        end if;
    end process;

    wr_index <= to_unsigned(wr_addr, 9);
    full     <= full_r;

end architecture;
