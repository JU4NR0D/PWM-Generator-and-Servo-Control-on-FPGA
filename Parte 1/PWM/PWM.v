module PWM(
    input wire clk,
    input wire reset,        // activo en bajo
    input wire [7:0] duty,   // switches activos en bajo
    output reg PWM           // LED activo en bajo
);

wire reset_activo = ~reset;
wire [7:0] duty_real = ~duty;

reg [7:0] div; // tick cada 2^8 ciclos de reloj clk es de 10ns entonces 10ns x 2e8
wire tick;

always @(posedge clk) begin
    if (reset_activo)
        div <= 0;
    else
        div <= div + 1'b1;
end

assign tick = (div == 0);

reg [7:0] contador;

always @(posedge clk) begin
    if (reset_activo)
        contador <= 0;
    else if (tick)
        contador <= contador + 1'b1;
end

always @(posedge clk) begin
    PWM <= (contador >= duty_real);
end

endmodule