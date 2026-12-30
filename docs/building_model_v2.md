# Building thermal model v2 (task #14)

Four thermal nodes: indoor air and the masses of the wall, roof and window. Each surface is a path from indoor air to outdoor air: convection, half conduction, thermal mass, half conduction, convection. This is the same network as the MathWorks Simscape "House Heating System" example, with the heater replaced by internal gains `Q_int` and a fan heat flow `Q_fan` (0 for now).

## Equations

```
C_air dTa/dt  = Q_int + Q_fan + Q_inf - sum_i (Ta - Tm_i)/R_am_i
C_i   dTm_i/dt = (Ta - Tm_i)/R_am_i - (Tm_i - To)/R_ma_i          i = wall, roof, window
Q_inf = mdot_inf * c_air * (To - Ta)
```

`R_am_i = 1/(h_in A) + (L/2)/(k A)`, `R_ma_i = (L/2)/(k A) + 1/(h_out A)`, `C_i = rho L A c`.

## Expected values (reference calculation in Python; compare with your MATLAB run)

| Quantity | Value |
|---|---|
| C_air, C_wall, C_roof, C_window | 1.504e6, 1.026e8, 3.212e6, 1.361e5 J/K |
| R_am wall, roof, window | 0.00835, 0.00452, 0.00774 K/W |
| R_ma wall, roof, window | 0.00832, 0.00442, 0.00628 K/W |
| G_env (sum of paths) | 243.23 W/K (same as v1) |
| Initial Ta0 | 30.289 C |
| Initial masses wall, roof, window | 28.641, 28.627, 28.473 C |

Baseline 7 days, fan off (`scripts/run_baseline_v2.m`), band 22.67 to 29.67 C:

| Metric | Value |
|---|---|
| Indoor air min / max / mean | 28.43 / 32.12 / 30.29 C |
| Time in comfort band | about 38.7 % |
| Degree-hours above band | about 155 K h |
| Daily swing of indoor air (peak to peak) | about 3.7 K |

R05 (constant outdoor 25 C, start 35 C, no gains): after 7 days the air is 1.30 C from outdoor, after 14 days 0.42 C, after 30 days 0.03 C. The test uses 30 days.

## Validation against the MathWorks example (R04)

The same network was simulated with the example's conditions (outdoor 12 + 8 sin(2 pi t/86400) C, all nodes start at 20 C) and compared with the plots of the example (readings from screenshots, approximate):

| Check | Example | Model v2 |
|---|---|---|
| Heater off: room peak | about 19.4 C at about 2.9e4 s | 19.36 C at 2.89e4 s |
| Heater off: room at 7.7e4 s | about 11.2 C | 11.23 C |
| Heater off: room at 1.8e5 s | about 13.5 C | 13.52 C |
| Heater on: first heater start | about 4.2e4 s | 4.21e4 s |
| Heater on: cost at 1.8e5 s | about 6.4 | 6.31 (cost 2.5e-8 per J) |

For the automated test, export the room temperature of the example (heater off) to `data/reference/example_heater_off.csv` with columns `time_s`, `room_C`. This file is generated locally and not committed (listed in `.gitignore`).

## v1 versus v2

v1 lumped all surfaces into one mass and gave a daily indoor swing of only about 0.6 K. v2 gives about 3.7 K, because the roof and the window respond within hours while the wall responds within days. Comfort time is therefore informative (38.7 %) instead of 0 % or 100 %.

## Limitations

- Convection coefficients are constants; the fan enters as a heat flow (air exchange), not through the coefficients.
- No radiation, no solar gain profile, no humidity, one zone.
- Scenario values (outdoor temperature, 800 W gains) are placeholders [TBC].

## Next

Fan heat flow `Q_fan` and infiltration `mdot_inf` (Part 2), second zone and air exchange between rooms (stretch of task #14).
