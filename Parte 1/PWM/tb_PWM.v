`timescale 1ns / 1ps

// Mide el ciclo de trabajo del LED para cinco posiciones de los switches.
// reset, switches y LED son activos en bajo, igual que en la tarjeta.
module tb_PWM;

    reg        clk = 0;
    reg        reset = 0;
    reg  [7:0] duty = 8'hFF;
    wire       PWM;

    PWM uut (.clk(clk), .reset(reset), .duty(duty), .PWM(PWM));

    always #10 clk = ~clk;   // 50 MHz

    integer i, encendido, fallos = 0;

    task medir(input [7:0] nivel);
        real medido, esperado;
        begin
            reset = 0; duty = ~nivel;
            repeat (4) @(posedge clk);
            reset = 1;
            repeat (65536) @(posedge clk);   // un periodo completo para estabilizar
            encendido = 0;
            for (i = 0; i < 65536; i = i + 1) begin
                @(negedge clk);
                if (!PWM) encendido = encendido + 1;
            end
            medido   = 100.0 * encendido / 65536;
            esperado = 100.0 * nivel / 256;
            $display("nivel %3d: LED encendido %.2f %% (esperado %.2f %%)", nivel, medido, esperado);
            if (medido < esperado - 0.01 || medido > esperado + 0.01) fallos = fallos + 1;
        end
    endtask

    initial begin
        if ($test$plusargs("ondas")) begin
            $dumpfile("tb_PWM.vcd");
            $dumpvars(1, tb_PWM.PWM, tb_PWM.duty);
        end
        medir(0);
        medir(64);
        medir(128);
        medir(192);
        medir(255);
        if (fallos == 0) $display("OK"); else $display("FALLOS: %0d", fallos);
        $finish;
    end
endmodule
