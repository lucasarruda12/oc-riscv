test_macr:
	verilator -Wno-fatal --binary --trace --timing RV32I-main/single_cycle_processor/Miniacelerador.sv RV32I-main/tb/macr.sv
