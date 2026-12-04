library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pet_pkg.all;

entity life_fsm is
    port (
        clk       : in  std_logic;
        rst       : in  std_logic;
        tick      : in  std_logic;
        feed_btn  : in  std_logic;
        play_btn  : in  std_logic;
        sleep_btn : in  std_logic;
        heal_btn  : in  std_logic;
        energy    : in  stat_t;
        health    : in  stat_t;
        phase     : out std_logic_vector(1 downto 0);
        feed_ok   : out std_logic;
        play_ok   : out std_logic;
        heal_ok   : out std_logic;
        sleeping  : out std_logic;
        stats_run : out std_logic
    );
end entity;

architecture rtl of life_fsm is
    type state_t is (EGG, AWAKE, SLEEP, GONE);
    signal state       : state_t := EGG;
    signal hatch_count : integer range 0 to HATCH_TICKS - 1 := 0;
begin

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                state       <= EGG;
                hatch_count <= 0;
            else
                case state is
                    when EGG =>
                        if tick = '1' then
                            if hatch_count = HATCH_TICKS - 1 then
                                hatch_count <= 0;
                                state       <= AWAKE;
                            else
                                hatch_count <= hatch_count + 1;
                            end if;
                        end if;

                    when AWAKE =>
                        if health = 0 then
                            state <= GONE;
                        elsif energy = 0 then
                            state <= SLEEP;
                        elsif sleep_btn = '1' and energy /= STAT_MAX then
                            state <= SLEEP;
                        end if;

                    when SLEEP =>
                        if health = 0 then
                            state <= GONE;
                        elsif energy = STAT_MAX or sleep_btn = '1' then
                            state <= AWAKE;
                        end if;

                    when GONE =>
                        null;
                end case;
            end if;
        end if;
    end process;

    feed_ok <= feed_btn when state = AWAKE else '0';
    play_ok <= play_btn when state = AWAKE else '0';
    heal_ok <= heal_btn when state = AWAKE or state = SLEEP else '0';

    sleeping  <= '1' when state = SLEEP else '0';
    stats_run <= '1' when state = AWAKE or state = SLEEP else '0';

    with state select
        phase <= PHASE_EGG   when EGG,
                 PHASE_AWAKE when AWAKE,
                 PHASE_SLEEP when SLEEP,
                 PHASE_GONE  when GONE;

end architecture;
