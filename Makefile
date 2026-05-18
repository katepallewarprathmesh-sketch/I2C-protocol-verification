# I2C Verification Environment Makefile

VLOG_DIR = rtl
TB_DIR = tb
SIM_DIR = sim

VLOG_FILES = $(TB_DIR)/i2c_if.sv $(TB_DIR)/i2c_pkg.sv $(TB_DIR)/i2c_tb.sv

COMPILE_FLAGS = -64bit +acc=rw -sv -work $(SIM_DIR)/work
SIMULATE_FLAGS = -64bit -work $(SIM_DIR)/work

.PHONY: all compile elaborate simulate test clean help

help:
	@echo "I2C Protocol Verification - Available targets:"
	@echo "  make compile        - Compile design and testbench"
	@echo "  make elaborate      - Elaborate design"
	@echo "  make simulate       - Run simulation"
	@echo "  make test           - Run all tests (write, read, random)"
	@echo "  make clean          - Clean simulation artifacts"

all: clean compile elaborate simulate

compile:
	@echo "========================================"
	@echo "Compiling I2C Verification Environment"
	@echo "========================================"
	mkdir -p $(SIM_DIR)/work
	vlog $(COMPILE_FLAGS) $(VLOG_FILES)
	@echo "Compilation completed successfully!"

elaborate:
	@echo "========================================"
	@echo "Elaborating Design"
	@echo "========================================"
	vlog $(COMPILE_FLAGS) -elaborate i2c_tb

simulate:
	@echo "========================================"
	@echo "Running Write Test"
	@echo "========================================"
	vsim $(SIMULATE_FLAGS) -c i2c_tb -t 1ps \
		-do "set StdArithmeticNoWarnings 1; set NumericStdNoWarnings 1; \
		run -all; quit" \
		+UVM_TESTNAME=i2c_write_test \
		+UVM_VERBOSITY=UVM_MEDIUM

test: compile
	@echo "========================================"
	@echo "Running I2C Verification Tests"
	@echo "========================================"
	@echo ""
	@echo "Test 1: Write Operations"
	@echo "========================================"
	vsim $(SIMULATE_FLAGS) -c i2c_tb -t 1ps \
		-do "run -all; quit" \
		+UVM_TESTNAME=i2c_write_test \
		+UVM_VERBOSITY=UVM_MEDIUM \
		+dump_wave
	@echo ""
	@echo "Test 2: Read Operations"
	@echo "========================================"
	vsim $(SIMULATE_FLAGS) -c i2c_tb -t 1ps \
		-do "run -all; quit" \
		+UVM_TESTNAME=i2c_read_test \
		+UVM_VERBOSITY=UVM_MEDIUM \
		+dump_wave
	@echo ""
	@echo "Test 3: Random Operations"
	@echo "========================================"
	vsim $(SIMULATE_FLAGS) -c i2c_tb -t 1ps \
		-do "run -all; quit" \
		+UVM_TESTNAME=i2c_random_test \
		+UVM_VERBOSITY=UVM_MEDIUM \
		+dump_wave
	@echo ""
	@echo "========================================"
	@echo "All tests completed!"
	@echo "========================================"

clean:
	@echo "Cleaning simulation artifacts..."
	rm -rf $(SIM_DIR)/work
	rm -f $(SIM_DIR)/*.vcd
	rm -f $(SIM_DIR)/*.wdb
	rm -f $(SIM_DIR)/*.log
	rm -f $(SIM_DIR)/transcript
	@echo "Clean completed!"
