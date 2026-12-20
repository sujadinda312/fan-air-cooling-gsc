# Intelligent Fan Air Cooling System

> MATLAB and Simulink Global Student Challenge 2026 project.
> Project description: [Intelligent Fan Air Cooling System (MathWorks Challenge Project Hub)](https://github.com/mathworks/MATLAB-Simulink-Challenge-Project-Hub/tree/main/projects/Intelligent%20Fan%20Air%20Cooling%20System)

## Team

| Name | Student ID | Role |
|------|------------|------|
| [Name 1] | [ID] | [Role] |
| [Name 2] | [ID] | [Role] |

## Project Summary

[Two to four sentences in English: the problem, the goal, and the main result.]

## Solution Approach

1. **Requirements**: written in [`docs/requirements.md`](docs/requirements.md) with measurable acceptance criteria.
2. **Building thermal model**: Simscape model of heat conduction, convection, and thermal capacitance of walls and room.
3. **Fan controller**: [PID / fuzzy / MPC / other] designed and tuned in Simulink.
4. **Testing**: scripts in `tests/` check the model against the acceptance criteria.
5. **Review and revision**: failures are inspected, the model or requirement is corrected, and tests are rerun.

## How MATLAB and Simulink Were Used

- **MATLAB**: analysis scripts, parameter setup, plotting, and tests.
- **Simulink**: system-level model and controller.
- **Simscape**: building thermal network.
- **Optional toolboxes used** (delete what is not used): Control System Toolbox, Model Predictive Control Toolbox, Optimization Toolbox, Statistics and Machine Learning Toolbox, Deep Learning Toolbox.

## How Generative AI Was Used

Details of every interaction are in [`docs/genai-log/genai-log.md`](docs/genai-log/genai-log.md).

- Tools used: [list]
- What AI helped with: [for example repository structure, script drafts, debugging]
- How results were verified: [for example run in clean MATLAB session, compared with acceptance criteria]
- What was decided and checked by the team: [list]

## Requirements

- MATLAB and Simulink R2026b
- Simscape
- [Other toolboxes actually used]

## How to Run

```matlab
% 1. Open the repository folder in MATLAB
% 2. Add folders to the path
addpath(genpath(pwd));
% 3. Run the main script
% run('scripts/main.m')
```

## Repository Structure

```
.
├── models/
│   ├── simulink/        Simulink models (.slx)
│   └── simscape/        Simscape thermal models
├── src/                 MATLAB functions
├── scripts/             Run and analysis scripts
├── data/                Input data (weather, parameters)
├── tests/               Tests and verification scripts
├── results/plots/       Generated figures
├── docs/
│   ├── requirements.md
│   └── genai-log/       GenAI usage log
├── LICENSE
└── README.md
```

## Results

[Add key plots and numbers, for example energy use compared with a baseline.]

## Project Video

[Link to YouTube video, 3 to 5 minutes, tagged #GlobalStudentChallenge2026]

## License

Released under the [MIT License](LICENSE).
