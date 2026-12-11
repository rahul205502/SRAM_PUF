
module PUF_CONTROL (
    input clk, rstn, en,
    input done_MV, done_LFSR,
    output logic en_SRAM, en_MV, en_LFSR
);

enum logic [1:0] { // enable condition for each module
SRAM,
MAJOR_VOTE,
LFSR,
DONE } state;

assign en_SRAM = en;

always @ (posedge clk or negedge rstn) begin
    if (!rstn) begin
        en_MV <= 0;
        en_LFSR <= 0;
        state <= SRAM;
    end
    else begin
        en_MV <= 0;
        en_LFSR <= 0;        
        case (state)
            SRAM: begin
                if (en) state <= MAJOR_VOTE;
            end            
            MAJOR_VOTE: begin 
                en_MV <= 1;
                state <= LFSR;
            end            
            LFSR: begin
                en_MV <= 0;
                if (done_MV) begin
                    en_LFSR <= 1;
                    state <= DONE;
                end
            end            
            DONE: begin
                en_LFSR <= 0;
                if (done_LFSR) state <= SRAM;
            end            
            default: state <= SRAM;
        endcase
    end
end

endmodule
