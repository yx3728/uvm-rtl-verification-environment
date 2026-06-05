SIM ?= dryrun
TEST ?= fifo_random_test
SEED ?= 1
TOP := tb_top
FILES := rtl/fifo.sv tb/fifo_if.sv tb/fifo_pkg.sv tb/top.sv

.PHONY: test regress clean

test:
	@mkdir -p logs waves work
ifeq ($(SIM),dryrun)
	@echo "[dryrun] $(TEST) seed=$(SEED) top=$(TOP)"
	@echo "[dryrun] compile: $(FILES)"
else ifeq ($(SIM),questa)
	vlog -sv +acc $(FILES)
	vsim -c $(TOP) +UVM_TESTNAME=$(TEST) +ntb_random_seed=$(SEED) -do "run -all; quit -f"
else ifeq ($(SIM),vcs)
	vcs -full64 -sverilog -ntb_opts uvm $(FILES) -top $(TOP) -o work/simv
	./work/simv +UVM_TESTNAME=$(TEST) +ntb_random_seed=$(SEED)
else
	$(error Unsupported SIM=$(SIM). Use dryrun, questa, or vcs.)
endif

regress:
	python scripts/run_regression.py --sim $(SIM)

clean:
	rm -rf work logs waves transcript vsim.wlf simv simv.daidir csrc *.vcd *.fst *.ucdb

