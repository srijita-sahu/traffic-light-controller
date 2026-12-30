`timescale 1ns/1ps

module tb_traffic_light;
    logic clk;
    logic rst;
    logic ped_btn;
    logic main_red, main_yellow, main_green;
    logic side_red, side_yellow, side_green;
    logic ped_walk;

    int safety_errors = 0;

    // Instantiate DUT
    traffic_light_controller dut (
        .clk(clk),
        .rst(rst),
        .ped_btn(ped_btn),
        .main_red(main_red),
        .main_yellow(main_yellow),
        .main_green(main_green),
        .side_red(side_red),
        .side_yellow(side_yellow),
        .side_green(side_green),
        .ped_walk(ped_walk)
    );

    // 10 ns clock period
    initial clk = 0;
    always #5 clk = ~clk;

    // ---------------------------------------------------------
    // Continuous Safety Check (Runs on every rising clock edge)
    // ---------------------------------------------------------
    always @(posedge clk) begin
        if (!rst) begin
            // 1. Main and Side must never both have Green/Yellow
            if ((main_green || main_yellow) && (side_green || side_yellow)) begin
                $display("SAFETY VIOLATION at t=%0t: Both roads active! Main=%b%b%b Side=%b%b%b",
                         $time, main_red, main_yellow, main_green, side_red, side_yellow, side_green);
                safety_errors++;
            end

            // 2. Pedestrian WALK must never be active unless BOTH roads are RED
            if (ped_walk && (!main_red || !side_red)) begin
                $display("SAFETY VIOLATION at t=%0t: PED WALK active while cars not RED! Main=%b%b%b Side=%b%b%b",
                         $time, main_red, main_yellow, main_green, side_red, side_yellow, side_green);
                safety_errors++;
            end

            // 3. Exactly one light active per road
            if ((main_red + main_yellow + main_green) != 1) begin
                $display("SAFETY VIOLATION at t=%0t: Invalid Main road light state: %b%b%b",
                         $time, main_red, main_yellow, main_green);
                safety_errors++;
            end
            if ((side_red + side_yellow + side_green) != 1) begin
                $display("SAFETY VIOLATION at t=%0t: Invalid Side road light state: %b%b%b",
                         $time, side_red, side_yellow, side_green);
                safety_errors++;
            end
        end
    end

    // ---------------------------------------------------------
    // Test Scenarios
    // ---------------------------------------------------------
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_traffic_light);

        rst     = 1;
        ped_btn = 0;
        repeat (2) @(posedge clk);
        rst = 0;

        // Scenario 1: Quick button press during S_MAIN_GREEN
        $display("\n[%0t] --- SCENARIO 1: Quick press during MAIN GREEN ---", $time);
        repeat (4) @(posedge clk);
        ped_btn = 1;
        @(posedge clk);
        ped_btn = 0;
        repeat (22) @(posedge clk);

        // Scenario 2: Quick button press during S_SIDE_GREEN
        $display("\n[%0t] --- SCENARIO 2: Quick press during SIDE GREEN ---", $time);
        repeat (16) @(posedge clk);
        ped_btn = 1;
        @(posedge clk);
        ped_btn = 0;
        repeat (22) @(posedge clk);

        // Scenario 3: Long button hold (8 cycles > 1 clock cycle)
        $display("\n[%0t] --- SCENARIO 3: Long 8-cycle button hold ---", $time);
        repeat (4) @(posedge clk);
        ped_btn = 1;
        repeat (8) @(posedge clk);
        ped_btn = 0;
        repeat (30) @(posedge clk);

        // Scenario 4: Press button right as walk phase starts
        $display("\n[%0t] --- SCENARIO 4: Press during active WALK phase ---", $time);
        repeat (4) @(posedge clk);
        ped_btn = 1;
        @(posedge clk);
        ped_btn = 0;
        repeat (12) @(posedge clk); // Now inside S_PED_WALK
        ped_btn = 1;
        @(posedge clk);
        ped_btn = 0;
        repeat (25) @(posedge clk);

        // Final Summary
        $display("\n=============================================");
        if (safety_errors == 0)
            $display("PASS: Zero safety violations across all scenarios!");
        else
            $display("FAIL: Detected %0d safety violations!", safety_errors);
        $display("=============================================\n");

        $finish;
    end

    // Monitor key signals
    initial begin
        $monitor("t=%0t | rst=%b btn=%b req=%b | Main(RYG)=%b%b%b | Side(RYG)=%b%b%b | Ped=%b",
                 $time, rst, ped_btn, dut.ped_req,
                 main_red, main_yellow, main_green,
                 side_red, side_yellow, side_green,
                 ped_walk);
    end
endmodule
