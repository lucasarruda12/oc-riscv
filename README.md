Arquivos do processador estão em `RV32I-main\single_cycle_processor`

Arquivo de teste em `RV32I-main\tb (top.sv)`

1. Adicionar todos os *.sv ao projeto
2. Compilar ALL
3. Simulate: 
```bash
vsim work.top
add wave -r /*
run -all
```
