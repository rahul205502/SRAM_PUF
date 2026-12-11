
module TOP_CONTROL (
    input clk, rstn, en, 
    input done_PUF, done_ECC, done_UART,
    output logic en_PUF, en_ECC, en_UART, done
);

enum logic [2:0] {PUF_EN, ECC_EN, ECC_DONE, UART_EN, UART_DONE, DONE} state;
assign en_PUF = en;

always_ff @(posedge clk or negedge rstn) begin
    if (!rstn) begin
        en_ECC <= 1'b0;
        en_UART <= 1'b0;
        done <= 1'b0;
        state <= PUF_EN;
    end
    else begin
        case (state)
            PUF_EN: if (en) state <= ECC_EN;
            ECC_EN: begin
                if (done_PUF) begin
                    en_ECC <= 1'b1;
                    state <= ECC_DONE;
                end
            end
            ECC_DONE: begin
                en_ECC <= 1'b0;
                if(done_ECC) begin
                    //ecc_done <= 1'b1;
                    state <= UART_EN;
                end
            end
            UART_EN: begin
                en_UART <= 1'b1;
                state <= UART_DONE;
            end
            UART_DONE: begin
                en_UART <= 1'b0;
                if (done_UART) state <= DONE;
            end
            DONE: begin
                done <= 1'b1;
                state <= PUF_EN;
            end
            default: state <= PUF_EN; 
        endcase
    end
end

endmodule
