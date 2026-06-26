// tb_contador.v
`timescale 1ns / 1ps

module tb_contador;

    // --- Señales ---
    reg  clk;
    reg  reset;
    wire [3:0] salida;

    // --- Instancia del DUT ---
    contador uut (
        .clk   (clk),
        .reset (reset),
        .salida(salida)
    );

    // --- Generador de reloj: período de 10ns (100 MHz) ---
    initial clk = 0;
    always #5 clk = ~clk;

    // --- Volcado de ondas ---
    initial begin
        $dumpfile("tb_contador.vcd");
        $dumpvars(0, tb_contador);
    end

    // --- Estímulos ---
    initial begin
        // 1. Reset activo al inicio
        reset = 1;
        #20;

        // 2. Liberar reset y dejar contar
        reset = 0;
        #400;   // 16 ciclos → el contador da la vuelta completa (0→15→0)

        // 3. Aplicar reset a mitad del conteo
        reset = 1;
        #15;
        reset = 0;
        #60;

        $display("Simulacion terminada.");
        $finish;
    end

endmodule