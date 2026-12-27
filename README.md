# Intelligent Fan Air Cooling System

> MATLAB and Simulink Global Student Challenge 2026 project.
> Project description: [Intelligent Fan Air Cooling System (MathWorks Challenge Project Hub #161)](https://github.com/mathworks/MATLAB-Simulink-Challenge-Project-Hub/tree/main/projects/Intelligent%20Fan%20Air%20Cooling%20System)

## Team

| Name | Student ID | Role |
|------|------------|------|
| Agat ([Full Name TBD]) | [Student ID] | [Role TBD] |
| Afifah ([Full Name TBD]) | [Student ID] | [Role TBD] |
| Suja ([Full Name TBD]) | [Student ID] | [Role TBD] |

## Project Summary

This project models and controls a fan-based air cooling system for a building (including night-purge ventilation) to improve indoor thermal comfort with lower energy use than compressor-based air conditioning. The team starts from measurable requirements and reference MathWorks house thermal models, builds a baseline building thermal model, and will develop and compare fan control strategies (hysteresis, PID, and MPC) on identical weather scenarios.

- **Current status:** Phase 0 (Setup) — requirements draft (`v0.2`), reference model notes, one-zone building thermal model (`v1`), fan-off baseline, and initial automated tests are in place.
- **Final result:** *[TBD — will be updated after controller comparison and calibration experiments are complete.]*

## Solution Approach

1. **Requirements**: written in [`docs/requirements.md`](docs/requirements.md) with measurable acceptance criteria (currently Draft v0.2; items marked `[TBC]` pending confirmation).
2. **Reference models**: MathWorks Simulink (`sldemo_househeat`) and Simscape (`HouseHeatingSystem`) examples run and documented in [`docs/reference_models.md`](docs/reference_models.md).
3. **Building thermal model**: initial one-zone RC thermal model implemented in MATLAB (`src/`) and Simulink (`models/simulink/building_v1.slx`); baseline documented in [`docs/building_model_v1.md`](docs/building_model_v1.md). Expansion to a Simscape thermal network is planned in the next phase.
4. **Fan controller**: *[TBD — hysteresis, PID, and MPC controllers will be designed and compared in Simulink.]*
5. **Testing**: function-based MATLAB unit tests in `tests/` verify energy balance, steady-state settling, and Simulink-to-ODE equivalence.
6. **Review and revision**: failures are inspected, the model or requirement is corrected (with change-log tracking), and tests are rerun.

## How MATLAB and Simulink Were Used

- **MATLAB**: parameter setup, ODE reference model, comfort metric calculations, baseline runner, plotting, and `matlab.unittest` verification scripts.
- **Simulink**: system-level one-zone building model (`models/simulink/building_v1.slx`), built programmatically via `scripts/build_building_v1_model.m`, and upcoming controller models.
- **Simscape**: used for reference model study (`HouseHeatingSystem`) and planned multi-element building thermal network.
- **Additional toolboxes** (*[TBD — confirm and remove unused entries before final submission]*): Control System Toolbox, Model Predictive Control Toolbox, Optimization Toolbox, Statistics and Machine Learning Toolbox, Deep Learning Toolbox.

## How Generative AI Was Used

Details of every interaction are recorded in [`docs/genai-log/genai-log.md`](docs/genai-log/genai-log.md) following the rules in [`docs/genai-log/README.md`](docs/genai-log/README.md).

- **Tools used**: Claude, DeepSeek V4.1 Flash (OpenCode agent), Gemini *(keep updated with all tools actually used)*.
- **What AI helped with**: toolbox and license checks, repository structure and README drafts, requirements drafting, guidance on running reference models, initial `building_v1` code/test drafts, migration/troubleshooting, and documentation formatting.
- **How results were verified**: scripts and models were run in MATLAB R2026a, key equations and reference parameters were hand-checked, `building_v1` was verified with `runtests('tests')`, and repository changes were checked with `git status`/`git diff`.
- **What was decided and checked by the team**: requirement scope and comfort model choice (marked `[TBC]` pending team sign-off), replacement of inaccurate AI-suggested model names, correction of wrong physical predictions, and final review of all committed files.

## Requirements

- MATLAB and Simulink **R2026a** (per [`docs/requirements.md`](docs/requirements.md))
- Simscape (for `HouseHeatingSystem` reference model and planned building thermal network)
- *[Other toolboxes actually used — TBD before final submission]*

## How to Run

```matlab
% 1. Open MATLAB in the repository root folder
% 2. Add project folders to the MATLAB path
addpath(genpath(pwd));

% 3. Run the 7-day fan-off baseline simulation and save baseline plot
result = run_baseline();          % saves results/plots/baseline_fan_off.png

% 4. Rebuild the Simulink building v1 model (optional; saves models/simulink/building_v1.slx)
build_building_v1_model(true, 7);

% 5. Run all unit tests
runtests('tests');

% 6. Full end-to-end entry point (planned for R12)
% run('scripts/main.m');          % [TBD]
```

## Repository Structure

```text
.
├── data/                         Input data (weather, parameters — [TBD])
├── docs/
│   ├── genai-log/
│   │   ├── README.md             Logging rules for GenAI usage
│   │   └── genai-log.md          Chronological GenAI usage log
│   ├── reference/
│   │   └── img/                  Screenshots and plots from reference models
│   ├── building_model_v1.md      Building model v1 baseline metrics
│   ├── reference_models.md       Notes & parameters from MathWorks examples (#6)
│   └── requirements.md           Measurable requirements & change log (Draft v0.2)
├── models/
│   ├── simscape/                 Simscape thermal models (planned)
│   └── simulink/
│       └── building_v1.slx       One-zone building thermal model (v1)
├── results/
│   └── plots/
│       └── baseline_fan_off.png  Generated 7-day fan-off baseline plot
├── scripts/
│   ├── build_building_v1_model.m Programmatic builder for building_v1.slx
│   └── run_baseline.m            Runs fan-off baseline and saves plot
├── src/
│   ├── building_v1_ode.m         Two-state ODE (zone air & envelope)
│   ├── comfort_limits.m          ASHRAE 55 adaptive comfort band helper
│   ├── comfort_metrics.m         Comfort % and degree-hours calculation
│   ├── outdoor_temperature.m     Synthetic outdoor temperature profile
│   └── params_building_v1.m      Building model v1 parameters
├── tests/
│   ├── test_energy_balance.m     Steady-state settling & energy conservation tests
│   └── test_model_matches_ode.m  Simulink building_v1 vs. ode45 equivalence test
├── .gitignore
├── LICENSE
└── README.md
```

## Results

### Building Model v1 — Baseline (Fan Off, 7 Days)

Source: [`docs/building_model_v1.md`](docs/building_model_v1.md) (generated by `scripts/run_baseline.m`).

| Metric | Value |
|--------|-------|
| Air temperature range (`Ta`) | 29.95 – 30.52 °C |
| Average air temperature | 30.25 °C |
| Comfort time | 0.0% |
| Degree-hours above band | 97.5 K·h |

![Baseline simulation plot: fan off, 7 days](results/plots/baseline_fan_off.png)

### Controller Comparison & Final Results

*[TBD — comparison table and plots for hysteresis, PID, and MPC controllers (including comfort time, fan energy, switching count, and comparison against AC energy) will be added here once implemented.]*

## Project Video

*[TBD — Link to YouTube video, 3 to 5 minutes, tagged `#GlobalStudentChallenge2026`.]*

## License

Released under the [MIT License](LICENSE).
