# Kruger Predators: lions, hyenas and zebra under variable rainfall

Modelling and Simulation (DESE71019) coursework, Imperial College London, 2026-27.
Leah Broer & Judy.

Theme: "Circle of Life in the Animal Kingdom" (Danby, *Computer Modeling*, Ch. 6).

## Question
How do lions (L), spotted hyenas (H) and their main grazing prey (Z, "zebra", standing
for the grazers lions hunt) respond to wet and dry years in Kruger National Park, and
would interventions such as culling lions actually help the prey?

## Model stages
| Stage | Content | Notebook | Owner |
|---|---|---|---|
| 0 | Zebra + lions (logistic prey, type II predation), non-dimensionalisation, Hopf bifurcation | `01_zebra_lion` | Leah |
| 1 | Add hyenas (competition, kleptoparasitism, intraguild predation), transcritical bifurcation | `02_add_hyenas` | Leah (analysis), Judy (sims) |
| 2 | Seasonal rainfall forcing, bifurcation diagram in A, Poincare sections | `03_seasonal_rain` | Leah |
| 3 | Random droughts, ensembles, interventions | `04_droughts_interventions` | Judy |
| 4 | (optional) Two zones, water holes | `05_two_zones` | Judy |
| - | Solvers: RK4, RKF45, accuracy, cost, chaos horizon | `90_numerics` | Judy |
| - | Parameter table with sources | `00_parameters` | Both |

## Repo layout
```
model/       shared Wolfram code (plain text .wl, loaded with Get)
  KrugerModel.wl   equations and parameters
  Solvers.wl       our own RK4 / RKF45
notebooks/   one Mathematica notebook per stage (one owner each)
figures/     every figure, exported from the notebooks
data/        rainfall records and other inputs
report/      report source / PDF
```

## How to run
Open any notebook in `notebooks/` and evaluate it. Each notebook starts with:
```wolfram
SetDirectory[ParentDirectory[NotebookDirectory[]]];
Get["model/KrugerModel.wl"];
Get["model/Solvers.wl"];
```

See `COLLABORATING.md` for how we work together on this repo.
