library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity datapath is
    port (
        clk        : in  std_logic;
        rst        : in  std_logic;
        -- Dados do teclado
        key_data   : in  std_logic_vector(3 downto 0);
        -- Sinais de Controle (Vindos da FSM)
        reg_load   : in  std_logic;
        count_inc  : in  std_logic;
        count_clr  : in  std_logic;
        -- Sinais de Status (Indo para a FSM)
        pass_match : out std_logic;
        count_eq_4 : out std_logic 
    );
end datapath;

architecture rtl of datapath is
    -- Sinais internos
    signal pass_reg    : std_logic_vector(15 downto 0); 
    signal digit_count : unsigned(2 downto 0);          
    
    -- Senha mestra (1234)
    constant MASTER_PASS : std_logic_vector(15 downto 0) := x"1234"; 

begin

    -- 1. REGISTRADOR DE DESLOCAMENTO
    process(clk, rst)
    begin
        if rst = '1' then
            pass_reg <= (others => '0'); 
        elsif rising_edge(clk) then
            if reg_load = '1' then
                -- Desloca e insere o novo digito
                pass_reg <= pass_reg(11 downto 0) & key_data;
            end if;
        end if;
    end process;

    -- 2. CONTADOR
    process(clk, rst)
    begin
        if rst = '1' then
            digit_count <= (others => '0');
        elsif rising_edge(clk) then
            if count_clr = '1' then
                digit_count <= (others => '0');
            elsif count_inc = '1' then
                digit_count <= digit_count + 1;
            end if;
        end if;
    end process;

    -- 3. COMPARADORES (Combinacional)
    pass_match <= '1' when (pass_reg = MASTER_PASS) else '0';
    
    count_eq_4 <= '1' when (digit_count = "100") else '0'; 

end rtl;