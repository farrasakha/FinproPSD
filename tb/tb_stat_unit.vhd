library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pet_pkg.all;

entity tb_stat_unit is
end entity;

architecture sim of tb_stat_unit is
    signal clk, rst, tick : std_logic := '0';
    signal stats_run, sleeping : std_logic := '0';
    signal feed_ok, play_ok, heal_ok : std_logic := '0';
    signal fullness, happiness, energy, health : stat_t;
    signal done : boolean := false;
begin

    clk <= not clk after 5 ns when not done else clk;

    dut : entity work.stat_unit
        port map (
            clk => clk, rst => rst, tick => tick,
            stats_run => stats_run, sleeping => sleeping,
            feed_ok => feed_ok, play_ok => play_ok, heal_ok => heal_ok,
            fullness => fullness, happiness => happiness,
            energy => energy, health => health
        );

    process
        procedure give_ticks(n : integer) is
        begin
            for i in 1 to n loop
                wait until falling_edge(clk);
                tick <= '1';
                wait until falling_edge(clk);
                tick <= '0';
            end loop;
        end procedure;

        procedure pulse(signal s : out std_logic) is
        begin
            wait until falling_edge(clk);
            s <= '1';
            wait until falling_edge(clk);
            s <= '0';
        end procedure;

        procedure check(actual : stat_t; expected : integer; name : string) is
        begin
            assert to_integer(actual) = expected
                report name & ": expected " & integer'image(expected) &
                       ", got " & integer'image(to_integer(actual))
                severity error;
        end procedure;
    begin
        rst <= '1';
        wait for 20 ns;
        rst <= '0';
        wait until falling_edge(clk);

        check(fullness, 80, "init fullness");
        check(happiness, 80, "init happiness");
        check(energy, 100, "init energy");
        check(health, 100, "init health");

        stats_run <= '1';
        give_ticks(3);
        check(fullness, 79, "fullness after 3 ticks");
        check(happiness, 80, "happiness after 3 ticks");

        pulse(feed_ok);
        check(fullness, 100, "feed saturates at 100");

        pulse(play_ok);
        check(happiness, 100, "play saturates at 100");
        check(energy, 90, "play costs 10 energy");

        sleeping <= '1';
        give_ticks(5);
        check(energy, 100, "sleep restores energy up to 100");
        sleeping <= '0';

        stats_run <= '0';
        give_ticks(10);
        check(energy, 100, "no change when stats_run = 0");

        stats_run <= '1';
        give_ticks(400);
        check(fullness, 0, "fullness saturates at 0");
        assert health < 100 report "health should drop when fullness is low" severity error;

        pulse(heal_ok);
        assert health >= HEAL_GAIN report "heal should add health" severity error;

        report "tb_stat_unit finished";
        done <= true;
        wait;
    end process;

end architecture;
