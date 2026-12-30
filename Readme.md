# PWM Generator and Servo Control on FPGA

Implementation of a programmable PWM generator on a Cyclone IV FPGA (50 MHz) for LED brightness control and standard servo motor positioning, designed entirely in Verilog with modular architecture.

![LED on-time at 25, 50 and 75 percent, measured in simulation](img/pwm.png)

## Overview

Pulse Width Modulation (PWM) is a fundamental technique in digital systems for controlling analog devices using digital outputs. This project implements a general-purpose PWM generator on an Altera Cyclone IV FPGA, applied to two use cases:

- **LED brightness control** using 8 switches for real-time duty cycle mapping (0–255)
- **Servo motor position control** generating the precise 20 ms period signal with 1–2 ms pulses required by standard servos

Both applications share the same core principle: **representing time as clock cycle counts** and using a **digital comparator** to generate the desired duty cycle.

## Technical Implementation

### Core PWM Architecture

The FPGA runs at 50 MHz (20 ns per cycle). The PWM generator uses two cascaded counters:

- **Frequency divider**: An 8-bit counter that generates a tick every 256 clock cycles, reducing the effective PWM frequency to ≈763 Hz
- **PWM counter**: An 8-bit counter incremented on each tick, cycling through 0–255
- **Digital comparator**: Compares the counter against the duty cycle threshold; the output goes low when `counter >= duty`

```verilog
always @(posedge clk) begin
    if (reset_activo)
        div <= 0;
    else
        div <= div + 1'b1;
end

assign tick = (div == 0);

always @(posedge clk) begin
    if (reset_activo)
        contador <= 0;
    else if (tick)
        contador <= contador + 1'b1;
end

always @(posedge clk) begin
    PWM <= (contador >= duty_real);
end
```

The 8 switches are inverted (`duty_real = ~switches`) to map intuitively: all-off = 0% brightness, all-on = maximum brightness (99.6%).

### Servo Motor Control

Standard servo motors require:
| Parameter | Value |
|-----------|-------|
| Signal period | 20 ms |
| Pulse at 0° | 1.0 ms (50,000 cycles at 50 MHz) |
| Pulse at 90° | 1.5 ms (75,000 cycles) |
| Pulse at 180° | 2.0 ms (100,000 cycles) |

A 20-bit counter handles the 1,000,000-cycle period. The 4-bit position input (0–15) is linearly mapped:

```
T_on_cycles = 50,000 + position × 3,333
```

providing 16 discrete angular positions between 0° and approximately 180°.

## Hardware Setup

The servo requires external 5V power with common ground shared with the FPGA:

```
FPGA (PWM pin)  —— Signal wire (white/orange)
FPGA GND         —— GND (brown)
External 5V      —— Vcc (red)
```

## Results

### LED PWM Control

| Switch state | duty_real | Duty cycle | Observed brightness |
|---|---|---|---|
| 11111111 | 0 | 0% | Off |
| 10111111 | 64 | 25% | Dim |
| 01111111 | 128 | 50% | Medium |
| 00111111 | 192 | 75% | Bright |
| 00000000 | 255 | 99.6% | Maximum |

Measured PWM frequency: **≈763 Hz**, consistent with the theoretical calculation `f = 50 MHz / 2¹⁶`.

### Servo Control

| Position value | T_on calculated | Expected angle |
|---|---|---|
| 0 | 1.000 ms | 0° / Full CCW |
| 7 | 1.467 ms | ≈84° / Almost stopped |
| 15 | 2.000 ms | ≈180° / Full CW |

The signals were verified with an oscilloscope confirming correct timing. (Note: the specific servo unit used was a continuous-rotation 360° type, so PWM maps to rotation direction instead of angle.)

## Simulate it

Both testbenches measure the signal and compare it with the expected value.

```bash
iverilog -g2012 -o pwm.vvp "Parte 1/PWM/PWM.v" "Parte 1/PWM/tb_PWM.v" && vvp pwm.vvp
iverilog -g2012 -o servo.vvp "Parte 2/PWM_Servo.v" "Parte 2/tb_PWM_Servo.v" && vvp servo.vvp
```

## Key Learnings

- **Time in digital systems is clock cycle counting**: knowing the base frequency (50 MHz → 20 ns/cycle) is essential for any timing-accurate design
- **The digital comparator is the heart of PWM**: changing the comparison threshold controls everything from LED brightness to servo position
- **Truncation and power-of-two approximations** are a practical reality in binary digital design
- Simulation with **Icarus Verilog and GTKWave** catches timing errors before hardware deployment

## Technologies Used

- **Verilog** (HDLs)
- **Altera Cyclone IV EP4CE10** (FPGA)
- **Quartus Prime Lite** (synthesis and programming)
- **Icarus Verilog / GTKWave** (simulation)
- **SG90 servo motor**, oscilloscope for signal verification
