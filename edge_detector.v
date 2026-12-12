// Note: This module was generated with the assistance of Google Gemini
module edge_detector (
    input clk,
    input btn_n,  // Active-low button input from DE1-SoC
    output wire pulse
);
    reg sync_0, sync_1, last_state;

    always @(posedge clk) begin
        // Double-flop synchronizer to prevent metastability
        sync_0 <= ~btn_n; // Invert so 1 = pressed
        sync_1 <= sync_0;
        
        // Delay by one clock to find the rising edge
        last_state <= sync_1;
    end

    // Pulse is high only on the exact clock cycle the button transitions to pressed
    assign pulse = sync_1 & ~last_state;

endmodule