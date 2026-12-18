# Calculus in MATLAB

One MATLAB script that works through four calculus topics on functions given to me for the course:
a curve, the area under it, a surface and a vector field.
Where it can, it gets the same answer in two ways and compares them.

![The surface with its lowest point marked](surface.png)

## The functions

- Curve: `g(x) = x³ - 3x² + 2x + sin(x)`
- Surface: `f(x, y) = 3x² + 2y² + xy + 4x + y + 50`
- Vector field: `F(x, y) = (x - 3y, 4x + 4y)`

## Result

| Part | What it finds | Answer |
|---|---|---|
| Curve | Local maximum and local minimum | at x = 0.714 and x = 1.580 |
| Area | Area under the curve from 0 to 1 | 0.7097 |
| Surface | Lowest point | 48.652 at (-0.652, -0.087) |
| Vector field | Line integral around the unit square | 7 |

Green's Theorem says the line integral around the square must equal a double integral over the square.
The script works out both, and both are 7.

![Each side of the square, then the two totals that should match](greens-theorem.png)

## Run it

Needs MATLAB with the Symbolic Math Toolbox (checked in R2026a).
Run `calculus_project`. It prints every step and saves 9 graphs in a `Graphs` folder.
Set `save_plots = false` at the top if you don't want the files.

## Limits

- It is written for these three functions. Some ranges and graph titles are typed in by hand, so a different curve would need changes.
- The functions are textbook ones, not from real data.

## Help used

This is my course project. I used AI tools to help write the MATLAB script.
I also used one (Claude) to tidy it for this repo, check that it runs and write this README.
