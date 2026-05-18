// I2C Testbench Top Module
module i2c_tb;
    
    import uvm_pkg::*;
    import i2c_pkg::*;
    
    `include "uvm_macros.svh"
    
    // Clock and Reset
    reg clk;
    reg rst_n;
    
    // I2C Interface Instance
    i2c_if i2c_interface(.clk(clk), .rst_n(rst_n));
    
    // Simple Slave Model for testing
    i2c_slave_model slave_inst(
        .clk(clk),
        .rst_n(rst_n),
        .sda(i2c_interface.sda),
        .scl(i2c_interface.scl),
        .slave_sda_en(i2c_interface.slave_sda_en)
    );
    
    // Clock Generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;  // 10 ns period = 100 MHz
    end
    
    // Reset Generation
    initial begin
        rst_n = 0;
        #25 rst_n = 1;
    end
    
    // UVM Initial Block
    initial begin
        // Store interface in config_db
        uvm_config_db #(virtual i2c_if)::set(null, "*", "i2c_if", i2c_interface);
        
        // Run UVM test
        run_test();
    end
    
    // Dump waveforms
    initial begin
        if ($test$plusargs("dump_wave")) begin
            $dumpfile("i2c_simulation.vcd");
            $dumpvars(0, i2c_tb);
        end
    end
    
endmodule : i2c_tb

// Simple I2C Slave Model for verification
module i2c_slave_model(
    input logic clk,
    input logic rst_n,
    inout wire sda,
    inout wire scl,
    output logic slave_sda_en
);
    
    logic slave_sda_en_internal;
    assign slave_sda_en = slave_sda_en_internal;
    
    // Simple state machine
    typedef enum {IDLE, ADDRESS_RX, ACK_TX, DATA_RX, DATA_TX} slave_state_e;
    
    slave_state_e state, next_state;
    
    logic [7:0] address_reg;
    logic [7:0] data_reg;
    logic [7:0] slave_mem[256];  // Simple 256-byte memory
    logic [2:0] bit_counter;
    logic [7:0] shift_reg;
    
    initial begin
        // Initialize slave memory with some test data
        for (int i = 0; i < 256; i++) begin
            slave_mem[i] = 8'hAA + i;
        end
    end
    
    // Detect START condition
    wire start_condition = (~sda & scl);
    wire stop_condition = (sda & ~scl);
    
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            slave_sda_en_internal <= 0;
        end else begin
            state <= next_state;
        end
    end
    
    always_comb begin
        next_state = state;
        slave_sda_en_internal = 0;
        
        case (state)
            IDLE: begin
                if (start_condition)
                    next_state = ADDRESS_RX;
            end
            
            ADDRESS_RX: begin
                // Simple address acceptance
                if (bit_counter == 7) begin
                    next_state = ACK_TX;
                end
            end
            
            ACK_TX: begin
                // Pull SDA low for ACK
                slave_sda_en_internal = 1;
                next_state = (address_reg[7] == 1) ? DATA_TX : DATA_RX;
            end
            
            DATA_RX, DATA_TX: begin
                if (stop_condition)
                    next_state = IDLE;
            end
            
            default: next_state = IDLE;
        endcase
    end
    
endmodule : i2c_slave_model
