`timescale 1ns / 1ps

// Mide el ancho del pulso y el periodo para tres posiciones.
// Las entradas son activas en bajo, igual que en la tarjeta.
module tb_PWM_Servo;

    reg        clk = 0;
    reg        reset = 0;
    reg  [3:0] switches = 4'hF;
    wire       PWM;

    PWM_Servo uut (.clk(clk), .reset(reset), .switches(switches), .PWM(PWM));

    always #10 clk = ~clk;   // 50 MHz

    integer fallos = 0;
    realtime subida, bajada, siguiente;

    task medir(input [3:0] posicion);
        real alto_ms, esperado_ms, periodo_ms;
        begin
            reset = 0; switches = ~posicion;
            #100 reset = 1;
            @(negedge PWM);              // descarta el primer pulso
            @(posedge PWM) subida = $realtime;
            @(negedge PWM) bajada = $realtime;
            @(posedge PWM) siguiente = $realtime;
            alto_ms     = (bajada - subida) / 1.0e6;
            periodo_ms  = (siguiente - subida) / 1.0e6;
            esperado_ms = (50000 + posicion * 3333) / 50000.0;
            $display("posicion %2d: pulso %.4f ms (esperado %.4f), periodo %.3f ms",
                     posicion, alto_ms, esperado_ms, periodo_ms);
            if (alto_ms < esperado_ms - 0.0001 || alto_ms > esperado_ms + 0.0001) fallos = fallos + 1;
            if (periodo_ms < 19.999 || periodo_ms > 20.001) fallos = fallos + 1;
        end
    endtask

    initial begin
        medir(0);
        medir(7);
        medir(15);
        if (fallos == 0) $display("OK"); else $display("FALLOS: %0d", fallos);
        $finish;
    end
endmodule
