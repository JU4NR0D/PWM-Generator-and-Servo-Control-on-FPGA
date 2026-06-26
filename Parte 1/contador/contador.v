module contador(
    input clk,
    input reset,
    output reg [3:0] salida
);

always @(posedge clk or posedge reset) begin
    if(reset) salida <= 0;
    else salida <= salida+1'b1;

end

endmodule