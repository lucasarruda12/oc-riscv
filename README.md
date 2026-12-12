# RISC-V RV32I monociclo + miniacelerador

- Processador: `RV32I-main/single_cycle_processor/`
- Miniacelerador (neurônio `y = max(0, x1*w1 + x2*w2)`): `RV32I-main/single_cycle_processor/Miniacelerador.sv`
- Testbench do processador: `RV32I-main/tb/top.sv`
- Testbench só do miniacelerador: `RV32I-main/tb/macr.sv`
- Interface do acelerador com registradores internos: `RV32I-main/single_cycle_processor/AcceleratorInterface.sv`
- Programas de teste (hex): `RV32I-main/R_type.txt`, `RV32I-main/NEURON_type.txt`, `RV32I-main/ACC_type.txt`
- Resultados esperados: `RV32I-main/expected/<TESTE>_expected.txt`

## Instrução `neuron`

`neuron rd, rs1, rs2` executa o miniacelerador e escreve o resultado em `rd`.

- Codificação (formato R): `0000000 rs2 rs1 011 rd 0001011` (opcode custom `0001011`, funct3 `011`)
- Operandos de 8 bits com sinal, empacotados nos registradores:
  - `rs1[7:0] = x1`, `rs1[15:8] = x2`
  - `rs2[7:0] = w1`, `rs2[15:8] = w2`
  - bits `[31:16]` são ignorados
- Exemplo: `neuron x3, x1, x2` = `0x0020B18B`

## Instruções `acc_load` / `acc_exec` (interface com registradores internos)

Segunda forma de usar o acelerador (`RV32I-main/single_cycle_processor/AcceleratorInterface.sv`): os operandos
ficam guardados em registradores internos do acelerador.

| Instrução | Codificação | O que faz |
|---|---|---|
| `acc_load rs1, rs2` | `0000000 rs2 rs1 100 00000 0001011` | guarda o par `x = rs1[7:0]`, `w = rs2[7:0]`; o 1º `acc_load` preenche (x1, w1), o 2º preenche (x2, w2). Não escreve em registrador. |
| `acc_exec rd` | `0000000 00000 00000 101 rd 0001011` | `rd = max(0, x1*w1 + x2*w2)` com os pares guardados; o próximo `acc_load` volta a preencher (x1, w1). |

Exemplo (`y = 3*4 + 2*5 = 22`):

```
addi x1, x0, 3
addi x2, x0, 4
acc_load x1, x2      # 0x0020C00B
addi x1, x0, 2
addi x2, x0, 5
acc_load x1, x2
acc_exec x10         # 0x0000550B -> x10 = 22
```

## Compilar e testar com Verilator

Requer o [Verilator](https://verilator.org) (testado com 5.020). Todos os comandos abaixo rodam na raiz do repositório.

### Miniacelerador isolado

```bash
make test_macr
./obj_dir/VMiniacelerador
```

Cada caso imprime `OK` ou `FALHA`.

### Processador com a instrução `neuron`

```bash
make run_neuron
```

Compila o processador (`make test_core`) e roda o programa `NEURON_type.txt`. No fim deve aparecer:

```
NEURON TEST: PASS
```

O teste executa 6 casos do neurônio (incluindo ReLU zerando resultados negativos e os extremos -128/127),
grava os resultados em x10–x15 e nos endereços 0–5 da memória de dados e compara tudo com
`expected/NEURON_expected.txt`.

### Processador com `acc_load` / `acc_exec`

```bash
make run_acc
```

Roda `ACC_type.txt` (os mesmos 6 casos, agora com `acc_load` ×2 + `acc_exec`) e compara com
`expected/ACC_expected.txt`. No fim deve aparecer `ACC TEST: PASS`.

### Rodar outros programas

O executável precisa ser chamado de dentro de `RV32I-main/`, porque lê os programas e a pasta `expected/` a partir dali:

```bash
make test_core
cd RV32I-main
../obj_dir/Vtop +TEST=NEURON +PROGRAM=NEURON_type.txt
```

Argumentos aceitos:

| Argumento | O que faz | Padrão |
|---|---|---|
| `+PROGRAM=<arquivo>` | programa carregado na memória de instruções | `R_type.txt` |
| `+TEST=<nome>` | usa `expected/<nome>_expected.txt` para conferir registradores e memória | `L_S_type` |
| `+TERMINATION=instruction_count` | em vez de esperar o store de conclusão, para após N instruções e imprime cada uma | `completion_store` |
| `+INSTRUCTION_COUNT=<N>` | número de instruções no modo acima | — |
| `+WAVE=<arquivo.vcd>` | grava a forma de onda (abrir com `gtkwave`) | não grava |

Formas de onda e logs já gerados ficam em `resultados/`. Para abrir com os sinais do acelerador já selecionados:
`cd resultados && gtkwave acc.vcd acc.gtkw` (ou `neuron.vcd neuron.gtkw`).

Para ver instrução por instrução o que foi escrito em cada registrador:

```bash
../obj_dir/Vtop +PROGRAM=NEURON_type.txt +TEST=NEURON +TERMINATION=instruction_count +INSTRUCTION_COUNT=23
```

O `R_type.txt` não tem arquivo esperado; rode-o nesse modo (`+INSTRUCTION_COUNT=13`) e confira os valores na saída.

O aviso `Data_Memory_Load.txt: $readmem file not found` pode ser ignorado: a memória de dados só começa zerada.

## Compilar e testar com ModelSim

1. Adicionar todos os `*.sv` de `single_cycle_processor/` e `tb/top.sv` ao projeto (diretório de trabalho: `RV32I-main/`)
2. Compilar ALL
3. Simular:

```bash
vsim work.top +TEST=NEURON +PROGRAM=NEURON_type.txt
add wave -r /*
run -all
```

Sem os argumentos `+TEST`/`+PROGRAM`, o comportamento é o antigo (carrega `R_type.txt`).
