library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- PL-only top level (backup demo, 125 MHz board clock)
entity pet_top is
    port (
        clk : in  std_logic;
        btn : in  std_logic_vector(3 downto 0);
        sw  : in  std_logic_vector(3 downto 0);
        led : out std_logic_vector(3 downto 0);
        rgb : out std_logic_vector(2 downto 0)
    );
end entity;

architecture structural of pet_top is
begin

    u_core : entity work.pet_core
        generic map (
            CLK_FREQ        => 125_000_000,
            DEBOUNCE_CYCLES => 1_250_000
        )
        port map (
            clk        => clk,
            ext_rst    => '0',
            btn        => btn,
            sw         => sw,
            cmd        => "0000",
            hist_addr  => (others => '0'),
            led        => led,
            rgb        => rgb,
            fullness   => open,
            happiness  => open,
            energy     => open,
            health     => open,
            phase      => open,
            mood       => open,
            stage      => open,
            sick       => open,
            crit       => open,
            paused     => open,
            fast       => open,
            age_days   => open,
            hist_data  => open,
            hist_index => open,
            hist_full  => open
        );

end architecture;
