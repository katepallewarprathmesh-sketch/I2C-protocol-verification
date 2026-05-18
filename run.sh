#!/bin/bash
# I2C Protocol Verification Run Script

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}I2C Protocol Verification Environment${NC}"
echo -e "${BLUE}========================================${NC}"

# Check if required tools are available
if ! command -v vlog &> /dev/null; then
    echo -e "${RED}Error: vlog compiler not found. Please install ModelSim.${NC}"
    exit 1
fi

# Create sim directory
mkdir -p sim/work

# Test configurations
declare -a TESTS=("i2c_write_test" "i2c_read_test" "i2c_random_test")
declare -a TEST_NAMES=("Write Test" "Read Test" "Random Test")

# Compile
echo -e "${YELLOW}Step 1: Compiling I2C Verification Environment...${NC}"
vlog -64bit +acc=rw -sv -work sim/work tb/i2c_if.sv tb/i2c_pkg.sv tb/i2c_tb.sv
if [ $? -ne 0 ]; then
    echo -e "${RED}Compilation failed!${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Compilation successful!${NC}"

echo -e "${YELLOW}Step 2: Running Verification Tests...${NC}"
echo ""

# Run each test
for i in "${!TESTS[@]}"; do
    TEST_NAME="${TESTS[$i]}"
    DISPLAY_NAME="${TEST_NAMES[$i]}"
    
    echo -e "${BLUE}Test $((i+1)): $DISPLAY_NAME${NC}"
    echo "----------------------------------------------"
    
    vsim -64bit -c -work sim/work i2c_tb -t 1ps \
        -do "run -all; quit" \
        +UVM_TESTNAME=$TEST_NAME \
        +UVM_VERBOSITY=UVM_MEDIUM \
        +dump_wave > sim/test_${TEST_NAME}.log 2>&1
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ $DISPLAY_NAME passed${NC}"
    else
        echo -e "${RED}✗ $DISPLAY_NAME failed${NC}"
        cat sim/test_${TEST_NAME}.log
    fi
    echo ""
done

echo -e "${BLUE}========================================${NC}"
echo -e "${GREEN}Verification run completed!${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""
echo "Generated files:"
echo "  - Simulation logs: sim/test_*.log"
echo "  - Waveforms: sim/i2c_simulation.vcd"
echo "  - Workspace: sim/work/"
