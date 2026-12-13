# Automatic Night Lamp

A light sensor (LDR) and two transistors turn on four LEDs when it gets dark.
The script works out the resistor values, runs the Simulink model and compares the two.

![Simulink model of the circuit](circuit.png)

## How it works

1. The LDR and an 87 kΩ resistance (82 kΩ + a 10 kΩ pot set at 5 kΩ) divide the 9 V battery voltage.
2. In the dark the LDR's resistance goes up, so the voltage at the base of Q1 (BC547) goes up and Q1 turns on.
3. One BC547 cannot give enough current for four LEDs, so it switches on Q2 (BC557), which drives them.
4. A 220 kΩ feedback resistor makes the OFF level higher than the ON level (hysteresis). This stops the lamp from flickering when the light is near the switching level.

## Result

| | Theory | Simulink |
|---|---|---|
| Lamp current in the dark | 59.5 mA | 60.7 mA |
| Turns on below, without feedback | 19.7 lux | 20.8 lux |
| Turns on below, with feedback | 19.7 lux | 23.0 lux |
| Turns off above, with feedback | 31.5 lux | 32.1 lux |

![Lamp current against light, with and without the feedback resistor](hysteresis.png)

## Run it

Needs MATLAB with Simulink and Simscape Electrical (made in R2026a).
Keep both files in the same folder and run `night_lamp`.

## Limits

- It is a simulation only. The circuit was not built on a board.
- LDRs vary a lot. One that is 8 kΩ or 20 kΩ at 10 lux, instead of 10 kΩ, moves the switching level to about 14 or 53 lux.
- The simple formula ignores the early effect of the feedback resistor, so it is 3.3 lux off for the ON level.

## Help used

I used AI tools for the design calculations, the model, the plots and checking the files.
I submitted an AI report about this with the project. This README was also written with AI help.
