library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_bram_log is
end entity;

architecture sim of tb_bram_log is
    signal clk, rst, tick : std_logic := '0';
    signal run      : std_logic := '1';
    signal din      : std_logic_vector(31 downto 0) := (others => '0');
    signal rd_addr  : unsigned(8 downto 0) := (others => '0');
    signal rd_data  : std_logic_vector(31 downto 0);
    signal wr_index : unsigned(8 downto 0);
    signal full     : std_logic;
    signal done     : boolean := false;
begin

    clk <= not clk after 5 ns when not done else clk;

    dut : entity work.bram_log
        generic map (DEPTH => 4, SAMPLE_TICKS => 2)
        port map (clk => clk, rst => rst, tick => tick, run => run, din => din,
                  rd_addr => rd_addr, rd_data => rd_data,
                  wr_index => wr_index, full => full);

    process
        procedure give_tick is
        begin
            wait until falling_edge(clk);
            tick <= '1';
            wait until falling_edge(clk);
            tick <= '0';
        end procedure;
    begin
        rst <= '1';
        wait for 20 ns;
        rst <= '0';

        for i in 1 to 8 loop
            din <= std_logic_vector(to_unsigned(i, 32));
            give_tick;
        end loop;
        assert wr_index = 0 and full = '1' report "4 samples should fill and wrap" severity error;

        rd_addr <= to_unsigned(1, 9);
        wait until falling_edge(clk);
        wait until falling_edge(clk);
        assert to_integer(unsigned(rd_data)) = 4 report "address 1 should hold sample 4" severity error;

        din <= std_logic_vector(to_unsigned(99, 32));
        give_tick;
        give_tick;
        rd_addr <= to_unsigned(0, 9);
        wait until falling_edge(clk);
        wait until falling_edge(clk);
        assert to_integer(unsigned(rd_data)) = 99 report "oldest entry should be overwritten" severity error;
        assert wr_index = 1 report "write index should move to 1" severity error;

        report "tb_bram_log finished";
        done <= true;
        wait;
    end process;

end architecture;
