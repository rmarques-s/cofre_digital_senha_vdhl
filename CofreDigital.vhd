library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity CofreDigital is
    port (
        -- Entradas
        CLOCK_50 : in std_logic;                    
        KEY      : in std_logic_vector(3 downto 0); 
        
        -- MUDANÇA AQUI: Reduzimos para apenas 10 chaves (0 a 9)
        SW       : in std_logic_vector(9 downto 0); 
        
        -- Saídas
        LEDR     : out std_logic_vector(17 downto 0); 
        LEDG     : out std_logic_vector(8 downto 0)   
    );
end CofreDigital;

architecture rtl of CofreDigital is

    component datapath
        port (
            clk, rst   : in  std_logic;
            key_data   : in  std_logic_vector(3 downto 0);
            reg_load   : in  std_logic;
            count_inc  : in  std_logic;
            count_clr  : in  std_logic;
            pass_match : out std_logic;
            count_eq_4 : out std_logic
        );
    end component;

    component controller
        port (
            clk, rst    : in  std_logic;
            key_pressed : in  std_logic;
            pass_match  : in  std_logic;
            count_eq_4  : in  std_logic;
            reg_load    : out std_logic;
            count_inc   : out std_logic;
            count_clr   : out std_logic;
            led_green   : out std_logic;
            led_red     : out std_logic
        );
    end component;

    -- Sinais internos (Com valor inicial := '0' para evitar UUUU)
    signal w_rst         : std_logic := '0';
    signal w_key_pressed : std_logic := '0';
    signal w_key_data    : std_logic_vector(3 downto 0) := "0000"; 
    
    signal w_reg_load    : std_logic := '0';
    signal w_count_inc   : std_logic := '0';
    signal w_count_clr   : std_logic := '0';
    signal w_pass_match  : std_logic := '0';
    signal w_count_eq_4  : std_logic := '0';
    signal w_led_green_out : std_logic := '0';
    signal w_led_red_out   : std_logic := '0';

begin

    -- Adaptação dos Botões
    w_rst <= NOT KEY(0);          
    w_key_pressed <= NOT KEY(1);  

    -- DECODIFICADOR DE TECLADO (Agora só olha até o bit 9)
    process(SW)
    begin
        if    SW(9) = '1' then w_key_data <= "1001"; 
        elsif SW(8) = '1' then w_key_data <= "1000"; 
        elsif SW(7) = '1' then w_key_data <= "0111"; 
        elsif SW(6) = '1' then w_key_data <= "0110"; 
        elsif SW(5) = '1' then w_key_data <= "0101"; 
        elsif SW(4) = '1' then w_key_data <= "0100"; 
        elsif SW(3) = '1' then w_key_data <= "0011"; 
        elsif SW(2) = '1' then w_key_data <= "0010"; 
        elsif SW(1) = '1' then w_key_data <= "0001"; 
        elsif SW(0) = '1' then w_key_data <= "0000"; 
        else                   w_key_data <= "0000"; 
        end if;
    end process;

    -- DATAPATH
    U1_Datapath : datapath
    port map (
        clk        => CLOCK_50,
        rst        => w_rst,
        key_data   => w_key_data,
        reg_load   => w_reg_load,
        count_inc  => w_count_inc,
        count_clr  => w_count_clr,
        pass_match => w_pass_match,
        count_eq_4 => w_count_eq_4
    );

    -- CONTROLADOR
    U2_Controller : controller
    port map (
        clk         => CLOCK_50,
        rst         => w_rst,
        key_pressed => w_key_pressed,
        pass_match  => w_pass_match,
        count_eq_4  => w_count_eq_4,
        reg_load    => w_reg_load,
        count_inc   => w_count_inc,
        count_clr   => w_count_clr,
        led_green   => w_led_green_out,
        led_red     => w_led_red_out
    );

    -- SAÍDAS
    LEDG(0) <= w_led_green_out; 
    LEDR(0) <= w_led_red_out;   
    LEDR(17) <= w_count_eq_4; 

end rtl;