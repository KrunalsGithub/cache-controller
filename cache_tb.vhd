----------------------------------------------------------------------------------
-- Module Name:   cache_tb
-- Project:       COE758 Project 1 - Memory Hierarchy: Cache Controller
--
-- Description:   Behavioural testbench for ISim. Instantiates CPU_gen,
--                CacheController, SRAM and SDRAMController directly and
--                drives clk and rst. No ChipScope cores -- ICON/ILA/VIO are
--                JTAG netlists and do not simulate.
--
--                CPU_gen's trig is driven by the controller's RDY, exactly as
--                in the synthesised top level, so the CPU transaction pattern
--                advances on its own.
--
-- Usage in ISE:
--   1. Add this file as a source, with Association = Simulation.
--   2. In the Design panel, switch the view radio button to "Simulation"
--      and select "Behavioral".
--   3. Select cache_tb in the hierarchy.
--   4. Processes -> ISim Simulator -> Simulate Behavioral Model.
--   5. In the ISim console: restart, then  run 100 us
--
--   To see inside the controller: in the Instances and Processes panel expand
--   cache_tb -> cache_ctrl, then drag current_state, counter, i, tag_memory,
--   validBits and dirtyBits into the waveform window.
--
--   Clock period is 20 ns (50 MHz), so one clock = 20 ns and ISim reports
--   time directly -- no sample-index conversion needed for the timing table.
----------------------------------------------------------------------------------
 
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
 
entity cache_tb is
end cache_tb;
 
architecture behavior of cache_tb is
 
    constant CLK_PERIOD : time := 20 ns;        -- 50 MHz
 
    --------------------------------------------------------------------
    -- Components under test
    --------------------------------------------------------------------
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
               RDY        : out STD_LOGIC;
               Add_out    : out STD_LOGIC_VECTOR (15 downto 0);
               Wr_out     : out STD_LOGIC;
               MSTRB      : out STD_LOGIC;
               Din_s      : out STD_LOGIC;
               Dout_s     : out STD_LOGIC;
               Wen        : out STD_LOGIC;
               Add_Cache  : out STD_LOGIC_VECTOR (7 downto 0);
               Next_state : out STD_LOGIC_VECTOR (2 downto 0);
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
 
    --------------------------------------------------------------------
    -- Stimulus
    --------------------------------------------------------------------
    signal clk : STD_LOGIC := '0';
    signal rst : STD_LOGIC := '1';
 
    --------------------------------------------------------------------
    -- Interconnect (all of these appear in the ISim waveform)
    --------------------------------------------------------------------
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
 
    --------------------------------------------------------------------
    -- 50 MHz clock
    --------------------------------------------------------------------
    clk_process : process
    begin
        clk <= '0';
        wait for CLK_PERIOD / 2;
        clk <= '1';
        wait for CLK_PERIOD / 2;
    end process;
 
    --------------------------------------------------------------------
    -- Reset: hold for 10 clocks, then release and let the CPU pattern run
    --------------------------------------------------------------------
    rst_process : process
    begin
        rst <= '1';
        wait for 10 * CLK_PERIOD;
        rst <= '0';
        wait;
    end process;
 
    --------------------------------------------------------------------
    -- Design under test
    --------------------------------------------------------------------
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
                   RDY        => cache_rdy,
                   Add_out    => sdram_add,
                   Wr_out     => sdram_wr,
                   MSTRB      => sdram_mstrb,
                   Din_s      => cache_din_s,
                   Dout_s     => cache_dout_s,
                   Wen        => cache_wen,
                   Add_Cache  => cache_add,
                   Next_state => state_out,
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
 
end behavior;
