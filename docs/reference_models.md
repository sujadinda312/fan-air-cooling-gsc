# Reference Models (#6)

## 1. Simulink: `sldemo_househeat` (Thermal Model of a House)

![Thermal Model of a House](reference/img/sldemo_diagram.png)
![Baseline Plot sldemo_househeat](reference/img/sldemo_baseline_plot.png)

| Quantity | Value | Unit |
|---|---|---|
| Simulation duration | 172,800 (48 h) | s |
| Set Point | 70 | °F |
| Indoor temperature | 65 – 75 | °F |
| Outdoor temperature | 35 – 65 (24 h period) | °F |
| Final HeatCost | ~30 | $ |

### Key Takeaways for Fan Project
1. Uses hysteresis control for heating; our project inverts this logic (removing heat with a fan). The sawtooth pattern is what we expect in the baseline.
2. **R01 (comfort time %):** fraction of time indoor temperature stays inside the comfort band.
3. **R03 (on/off cycles per day):** measurable by counting sawtooth peaks per day.

### Parameters (`sldemo_househeat`)
| Group | Variable | Value | Unit | Notes |
|---|---|---|---|---|
| Geometry | `lenHouse`, `widHouse`, `htHouse` | 30, 10, 4 | m | length, width, wall height |
| Geometry | `pitRoof` | 0.698 | rad (~40°) | roof pitch |
| Geometry | `numWindows`, `widWindows`, `htWindows` | 6, 1, 1 | -, m, m | windows |
| Geometry | `wallArea`, `windowArea` | 960.9, 6 | m² | wall and window area |
| Material | `LWall`, `LWindow` | 0.2, 0.01 | m | thickness |
| Material | `kWall`, `kWindow` | 0.038, 0.78 | W/(m·K) | thermal conductivity |
| Thermal | `RWall`, `RWindow`, `Req` | 0.00548, 0.00214, 0.001537 | K/W | thermal resistances |
| Air | `M`, `c`, `densAir` | 1778.4 kg, 1005.4, 1.225 | kg, J/(kg·K), kg/m³ | indoor air mass & properties |
| Heater | `Mdot`, `THeater` | 1, 50 | kg/s, °C | flow rate & heater air temp |
| Other | `TinIC`, `cost` | 20, 2.5e-8 | °C, $/J | initial temp & electricity cost |

### Experiment: `Avg Outdoor Temp = 80 °F`
![80F Experiment Plot](reference/img/sldemo_80F_plot.png)
- `HeatCost` stays flat at **0** (heater never turns on in 48 h).
- Outdoor temp oscillates between 65–95 °F (same ±15 °F amplitude, shifted up from 50 to 80 °F).
- Indoor temp tracks outdoor temp up to ~95 °F because the model has no cooling.
- Hand-checked values matched MATLAB: `RWall = 0.0055`, `RWindow = 0.0021`, `Req = 0.0015`, `cost = 2.5000e-08`.

---

## 2. Simscape: `HouseHeatingSystem`

![Simscape House Heating System](reference/img/simscape_diagram.png)
![House Thermal Network](reference/img/simscape_thermal_network.png)

### Observations
- Outdoor temp oscillates between ~4 and 20 °C (24 h period).
- Initial indoor temp is 20 °C; heater stays off until ~4.2×10⁴ s (~11.7 h) when room temp hits 18 °C, then cycles between 18 and 23 °C.
- **Night purge insight:** At peak outdoor heat (~10.8×10⁴ s, 20 °C), indoor temp stays around ~18 °C because thermal mass stores cooler night air.
- Compared to the Simulink air-only model (~46 min time constant), the Simscape model reacts much more slowly due to roof, wall, and window thermal masses.

### Thermal Network Structure (3 parallel paths: Roof, Wall, Window)
1. **Convection** (`Air-Roof`, `Air-Wall`, `Air-Window`)
2. **Conduction** (`Half ...-Air`)
3. **Thermal Mass** (`Roof`, `Wall`, `Window`)
4. **Conduction** (`Half ...-Atm`)
5. **Convection** (`Atm-...`)

### Parameters (`HouseHeatingSystem`)
| Group | Variable | Value | Unit | Notes |
|---|---|---|---|---|
| Geometry | `lenHouse`, `widHouse`, `htHouse` | 30, 10, 4 | m | house dimensions |
| Geometry | `htWindows`, `widWindows`, `numWindows` | 1, 1, 6 | m, m, - | windows |
| Geometry | `pitRoof` | 0.0707 | rad (~4°) | roof pitch |
| Area | `wallArea`, `roofArea`, `windowArea` | 320, 601.08, 6 | m² | surface areas |
| Thickness | `LWall`, `LRoof`, `LWindow` | 0.2, 0.2, 0.01 | m | layer thicknesses |
| Conductivity | `kWall`, `kRoof`, `kWindow` | 0.038, 0.038, 0.78 | W/(m·K) | thermal conductivity |
| Convection (in) | `h_A_R`, `h_A_W`, `h_A_Wnd` | 12, 24, 25 | W/(m²·K) | air to inner surface |
| Convection (out) | `h_R_Atm`, `h_W_Atm`, `h_Wnd_Atm` | 38, 34, 32 | W/(m²·K) | outer surface to outdoor |
| Air | `M_air`, `c_air`, `densAir` | 1496.04, 1005.4, 1.225 | kg, J/(kg·K), kg/m³ | indoor air |
| Wall | `wallVolume`, `wallDensity`, `wallMass`, `c_wall` | 64 m³, 1920 kg/m³, 122,880 kg, 835 J/(kg·K) | - | wall thermal mass |
| Roof | `roofVolume`, `roofDensity`, `roofMass`, `c_roof` | 120.22 m³, 32 kg/m³, 3,846.94 kg, 835 J/(kg·K) | - | roof thermal mass |
| Window | `windowVolume`, `windowDensity`, `windowMass`, `c_window` | 0.06 m³, 2700 kg/m³, 162 kg, 840 J/(kg·K) | - | glass thermal mass |
| Heater | `HeaterAirFlow`, `THeater`, `min_temp`, `max_temp` | 1, 50, 18, 23 | kg/s, °C, °C, °C | flow, temp, hysteresis band |
| Other | `TinIC`, `cost` | 20, 2.5e-8 | °C, $/J | initial temp & cost |
```[cite: 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18]

Kalau kamu mau, kamu bisa:
1. Tempel teks di atas ke `docs/reference_models.md`
2. Masukkan 5 gambar utama itu ke `docs/reference/img/` dengan nama sesuai link di atas
3. Lalu push update kecil:
   ```powershell
   git add docs/reference_models.md docs/reference/img
   git commit -m "Add reference model notes and screenshots (#6)"
   git push
