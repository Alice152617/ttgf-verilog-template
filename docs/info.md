<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

The controller cycles through main-road green, main-road yellow, all red,
branch-road green, branch-road yellow, and all red. `ui_in[0]` is an
active-high branch-road vehicle detector. It is sampled only when a main-road
green interval ends; if a vehicle is waiting then, the main-road signal moves
to yellow. Otherwise, another main-road green interval begins. Branch-road
green always ends at its configured interval.

The six signal outputs are `uo_out[0]` main green, `[1]` main yellow,
`[2]` main red, `[3]` branch green, `[4]` branch yellow, and `[5]` branch red.
The timing parameters `MAIN_GREEN_T`, `BRANCH_GREEN_T`, `YELLOW_T`, and
`ALL_RED_T` are measured in clock cycles and can be overridden when
instantiating the module. At 50 MHz, defaults provide 30 seconds main green,
15 seconds branch green, 5 seconds yellow, and 1 second all red. RTL tests
override these values to shorten simulation time.

## How to test

Run `make` from the `test` directory to simulate the controller with cocotb.

## External hardware

List external hardware used in your project (e.g. PMOD, LED display, etc), if any
