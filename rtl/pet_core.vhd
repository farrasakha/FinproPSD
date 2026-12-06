library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pet_pkg.all;

entity pet_core is
    generic (
        CLK_FREQ        : integer := 100_000_000;
        DEBOUNCE_CYCLES : integer := 1_000_000
    );
    port (
        clk        : in  std_logic;
        ext_rst    : in  std_logic;
        btn        : in  std_logic_vector(3 downto 0);
        sw         : in  std_logic_vector(3 downto 0);
        cmd        : in  std_logic_vector(3 downto 0);
        hist_addr  : in  unsigned(8 downto 0);
        led        : out std_logic_vector(3 downto 0);
        rgb        : out std_logic_vector(2 downto 0);
        fullness   : out stat_t;
        happiness  : out stat_t;
        energy     : out stat_t;
        health     : out stat_t;
        phase      : out std_logic_vector(1 downto 0);
        mood       : out std_logic_vector(1 downto 0);
        stage      : out std_logic_vector(1 downto 0);
        sick       : out std_logic;
        crit       : out std_logic_vector(3 downto 0);
        paused     : out std_logic;
        fast       : out std_logic;
        age_days   : out unsigned(15 downto 0);
        hist_data  : out std_logic_vector(31 downto 0);
        hist_index : out unsigned(8 downto 0);
        hist_full  : out std_logic
    );
end entity;

architecture structural of pet_core is
    signal sw_meta, sw_sync : std_logic_vector(3 downto 0) := (others => '0');
    signal rst              : std_logic;

    signal btn_clean, btn_pulse, action : std_logic_vector(3 downto 0);

    signal tick                      : std_logic;
    signal phase_s, mood_s           : std_logic_vector(1 downto 0);
    signal feed_ok, play_ok, heal_ok : std_logic;
    signal sleeping, stats_run       : std_logic;
    signal full_s, happy_s           : stat_t;
    signal energy_s, health_s        : stat_t;
    signal crit_s                    : std_logic_vector(3 downto 0);
    signal sample                    : std_logic_vector(31 downto 0);
begin

    process(clk)
    begin
        if rising_edge(clk) then
            sw_meta <= sw;
            sw_sync <= sw_meta;
        end if;
    end process;

    rst <= ext_rst or sw_sync(0);

    btn_gen : for i in 0 to 3 generate
        db : entity work.debouncer
            generic map (DEBOUNCE_CYCLES => DEBOUNCE_CYCLES)
            port map (clk => clk, btn_in => btn(i), btn_clean => btn_clean(i));

        ed : entity work.edge_detect
            port map (clk => clk, btn_clean => btn_clean(i), btn_pulse => btn_pulse(i));
    end generate;

    action <= (btn_pulse or cmd) when sw_sync(2) = '0' else "0000";

    u_tick : entity work.tick_gen
        generic map (CLK_FREQ => CLK_FREQ)
        port map (clk => clk, rst => rst, fast => sw_sync(1), pause => sw_sync(2), tick => tick);

    u_fsm : entity work.life_fsm
        port map (
            clk       => clk,
            rst       => rst,
            tick      => tick,
            feed_btn  => action(0),
            play_btn  => action(1),
            sleep_btn => action(2),
            heal_btn  => action(3),
            energy    => energy_s,
            health    => health_s,
            phase     => phase_s,
            feed_ok   => feed_ok,
            play_ok   => play_ok,
            heal_ok   => heal_ok,
            sleeping  => sleeping,
            stats_run => stats_run
        );

    u_stat : entity work.stat_unit
        port map (
            clk       => clk,
            rst       => rst,
            tick      => tick,
            stats_run => stats_run,
            sleeping  => sleeping,
            feed_ok   => feed_ok,
            play_ok   => play_ok,
            heal_ok   => heal_ok,
            fullness  => full_s,
            happiness => happy_s,
            energy    => energy_s,
            health    => health_s
        );

    u_age : entity work.age_counter
        port map (clk => clk, rst => rst, tick => tick, phase => phase_s,
                  age_days => age_days, stage => stage);

    u_flags : entity work.flags_unit
        port map (fullness => full_s, happiness => happy_s, energy => energy_s,
                  health => health_s, crit => crit_s, sick => sick, mood => mood_s);

    u_led : entity work.led_rgb_driver
        port map (phase => phase_s, mood => mood_s, crit => crit_s, led => led, rgb => rgb);

    sample <= '0' & std_logic_vector(health_s) & '0' & std_logic_vector(energy_s) &
              '0' & std_logic_vector(happy_s)  & '0' & std_logic_vector(full_s);

    u_log : entity work.bram_log
        port map (clk => clk, rst => rst, tick => tick, run => stats_run, din => sample,
                  rd_addr => hist_addr, rd_data => hist_data,
                  wr_index => hist_index, full => hist_full);

    fullness  <= full_s;
    happiness <= happy_s;
    energy    <= energy_s;
    health    <= health_s;
    phase     <= phase_s;
    mood      <= mood_s;
    crit      <= crit_s;
    paused    <= sw_sync(2);
    fast      <= sw_sync(1);

end architecture;
