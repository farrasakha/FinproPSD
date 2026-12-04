library ieee;
use ieee.std_logic_1164.all;

entity tb_tick_gen is
end entity;

architecture sim of tb_tick_gen is
    signal clk, rst, fast, pause, tick : std_logic := '0';
    signal done      : boolean := false;
    signal tick_cnt  : integer := 0;
begin

    clk <= not clk after 5 ns when not done else clk;

    dut : entity work.tick_gen
        generic map (CLK_FREQ => 10)
        port map (clk => clk, rst => rst, fast => fast, pause => pause, tick => tick);

    process(clk)
    begin
        if rising_edge(clk) and tick = '1' then
            tick_cnt <= tick_cnt + 1;
        end if;
    end process;

    process
        variable start : integer;
        variable t0    : time;
    begin
        rst <= '1';
        wait for 20 ns;
        rst <= '0';

        wait until rising_edge(clk) and tick = '1';
        t0 := now;
        wait until rising_edge(clk) and tick = '1';
        assert now - t0 = 100 ns
            report "normal mode: one tick every 10 clocks expected" severity error;

        fast <= '1';
        wait until rising_edge(clk) and tick = '1';
        t0 := now;
        wait until rising_edge(clk) and tick = '1';
        assert now - t0 = 10 ns
            report "fast mode: one tick every clock expected" severity error;

        fast  <= '0';
        pause <= '1';
        wait for 20 ns;
        start := tick_cnt;
        wait for 1000 ns;
        assert tick_cnt - start = 0
            report "pause: expected 0 ticks, got " & integer'image(tick_cnt - start) severity error;

        report "tb_tick_gen finished";
        done <= true;
        wait;
    end process;

end architecture;
