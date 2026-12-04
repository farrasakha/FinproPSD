library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pet_pkg.all;

entity age_counter is
    port (
        clk      : in  std_logic;
        rst      : in  std_logic;
        tick     : in  std_logic;
        phase    : in  std_logic_vector(1 downto 0);
        age_days : out unsigned(15 downto 0);
        stage    : out std_logic_vector(1 downto 0)
    );
end entity;

architecture rtl of age_counter is
    signal day_cnt : integer range 0 to DAY_TICKS - 1 := 0;
    signal days    : unsigned(15 downto 0) := (others => '0');
begin

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                day_cnt <= 0;
                days    <= (others => '0');
            elsif tick = '1' and (phase = PHASE_AWAKE or phase = PHASE_SLEEP) then
                if day_cnt = DAY_TICKS - 1 then
                    day_cnt <= 0;
                    days    <= days + 1;
                else
                    day_cnt <= day_cnt + 1;
                end if;
            end if;
        end if;
    end process;

    stage <= STAGE_EGG   when phase = PHASE_EGG else
             STAGE_ADULT when days >= ADULT_DAY else
             STAGE_TEEN  when days >= TEEN_DAY else
             STAGE_BABY;

    age_days <= days;

end architecture;
