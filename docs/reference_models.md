# Reference models (task #6)

Notes on two MathWorks example models used as a starting point for the Fan project. The models belong to MathWorks and are **not** included in this repository. Only our notes, parameter values, and screenshots are. Environment: MATLAB R2026a with Simulink and Simscape. Screenshots are in `docs/reference/img/`.

Units are assumed from the model type unless marked "(verified)". Values read from plots are approximate.

## 1. Simulink: Thermal Model of a House (`sldemo_househeat`)

**Structure.** Thermostat (relay), heater, a house with one lumped air mass and one equivalent thermal resistance, outdoor temperature (average plus a daily sine), and a cost calculator. The plots use degrees Fahrenheit.

**Settings.** Stop time 172800 s (48 h). Set point 70 F, thermostat band about +/-5 F (65 to 75 F in the plot). Average outdoor temperature 50 F with a daily sine (period 24 h, about 35 to 65 F).

**Parameters (model workspace).**

| Variable | Value | Unit | Meaning |
|---|---|---|---|
| lenHouse, widHouse, htHouse | 30, 10, 4 | m | house length, width, wall height |
| pitRoof | 0.698 | rad | roof pitch |
| r2d | 57.2958 | deg/rad | conversion factor |
| numWindows, widWindows, htWindows | 6, 1, 1 | -, m, m | windows |
| wallArea, windowArea | 960.9, 6 | m^2 | wall and window area |
| LWall, LWindow | 0.2, 0.01 | m | thickness |
| kWall, kWindow | 0.038, 0.78 | W/(m K) | thermal conductivity |
| RWall, RWindow | 0.005477, 0.002137 | K/W | thermal resistance |
| Req | 0.001537 | K/W | equivalent house resistance |
| M | 1778.4 | kg | air mass in the house |
| c, densAir | 1005.4, 1.225 | J/(kg K), kg/m^3 | air properties |
| Mdot, THeater | 1, 50 | kg/s, C | heater air flow and temperature |
| TinIC | 20 | C | initial room temperature |
| cost | 2.5e-8 | $/J | electricity cost (0.09 $/kWh) |

**Hand checks (all matched).** RWall = LWall/(kWall x wallArea) = 0.0055. RWindow = LWindow/(kWindow x windowArea) = 0.0021. Req is RWall and RWindow in parallel = 0.0015. cost = 0.09/3.6e6 = 2.5e-8.

**Experiments** (run through a `Simulink.SimulationInput` object, so the model file was never changed).

| # | Change | Prediction | Result | Explanation |
|---|---|---|---|---|
| A | none | - | Cost about 30 $ in 48 h. Indoor temperature cycles between 65 and 75 F. | Relay thermostat (hysteresis). |
| B | Avg Outdoor Temp 50 -> 80 F | "The cost increases." | Cost stays 0. Indoor temperature follows the outdoor temperature up to about 95 F. | The heater never starts because the house rarely cools to 65 F. The model has no cooling, so the room exceeds the set point. My prediction was wrong. |
| C | Req x 2 | (write your own prediction here) | Cost about 15 $, half of A. Indoor temperature still 65 to 75 F. | Heat loss = (Troom - Tout)/Req, so doubling Req halves the heat loss and the heating energy. |

**Estimate (my own calculation, not verified in the model).** With the heater off, the air-only time constant is about Req x M x c = 0.001537 x 1778 x 1005 = 2750 s (about 46 min).

## 2. Simscape: House Heating System (`HouseHeatingSystem`)

**Structure.** Manual heater switch, thermostat (MATLAB function), heater, and a *House Thermal Network*. The network has three parallel paths from indoor air to the atmosphere (roof, wall, window). Each path is: convection, half conduction, thermal mass, half conduction, convection. The indoor air also has its own thermal mass. Convection type is *Constant* (verified: Area = `wallArea` in m^2, coefficient = `h_A_W` in W/m^2/K).

**Settings.** Stop time 180000 s (50 h). Heater on below 18 C and off above 23 C (`min_temp`, `max_temp`). Outdoor temperature about 4 to 20 C with a 24 h period. Initial room temperature 20 C.

**Parameters (base workspace, 43 variables).**

| Group | Variable | Value | Unit |
|---|---|---|---|
| Geometry | lenHouse, widHouse, htHouse | 30, 10, 4 | m |
| | numWindows, widWindows, htWindows | 6, 1, 1 | -, m, m |
| | pitRoof | 0.0707 | rad |
| | wallArea, roofArea, windowArea | 320, 601.08, 6 | m^2 |
| | wallVolume, roofVolume, windowVolume | 64, 120.22, 0.06 | m^3 |
| Thickness | LWall, LRoof, LWindow | 0.2, 0.2, 0.01 | m |
| Conductivity | kWall, kRoof, kWindow | 0.038, 0.038, 0.78 | W/(m K) |
| Convection (inside) | h_A_R, h_A_W, h_A_Wnd | 12, 24, 25 | W/(m^2 K) |
| Convection (outside) | h_R_Atm, h_W_Atm, h_Wnd_Atm | 38, 34, 32 | W/(m^2 K) |
| Density | wallDensity, roofDensity, windowDensity, densAir | 1920, 32, 2700, 1.225 | kg/m^3 |
| Mass | wallMass, roofMass, windowMass, M_air | 122880, 3846.94, 162, 1496.04 | kg |
| Specific heat | c_wall, c_roof, c_window, c_air | 835, 835, 840, 1005.4 | J/(kg K) |
| Heater | HeaterAirFlow, THeater | 1, 50 | kg/s, C |
| Thermostat | min_temp, max_temp | 18, 23 | C |
| Other | TinIC, cost | 20, 2.5e-8 | C, $/J |

**Hand checks (all matched).** wallArea = 2 x (30+10) x 4 = 320. wallVolume = 320 x 0.2 = 64. wallMass = 1920 x 64 = 122880. windowVolume = 6 x 0.01 = 0.06, so windowMass = 2700 x 0.06 = 162. roofMass = 32 x 120.22 = 3846.9.

**Heat capacity (mass x specific heat, my calculation).**

| Part | Heat capacity | Relative to air |
|---|---|---|
| Air | 1.50e6 J/K | 1 |
| Roof | 3.21e6 J/K | about 2 |
| Wall | 1.03e8 J/K | about 68 |
| Window | 1.4e5 J/K | about 0.1 |

The wall holds about 95% of the total heat capacity.

**Experiments.**

| # | Change | Prediction | Result | Explanation |
|---|---|---|---|---|
| D | none | - | Heater first starts at about 4.2e4 s. After that the room cycles between 18 and 23 C about every 50 to 65 min. Cost rises in steps (about 6.4 at the end; unit not verified). | Hysteresis thermostat. The cycles stop when the outdoor temperature is high. |
| E | Heater switch off | "The room follows the outdoor temperature, but the drop is slower, maybe approaching 4 C." | Room temperature between about 11 and 18.5 C, outdoor 4 to 20 C. Room peak lags the outdoor peak by about 3 h. Cost stays 0. | The first half is right. The room does not reach 4 C because the thermal mass (mostly the walls) damps the swing to about half of the outdoor swing. |

## 3. Comparison and consequences for our model

| | Simulink example | Simscape example |
|---|---|---|
| Thermal mass | air only | air, roof, wall, window |
| Air-only time constant | about 46 min | much slower overall |
| Convection | lumped into Req | constant coefficients per surface |
| Cooling | none | none |

- Our building model needs thermal mass of walls and roof. Night purge works by cooling that mass at night.
- Convection coefficients are constant here, so fan airflow does not enter through them. The fan must be added as a separate heat flow (air exchange). This is a design idea to test in Part 2.
- Both reference thermostats switch the heater about 45 to 55 times per day when it is cold (hand-counted estimate from the plot). Our requirement R03 sets a much stricter limit.

## 4. Verification status

- Verified: hand calculations above, units of the convection block, model names.
- Not verified: units marked as assumed, time constants, the cost unit in the Simscape example, readings taken from plots.

## 5. What I learned

(Write 4 to 6 sentences in your own words: what each model contains, why the Simulink example cannot show night purge, what the heater-off test showed, and one thing you predicted wrongly.)

*(TODO: Screenshot diagram blok model referensi akan ditambahkan)*

