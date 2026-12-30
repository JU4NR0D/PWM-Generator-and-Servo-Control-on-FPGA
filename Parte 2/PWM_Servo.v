module PWM_Servo(
    input wire clk,
    input wire reset,
    input wire [3:0] switches,
    output reg PWM
);


wire resetActivo = ~reset;
wire [3:0] control = ~switches;

// 1.000.000 de ciclos para contador de 20ms

reg [19:0] contadorPeriodo; //1048576
wire[19:0] senal = 50_000 + control * 3_333;// Mapeo


always @(posedge clk) begin
    if (resetActivo) begin
        PWM <= 0;
        contadorPeriodo <= 0;
    end
    else begin
        // pulso en alto mientras el contador no llegue a "senal"
        PWM <= (contadorPeriodo < senal);

        if (contadorPeriodo == 999_999)
            contadorPeriodo <= 0;
        else
            contadorPeriodo <= contadorPeriodo + 1'b1;
    end
end

endmodule
