`timescale 1ns / 1ps

module tb_PWM;

    // --- Señales ---
    reg        clk;
    reg        reset;
    reg  [7:0] duty;
    wire       PWM;

    // --- Instancia del DUT ---
    PWM uut (
        .clk  (clk),
        .reset(reset),
        .duty (duty),
        .PWM  (PWM)
    );

    // --- Reloj: período 10ns ---
    initial clk = 0;
    always #5 clk = ~clk;

    // --- TRUCO: forzar div a un valor alto para que tick ocurra rápido ---
    // Esto hace que tick ocurra cada 256 ciclos en vez de 65536
    // Solo válido para simulación, no afecta la síntesis
    initial begin
        force uut.div = 16'hFF00; // div arranca cerca de desbordarse
    end

    // --- Volcado de ondas ---
    initial begin
        $dumpfile("tb_PWM.vcd");
        $dumpvars(0, tb_PWM);
    end

    // --- Estímulos ---
    initial begin
        // 1. Reset inicial
        reset = 1;
        duty  = 8'd0;
        #50;
        reset = 0;

        // 2. Duty = 0 → PWM siempre en bajo
        duty = 8'd0;
        #200000;

        // 3. Duty = 8 → 50% (contador va de 0 a 15, duty=8 → mitad del tiempo en alto)
        duty = 8'd128;
        #500000;

        // 4. Duty = 15 → casi siempre en alto
        duty = 8'd200;
        #500000;

        // 5. Duty = 255 → siempre en alto (255 > contador máximo 15)
        duty = 8'd255;
        #200000;

        // 6. Reset a mitad del ciclo
        reset = 1;
        #100;
        reset = 0;
        duty = 8'd8;
        #300000;
    end

endmodule