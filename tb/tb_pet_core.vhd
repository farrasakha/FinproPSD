library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pet_pkg.all;

entity tb_pet_core is
end entity;

architecture sim of tb_pet_core is
    constant CLK_FREQ : integer := 10;

    signal clk      : std_logic := '0';
    signal btn, sw  : std_logic_vector(3 downto 0) := (others => '0');
    signal cmd      : std_logic_vector(3 downto 0) := (others => '0');
    signal led, crit : std_logic_vector(3 downto 0);
    signal rgb      : std_logic_vector(2 downto 0);
    signal fullness, happiness, energy, health : stat_t;
    signal phase, mood, stage : std_logic_vector(1 downto 0);
    signal sick, paused, fast, hist_full : std_logic;
    signal age_days   : unsigned(15 downto 0);
    signal hist_data  : std_logic_vector(31 downto 0);
    signal hist_index : unsigned(8 downto 0);
    signal done       : boolean := false;
begin

    clk <= not clk after 5 ns when not done else clk;

    dut : entity work.pet_core
        generic map (CLK_FREQ => CLK_FREQ, DEBOUNCE_CYCLES => 2)
        port map (
            clk => clk, ext_rst => '0', btn => btn, sw => sw, cmd => cmd,
            hist_addr => (others => '0'), led => led, rgb => rgb,
            fullness => fullness, happiness => happiness, energy => energy, health => health,
            phase => phase, mood => mood, stage => stage, sick => sick, crit => crit,
            paused => paused, fast => fast, age_days => age_days,
            hist_data => hist_data, hist_index => hist_index, hist_full => hist_full
        );

    process
        procedure wait_ticks(n : integer) is
        begin
            wait for n * CLK_FREQ * 10 ns;
        end procedure;

        procedure press(i : integer) is
        begin
            btn(i) <= '1';
            wait for 80 ns;
            btn(i) <= '0';
            wait for 80 ns;
        end procedure;

        procedure do_reset is
        begin
            sw(0) <= '1';
            wait for 50 ns;
            sw(0) <= '0';
            wait for 50 ns;
        end procedure;

        variable before : integer;
    begin
        do_reset;
        assert phase = PHASE_EGG report "should start as EGG" severity error;
        assert rgb = "110" report "EGG should be yellow" severity error;

        -- hatch, then feed: 80 + 30 saturates at 100
        wait_ticks(HATCH_TICKS + 1);
        assert phase = PHASE_AWAKE report "should hatch" severity error;
        press(0);
        assert to_integer(fullness) = 100 report "feed should saturate at 100" severity error;

        -- feed during sleep is rejected
        press(1);
        press(2);
        assert phase = PHASE_SLEEP report "should be asleep" severity error;
        assert rgb = "001" report "SLEEP should be blue" severity error;
        before := to_integer(fullness);
        press(0);
        assert to_integer(fullness) <= before report "feed during sleep must be rejected" severity error;

        -- pause freezes the game
        sw(2) <= '1';
        wait for 50 ns;
        before := to_integer(fullness);
        wait_ticks(20);
        assert to_integer(fullness) = before report "pause should freeze stats" severity error;
        sw(2) <= '0';

        -- fast mode: 10x more ticks
        sw(1) <= '1';
        before := to_integer(fullness);
        wait_ticks(3);
        assert before - to_integer(fullness) >= 8 report "fast mode should speed up decay" severity error;
        sw(1) <= '0';

        -- left alone: gets sick, sleep + sick, heal works
        wait until sick = '1' for 20 ms;
        wait for 1 ns;
        assert sick = '1' report "pet should get sick" severity error;
        assert led(3) = '1' report "LD3 should show low health" severity error;
        if phase = PHASE_AWAKE and energy < 100 then
            press(2);
        end if;
        assert phase = PHASE_SLEEP report "should sleep while sick" severity error;
        before := to_integer(health);
        press(3);
        assert to_integer(health) >= before + HEAL_GAIN - 1 report "heal should work in SLEEP" severity error;

        -- left alone until game over
        wait until phase = PHASE_GONE for 20 ms;
        assert phase = PHASE_GONE report "pet should leave when health = 0" severity error;
        assert led = "0000" and rgb = "000" report "GONE should turn indicators off" severity error;
        assert hist_index /= 0 or hist_full = '1' report "history should have samples" severity error;

        -- reset starts over
        do_reset;
        assert phase = PHASE_EGG report "reset should go back to EGG" severity error;
        assert to_integer(fullness) = INIT_FULLNESS and to_integer(health) = INIT_HEALTH
            report "reset should restore start values" severity error;
        assert age_days = 0 report "reset should clear age" severity error;

        report "tb_pet_core finished";
        done <= true;
        wait;
    end process;

end architecture;
