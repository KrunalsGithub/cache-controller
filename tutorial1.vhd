library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tutorial1 is 
    Port ( clk      : in  STD_LOGIC);
end tutorial1;

architecture Behavioral of tutorial1 is

    component icon
        PORT ( CONTROL0 : INOUT STD_LOGIC_VECTOR(35 DOWNTO 0);
               CONTROL1 : INOUT STD_LOGIC_VECTOR(35 DOWNTO 0));
    end component;
 
    component ila
        PORT ( CONTROL : INOUT STD_LOGIC_VECTOR(35 DOWNTO 0);
               CLK     : IN    STD_LOGIC;
               DATA    : IN    STD_LOGIC_VECTOR(83 DOWNTO 0);
               TRIG0   : IN    STD_LOGIC_VECTOR(7 DOWNTO 0));
    end component;

    component vio
        PORT ( CONTROL   : INOUT STD_LOGIC_VECTOR(35 DOWNTO 0);
               ASYNC_OUT : OUT   STD_LOGIC_VECTOR(17 DOWNTO 0));
    end component;

    component CPU_gen
        Port ( clk     : in  STD_LOGIC;
               rst     : in  STD_LOGIC;
               trig    : in  STD_LOGIC;
               Address : out STD_LOGIC_VECTOR (15 downto 0);
               wr_rd   : out STD_LOGIC;
               cs      : out STD_LOGIC;
               DOut    : out STD_LOGIC_VECTOR (7 downto 0));
    end component;

    component CacheController
        Port ( clk        : in  STD_LOGIC;
               rst        : in  STD_LOGIC;
               Add_in     : in  STD_LOGIC_VECTOR (15 downto 0);
               Wr_in      : in  STD_LOGIC;
               CS         : in  STD_LOGIC;
               Add_out    : out STD_LOGIC_VECTOR (15 downto 0);
               Wr_out     : out STD_LOGIC;
               MSTRB      : out STD_LOGIC;
               Din_s      : out STD_LOGIC;
               Dout_s     : out STD_LOGIC;
               Wen        : out STD_LOGIC;
               Add_Cache  : out STD_LOGIC_VECTOR (7 downto 0);
               Next_state : out STD_LOGIC_VECTOR (2 downto 0);
               RDY        : out STD_LOGIC;
               dBit       : out STD_LOGIC);
    end component;

    component SRAM
        Port ( clk         : in  STD_LOGIC;
               wen         : in  STD_LOGIC;
               AddrIn      : in  STD_LOGIC_VECTOR (7 downto 0);
               CPU_Din     : in  STD_LOGIC_VECTOR (7 downto 0);
               SDRAM_Din   : in  STD_LOGIC_VECTOR (7 downto 0);
               CPU_Dout    : out STD_LOGIC_VECTOR (7 downto 0);
               SDRAM_Dout  : out STD_LOGIC_VECTOR (7 downto 0);
               DinControl  : in  STD_LOGIC;
               DoutControl : in  STD_LOGIC);
    end component;

    component SDRAMController
        Port ( clk   : in  STD_LOGIC;
               Add   : in  STD_LOGIC_VECTOR (15 downto 0);
               Wr    : in  STD_LOGIC;
               MSTRB : in  STD_LOGIC;
               Din   : in  STD_LOGIC_VECTOR (7 downto 0);
               Dout  : out STD_LOGIC_VECTOR (7 downto 0));
    end component;
	 --- ChipScope signals
    signal control0 : STD_LOGIC_VECTOR(35 downto 0);
    signal control1 : STD_LOGIC_VECTOR(35 downto 0);
    signal ila_data : STD_LOGIC_VECTOR(83 downto 0);
    signal trig0    : STD_LOGIC_VECTOR(7 downto 0);
    signal vio_out  : STD_LOGIC_VECTOR(17 downto 0);

    signal rst : STD_LOGIC;

    signal cpu_address : STD_LOGIC_VECTOR(15 downto 0);
    signal cpu_wr_rd   : STD_LOGIC;
    signal cpu_cs      : STD_LOGIC;
    signal cpu_dout    : STD_LOGIC_VECTOR(7 downto 0);
    signal cpu_din     : STD_LOGIC_VECTOR(7 downto 0);
    signal cache_rdy   : STD_LOGIC;

    signal sdram_add   : STD_LOGIC_VECTOR(15 downto 0);
    signal sdram_wr    : STD_LOGIC;
    signal sdram_mstrb : STD_LOGIC;
    signal to_sdram    : STD_LOGIC_VECTOR(7 downto 0);
    signal from_sdram  : STD_LOGIC_VECTOR(7 downto 0);

    signal cache_add    : STD_LOGIC_VECTOR(7 downto 0);
    signal cache_wen    : STD_LOGIC;
    signal cache_din_s  : STD_LOGIC;
    signal cache_dout_s : STD_LOGIC;

    signal state_out : STD_LOGIC_VECTOR(2 downto 0);
    signal dirtyBit  : STD_LOGIC;

begin

    rst <= vio_out(0);

    sys_icon : icon
        port map ( CONTROL0 => control0,
                   CONTROL1 => control1 );

    sys_ila : ila
        port map ( CONTROL => control0,
                   CLK     => clk,
                   DATA    => ila_data,
                   TRIG0   => trig0 );

    system_vio : vio
        port map ( CONTROL   => control1,
                   ASYNC_OUT => vio_out );

	 -- Cache System
    cpu_generator : CPU_gen
        port map ( clk     => clk,
                   rst     => rst,
                   trig    => cache_rdy,
                   Address => cpu_address,
                   wr_rd   => cpu_wr_rd,
                   cs      => cpu_cs,
                   DOut    => cpu_dout );

    cache_ctrl : CacheController
        port map ( clk        => clk,
                   rst        => rst,
                   Add_in     => cpu_address,
                   Wr_in      => cpu_wr_rd,
                   CS         => cpu_cs,
                   Add_out    => sdram_add,
                   Wr_out     => sdram_wr,
                   MSTRB      => sdram_mstrb,
                   Din_s      => cache_din_s,
                   Dout_s     => cache_dout_s,
                   Wen        => cache_wen,
                   Add_Cache  => cache_add,
                   Next_state => state_out,
                   RDY        => cache_rdy,
                   dBit       => dirtyBit );

    cache_sram : SRAM
        port map ( clk         => clk,
                   wen         => cache_wen,
                   AddrIn      => cache_add,
                   CPU_Din     => cpu_dout,
                   SDRAM_Din   => from_sdram,
                   CPU_Dout    => cpu_din,
                   SDRAM_Dout  => to_sdram,
                   DinControl  => cache_din_s,
                   DoutControl => cache_dout_s );

    sdram_ctrl : SDRAMController
        port map ( clk   => clk,
                   Add   => sdram_add,
                   Wr    => sdram_wr,
                   MSTRB => sdram_mstrb,
                   Din   => to_sdram,
                   Dout  => from_sdram );

    -------------------
    -- ILA data
    -------------------
    ila_data(0)            <= cpu_cs;
    ila_data(1)            <= cpu_wr_rd;
    ila_data(2)            <= cache_rdy;
    ila_data(3)            <= sdram_mstrb;
    ila_data(4)            <= sdram_wr;
    ila_data(5)            <= cache_wen;
    ila_data(6)            <= cache_din_s;
    ila_data(7)            <= cache_dout_s;
    ila_data(8)            <= dirtyBit;
    ila_data(11 downto 9)  <= state_out;
    ila_data(27 downto 12) <= cpu_address;
    ila_data(35 downto 28) <= cpu_dout;
    ila_data(43 downto 36) <= cpu_din;
    ila_data(51 downto 44) <= cache_add;
    ila_data(67 downto 52) <= sdram_add;
    ila_data(75 downto 68) <= to_sdram;
    ila_data(83 downto 76) <= from_sdram;
 
    -----------------------
    -- ILA trigger
    -----------------------
    trig0(0)          <= cpu_cs;
    trig0(1)          <= sdram_mstrb;
    trig0(2)          <= cache_rdy;
    trig0(3)          <= cpu_wr_rd;
    trig0(4)          <= dirtyBit;
    trig0(7 downto 5) <= state_out;

end Behavioral;