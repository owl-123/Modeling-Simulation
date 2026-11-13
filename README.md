# Kruger Predators

Modelling and Simulation (DESE71019) coursework, Leah & Judy.

Lions, spotted hyenas and zebra in Kruger National Park, driven by rainfall. The model is built
up one stage at a time, and Leah and Judy take the steps in turns.

## Summary

| Step | Who | What | Notebook | Report section |
|---|---|---|---|---|
| 1 | Leah | Context, scope, systems diagram, assumptions | none | §1, §2 |
| 2 | Judy | Parameter table with sources | `00_parameters` | §2 |
| 3 | Leah | Stage 0a: zebra on their own (logistic growth) | `01_zebra_lion` | §3 |
| 4 | Judy | Our own RK4 solver, tested *(parallel)* | `90_numerics` | §4 |
| 5 | Leah | Stage 0b: add lions, fixed points, stability | `01_zebra_lion` | §3 |
| 6 | Judy | Euler vs RK4 vs RKF45: accuracy and cost | `90_numerics` | §4 |
| 7 | Leah | Non-dimensionalise, Hopf bifurcation, Manipulate | `01_zebra_lion` | §3 |
| 8 | Judy | Stage 1: add hyenas and simulate | `02_add_hyenas` | §5 |
| 9 | Leah | Stage 1: hyena invasion, transcritical bifurcation | `02_add_hyenas` | §5 |
| 10 | Judy | Stage 2: seasonal rainfall, wet-year result | `03_seasonal_rain` | §6 |
| 11 | Leah | Stage 2: period doubling, chaos, animation | `03_seasonal_rain` | §6 |
| 12 | Judy | How long a chaotic run stays trustworthy *(parallel)* | `90_numerics` | §4 |
| 13 | Leah | Stage 3: random droughts, ensembles, sensitivity | `04_droughts_interventions` | §7 |
| 14 | Judy | Stage 3: test the interventions (culling) | `04_droughts_interventions` | §7 |
| – | Both | Decide whether to do Stage 4 (two zones, water holes) | `05_two_zones` (Judy) | – |
| 15 | Leah | Discussion, conclusion, abstract | none | §8 |
| 16 | Judy | Tidy figures and notebooks, check references | all | References |
| 17 | Leah | Assemble the full draft | none | all |
| 18 | Judy | Fresh-clone check, make the repo public | none | title page |
| 19 | Leah | Final edit and submit | none | all |

*Parallel* steps don't depend on the step before, so both can work at the same time.

## How we work

- **One person edits a notebook at a time.** Whoever has the step edits that notebook, pushes it,
  and hands over. Notebooks shared by two steps (`02`, `03`, `04`) pass between us this way.
- **A step is done when** the notebook is pushed, its figures are exported to `figures/`, and its
  report paragraphs are written in Overleaf.
- **Handover check:** before starting your next step, pull, run the other person's notebook from
  the top, and read their paragraphs.
- **Every session:** pull first; in Mathematica use *Cell > Delete All Output* before saving;
  commit and push when you finish.

## Step by step

### Setting up the problem

**Step 1 · Leah: Context, scope and systems diagram**
Draw a systems diagram of rain, grass, zebra, lions and hyenas, and list the model's assumptions.
Write §1 Introduction (~350 words) and the assumptions part of §2.

**Step 2 · Judy: Parameter table with sources**
Create `00_parameters`: one table with each symbol, its meaning, units, value, range and source.
Write the §2 parameter table.

### Stage 0: zebra and lions

**Step 3 · Leah: Zebra on their own**
Start `01_zebra_lion` with logistic growth, compare the exact and numerical solutions, and find
the characteristic time 1/r. Write the opening of §3, ending with why this model isn't enough.

**Step 4 · Judy: Our own RK4 solver** *(parallel)*
Start `90_numerics`: write RK4 and test it against the exact logistic solution and on plain
Lotka-Volterra. Write the §4 methods paragraph.

**Step 5 · Leah: Add lions**
In `01_zebra_lion`, add lions with a type II hunting rate. Plot time series, a phase portrait and
nullclines, find the coexistence point Z*, and test its stability. Write that part of §3.

**Step 6 · Judy: Accuracy and cost**
In `90_numerics`, compare Euler, RK4 and RKF45: drift of the conserved quantity V, a log-log
error plot, and runtime. Write the §4 accuracy and cost paragraphs.

**Step 7 · Leah: Non-dimensionalise and find the Hopf bifurcation**
In `01_zebra_lion`, rescale to get the groups α, β and δ, raise K until the system cycles, and add
a Manipulate slider. Move the shared equations into `model/KrugerModel.wl`. Finish §3.

### Stage 1: hyenas

**Step 8 · Judy: Add hyenas and simulate**
Create `02_add_hyenas`: hyenas share the prey, lose kills to lions and are killed by lions. Plot
wet and dry cases. Write the opening of §5. Hand the notebook to Leah.

**Step 9 · Leah: Hyena invasion and the transcritical bifurcation**
In `02_add_hyenas`, derive when hyenas can invade, find the K at which they're squeezed out, and
check for chaos. Finish §5.

### Stage 2: seasonal rain

**Step 10 · Judy: Add seasonal rainfall**
Create `03_seasonal_rain`: rainfall drives both grass and lion hunting success. Sweep γ to explain
the Kruger wet-year result. Write the opening of §6. Hand the notebook to Leah.

**Step 11 · Leah: Period doubling, chaos and animation**
In `03_seasonal_rain`, make a bifurcation diagram against rainfall amplitude A, a Poincaré
section and an animation. Finish §6.

**Step 12 · Judy: How long a chaotic run stays trustworthy** *(parallel)*
In `90_numerics`, measure how fast two nearly identical runs separate, cover floating point and
the extinction rule, and estimate the cost of 500 runs. Finish §4.

### Stage 3: droughts and interventions

**Step 13 · Leah: Random droughts and ensembles**
Create `04_droughts_interventions`: random yearly rainfall, 500 runs of 50 years, parameters
varied ±10% and starting numbers varied. Write the first half of §7. Hand the notebook to Judy.

**Step 14 · Judy: Test the interventions**
In `04_droughts_interventions`, compare doing nothing, culling lions, and culling at different
points in the rain cycle, with and without a lion death rate that rises with lion numbers. End
with a recommendation backed by numbers. Finish §7.

**Both: decide on Stage 4.** Only go ahead if Steps 1–14 are finished. If yes, Judy builds
`05_two_zones`.

### Finishing

**Step 15 · Leah:** write §8 (discussion, limitations, recommendation) and the abstract.

**Step 16 · Judy:** make all figures consistent, make each notebook run cleanly from the top, and
check the references.

**Step 17 · Leah:** assemble the full draft; Judy reads it through.

**Step 18 · Judy:** clone the repo into a new folder, run every notebook, make the repo public,
and put the link on the title page.

**Step 19 · Leah:** final edit and submit.
