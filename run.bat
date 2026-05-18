@echo off
REM I2C Protocol Verification Run Script for Windows

setlocal enabledelayedexpansion

echo.
echo ========================================
echo I2C Protocol Verification Environment
echo ========================================
echo.

REM Check if required tools are available
where vlog >nul 2>nul
if errorlevel 1 (
    echo Error: vlog compiler not found. Please install ModelSim.
    pause
    exit /b 1
)

REM Create sim directory
if not exist sim\work mkdir sim\work

REM Compile
echo Step 1: Compiling I2C Verification Environment...
echo.

vlog -64bit +acc=rw -sv -work sim\work tb\i2c_if.sv tb\i2c_pkg.sv tb\i2c_tb.sv
if errorlevel 1 (
    echo.
    echo Compilation failed!
    pause
    exit /b 1
)

echo.
echo Compilation successful!
echo.

echo Step 2: Running Verification Tests...
echo.

REM Define test arrays
setlocal enabledelayedexpansion
set "tests[0]=i2c_write_test"
set "tests[1]=i2c_read_test"
set "tests[2]=i2c_random_test"

set "test_names[0]=Write Test"
set "test_names[1]=Read Test"
set "test_names[2]=Random Test"

REM Run each test
for /L %%i in (0,1,2) do (
    set test_name=!tests[%%i]!
    set display_name=!test_names[%%i]!
    
    echo.
    echo Test %%i+1: !display_name!
    echo ======================================
    
    vsim -64bit -c -work sim\work i2c_tb -t 1ps ^
        -do "run -all; quit" ^
        +UVM_TESTNAME=!test_name! ^
        +UVM_VERBOSITY=UVM_MEDIUM ^
        +dump_wave > sim\test_!test_name!.log 2^>^&1
    
    if !errorlevel! equ 0 (
        echo Test passed: !display_name!
    ) else (
        echo Test failed: !display_name!
    )
)

echo.
echo ========================================
echo Verification run completed!
echo ========================================
echo.
echo Generated files:
echo   - Simulation logs: sim\test_*.log
echo   - Waveforms: sim\i2c_simulation.vcd
echo   - Workspace: sim\work\
echo.
pause
