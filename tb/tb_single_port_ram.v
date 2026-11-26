`timescale 1ns / 1ps

module tb_single_port_ram;

    // Parameters
  parameter ADDR_WIDTH = 7;
  parameter DATA_WIDTH = 16;

    localparam DEPTH = (1 << ADDR_WIDTH);

    // DUT control signals
    reg clk;
    reg cs;
    reg we;
    reg oe;

    reg [ADDR_WIDTH-1:0] addr;

    // Testbench data bus driver
    reg tb_drive;
    reg [DATA_WIDTH-1:0] tb_data;

    wire [DATA_WIDTH-1:0] data_bus;

    // Reference memory
    reg [DATA_WIDTH-1:0] expected_mem [0:DEPTH-1];

    // Address coverage
    reg [DEPTH-1:0] write_coverage;
    reg [DEPTH-1:0] read_coverage;

    // Variables
    integer i;
    integer txn;
    integer errors;
    integer seed;
    integer random_addr;
    integer random_choice;

    reg [DATA_WIDTH-1:0] random_data;
    reg [DATA_WIDTH-1:0] init_data;


    // External device drives bus only during writes
    assign data_bus = tb_drive ?
                      tb_data :
                      {DATA_WIDTH{1'bz}};


    // Instantiate RAM
    single_port_ram #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) DUT (
        .clk(clk),
        .cs(cs),
        .we(we),
        .oe(oe),
        .addr(addr),
        .data(data_bus)
    );


    // Clock generation
    initial begin
        clk = 0;
    end

    always #5 clk = ~clk;


    // Task 1: Write data into RAM
    task write_word;

        input [ADDR_WIDTH-1:0] wr_addr;
        input [DATA_WIDTH-1:0] wr_data;

        begin

            @(negedge clk);

            cs = 1;
            we = 1;
            oe = 0;

            addr = wr_addr;

            tb_drive = 1;
            tb_data = wr_data;

            @(posedge clk);

            expected_mem[wr_addr] = wr_data;
            write_coverage[wr_addr] = 1'b1;

            @(negedge clk);

            cs = 0;
            we = 0;
            oe = 0;

            tb_drive = 0;

        end

    endtask


    // Task 2: Read data and compare with reference
    task read_word;

        input [ADDR_WIDTH-1:0] rd_addr;

        reg [DATA_WIDTH-1:0] observed;

        begin

            @(negedge clk);

            cs = 1;
            we = 0;
            oe = 1;

            addr = rd_addr;

            tb_drive = 0;

            // Allow combinational output to settle
            #1;

            observed = data_bus;

            read_coverage[rd_addr] = 1'b1;

            if (observed !== expected_mem[rd_addr]) begin

                $display(
                    "ERROR: Address=%0d Expected=%h Actual=%h",
                    rd_addr,
                    expected_mem[rd_addr],
                    observed
                );

                errors = errors + 1;

            end

            else begin

                $display(
                    "PASS: Address=%0d Data=%h",
                    rd_addr,
                    observed
                );

            end

            @(negedge clk);

            cs = 0;
            we = 0;
            oe = 0;

        end

    endtask


    // Task 3: Verify tri-state bus
    task check_bus_release;

        begin

            @(negedge clk);

            cs = 0;
            we = 0;
            oe = 0;

            tb_drive = 0;

            #1;

            if (data_bus !== {DATA_WIDTH{1'bz}}) begin

                $display("ERROR: Data bus is not in Z state");

                errors = errors + 1;

            end

            else begin

                $display("PASS: Data bus is in high-impedance state");

            end

        end

    endtask


    // Main test sequence
    initial begin

        // Initialize signals
        cs = 0;
        we = 0;
        oe = 0;

        addr = 0;

        tb_drive = 0;
        tb_data = 0;

        errors = 0;

        seed = 32'h12345678;

        write_coverage = 0;
        read_coverage = 0;


        $display("--------------------------------");
        $display("STARTING RAM TEST");
        $display("--------------------------------");


        // Initialize reference memory
        for (i = 0; i < DEPTH; i = i + 1) begin

            expected_mem[i] = 0;

        end


        // STEP 1: Initialize every RAM address through writes
        $display("Initializing RAM...");

        for (i = 0; i < DEPTH; i = i + 1) begin

            init_data = (i * 13) + 8'h5A;

            write_word(i, init_data);

        end


        // STEP 2: Read back every initialized address
        $display("Checking initialized memory...");

        for (i = 0; i < DEPTH; i = i + 1) begin

            read_word(i);

        end


        // STEP 3: Randomized read/write transactions
        $display("Starting randomized transactions...");

        for (txn = 0; txn < 100; txn = txn + 1) begin

            random_addr = $random(seed);
            random_addr = random_addr & (DEPTH - 1);

            random_data = $random(seed);

            random_choice = $random(seed);

            if (random_choice[0]) begin

                write_word(random_addr, random_data);

            end

            else begin

                read_word(random_addr);

            end

        end


        // STEP 4: Check bus release
        check_bus_release;


        // STEP 5: Check address coverage
        if (write_coverage !== {DEPTH{1'b1}}) begin

            $display("ERROR: Incomplete write address coverage");

            errors = errors + 1;

        end

        else begin

            $display("PASS: All addresses written");

        end


        if (read_coverage !== {DEPTH{1'b1}}) begin

            $display("ERROR: Incomplete read address coverage");

            errors = errors + 1;

        end

        else begin

            $display("PASS: All addresses read");

        end


        // FINAL RESULT
        $display("--------------------------------");

        if (errors == 0) begin

            $display("ALL RAM TESTS PASSED");

        end

        else begin

            $display("RAM TEST FAILED: %0d errors", errors);

        end

        $display("--------------------------------");

        $finish;

    end

endmodule