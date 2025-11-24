library ieee;
use ieee.std_logic_1164.all;

entity controller is
    port (
        clk        : in  std_logic;
        rst        : in  std_logic;
        -- Entradas (Vindas do Datapath ou Teclado)
        key_pressed : in std_logic; -- Sinal que avisa "alguém apertou uma tecla"
        pass_match  : in std_logic; -- Do Datapath: "Senha igual"
        count_eq_4  : in std_logic; -- Do Datapath: "Já foram 4 digitos"
        
        -- Saídas de Controle (Para o Datapath)
        reg_load    : out std_logic;
        count_inc   : out std_logic;
        count_clr   : out std_logic;
        
        -- Saídas Visuais
        led_green   : out std_logic;
        led_red     : out std_logic
    );
end controller;

architecture rtl of controller is
    -- Definição dos Estados (Conforme seu relatório)
    type state_type is (S_IDLE, S_SHIFT, S_WAIT_KEY_UP, S_CHECK, S_UNLOCKED, S_ERROR);
    signal state : state_type;

begin

    -- Processo de Troca de Estados
    process(clk, rst)
    begin
        if rst = '1' then
            state <= S_IDLE;
        elsif rising_edge(clk) then
            case state is
                when S_IDLE =>
                    -- Se apertou tecla, começa a processar
                    if key_pressed = '1' then
                        state <= S_SHIFT;
                    else
                        state <= S_IDLE;
                    end if;

                when S_SHIFT =>
                    -- Estado passageiro: Só serve para dar o comando de load/inc
                    -- Logo depois vamos esperar o usuário soltar a tecla
                    state <= S_WAIT_KEY_UP;

                when S_WAIT_KEY_UP =>
                    -- Espera o usuário tirar o dedo do botão para não ler duplicado
                    if key_pressed = '0' then
                        -- Se já temos 4 digitos, vai checar. Se não, volta pro IDLE esperar o próximo.
                        if count_eq_4 = '1' then
                            state <= S_CHECK;
                        else
                            state <= S_IDLE;
                        end if;
                    else
                        state <= S_WAIT_KEY_UP;
                    end if;

                when S_CHECK =>
                    -- Decide se abre ou trava
                    if pass_match = '1' then
                        state <= S_UNLOCKED;
                    else
                        state <= S_ERROR;
                    end if;

                when S_UNLOCKED =>
                    -- Fica aqui para sempre (até resetar)
                    state <= S_UNLOCKED;

                when S_ERROR =>
                    -- Fica aqui para sempre (até resetar)
                    state <= S_ERROR;
                    
            end case;
        end if;
    end process;

    -- Processo das Saídas (Lógica Combinacional baseada no Estado)
    process(state)
    begin
        -- Valores padrão (para não ter que repetir em todo lugar)
        reg_load  <= '0';
        count_inc <= '0';
        count_clr <= '0';
        led_green <= '0';
        led_red   <= '0';

        case state is
            when S_IDLE =>
                -- Zera contador se estiver no inicio
                -- (Mas cuidado: só zera se não estivermos no meio da digitação. 
                --  Na verdade, vamos zerar apenas no reset global para simplificar)
                null; 

            when S_SHIFT =>
                reg_load  <= '1'; -- Manda guardar o numero
                count_inc <= '1'; -- Manda contar +1

            when S_WAIT_KEY_UP =>
                null; -- Nada acontece, só espera

            when S_CHECK =>
                null; -- Nada acontece, só decide

            when S_UNLOCKED =>
                led_green <= '1'; -- ACESSO LIBERADO

            when S_ERROR =>
                led_red   <= '1'; -- ERRO
                
        end case;
    end process;

end rtl;