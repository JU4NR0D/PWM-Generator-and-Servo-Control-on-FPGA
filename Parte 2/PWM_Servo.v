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
        PWM<=0;
        contadorPeriodo<=0;
    end

    if (contadorPeriodo < senal) //invertir salida
       PWM <= 1;
    else
        PWM <= 0;
    
    if (contadorPeriodo == 999_999)
        contadorPeriodo <= 0;
    else
        contadorPeriodo <= contadorPeriodo+1;
end

