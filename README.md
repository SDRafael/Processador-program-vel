# Processador Programável de 16 bits — VHDL / Altera Cyclone II

## 1. Visão geral

Este repositório contém a implementação, em VHDL, de um processador programável de 16 bits, desenvolvido com base nos conceitos de arquitetura de processadores programáveis apresentados por Frank Vahid e adaptado para síntese no FPGA Altera Cyclone II, utilizado na placa DE2.

O processador possui uma arquitetura organizada em caminho de dados (*datapath*), unidade de controle e uma máquina de estados finitos (FSM) que coordena as etapas de busca, decodificação e execução das instruções.

A versão atual implementa seis instruções: transferência da memória para registrador (**LOAD**), transferência de registrador para memória (**STORE**), soma (**ADD**), carregamento de imediato (**MOV imediato**), subtração (**SUB**) e desvio condicional quando o resultado é zero (**JMPZ**).

A memória de instruções é uma ROM de 256 palavras de 16 bits inicializada diretamente no código VHDL. O programa é executado a partir do endereço zero após a aplicação do reset.

> **Situação do projeto:** os componentes foram integrados, o projeto foi compilado no Quartus e o programa de validação foi executado em simulação funcional no ModelSim e no ambiente de simulação do Quartus. A validação física na placa DE2 ainda deve ser realizada.

---

## 2. Características da arquitetura

| Característica | Especificação |
|---|---|
| Largura da palavra de dados | 16 bits |
| Largura da instrução | 16 bits |
| Contador de programa (PC) | 16 bits |
| Banco de registradores | 16 registradores de 16 bits (`R0` a `R15`) |
| Portas de leitura do banco de registradores | 2, combinacionais |
| Porta de escrita do banco de registradores | 1, síncrona |
| Memória de dados (RAM) | 256 palavras de 16 bits |
| Memória de instruções (ROM) | 256 palavras de 16 bits |
| Endereçamento da ROM | 8 bits, obtidos de `PC(7 downto 0)` |
| Endereçamento da RAM | 8 bits |
| ULA | PASS A, ADD e SUB |
| Controle | Unidade de controle combinacional + FSM |
| Desvio condicional | `JMPZ`, com deslocamento relativo de 8 bits com sinal |
| FPGA de destino | Altera Cyclone II — placa DE2 |

O PC possui 16 bits, mas a ROM implementada possui 256 posições. Por isso, somente os oito bits menos significativos do PC são utilizados como endereço da ROM. O incremento normal do PC é de uma unidade por instrução.

O banco de registradores e a RAM são estruturas distintas. Por exemplo, `R0` identifica o registrador zero do banco de registradores, enquanto `RAM[0]` identifica a posição de endereço zero da memória de dados. Não existe correspondência automática entre esses endereços.

---

## 3. Organização funcional

O processador é dividido em três partes principais:

1. **Caminho de dados:** contém o banco de registradores, a ULA, a memória de dados e a lógica de seleção do dado que será escrito no banco de registradores.
2. **Controle:** decodifica a instrução e determina as operações e os caminhos de dados necessários.
3. **Sequenciamento:** utiliza a FSM, o registrador de instrução e a lógica do PC para coordenar os ciclos de execução.

### 3.1 Diagrama conceitual

```mermaid
flowchart TB
    PC[Contador de Programa - PC] -->|PC(7:0)| ROM[Memória de Instruções - ROM]
    ROM -->|instrução de 16 bits| IR[Registrador de Instrução - IR]
    IR --> CU[Unidade de Controle - CU]
    IR --> FSM[Máquina de Estados - FSM]
    CU -->|decodificação e controles| DP[Caminho de Dados - Datapath]
    DP -->|zero / condição| CU
    CU -->|branch_taken e offset| FSM
    FSM -->|enable de busca, execução e desvio| PCLOGIC[Lógica do próximo PC]
    PC --> PCLOGIC
    PCLOGIC -->|pc_next / pc_enable| PC
    FSM -->|habilitações de estado| DP
    DP --> RF[Banco de Registradores]
    DP --> ALU[ULA]
    DP --> RAM[Memória de Dados - RAM]
```

O diagrama representa o fluxo funcional. Os módulos `RF`, `ALU` e `RAM` estão encapsulados no `datapath.vhd`; eles não são módulos independentes na interface externa do processador.

### 3.2 Fluxo geral de execução

Após o reset, o PC assume zero e a FSM inicia no estado `FETCH`. A execução de cada instrução segue, em termos gerais, este fluxo:

1. **FETCH:** a ROM fornece a palavra indicada pelo PC. Na borda ativa do clock, o IR captura a instrução e o PC é incrementado.
2. **DECODE:** a unidade de controle identifica o opcode e seleciona os registradores, a operação da ULA, a fonte de escrita e os sinais de memória necessários.
3. **EXECUÇÃO:** a FSM seleciona o estado específico da instrução. A operação é realizada no caminho de dados.
4. **RETORNO:** a FSM volta a `FETCH`, exceto quando a leitura de memória exige a sequência de dois estados (`LOAD_REQ` e `LOAD_WB`).

O IR mantém a instrução capturada durante os estados de decodificação e execução. Como PC e IR são registradores síncronos, ambos capturam os valores anteriores à mesma borda de clock: o IR recebe a instrução do endereço antigo e o PC avança para o endereço seguinte. Assim, é esperado que `pc_debug` já mostre o endereço seguinte enquanto `instruction_debug` ainda apresenta a instrução que está sendo executada.

---

## 4. Conjunto de instruções (ISA)

Todas as instruções possuem 16 bits. O campo `opcode` ocupa os quatro bits mais significativos (`instruction(15 downto 12)`). Os demais campos dependem da instrução.

### 4.1 Resumo dos opcodes

| Opcode | Instrução | Operação |
|---|---|---|
| `0000` | `MOV Ra, d` — LOAD | `RF[Ra] ← RAM[d]` |
| `0001` | `MOV d, Ra` — STORE | `RAM[d] ← RF[Ra]` |
| `0010` | `ADD Ra, Rb, Rc` | `RF[Ra] ← RF[Rb] + RF[Rc]` |
| `0011` | `MOV Ra, #C` | `RF[Ra] ← zero_extend(C)` |
| `0100` | `SUB Ra, Rb, Rc` | `RF[Ra] ← RF[Rb] − RF[Rc]` |
| `0101` | `JMPZ Ra, offset` | Se `RF[Ra] = 0`, desvia relativamente ao PC |

### 4.2 Formatos das instruções

**LOAD — `MOV Ra, d`**

| Bits | Campo |
|---|---|
| `15:12` | Opcode `0000` |
| `11:8` | Registrador de destino `Ra` |
| `7:0` | Endereço da RAM `d` |

A instrução solicita a leitura síncrona de `RAM[d]` e, no estado seguinte de *write-back*, grava o dado lido em `Ra`.

**STORE — `MOV d, Ra`**

| Bits | Campo |
|---|---|
| `15:12` | Opcode `0001` |
| `11:8` | Registrador de origem `Ra` |
| `7:0` | Endereço da RAM `d` |

A instrução grava em `RAM[d]` o conteúdo de `Ra`.

**ADD — `ADD Ra, Rb, Rc`**

| Bits | Campo |
|---|---|
| `15:12` | Opcode `0010` |
| `11:8` | Registrador de destino `Ra` |
| `7:4` | Primeiro operando `Rb` |
| `3:0` | Segundo operando `Rc` |

A ULA soma os conteúdos de `Rb` e `Rc`, e o resultado é escrito em `Ra`.

**MOV imediato — `MOV Ra, #C`**

| Bits | Campo |
|---|---|
| `15:12` | Opcode `0011` |
| `11:8` | Registrador de destino `Ra` |
| `7:0` | Constante imediata `C` |

O imediato de oito bits é estendido com zeros para formar uma palavra de 16 bits antes de ser escrito no registrador.

**SUB — `SUB Ra, Rb, Rc`**

| Bits | Campo |
|---|---|
| `15:12` | Opcode `0100` |
| `11:8` | Registrador de destino `Ra` |
| `7:4` | Primeiro operando `Rb` |
| `3:0` | Segundo operando `Rc` |

A ULA subtrai o conteúdo de `Rc` do conteúdo de `Rb`, e grava o resultado em `Ra`. A representação numérica é de 16 bits; resultados negativos aparecem em complemento de dois.

**JMPZ — `JMPZ Ra, offset`**

| Bits | Campo |
|---|---|
| `15:12` | Opcode `0101` |
| `11:8` | Registrador testado `Ra` |
| `7:0` | Deslocamento relativo com sinal |

A instrução desvia somente quando o conteúdo de `Ra` é zero. O deslocamento de oito bits é interpretado como número com sinal em complemento de dois e somado ao PC já incrementado durante o FETCH:

```text
Se RF[Ra] = 0:
    PC ← PC_atual + sign_extend(offset)
Caso contrário:
    continua no endereço sequencial
```

O desvio possui prioridade sobre o incremento normal na lógica de atualização do PC.

### 4.3 Opcode não implementado

A palavra `F000` é utilizada nas posições não ocupadas pelo programa de teste. Seu opcode (`1111`) não corresponde a nenhuma das seis instruções implementadas. Na unidade de controle atual, esse caso não habilita escrita na ULA, no banco de registradores ou na RAM; após a decodificação, a FSM retorna à busca. Assim, `F000` funciona como uma operação sem efeito (*no-op* implícita), não como uma sétima instrução formal da ISA.

---

## 5. Descrição dos componentes VHDL

Esta seção apresenta os módulos que compõem o hardware e a responsabilidade de cada arquivo.

### 5.1 `register_file.vhd` — Banco de registradores

Implementa 16 registradores de 16 bits (`R0` a `R15`). Possui duas portas de leitura combinacionais e uma porta de escrita síncrona.

**Responsabilidades:**

- Fornecer simultaneamente dois operandos para a ULA;
- Receber o endereço e o dado de escrita;
- Atualizar um registrador na borda ativa do clock quando `w_wr` estiver habilitado;
- Zerar todos os registradores quando o reset síncrono estiver ativo.

Esse banco é utilizado pelas instruções aritméticas, pelo MOV imediato e pelas transferências de dados entre registradores e RAM.

### 5.2 `alu.vhd` — Unidade Lógica e Aritmética

Implementa as operações selecionadas por `alu_sel`:

| `alu_sel` | Operação |
|---|---|
| `00` | PASS A — encaminha o operando A |
| `01` | ADD — soma A e B |
| `10` | SUB — subtrai B de A |
| `11` | Reservado; resultado zero na implementação atual |

A saída `zero` é ativada quando o resultado da ULA é `0000`. Além de indicar resultados aritméticos iguais a zero, esse sinal é utilizado na avaliação da instrução `JMPZ`.

### 5.3 `data_memory.vhd` — Memória de dados

Implementa uma RAM de 256 palavras de 16 bits, endereçada por oito bits.

**Responsabilidades:**

- Receber o endereço de leitura ou escrita;
- Gravar o dado de entrada quando `wr_en` estiver ativo;
- Realizar leitura síncrona quando `rd_en` estiver ativo;
- Manter o último dado lido na saída registrada até uma nova leitura.

Quando leitura e escrita são solicitadas simultaneamente, a escrita tem prioridade na implementação atual. A RAM não possui inicialização explícita nem reset de conteúdo. Portanto, posições que nunca receberam escrita podem aparecer como `XXXX` em simulação. Os programas de teste devem gravar uma posição antes de lê-la.

### 5.4 `datapath.vhd` — Caminho de dados

Integra o banco de registradores (`RF`), a ULA (`ALU`) e a memória de dados (`DM`). Também implementa o multiplexador que seleciona qual valor será escrito no banco de registradores.

A seleção de *write-back* (`wb_sel`) é:

| `wb_sel` | Dado encaminhado ao banco de registradores |
|---|---|
| `00` | Resultado da ULA |
| `01` | Dado lido da RAM |
| `10` | Valor imediato estendido |
| Outros | Zero na implementação atual |

O datapath recebe os sinais de controle da unidade de controle e da FSM, executa as transferências e operações solicitadas e disponibiliza sinais de observação, como operandos, resultado da ULA, dado da memória e indicador zero.

### 5.5 `control_unit.vhd` — Unidade de controle

Decodifica os 16 bits da instrução armazenada no IR. A partir do opcode e dos campos da instrução, produz:

- Endereços de leitura e escrita do banco de registradores;
- Seleção da operação da ULA;
- Seleção da fonte de *write-back*;
- Valor imediato;
- Endereço da RAM;
- Habilitações de leitura e escrita da RAM;
- Habilitação de escrita no banco de registradores;
- Indicador de condição de desvio e deslocamento (`branch_offset`).

A unidade é combinacional: seus sinais são determinados pela instrução atual e pelo sinal `zero` da ULA. A execução efetiva das habilitações é coordenada pela FSM.

### 5.6 `program_counter.vhd` — Contador de programa

Implementa o PC de 16 bits. Possui reset síncrono, sinal de habilitação e entrada com o próximo valor (`pc_next`).

- Com reset ativo, o PC assume zero;
- Com `enable` ativo, o PC captura `pc_next` na borda do clock;
- Com `enable` inativo, mantém o valor atual.

A ROM utiliza apenas `PC(7 downto 0)` como endereço.

### 5.7 `instruction_memory.vhd` — Memória de instruções

Implementa uma ROM de 256 palavras de 16 bits, inicializada por uma constante VHDL. A saída é combinacional: o conteúdo da posição indicada pelo endereço é apresentado para ser capturado pelo IR durante FETCH.

O programa de validação descrito neste README está inserido nessa ROM. As posições não especificadas recebem `F000`.

### 5.8 `instruction_register.vhd` — Registrador de instrução

Armazena a instrução de 16 bits fornecida pela ROM. Possui reset síncrono e habilitação de escrita (`enable`).

O IR captura uma nova instrução durante FETCH e mantém o valor armazenado durante DECODE e execução. Isso impede que a instrução mude enquanto a unidade de controle a interpreta e executa.

### 5.9 `control_fsm.vhd` — Máquina de estados finitos

Coordena temporalmente as etapas do processador. Os estados implementados são:

| Estado | Função |
|---|---|
| `FETCH` | Captura a instrução no IR e habilita o incremento normal do PC |
| `DECODE` | Analisa o opcode e escolhe o estado de execução |
| `LOAD_REQ` | Solicita leitura síncrona da RAM |
| `LOAD_WB` | Escreve no registrador o dado recebido da RAM |
| `STORE` | Habilita a escrita na RAM |
| `EXEC_ALU` | Executa ADD ou SUB e habilita a escrita do resultado |
| `EXEC_IMM` | Escreve o imediato no registrador de destino |
| `JMPZ` | Executa a avaliação e, quando aplicável, habilita o desvio |

Fluxo simplificado:

```mermaid
stateDiagram-v2
    [*] --> FETCH
    FETCH --> DECODE
    DECODE --> LOAD_REQ: LOAD
    LOAD_REQ --> LOAD_WB
    LOAD_WB --> FETCH
    DECODE --> STORE: STORE
    STORE --> FETCH
    DECODE --> EXEC_ALU: ADD / SUB
    EXEC_ALU --> FETCH
    DECODE --> EXEC_IMM: MOV imediato
    EXEC_IMM --> FETCH
    DECODE --> JMPZ: JMPZ
    JMPZ --> FETCH
```

A FSM também gera as habilitações utilizadas para separar os controles produzidos pela unidade de controle das ações realmente executadas em cada estado. No LOAD, por exemplo, a leitura da RAM e a escrita no banco de registradores ocorrem em estados diferentes.

### 5.10 `pc_next_logic.vhd` — Lógica do próximo PC

Determina o próximo valor do contador de programa e sua habilitação.

A prioridade é:

1. Se o desvio estiver habilitado, calcula `PC + sign_extend(branch_offset)`;
2. Caso contrário, se o incremento estiver habilitado, calcula `PC + 1`;
3. Se nenhuma condição estiver habilitada, mantém o PC e desabilita a atualização.

O deslocamento é tratado como número de oito bits com sinal e estendido para 16 bits. Essa lógica implementa o desvio relativo definido para `JMPZ`.

### 5.11 `processor.vhd` — Integração do processador

É o módulo de topo (*top-level*) do processador. Instancia e conecta:

- `PC` — contador de programa;
- `ROM` — memória de instruções;
- `IR` — registrador de instrução;
- `CU` — unidade de controle;
- `FSM` — máquina de estados;
- `PC_LOGIC` — lógica do próximo PC;
- `DP` — caminho de dados.

O módulo conecta os sinais de instrução, dados e controle entre esses blocos. Também combina os sinais produzidos pela CU e pela FSM para habilitar as escritas e leituras no momento correto.

Na integração, as habilitações efetivas são condicionadas pelo estado da FSM. Na implementação atual, a lógica é equivalente a:

```vhdl
rf_wr_en_effective <= (cu_rf_wr_en and execute_enable) or load_writeback_enable;
dm_rd_en_effective <= cu_dm_rd_en and load_read_enable;
dm_wr_en_effective <= cu_dm_wr_en and store_enable;
```

Isso garante que uma operação solicitada pela unidade de controle só altere o caminho de dados no estado apropriado. A escrita do LOAD é habilitada especificamente em `LOAD_WB`, depois que a RAM síncrona disponibiliza o dado.

As saídas de depuração da entidade são:

| Saída | Conteúdo |
|---|---|
| `pc_debug` | Valor atual do PC |
| `instruction_debug` | Instrução armazenada no IR |
| `alu_result_debug` | Resultado da ULA |
| `operand_a_debug` | Primeiro operando da ULA |
| `operand_b_debug` | Segundo operando da ULA |
| `memory_data_debug` | Saída registrada de leitura da RAM |
| `zero_debug` | Indicador de resultado zero da ULA |

Essas saídas permitem acompanhar parte do funcionamento na simulação. Elas não expõem diretamente todos os registradores nem todas as posições da RAM.

### 5.12 `tb_processor.vhd` — Testbench

É o ambiente de simulação do processador e não faz parte do hardware sintetizado para a FPGA.

O testbench gera o clock, aplica o reset e instancia o módulo `processor`. Na configuração utilizada para a simulação, o clock possui período de 10 ns e o reset permanece ativo nos primeiros 20 ns. O testbench permite acompanhar os sinais de depuração sem precisar de uma placa física.

---

## 6. Programa de validação integrado

O programa abaixo exercita as seis instruções da ISA e verifica a interação entre o banco de registradores, a ULA, a RAM, o controle e o desvio condicional.

### 6.1 Conteúdo da ROM

| Endereço | Palavra (hex) | Instrução | Descrição |
|---:|---:|---|---|
| `00` | `300C` | `MOV R0, #12` | Carrega 12 em R0 |
| `01` | `3104` | `MOV R1, #4` | Carrega 4 em R1 |
| `02` | `2201` | `ADD R2, R0, R1` | Soma R0 e R1 em R2 |
| `03` | `330A` | `MOV R3, #10` | Carrega 10 em R3 |
| `04` | `4421` | `SUB R4, R2, R1` | Subtrai R1 de R2 e grava em R4 |
| `05` | `1200` | `STORE M[0], R2` | Grava R2 na posição zero da RAM |
| `06` | `0500` | `LOAD R5, M[0]` | Lê RAM[0] para R5 |
| `07` | `4652` | `SUB R6, R5, R2` | Calcula R5 − R2 em R6 |
| `08` | `5602` | `JMPZ R6, +2` | Desvia se R6 for zero |
| `09` | `3701` | `MOV R7, #1` | Deve ser ignorada pelo desvio |
| `0A` | `3702` | `MOV R7, #2` | Deve ser ignorada pelo desvio |
| `0B` | `3703` | `MOV R7, #3` | Deve ser executada |
| `0C` em diante | `F000` | Opcode não implementado | Sem efeito na implementação atual |

Código VHDL equivalente para a constante ROM:

```vhdl
constant ROM : rom_type := (
    0  => x"300C",
    1  => x"3104",
    2  => x"2201",
    3  => x"330A",
    4  => x"4421",
    5  => x"1200",
    6  => x"0500",
    7  => x"4652",
    8  => x"5602",
    9  => x"3701",
    10 => x"3702",
    11 => x"3703",
    others => x"F000"
);
```

### 6.2 Comportamento esperado do programa

1. As instruções dos endereços `00` e `01` inicializam R0 com 12 e R1 com 4.
2. A instrução `ADD` calcula `12 + 4`, grava `0010` em R2 e deixa o indicador zero desativado.
3. R3 recebe 10 por MOV imediato.
4. A instrução `SUB` calcula `16 − 4` e grava `000C` em R4.
5. `STORE` grava `0010` em `RAM[0]`.
6. `LOAD` lê `RAM[0]` e grava `0010` em R5.
7. A segunda subtração calcula `R5 − R2 = 0`, grava zero em R6 e ativa o indicador `zero` durante essa operação.
8. `JMPZ R6, +2` encontra R6 igual a zero. Como o PC já foi incrementado durante FETCH, o desvio parte do endereço sequencial `09` e chega ao endereço `0B`.
9. As instruções dos endereços `09` e `0A` não são executadas. A instrução no endereço `0B` grava `0003` em R7.

### 6.3 Resultados finais esperados

**Banco de registradores:**

| Registrador | Valor esperado (hex) | Valor decimal |
|---|---:|---:|
| R0 | `000C` | 12 |
| R1 | `0004` | 4 |
| R2 | `0010` | 16 |
| R3 | `000A` | 10 |
| R4 | `000C` | 12 |
| R5 | `0010` | 16 |
| R6 | `0000` | 0 |
| R7 | `0003` | 3 |

**Memória de dados:**

| Posição | Valor esperado |
|---|---:|
| `RAM[0]` | `0010` |

As demais posições da RAM não são inicializadas pelo projeto e podem aparecer como indefinidas (`XXXX`) na simulação, caso não tenham sido escritas.

---

## 7. Simulação e validação

### 7.1 ModelSim

O processador foi simulado em RTL no ModelSim-Altera. O testbench aplica clock e reset, e os sinais de depuração são acompanhados em waveform. A memória de dados foi observada hierarquicamente na simulação para confirmar o valor armazenado em `RAM[0]`.

### 7.2 Quartus — simulação funcional

O programa integrado foi executado em simulação funcional no ambiente de simulação do Quartus. O waveform mostrou:

- A sequência de instruções presente na ROM atualizada;
- O avanço do PC;
- Os resultados aritméticos da ULA;
- A leitura de `0010` da memória de dados;
- A ativação do sinal `zero` no resultado zero da subtração;
- O desvio de `JMPZ`, que faz o processador alcançar `3703` sem executar `3701` e `3702`.

A indicação de `pc_debug = 0006` enquanto `instruction_debug = 1200`, por exemplo, é esperada: a instrução `1200` foi capturada quando o PC apontava para `0005`, e o PC foi incrementado durante o mesmo FETCH para `0006`.

### 7.3 Espaço para imagens das simulações

Adicione as capturas de tela no diretório `docs/images/` do repositório e atualize os caminhos abaixo, caso utilize outros nomes.

**Figura 1 — Waveform de integração no ModelSim**

<!-- Inserir a captura do waveform do ModelSim neste local. -->

![Waveform da simulação integrada no ModelSim](docs/images/waveform-modelsim-integracao.png)

**Figura 2 — Waveform de integração no Quartus**

<!-- Inserir a captura do waveform do Quartus neste local. -->

![Waveform da simulação funcional no Quartus](docs/images/waveform-quartus-integracao.png)

**Figura 3 — Visualização dos registradores e da memória de dados no ModelSim**

<!-- Inserir a captura com register_file e RAM expandidos, incluindo R0-R7 e RAM[0]. -->

![Registradores e memória de dados](docs/images/registradores-e-ram-modelsim.png)

---

## 8. Compilação e ferramentas

O projeto foi compilado no Quartus II para o dispositivo Altera Cyclone II. A implementação também foi simulada com ModelSim-Altera.

Os arquivos principais do projeto são:

```text
register_file.vhd         Banco de registradores
alu.vhd                   Unidade lógica e aritmética
data_memory.vhd           Memória de dados
datapath.vhd              Caminho de dados
control_unit.vhd           Unidade de controle
program_counter.vhd        Contador de programa
instruction_memory.vhd     Memória de instruções
instruction_register.vhd   Registrador de instrução
control_fsm.vhd             Máquina de estados finitos
pc_next_logic.vhd           Lógica do próximo PC
processor.vhd               Integração / módulo de topo
tb_processor.vhd            Testbench de simulação
```

Para simular, os módulos devem ser compilados antes do testbench. Exemplo de sequência no ModelSim, considerando VHDL-93 e os arquivos no diretório atual:

```tcl
vcom -93 register_file.vhd
vcom -93 alu.vhd
vcom -93 data_memory.vhd
vcom -93 datapath.vhd
vcom -93 control_unit.vhd
vcom -93 program_counter.vhd
vcom -93 instruction_memory.vhd
vcom -93 instruction_register.vhd
vcom -93 control_fsm.vhd
vcom -93 pc_next_logic.vhd
vcom -93 processor.vhd
vcom -93 tb_processor.vhd
vsim work.tb_processor
run 500 ns
```

A compilação do projeto no Quartus foi concluída sem erros. A programação física da FPGA e a validação dos sinais na placa DE2 permanecem como etapa posterior.

---

## 9. Limitações e pontos de atenção

- A ROM é inicializada por uma constante VHDL nesta versão; o programa é alterado editando `instruction_memory.vhd` e recompilando o projeto.
- A ROM contém 256 palavras, mas o PC possui 16 bits e a ROM recebe somente `PC(7 downto 0)`.
- A RAM de dados não é inicializada no reset. Deve-se escrever em uma posição antes de ler seu conteúdo.
- A leitura da RAM é síncrona e, por isso, LOAD utiliza os estados `LOAD_REQ` e `LOAD_WB`.
- O reset do banco de registradores e do PC é síncrono e ativo em nível alto.
- As saídas de depuração do módulo de topo não expõem diretamente todos os registradores ou posições da RAM. A observação desses elementos na simulação pode exigir acesso hierárquico; na FPGA, pode exigir SignalTap II ou lógica de depuração adicional.
- A simulação funcional e a compilação não substituem o teste físico na placa.

---

## 10. Estado atual e próximas etapas

| Atividade | Situação |
|---|---|
| Definição da arquitetura e da ISA | Concluída |
| Implementação dos módulos VHDL | Concluída |
| Integração do processador | Concluída |
| Simulação funcional no ModelSim | Concluída |
| Simulação funcional no Quartus | Concluída |
| Compilação no Quartus para Cyclone II | Concluída |
| Programação da FPGA DE2 | Pendente |
| Validação física das seis instruções | Pendente |
| Registro fotográfico da execução na placa | Pendente |

Após a validação física, recomenda-se incluir neste README as fotografias da placa, a configuração de pinos utilizada, a forma de visualização dos resultados e as evidências da execução do programa de teste.

---

## 11. Licença e autoria

Projeto acadêmico desenvolvido para estudo de arquitetura e organização de computadores, projeto de processadores em VHDL e implementação em FPGA. Preencha esta seção com os nomes dos integrantes, disciplina, instituição, professor e licença adotada pelo repositório.
