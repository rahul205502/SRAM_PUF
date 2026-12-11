
module TOP #(parameter N=8, M=8, K=9, CLK_SPEED=100_000_000, BAUD_RATE=115200) (
    input clk, rstn, en,
    input [N-1:0] ch,
    output logic tx, busy, done 
);

logic ecc_enroll, puf_done, ecc_done, en_PUF, en_UART, done_UART;
logic [N-1:0] rp;
logic [N+$clog2(N):0] ecc_rp;

localparam ECC_W = N+$clog2(N)+1; 
PUF_TOP #(N,M,K) p1 (.clk(clk), .rstn(rstn), .en(en_PUF), .ch(ch), .rp(rp), .done(puf_done));
ECC_ENCODER #(N) e1 (.clk(clk), .rstn(rstn), .enroll(ecc_enroll), .D_in(rp), .D_out(ecc_rp), .done(ecc_done));
UART #(ECC_W, CLK_SPEED, BAUD_RATE) u1 (
    .clk (clk),
    .rstn (rstn),
    .en (en_UART),
    .data (ecc_rp),
    .tx (tx), 
    .busy (busy),
    .done (done_UART)
);

//enum logic [2:0] {PUF_EN, ECC_EN, ECC_DONE, UART_EN, UART_DONE, DONE} state;

//always_ff @(posedge clk or negedge rstn) begin
//    if (!rstn) begin
//        ecc_enroll <= 1'b0;
//        done <= 1'b0;
//        state <= PUF_EN;
//    end
//    else begin
//        case (state)
//            PUF_EN: if (en) state <= ECC_EN;
//            ECC_EN: begin
//                if (puf_done) begin
//                    ecc_enroll <= 1'b1;
//                    state <= ECC_DONE;
//                end
//            end
//            ECC_DONE: begin
//                ecc_enroll <= 1'b0;
//                if(ecc_done) begin
//                    //ecc_done <= 1'b1;
//                    state <= UART_EN;
//                end
//            end
//            UART_EN: begin
//                en_UART <= 1'b1;
//                state <= UART_DONE;
//            end
//            UART_DONE: begin
//                en_UART <= 1'b0;
//                if (done_UART) state <= DONE;
//            end
//            DONE: begin
//                done <= 1'b1;
//                state <= PUF_EN;
//            end
//            default: state <= PUF_EN; 
//        endcase
//    end
//end
                
TOP_CONTROL tc1 ( 
    .clk(clk), 
    .rstn(rstn), 
    .en(en), 
    .done_PUF(puf_done), 
    .done_ECC(ecc_done), 
    .done_UART(done_UART),
    .en_PUF(en_PUF), 
    .en_ECC(ecc_enroll), 
    .en_UART(en_UART), 
    .done(done)
);
`ifndef SYNTHESIS
reg [2*N-1:0] mem_sim [M];

function automatic void initialize_mem (input reg [2*N-1:0] mem [M] = mem_sim);
     p1.s1.initialize_mem (.mem(mem));
endfunction

function automatic void change_cond (input real temp=25.0, input real volt=1.0);
    p1.s1.change_cond (.temp(temp), .volt(volt));
endfunction

initial foreach(mem_sim[i]) mem_sim[i] = $random;

function real get_errProb ();
    get_errProb = p1.s1.get_errProb ();
endfunction

`endif

endmodule
