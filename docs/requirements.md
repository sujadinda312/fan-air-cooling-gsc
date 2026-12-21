# Requirements: Intelligent Fan Air Cooling System

Project: MathWorks Challenge Project Hub #161, MATLAB and Simulink Global Student Challenge 2026.

Status: **Draft v0.1 (2026-12-21).** Values marked **[TBC]** are proposals and must be confirmed after the reference models (task #6) and the no-fan baseline have been run.

## 1. Purpose

These requirements define what the fan cooling system must achieve and how each point is verified. Every requirement has a numeric acceptance criterion and a test in `tests/`.

## 2. Scope and assumptions

| Item | Assumption | Status |
|---|---|---|
| Fan type | Extractor fan (single direction). Two-way fan is an optional comparison. | [TBC] |
| Comfort range | `T_min = 23 °C`, `T_max = 27 °C`, configurable by the user. Source: thermal comfort standard to be cited. | [TBC] |
| Location and weather | Hourly weather data of one location in Indonesia (source and period documented in `data/`). | [TBC] |
| Simulation scenario | 7 simulated days, 1 s to 60 s time step, fixed scenario file in `data/`. | [TBC] |
| Baseline | Same building and weather with the fan permanently off. | Fixed |
| MATLAB version | R2026a (project files are saved in R2026a format). | Fixed |

## 3. Requirements

Priority: **M** = must, **S** = should, **C** = could.

| ID | Requirement | Acceptance criterion | Verification | Part | Priority |
|---|---|---|---|---|---|
| R01 | The controller shall increase the time spent in the comfort range compared with the baseline. | Time in `[T_min, T_max]` is at least **5 percentage points** higher than the baseline over the 7-day scenario [TBC]. | `tests/test_comfort_time.m` compares the two simulations. | 3 | M |
| R02 | The fan shall run only when outdoor air is cooler than indoor air. | Fan turns on only if `T_out <= T_in - 1.0 °C` and turns off if `T_out >= T_in - 0.5 °C`. **Zero violations** in all test scenarios. | `tests/test_fan_logic.m` checks the logged fan signal against temperatures. | 3 | M |
| R03 | The fan shall not switch on and off too frequently. | At most **10 on/off transitions per day**, and each on or off state lasts at least **5 minutes**. | `tests/test_switching.m` counts transitions in the log. | 3 | M |
| R04 | The building thermal model shall reproduce the reference house example when given the same parameters. | Indoor temperature differs by at most **0.5 °C** from the output of the MathWorks "Thermal Model of a House" example. | `tests/test_reference_match.m` using the parameters recorded in task #6. | 1 | M |
| R05 | The building model shall conserve energy and settle to the outdoor temperature when no fan runs. | With constant outdoor temperature and fan off, indoor air temperature is within **0.1 °C** of outdoor after 72 h, and the energy balance error is at most **1%**. | `tests/test_energy_balance.m` | 1 | M |
| R06 | The fan model shall follow the fan affinity laws. | Airflow is proportional to speed, and power is proportional to speed cubed, within **2%** at 50%, 75% and 100% speed (for example, power at 50% speed is 12.5% of rated). | `tests/test_fan_affinity.m` | 2 | M |
| R07 | The calibrated model shall match measured data. | After calibrating with at least **48 h** of logged indoor and outdoor temperature, indoor temperature RMSE is at most **1.0 °C** and the maximum absolute error is at most **2.0 °C** [TBC]. | `scripts/calibrate_model.m` and `tests/test_calibration.m` | 2 | S |
| R08 | Three controllers shall be compared on identical inputs. | Hysteresis, PID and MPC (with weather forecast) run on the same weather and building. The results table lists comfort time, fan energy (kWh) and switching count for each. | `scripts/compare_controllers.m` produces `results/controller_comparison.csv`. | 3 | M |
| R09 | At least one advanced controller shall show a measurable benefit over hysteresis. | PID or MPC achieves at least **2 percentage points** more comfort time, or at least **10% less fan energy** at equal comfort time [TBC]. | `tests/test_controller_benefit.m` reads the comparison table. | 3 | S |
| R10 | Fan energy shall be compared with a compressor air conditioner model. | Report the ratio of fan energy to air conditioner energy for the same comfort time. Target: **at most 25%** [TBC]. If the target is missed, the result is reported honestly with an explanation. | `scripts/compare_energy.m` | Advanced | C |
| R11 | The analysis shall show where night-purge cooling is effective. | Comfort time improvement is reported for at least **2 weather datasets** (one in Indonesia and one other climate) with a short explanation of the difference. | `scripts/climate_analysis.m` produces `results/plots/climate_comparison.png`. | Advanced | S |
| R12 | The whole project shall be reproducible on a clean MATLAB installation. | Running `scripts/main.m` on clean MATLAB R2026a completes with **0 errors** in at most **10 minutes**, and **all tests in `tests/` pass**. Data sources are documented. | A reviewer runs the project in a clean session before submission. | All | M |

## 4. Traceability to project parts

| Project part | Requirements |
|---|---|
| Part 1: building thermal model | R04, R05 |
| Part 2: fan model and calibration | R06, R07 |
| Part 3: control system | R01, R02, R03, R08, R09 |
| Advanced work | R10, R11 |
| Whole project | R12 |

## 5. Open items (to confirm)

1. Fan type: extractor or two-way.
2. Comfort range and the standard it comes from.
3. Location and period of the weather data.
4. Numeric thresholds marked [TBC], set after the baseline run and before the controllers are tuned.

## 6. Change log

Requirements may change when new information appears (for example calibration or baseline results). Changes are never made only to make a test pass. Each change is recorded here with the reason.

| Date | Change | Reason | Author |
|---|---|---|---|
| 2026-12-21 | Draft v0.1 created | Initial proposal | |
