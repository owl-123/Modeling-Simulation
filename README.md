# Kruger Predators

Modelling and Simulation (DESE71019) coursework.

## The story

On the African savanna, lions and spotted hyenas hunt the same prey, such as zebra and wildebeest.
They also steal each other's kills, and lions kill hyenas: in one Namibian study, lions caused 71%
of hyena deaths.

Rainfall drives the whole system. A long-term study in Kruger National Park (1968–1992) found that
zebra and wildebeest did *worse* in wet years, partly because lions caught them more easily then.
Our model aims to explain that surprising result.

Kruger has tried two interventions that went wrong, and our model tests them:

- **Culling lions to protect zebra.** The lions replaced themselves, and the prey kept declining
  until the next dry cycle.
- **Building water holes.** The zebra moved into previously dry areas, and the lions followed them,
  so the water helped the hunters too.

"Zebra" in the model stands for the main grazers lions hunt (zebra and wildebeest grouped together).

## How the model builds up

Each stage adds one new feature, and opens by saying what the stage before it couldn't explain.

| Stage | What's added | What we look for |
|---|---|---|
| 0 | Zebra and lions | Balance points, whether they're stable, timescales (zebra breed faster than lions), and when the system starts cycling |
| 1 | Hyenas | Two hunters sharing one prey. Can both survive, or does one push the other out? Three animals is the minimum for chaos |
| 2 | Wet and dry seasons | Rain changes the grass and how easily zebra are caught. Explains the wet-year result, and where chaos appears |
| 3 | Random droughts | The catastrophe: does a long drought crash zebra numbers and wipe out a hunter, and can it come back? Compare with the 2015/16 Kruger drought |
| 4 | Interventions | Hundreds of runs with random rainfall, comparing doing nothing, culling lions, and adding water holes (many or few) |
| 5 *(optional)* | Two zones | Near water and far from water, with animals moving between them (the brief's "pride lands vs shadow lands") |

## What's in each file

| File | What it contains |
|---|---|
| `notebooks/00_parameters.nb` | Every parameter: symbol, meaning, units, value, range and source |
| `notebooks/01_zebra_lions.nb` | Stage 0: zebra alone first, then add lions. Time series, phase portrait, balance points and their stability, non-dimensionalisation, the bifurcation where cycles start, an interactive slider |
| `notebooks/02_hyenas.nb` | Stage 1: add hyenas. Simulations, when hyenas can survive alongside lions, the bifurcation where they're pushed out, a check for chaos |
| `notebooks/03_seasons.nb` | Stage 2: seasonal rain. The wet-year result, a bifurcation diagram against rainfall strength, a once-a-year snapshot plot (Poincaré section), an animation |
| `notebooks/04_droughts.nb` | Stage 3: random droughts. Hundreds of runs, how likely each animal is to die out, and how sensitive results are to parameters and starting numbers |
| `notebooks/05_interventions.nb` | Stage 4: doing nothing vs culling lions vs water holes, ending in a recommendation with numbers |
| `notebooks/06_two_zones.nb` | Stage 5 *(optional)*: near-water and far-from-water zones |
| `notebooks/90_numerics.nb` | Our own solvers tested: accuracy, step size, speed, and how long a chaotic run stays trustworthy |
| `model/KrugerModel.wl` | The shared equations and parameter values, loaded by every notebook |
| `model/Solvers.wl` | Our own RK4 and RKF45 solvers |
| `figures/` | Every figure used in the report, exported from the notebooks |
| `data/` | Real inputs, such as Kruger rainfall records |

## Mark scheme coverage

| Criterion | Where it's covered |
|---|---|
| Scope and context of the system | The story (report introduction) |
| Variables, parameters and assumptions | `00_parameters`, systems diagram |
| Start small and increase complexity | Stages 0 → 5, each opening with the last stage's limitation |
| Numerical implementation | `model/`, every notebook |
| Characteristic times, non-dimensionalisation | `01_zebra_lions` |
| Fixed points, phase space, chaos | `01`, `02`, `03` |
| Bifurcations and the parameters that drive them | Cycles starting (`01`), hyenas pushed out (`02`), route to chaos (`03`) |
| Sensitivity to parameters and starting numbers, using many runs | `04_droughts`, `90_numerics` |
| Stability, accuracy and cost of the algorithms | `90_numerics` |
| Explaining what the results mean | A sentence of interpretation under every figure |
| Justifying interventions with predictions | `05_interventions` |
| Systems diagram, time series, phase portraits, bifurcation diagrams | `figures/` |
| Animation or interactive plots | Slider (`01`), animation (`03`) |
| Clear notebook structure, linked from the report | This repo |
| Proper referencing | `00_parameters` and the report's references |

## Things to watch

- Hyena parameters are harder to find than lion ones, so use ranges and let the many runs carry the
  uncertainty.
- Lions eat many prey species, so say clearly that "zebra" stands for all the grazers they hunt.

## Working on the repo

Pull before you start. In Mathematica, use *Cell > Delete All Output* before saving. Commit and
push when you finish. Only one person edits a notebook at a time.
