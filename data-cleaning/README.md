# Continuity-Based Data Cleaning

Real readings such as temperature change smoothly. If one reading jumps away from both of its neighbours,
it is probably wrong. This project finds such readings and repairs them.

![The slider version with three wrong points found](result.png)

## The rule

For each reading, measure the jump from the previous one and to the next one.
If **both** jumps are bigger than a limit `L`, replace the reading with the average of its two neighbours.

## Files

| File | What it is |
|---|---|
| `clean_data.m` | The basic script: 50 points with 3 wrong ones added |
| `clean_data_gui.m` | The same rule with a slider to change `L` |
| `arduino_spike_demo/` | The rule on live readings: Arduino Uno + TMP36 temperature sensor in Tinkercad. A button adds one fake wrong reading |

## Result

With `L = 3` it finds exactly the 3 wrong points (10, 25 and 40).

## Run it

Run `clean_data` or `clean_data_gui` in MATLAB. For the Arduino version, the wiring is written at the top of the sketch.

## Limits

- The test data is made by a formula, not measured.
- `L` has to be chosen by hand. With `L = 0.3` it wrongly marks 22 points.
- Two wrong readings in a row can be missed, because then one of the jumps is small.
- The first and last readings are not checked.

## Help used

This is my course project. I used an AI tool (Claude) to translate the code comments into English,
check that the files run and write this README.
