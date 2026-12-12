# RISC-V RV32I monociclo + miniacelerador

- Processador: `RV32I-main/single_cycle_processor/`
- Miniacelerador (neurônio `y = max(0, x1*w1 + x2*w2)`): `RV32I-main/single_cycle_processor/Miniacelerador.sv`
- Testbench do processador: `RV32I-main/tb/top.sv`
- Testbench só do miniacelerador: `RV32I-main/tb/macr.sv`
- Programas de teste (hex): `RV32I-main/R_type.txt`, `RV32I-main/NEURON_type.txt`
- Resultados esperados: `RV32I-main/expected/<TESTE>_expected.txt`

## Instrução `neuron`

`neuron rd, rs1, rs2` executa o miniacelerador e escreve o resultado em `rd`.

- Codificação (formato R): `0000000 rs2 rs1 011 rd 0001011` (opcode custom `0001011`, funct3 `011`)
- Operandos de 8 bits com sinal, empacotados nos registradores:
  - `rs1[7:0] = x1`, `rs1[15:8] = x2`
  - `rs2[7:0] = w1`, `rs2[15:8] = w2`
  - bits `[31:16]` são ignorados
- Exemplo: `neuron x3, x1, x2` = `0x0020B18B`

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
