test_macr:
	verilator -Wno-fatal --binary --trace --timing RV32I-main/single_cycle_processor/Miniacelerador.sv RV32I-main/tb/macr.sv

test_core:
	verilator -Wno-fatal --binary --trace --timing --timescale 1ns/1ps --top-module top \
	  RV32I-main/single_cycle_processor/risc_v_32_i_pkg.sv \
	  $(filter-out %risc_v_32_i_pkg.sv,$(wildcard RV32I-main/single_cycle_processor/*.sv)) \
	  RV32I-main/tb/top.sv

run_neuron: test_core
	cd RV32I-main && ../obj_dir/Vtop +TEST=NEURON +PROGRAM=NEURON_type.txt

run_acc: test_core
	cd RV32I-main && ../obj_dir/Vtop +TEST=ACC +PROGRAM=ACC_type.txt
