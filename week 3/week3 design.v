module traffic_light_controller (
    input  logic clk,
    input  logic rst,
    input  logic ped_btn,
    output logic main_red,
    output logic main_yellow,
    output logic main_green,
    output logic side_red,
    output logic side_yellow,
    output logic side_green,
    output logic ped_walk
);

    // State encoding (Moore FSM)
    typedef enum logic [2:0] {
        S_MAIN_GREEN  = 3'd0,
        S_MAIN_YELLOW = 3'd1,
        S_SIDE_GREEN  = 3'd2,
        S_SIDE_YELLOW = 3'd3,
        S_PED_WALK    = 3'd4
    } state_t;

    state_t state, next_state;

    // Timer durations (in clock cycles)
    localparam int GREEN_TIME  = 10;
    localparam int YELLOW_TIME = 2;
    localparam int WALK_TIME   = 6;

    int   count;
    logic timer_done;

    // ---------------------------------------------------------
    // 1. Pedestrian Button Synchronizer + Edge Detector + Latch
    // ---------------------------------------------------------
    logic ped_sync1, ped_sync2, ped_sync2_d;
    logic ped_pulse;
    logic ped_req;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            ped_sync1   <= 1'b0;
            ped_sync2   <= 1'b0;
            ped_sync2_d <= 1'b0;
        end else begin
            ped_sync1   <= ped_btn;
            ped_sync2   <= ped_sync1;
            ped_sync2_d <= ped_sync2;
        end
    end

    // Fires high for exactly ONE cycle on rising edge (0 -> 1)
    assign ped_pulse = ped_sync2 & ~ped_sync2_d;

    // Latch request until S_PED_WALK is served
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            ped_req <= 1'b0;
        end else if (state == S_PED_WALK && timer_done) begin
            ped_req <= 1'b0; // Clear latch once walk phase finishes
        end else if (ped_pulse) begin
            ped_req <= 1'b1; // Latch new request
        end
    end

    // ---------------------------------------------------------
    // 2. State Timer Counter
    // ---------------------------------------------------------
    always_comb begin
        case (state)
            S_MAIN_GREEN:  timer_done = (count == GREEN_TIME  - 1);
            S_MAIN_YELLOW: timer_done = (count == YELLOW_TIME - 1);
            S_SIDE_GREEN:  timer_done = (count == GREEN_TIME  - 1);
            S_SIDE_YELLOW: timer_done = (count == YELLOW_TIME - 1);
            S_PED_WALK:    timer_done = (count == WALK_TIME   - 1);
            default:       timer_done = 1'b1;
        endcase
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            count <= 0;
        end else if (timer_done) begin
            count <= 0;
        end else begin
            count <= count + 1;
        end
    end

    // ---------------------------------------------------------
    // 3. State Register & Next-State Logic
    // ---------------------------------------------------------
    always_ff @(posedge clk or posedge rst) begin
        if (rst) state <= S_MAIN_GREEN;
        else     state <= next_state;
    end

    always_comb begin
        next_state = state;
        case (state)
            S_MAIN_GREEN: begin
                if (timer_done) next_state = S_MAIN_YELLOW;
            end
            S_MAIN_YELLOW: begin
                if (timer_done) begin
                    if (ped_req) next_state = S_PED_WALK;
                    else         next_state = S_SIDE_GREEN;
                end
            end
            S_SIDE_GREEN: begin
                if (timer_done) next_state = S_SIDE_YELLOW;
            end
            S_SIDE_YELLOW: begin
                if (timer_done) begin
                    if (ped_req) next_state = S_PED_WALK;
                    else         next_state = S_MAIN_GREEN;
                end
            end
            S_PED_WALK: begin
                if (timer_done) next_state = S_MAIN_GREEN;
            end
            default: next_state = S_MAIN_GREEN;
        endcase
    end

    // ---------------------------------------------------------
    // 4. Moore Output Logic (Outputs depend ONLY on state)
    // ---------------------------------------------------------
    always_comb begin
        // Safe default: all cars RED, pedestrian WAIT
        main_red    = 1'b1; main_yellow = 1'b0; main_green = 1'b0;
        side_red    = 1'b1; side_yellow = 1'b0; side_green = 1'b0;
        ped_walk    = 1'b0;

        case (state)
            S_MAIN_GREEN: begin
                main_red   = 1'b0; main_green = 1'b1;
            end
            S_MAIN_YELLOW: begin
                main_red   = 1'b0; main_yellow = 1'b1;
            end
            S_SIDE_GREEN: begin
                side_red   = 1'b0; side_green = 1'b1;
            end
            S_SIDE_YELLOW: begin
                side_red   = 1'b0; side_yellow = 1'b1;
            end
            S_PED_WALK: begin
                // Both roads stay RED (safe defaults)
                ped_walk   = 1'b1;
            end
            default: begin
                // Keep all cars RED, pedestrian WAIT
            end
        endcase
    end

endmodule
