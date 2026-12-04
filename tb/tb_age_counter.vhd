library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pet_pkg.all;

entity tb_age_counter is
end entity;

architecture sim of tb_age_counter is
    signal clk, rst, tick : std_logic := '0';
    signal phase    : std_logic_vector(1 downto 0) := PHASE_EGG;
    signal age_days : unsigned(15 downto 0);
    signal stage    : std_logic_vector(1 downto 0);
    signal done     : boolean := false;
begin

    clk <= not clk after 5 ns when not done else clk;

    dut : entity work.age_counter
        port map (clk => clk, rst => rst, tick => tick, phase => phase,
                  age_days => age_days, stage => stage);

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
    begin
        rst <= '1';
        wait for 20 ns;
        rst <= '0';

        give_ticks(DAY_TICKS);
        assert age_days = 0 report "age must not grow as EGG" severity error;
        assert stage = STAGE_EGG report "stage should be EGG" severity error;

        phase <= PHASE_AWAKE;
        give_ticks(DAY_TICKS);
        assert age_days = 1 report "one day should pass" severity error;
        assert stage = STAGE_BABY report "stage should be BABY" severity error;

        phase <= PHASE_SLEEP;
        give_ticks(DAY_TICKS);
        assert stage = STAGE_TEEN report "stage should be TEEN at day 2" severity error;

        phase <= PHASE_AWAKE;
        give_ticks(3 * DAY_TICKS);
        assert age_days = 5 report "age should be 5 days" severity error;
        assert stage = STAGE_ADULT report "stage should be ADULT at day 5" severity error;

        phase <= PHASE_GONE;
        give_ticks(DAY_TICKS);
        assert age_days = 5 report "age must stop when GONE" severity error;

        report "tb_age_counter finished";
        done <= true;
        wait;
    end process;

end architecture;
