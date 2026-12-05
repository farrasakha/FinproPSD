library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pet_pkg.all;

-- AXI4-Lite slave around pet_core
-- 0x00 STATUS (R)  0x04 STATE (R)  0x08 AGE (R)  0x0C CMD (W)
-- 0x10 HIST_ADDR (W)  0x14 HIST_DATA (R)  0x18 HIST_INFO (R)
entity pet_axi is
    generic (
        CLK_FREQ        : integer := 100_000_000;
        DEBOUNCE_CYCLES : integer := 1_000_000
    );
    port (
        btn : in  std_logic_vector(3 downto 0);
        sw  : in  std_logic_vector(3 downto 0);
        led : out std_logic_vector(3 downto 0);
        rgb : out std_logic_vector(2 downto 0);

        s_axi_aclk    : in  std_logic;
        s_axi_aresetn : in  std_logic;
        s_axi_awaddr  : in  std_logic_vector(4 downto 0);
        s_axi_awprot  : in  std_logic_vector(2 downto 0);
        s_axi_awvalid : in  std_logic;
        s_axi_awready : out std_logic;
        s_axi_wdata   : in  std_logic_vector(31 downto 0);
        s_axi_wstrb   : in  std_logic_vector(3 downto 0);
        s_axi_wvalid  : in  std_logic;
        s_axi_wready  : out std_logic;
        s_axi_bresp   : out std_logic_vector(1 downto 0);
        s_axi_bvalid  : out std_logic;
        s_axi_bready  : in  std_logic;
        s_axi_araddr  : in  std_logic_vector(4 downto 0);
        s_axi_arprot  : in  std_logic_vector(2 downto 0);
        s_axi_arvalid : in  std_logic;
        s_axi_arready : out std_logic;
        s_axi_rdata   : out std_logic_vector(31 downto 0);
        s_axi_rresp   : out std_logic_vector(1 downto 0);
        s_axi_rvalid  : out std_logic;
        s_axi_rready  : in  std_logic
    );
    attribute X_INTERFACE_PARAMETER : string;
    attribute X_INTERFACE_PARAMETER of s_axi_aclk : signal is
        "ASSOCIATED_BUSIF s_axi, ASSOCIATED_RESET s_axi_aresetn";
end entity;

architecture rtl of pet_axi is
    signal clk, rst : std_logic;

    signal awready, wready, bvalid : std_logic := '0';
    signal arready, rvalid         : std_logic := '0';
    signal rdata                   : std_logic_vector(31 downto 0) := (others => '0');

    signal cmd       : std_logic_vector(3 downto 0) := (others => '0');
    signal hist_addr : unsigned(8 downto 0) := (others => '0');

    signal fullness, happiness, energy, health : stat_t;
    signal phase, mood, stage                  : std_logic_vector(1 downto 0);
    signal sick, paused, fast, hist_full       : std_logic;
    signal crit                                : std_logic_vector(3 downto 0);
    signal age_days                            : unsigned(15 downto 0);
    signal hist_data                           : std_logic_vector(31 downto 0);
    signal hist_index                          : unsigned(8 downto 0);

    signal reg_status, reg_state, reg_age, reg_info : std_logic_vector(31 downto 0);
begin

    clk <= s_axi_aclk;
    rst <= not s_axi_aresetn;

    u_core : entity work.pet_core
        generic map (CLK_FREQ => CLK_FREQ, DEBOUNCE_CYCLES => DEBOUNCE_CYCLES)
        port map (
            clk        => clk,
            ext_rst    => rst,
            btn        => btn,
            sw         => sw,
            cmd        => cmd,
            hist_addr  => hist_addr,
            led        => led,
            rgb        => rgb,
            fullness   => fullness,
            happiness  => happiness,
            energy     => energy,
            health     => health,
            phase      => phase,
            mood       => mood,
            stage      => stage,
            sick       => sick,
            crit       => crit,
            paused     => paused,
            fast       => fast,
            age_days   => age_days,
            hist_data  => hist_data,
            hist_index => hist_index,
            hist_full  => hist_full
        );

    reg_status <= '0' & std_logic_vector(health) & '0' & std_logic_vector(energy) &
                  '0' & std_logic_vector(happiness) & '0' & std_logic_vector(fullness);

    reg_state <= (31 downto 13 => '0') & crit & fast & paused & stage & mood & sick & phase;

    reg_age  <= x"0000" & std_logic_vector(age_days);
    reg_info <= (31 downto 10 => '0') & hist_full & std_logic_vector(hist_index);

    -- write channel
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                awready   <= '0';
                wready    <= '0';
                bvalid    <= '0';
                cmd       <= (others => '0');
                hist_addr <= (others => '0');
            else
                cmd <= (others => '0');

                if awready = '0' and s_axi_awvalid = '1' and s_axi_wvalid = '1' and bvalid = '0' then
                    awready <= '1';
                    wready  <= '1';
                    case s_axi_awaddr(4 downto 2) is
                        when "011"  => cmd       <= s_axi_wdata(3 downto 0);
                        when "100"  => hist_addr <= unsigned(s_axi_wdata(8 downto 0));
                        when others => null;
                    end case;
                else
                    awready <= '0';
                    wready  <= '0';
                end if;

                if awready = '1' then
                    bvalid <= '1';
                elsif s_axi_bready = '1' then
                    bvalid <= '0';
                end if;
            end if;
        end if;
    end process;

    -- read channel
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                arready <= '0';
                rvalid  <= '0';
                rdata   <= (others => '0');
            else
                if arready = '0' and s_axi_arvalid = '1' and rvalid = '0' then
                    arready <= '1';
                    case s_axi_araddr(4 downto 2) is
                        when "000"  => rdata <= reg_status;
                        when "001"  => rdata <= reg_state;
                        when "010"  => rdata <= reg_age;
                        when "101"  => rdata <= hist_data;
                        when "110"  => rdata <= reg_info;
                        when others => rdata <= (others => '0');
                    end case;
                else
                    arready <= '0';
                end if;

                if arready = '1' then
                    rvalid <= '1';
                elsif s_axi_rready = '1' then
                    rvalid <= '0';
                end if;
            end if;
        end if;
    end process;

    s_axi_awready <= awready;
    s_axi_wready  <= wready;
    s_axi_bresp   <= "00";
    s_axi_bvalid  <= bvalid;
    s_axi_arready <= arready;
    s_axi_rdata   <= rdata;
    s_axi_rresp   <= "00";
    s_axi_rvalid  <= rvalid;

end architecture;
