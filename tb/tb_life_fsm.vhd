library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pet_pkg.all;

entity tb_life_fsm is
end entity;

architecture sim of tb_life_fsm is
    signal clk, rst, tick : std_logic := '0';
    signal feed_btn, play_btn, sleep_btn, heal_btn : std_logic := '0';
    signal energy, health : stat_t := to_unsigned(100, 7);
    signal phase : std_logic_vector(1 downto 0);
    signal feed_ok, play_ok, heal_ok, sleeping, stats_run : std_logic;
    signal done : boolean := false;
begin

    clk <= not clk after 5 ns when not done else clk;

    dut : entity work.life_fsm
        port map (
            clk => clk, rst => rst, tick => tick,
            feed_btn => feed_btn, play_btn => play_btn,
            sleep_btn => sleep_btn, heal_btn => heal_btn,
            energy => energy, health => health,
            phase => phase, feed_ok => feed_ok, play_ok => play_ok,
            heal_ok => heal_ok, sleeping => sleeping, stats_run => stats_run
        );

    process
        procedure give_tick is
        begin
            wait until falling_edge(clk);
            tick <= '1';
            wait until falling_edge(clk);
            tick <= '0';
        end procedure;

        procedure press(signal b : out std_logic) is
        begin
            wait until falling_edge(clk);
            b <= '1';
            wait until falling_edge(clk);
            b <= '0';
        end procedure;
    begin
        rst <= '1';
        wait for 20 ns;
        rst <= '0';

        assert phase = PHASE_EGG report "should start as EGG" severity error;

        for i in 1 to HATCH_TICKS - 1 loop
            give_tick;
        end loop;
        assert phase = PHASE_EGG report "hatched too early" severity error;
        give_tick;
        assert phase = PHASE_AWAKE report "should hatch after 10 ticks" severity error;

        wait until falling_edge(clk);
        feed_btn <= '1';
        wait for 1 ns;
        assert feed_ok = '1' report "feed should be allowed when AWAKE" severity error;
        wait until falling_edge(clk);
        feed_btn <= '0';

        press(sleep_btn);
        assert phase = PHASE_AWAKE report "sleep must be rejected when energy = 100" severity error;

        energy <= to_unsigned(50, 7);
        press(sleep_btn);
        assert phase = PHASE_SLEEP report "should sleep when energy < 100" severity error;

        wait until falling_edge(clk);
        feed_btn <= '1';
        heal_btn <= '1';
        wait for 1 ns;
        assert feed_ok = '0' report "feed must be rejected when SLEEP" severity error;
        assert heal_ok = '1' report "heal should be allowed when SLEEP" severity error;
        wait until falling_edge(clk);
        feed_btn <= '0';
        heal_btn <= '0';

        energy <= to_unsigned(100, 7);
        wait until falling_edge(clk);
        wait until falling_edge(clk);
        assert phase = PHASE_AWAKE report "should wake up when energy = 100" severity error;

        energy <= to_unsigned(0, 7);
        wait until falling_edge(clk);
        wait until falling_edge(clk);
        assert phase = PHASE_SLEEP report "energy = 0 should force sleep" severity error;

        health <= to_unsigned(0, 7);
        wait until falling_edge(clk);
        wait until falling_edge(clk);
        assert phase = PHASE_GONE report "health = 0 should end the game" severity error;
        assert stats_run = '0' report "stats must stop when GONE" severity error;

        rst <= '1';
        wait until falling_edge(clk);
        rst <= '0';
        wait until falling_edge(clk);
        assert phase = PHASE_EGG report "reset should go back to EGG" severity error;

        report "tb_life_fsm finished";
        done <= true;
        wait;
    end process;

end architecture;
