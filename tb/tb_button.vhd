library ieee;
use ieee.std_logic_1164.all;

-- debouncer + edge_detect
entity tb_button is
end entity;

architecture sim of tb_button is
    signal clk, btn_in, btn_clean, btn_pulse : std_logic := '0';
    signal pulse_cnt : integer := 0;
    signal done      : boolean := false;
begin

    clk <= not clk after 5 ns when not done else clk;

    db : entity work.debouncer
        generic map (DEBOUNCE_CYCLES => 4)
        port map (clk => clk, btn_in => btn_in, btn_clean => btn_clean);

    ed : entity work.edge_detect
        port map (clk => clk, btn_clean => btn_clean, btn_pulse => btn_pulse);

    process(clk)
    begin
        if rising_edge(clk) and btn_pulse = '1' then
            pulse_cnt <= pulse_cnt + 1;
        end if;
    end process;

    process
    begin
        wait for 50 ns;

        -- bouncing press, then held down
        for i in 1 to 3 loop
            btn_in <= '1';
            wait for 10 ns;
            btn_in <= '0';
            wait for 10 ns;
        end loop;
        btn_in <= '1';
        wait for 300 ns;
        assert pulse_cnt = 1
            report "one press should give 1 pulse, got " & integer'image(pulse_cnt) severity error;

        btn_in <= '0';
        wait for 200 ns;
        assert pulse_cnt = 1 report "release must not give a pulse" severity error;

        btn_in <= '1';
        wait for 200 ns;
        btn_in <= '0';
        wait for 200 ns;
        assert pulse_cnt = 2
            report "second press should give a 2nd pulse, got " & integer'image(pulse_cnt) severity error;

        report "tb_button finished";
        done <= true;
        wait;
    end process;

end architecture;
