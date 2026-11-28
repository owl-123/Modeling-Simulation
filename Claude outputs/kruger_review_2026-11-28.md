# Kruger Predators: review of the report and code (28 Nov 2026)

I re-ran the model maths from `model/KrugerModel.wl` and `model/Solvers.wl` and read every notebook cell by cell. I didn't change anything in the repo. Line numbers refer to the `.tex` file Judy sent.

---

## 1. Marking against the brief

The brief gives criteria but no weightings, so these are my ratings per criterion, not an official mark.

| # | Criterion | Rating | Main reason |
|---|---|---|---|
| 1 | Scope in its own context | Strong | Field notes, the wet-year puzzle and both interventions are all there. Fix the zebra/wildebeest wording (C3). |
| 2 | Variables, parameters, assumptions | Good | Tables and assumption lists are clear. 140 kg wording, the unsourced ranges and the hyena-share assumption still need fixing (C3–C6). |
| 3 | Smallest model first, then build up | Strong | Every section opens with the previous section's limitation. |
| 4 | Numerical implementation | Strong | Your own RK4/RKF45 in one shared file, used everywhere. |
| 5 | Characteristic units, non-dimensionalisation | Strong | Three groups, the timescales, and the timescale argument for the 20-year rain cycle are all good. |
| 6 | Fixed points, phase space, chaos | Strong | Table, phase portrait, 3D phase space and a real chaos test. The Kruger-values Poincaré plot is missing from the report (C11). |
| 7 | Bifurcations and what drives them | Strong | Transcritical, Hopf, ρ_c and the period-doubling route are all there. |
| 8 | Sensitivity and ensembles | Good, but there's a flaw | Ensembles and the all-parameter Monte Carlo are good, but every run starts off the rain cycle, so the 50-/100-year numbers are mostly drift (A1). |
| 9 | Algorithm stability, accuracy, cost | Very strong | Order plot, the k5 fix, cost, RK4 blow-up, Newton, chaos trust horizon. Few groups will do this much. |
| 10 | Explaining results | Strong | Kruger-language interpretation throughout. |
| 11 | Justifying interventions | Good, but there's a flaw | Fair comparison with the same droughts. The 400-year cull claim is wrong as written, and the 18% cull share is probably wrong (A2, A3). |
| 12 | Diagrams, time series, phase, bifurcation | Strong | All present. |
| 13 | Animation / interactive | Good | Sliders in 01 and 03, plus a GIF. The report mentions them. |
| 14 | Notebook code clear and linked | Needs work | The repo URL is a placeholder, the README is out of date, captions for Figs 3–6 don't name their notebook, and 05 doesn't run top to bottom (B). |
| 15 | Referencing | Needs work | The report uses numeric `unsrt` but the notebooks use Harvard, so it isn't one style. Some web sources are weak (C14). |

Every number I could recompute matches the report: β = 5.93, σ = 7.59, δ = 1.09, eigenvalues −0.030 ± 0.054i, K_H = 82,723, L₃* = 98.4, H₃* = 94.6, the three-species eigenvalues for ρ = 0 and ρ = 0.25, ρ_c = 0.199, and a_H, s, q, e_H.

The report runs to about 4,900 words against the anchor of about 3,000. There is no limit, but if you need cuts, take them from "First signs of chaos" and Section 7.1's cost paragraph before anything else.

---

## 2. Priority A: substantive (do these first)

### A1. The ensembles and policies start off the rain cycle, so the 50-/100-year results are mostly drift

`04_drought.nb` and `05_manage.nb` start every run at the **no-rain** Stage 1 balance `{Zstar, Lstar3, Hstar3}`. But Section 4 itself says that with rain, lions settle about 20% lower and hyenas about 29% higher. The slowest mode takes about 117 years, so over a 100-year run the populations are still drifting toward the rain-settled state. I re-ran `managedModel` with no droughts and no management:

| Year | Zebra | Lions | Hyenas (fraction of Stage 1 balance) |
|---|---|---|---|
| 50 | 1.05 | 1.02 | 1.09 |
| 100 | 1.10 | 0.81 | 1.12 |
| 200 | 1.12 | 0.76 | 1.20 |
| 400+ | 1.13 | 0.74 | 1.25 |

Once settled, the rain cycle alone moves lions between 0.73 and 0.86. So "Do nothing: lions 99%", "lions never fell below 70%", and "the rain cycle, not the droughts, sets the lows" (Fig. 16 caption) describe the drift, not the droughts.

**Fix (recommended, about an hour of re-running):** start Stage 3 and 4 runs from a rain-settled state. 600 years is 30 whole rain cycles, so the rain phase at t = 0 is unchanged.

In `model/KrugerModel.wl`, at the end of the `Stage 3: random droughts` section, after `droughtYears[...]`, paste:

```mathematica
(* Rain-settled start: the rain model run for 600 years (30 whole rain cycles) from the Stage 1 balance.
   Drought and management runs start here, on the rain cycle, rather than at the no-rain balance. *)
rainStart := rainStart = runRK4[forSolver[rainModel[K, epsK, epsA, rainPeriod, rho]],
    {Zstar, Lstar3, Hstar3}, 0.1, 600][[-1, 2]];
```

Then replace the starting state in these places (everything else stays the same):

- `04_drought.nb`, the `runDrought[...]` cell: replace `{Zstar, Lstar3, Hstar3}, 0.1, years]` with `rainStart, 0.1, years]`.
- `04_drought.nb`, the check cell under "Check: with no droughts…": replace `{Zstar, Lstar3, Hstar3}, 0.1, 100]` with `rainStart, 0.1, 100]`.
- `04_drought.nb`, `runStart[...]`: replace `start*scale` with `start*rainStart`.
- `05_manage.nb`, `runM[...]` and `runNoDrought[...]`: replace `scale, 0.1, years]` with `rainStart, 0.1, years]`.
- `05_manage.nb`, the check cell: replace both `scale, 0.1, 100]` with `rainStart, 0.1, 100]`.

Keep dividing by `scale`, so results stay "fraction of the Stage 1 balance". Then re-run 04 and 05 and update every number in Sections 5 and 6 and in Table 6.

Add this to the start of Section 5.1 in the report (after line 489, before "Each drought knocks…"):

```latex
Every run starts after 600 years of rain alone, so the populations are already following the rain cycle; otherwise the first century would show the slow drift towards the rain-settled state of Section~\ref{sec:seasons} rather than the droughts.
```

**If you run out of time**, keep the code as it is and add this limitation to Section 8 instead (it's honest, but weaker):

```latex
\textbf{Runs start at the no-rain balance:} drought and policy runs begin at the balance of Section~\ref{sec:hyenas}, but with rain the lions settle about 20\% lower over about a century. Our 50- and 100-year figures therefore mix the droughts with this slow drift; comparisons between policies are fair because every policy shares the same start and weather.
```

### A2. "After a 20% cull, lions are still at 77% of balance 400 years later" is misleading (line 566)

`05_manage.nb` follows the cull for 400 years but never compares it with *no cull*. When I re-run it, the 20% cull gives lions at **0.71** at year 400 (not 77; the report number looks stale) while doing nothing gives **0.74**. So by year 400 the lions have essentially recovered. The real effect is large but finite:

| Year | Lions, no cull | Lions, 20% cull for 10 yr |
|---|---|---|
| 50 | 1.02 | 0.43 |
| 100 | 0.81 | 0.48 |
| 200 | 0.76 | 0.63 |
| 300 | 0.74 | 0.69 |
| 400 | 0.74 | 0.71 |

In `05_manage.nb`, replace the cell under "Do the lions ever come back?" with:

```mathematica
longRun = runNoDrought[Association[none, "cull" -> 0.2, "cullEnd" -> 10], 400];
noCull = runNoDrought[none, 400];
Dataset[AssociationMap[
  Round[{longRun[[Round[#/0.1] + 1, 2, 2]], noCull[[Round[#/0.1] + 1, 2, 2]]}/Lstar3, 0.01] &,
  {50, 100, 200, 300, 400}]]
```

Change the Text cell above it to: `Do the lions ever come back? We follow a 20% cull for 400 years and compare it with doing nothing, under the same rain,`

In the report, line 566, replace `and it barely reverses: after a 20\% cull, lions are still at 77\% of balance 400 years later.` with (re-check the numbers after A1):

```latex
and it reverses only slowly: after a 20\% cull, lions are at 43\% of balance after 50 years against 102\% with no cull, still 13 points behind after 200 years, and back to the no-cull level only after about 400 years.
```

Line 579 ("a long one swaps lions for hyenas for centuries") and line 638 ("for centuries") are then fine to keep.

### A3. The one-off cull share of 18% is probably wrong (lines 49 and 539, and the policy code)

Smuts (1976) captured and marked 347 lions and **destroyed 62**, but the same abstract gives at least 708 lions in the Central District plus 67 at Crocodile Bridge. So 62 is about **8%** of the lions in the study areas, not 18% (62/347 divides by the number *marked*, not the population). Open the PDF (Koedoe 19:153–164, doi 10.4102/koedoe.v19i1.1189, open access) and check where the 62 were removed. If they came from one sub-area, use that area's count instead.

- Line 49: replace `In 1974--75 we removed 62 of 347 marked lions~\cite{smuts1976}` with `In 1974--75 we marked 347 lions and removed 62 of the roughly 775 in the study areas~\cite{smuts1976}`.
- Line 539: replace `A one-off cull removes 18\% of lions in one year, the share removed in the 1974--75 experiment (62 of 347 lions~\cite{smuts1976})` with `A one-off cull removes 8\% of lions in one year, the share removed in the 1974--75 experiment (62 of about 775 lions~\cite{smuts1976})`.
- `05_manage.nb`, `policies` cell: replace `"One-off cull (18%)" -> Association[none, "cull" -> -Log[1 - 0.18], "cullEnd" -> 1]` with `"One-off cull (8%)" -> Association[none, "cull" -> -Log[1 - 0.08], "cullEnd" -> 1]`. Update the matching label in `names`/`labelsP`, the Text cell above, and Table 6's row name.

### A4. The 2015/16 drought: the model gets lions right but not hyenas

Ferreira & Viljoen (2022) found that lions held their numbers during the drought **while spotted hyena numbers increased further**. Your model has hyenas "barely notice". That's a useful validation point and costs one sentence. Line 491: after `as with the 2015/16 lions.` add:

```latex
Kruger's hyenas, however, kept increasing through that drought~\cite{ferreira2022}, which our model does not reproduce: in the model, hyenas gain only when lions lose.
```

Also make sure the `ferreira2022` bib entry has both authors: Ferreira, S.M. and Viljoen, P. (2022) 'African large carnivore population changes in response to a drought', *African Journal of Wildlife Research*, 52(1).

---

## 3. Priority B: code runs, style, and the repo

### B1. `05_manage.nb` doesn't run top to bottom (bug)

The cell under "Let's test what happens if water points mainly help lions hunt" calls `outcome`, `nRuns` and `out` **before** they are defined (they're in the next cell). On *Evaluate Notebook* from a fresh kernel it errors, and its result would be erased anyway by `out = Association[]`. The `Do` loop already runs this policy, because it's in `policies`. Replace that whole cell with just:

```mathematica
policies["Water helps hunting most"] = Association[none, "wK" -> 0.05, "wA" -> 0.5];
```

Also in 05:
- Move the orphan Text cell "Now we vary the yearly cull from 0 to 30%…" so it sits directly above the `runNoDrought` / `cullScan` cell. Right now it's above the policy-figure Text cell.
- Rename the Section `Section cell: Figures for the report` to `Figures for the report`.

### B2. `03_rain.nb`: typo in a colour (bug)

In the `swingPlot` cell, `Directive[Gery, Dashed, Thick]` should be `Directive[Gray, Dashed, Thick]`. `Gery` is an undefined symbol, so that gridline isn't drawn properly. Check Fig. 10 after re-exporting.

### B3. First Text cell of every notebook

Only `04_drought.nb` says which report section it supports. Make each notebook's first Text cell start with:

- `00_parameters.nb`: `This notebook supports Sections 2 and 3 of the report (parameter Tables 2 and 4).`
- `01_zebra_lions.nb`: `This notebook supports Section 2 of the report.`
- `02_hyenas.nb`: `This notebook supports Section 3 of the report.`
- `03_rain.nb`: `This notebook supports Section 4 of the report.`
- `05_manage.nb`: `This notebook supports Section 6 of the report.`
- `90_numerics.nb`: `This notebook supports Section 7 of the report.`

### B4. Text-cell style (match the lecturer's "We…, / Let's…," voice)

These are small, but a marker reading the Text cells top to bottom will notice them.

| Notebook | Current Text cell | Replace with |
|---|---|---|
| 01 | `Loading our own RK4 and RKF45 solvers from model/Solvers.wl:` | `We load the shared parameters and equations, and our own RK4 and RKF45 solvers,` |
| 01 | `Ploting both populations…` | `Let's plot both populations relative to their balance values, so they fit on the same axes (1 = at balance),` |
| 02 | Section "Parameters and solvers" has no Text cell before its Input | add: `We load the shared parameters and our own solvers, and print the calibrated balance and territoriality,` |
| 03 | `see where the snapshots come from: …` | `To see where the snapshots come from, we plot the chaotic path against zebra, lions and the rain level, with the plane R = 0 where every snapshot is taken (red dots),` |
| 03 | `In Section 3 (hyenas)it shrank` | `In Section 3 (hyenas) it shrank` |
| 03 | `…at the same point in the rain cycle.` (once-per-cycle) | end it with a comma, as it leads into code |
| 04 | `function that runs the drought model…` | `We write one function that runs the drought model for a set of parameters and a seed, and store our baseline values,` |
| 04 | `how low do the hunters get, and how often? …` | `How low do the hunters get, and how often? We also test a harsh climate: droughts three times as often, each losing 80% of the grass,` |
| 05 | `one function that runs a 100-year park…` | `We write one function that runs a 100-year park under a management policy, with the drought years from a given seed,` |
| 05 | `show the table as a figure: …` | `Let's show the table as a figure: for each policy, the average after 50 years and the range holding 90% of runs, with a grey line at balance,` |
| 90 | `Newton's method as a higher-order function, as in Newton.nb.` | `Newton's method as a higher-order function, as in the lecture Extra items exercise on Newton's method.` (there's no `Newton.nb` in the lecture repo, so check before naming a file) |

The `Export[...]` cells in 01, 02 and 03 have no Text cell above them. Add `Saving the figure for the report,` above each.

### B5. `model/Solvers.wl`: credit the lecturer's solver and the k5 fix in the code

Your RKF45 builds the stages in a loop rather than copying his explicit `f1…f6`. That's fine, and the report explains why, but the file should say so. Replace the comment above `updateRKF45prime` with:

```mathematica
(* RKF45, adapted from rkf45 in the lecture notebooks. A state is {t, y, h}; the step h adapts so
   the error per step stays below tol (an absolute tolerance, in animals).
   Each stage is built from all earlier stages (beta[[i]] . k), so the sixth stage uses k5 as
   Fehlberg's scheme requires. The copies in Lorenz.nb and Limit Cycles.nb use f3 (k4) there;
   90_numerics.nb, "Order of accuracy", shows that version falls to second order. *)
```

### B6. `model/KrugerModel.wl`: tidy comments

- In the `Connecting the models…` section, `so the existing notebooks keep working unchanged` describes the file's history rather than what it does. Replace it with `for Solve, Grad and Eigenvalues, as in Lorenz.nb.`
- The `zebraLions` and `threeSpecies` definitions are at the bottom, after Stage 4. Optionally move each into its own stage section, so the file reads in the same order as the report.

### B7. `00_parameters.nb`: the Assumptions Text cell is out of date

Replace assumptions 1 and 7, and add 10, so they match the report:

```
1. "Zebra" are plains zebra, standing in for the grazers lions hunt; other prey is outside the model.
7. Each zebra gives 140 kg of food: a 200 kg animal minus 60 kg of gut contents, as assumed by Konno (2014).
10. hL uses the top lion intake (10 kg/day), because 1/hL is the most zebra a lion could eat in a year.
```

The line `Hyenas (three-species model)` is a heading written inside a Text cell. Make it its own Section cell.

### B8. README is out of date (criterion 14)

File names are wrong (`03_seasons`, `04_droughts`, `05_interventions`, `06_two_zones`, `data/` don't exist), stage numbers don't match report sections, and the culling sentences still follow the tourism page. Replace the **"What's in each file"** table with:

```markdown
| File | What it contains | Report section |
|---|---|---|
| `00_parameters.nb` | Every parameter: symbol, meaning, units, value, range and source; calibration checks | 2, 3 |
| `01_zebra_lions.nb` | Zebra and lions: time series, non-dimensionalisation, balance points and stability, phase portrait, transcritical and Hopf bifurcations, interactive slider | 2 |
| `02_hyenas.nb` | Adding hyenas: who survives, territoriality and the coexistence threshold ρ_c, 3D phase space, chaos test | 3 |
| `03_rain.nb` | 20-year wet/dry cycle: timescales, the wet-year result, Poincaré snapshots, what-if route to chaos, sliders and animation (`figures/rain_chaos.gif`) | 4 |
| `04_drought.nb` | Random droughts: 200-run ensembles, starting numbers, sensitivity to every uncertain parameter | 5 |
| `05_manage.nb` | Doing nothing vs culling lions vs water points, with the same droughts for every policy | 6 |
| `90_numerics.nb` | Our solvers tested: order of accuracy, the RKF45 k5 fix, cost, RK4 stability, Newton's method, chaos trust horizon | 7 |
| `model/KrugerModel.wl` | The shared equations and parameter values, loaded by every notebook | all |
| `model/Solvers.wl` | Our own RK4 and RKF45 solvers | all |
| `figures/` | Every figure in the report, exported from the notebooks | all |
| `pdf/` | Each notebook saved as PDF with outputs, for reading on GitHub | all |
```

Replace the two culling/water bullets in "The story" with:

```markdown
- **Culling lions.** In 1974–75 Kruger removed 62 lions in an experimental cull (Smuts 1976), yet the grazers kept declining: wet years and extra water mattered as much as the lions (Smuts 1978).
- **Adding water points.** New water let zebra and wildebeest move into roan antelope country, lions followed, and the roan collapsed until some water points were closed (Harrington et al. 1999).
```

Delete the line `"Zebra" in the model stands for the main grazers lions hunt (zebra and wildebeest grouped together).` and the `5 (optional) Two zones` row, or mark it "not built; see report Section 8".

### B9. Final submission steps (from the plan, still open)

- Run every notebook from a fresh kernel and save **with outputs** for the final commit (the README's "delete all output" rule is for working only).
- Save each as PDF into a new `pdf/` folder.
- Add the four report images to `figures/`: `kruger_map.png`, `Kruger_Zebra.jpeg`, `systems_diagram.jpg`, and `zebra_lions_diagram.png1.PNG`. Rename the last one to `zebra_lions_diagram.png`, both in the repo and on report line 106.
- Decide on the repo name **before** putting the URL in the report, then `git tag v1.0-submission` and `git push --tags`.

---

## 4. Priority C: report text fixes (copy-paste)

### C1. Title page (lines 26–33)

Line 26: replace `Leah Broer (CID)` with your CID.

Replace lines 31–33 with (fill in the brackets):

```latex
\begin{center}
Report and code: \url{https://github.com/owl-123/Modeling-Simulation}\\
Submitted version: tag \texttt{v1.0-submission}
\end{center}
\vspace{2em}
\noindent\textbf{Use of generative AI.} [Say what you used, e.g. ``We used Claude (Anthropic) as a tutor to check our maths, code and references and to review drafts. All models, code, figures and text are our own.''] [Check this against the module's GenAI policy.]
```

### C2. One referencing style (criterion 15)

The notebooks use Harvard; the report uses numeric `unsrt`. Switch the report to author–year:

- Insert **before** line 10 (`hyperref` must load after natbib):

```latex
\usepackage[authoryear,round]{natbib}
\let\cite\citep
```

- Line 641: replace `\bibliographystyle{unsrt}` with `\bibliographystyle{plainnat}`.
- Line 366: replace `during Mills et al.'s study~\cite{mills1995}` with `during the study of \citet{mills1995}`.
- Line 68: replace `the predator--prey progression in Danby~\cite{danby1997} and the stability methods in Strogatz~\cite{strogatz2015}` with `the predator--prey progression in \citet{danby1997} and the stability methods in \citet{strogatz2015}`.

Check the `.bib` too: `pereira2013` should be year 2014 (Mammal Review 44(1)), matching `00_parameters`. Also remove `krugertimes` from line 49. It's the krugerpark.co.za tourism page flagged in the first review, and `smuts1978` carries the claim.

### C3. What "zebra" means (lines 64, 114–116)

Line 64: replace `It holds grazers (zebra and wildebeest, grouped as ``zebra''), lions and spotted hyenas` with:

```latex
It holds plains zebra, standing in for the grazers lions hunt, lions and spotted hyenas
```

### C4. The 140 kg and the handling time (lines 122–124)

Replace `because eating each zebra takes time. One zebra provides 140\,kg of usable meat~\cite{konno2014}.` with:

```latex
because eating each zebra takes time. We take 140\,kg of food per zebra, a 200\,kg animal minus 60\,kg of gut contents, as assumed by Konno~\cite{konno2014}. The handling time $h_L$ uses the top lion intake of 10\,kg a day~\cite{lionlandscapes}, because $1/h_L$ is the most zebra a lion could eat in a year.
```

### C5. Unsourced ranges (Table 2, lines 154–155)

Change the Source column for `$r$` from `\cite{duncan2024}` to `\cite{duncan2024}; range assumed ($\pm25\%$)`.

### C6. Hyena share assumption (Section 3.1, after line 266)

Add as a new bullet:

```latex
  \item As for lions, model hyenas eat only zebra, so they represent the share of Kruger's hyenas that zebra feed, not the whole population.
```

### C7. Equation punctuation (line 166)

The equation ends in `.` and the next line starts `so the model…`. Change the final ` .` before `\label{eq:calib}` to ` ,`.

### C8. Hopf wording (lines 238–240)

Replace `until the lion nullcline passes to the left of the hump, at` with `until the lion nullcline passes to the left of the peak of the hump, at`.

### C9. Stage 0 figure captions need their notebook (criterion 14)

- Line 107: add ` Source: \texttt{01\_zebra\_lions.nb}.` to the end of the caption.
- Line 198: replace `$1.2Z^*$ and $0.8L^*$.}` with `$1.2Z^*$ and $0.8L^*$ ($K = 60{,}000$, RKF45, tolerance $10^{-6}$). Lions take about 50 years to respond, so recovery takes a century. Source: \texttt{01\_zebra\_lions.nb}, ``Simulation''.}`
- Line 229: before `}` add ` Every start with both species spirals into the same balance. Source: \texttt{01\_zebra\_lions.nb}, ``Phase portrait''.`
- Line 253: before `}` add ` Above $K_H$ the populations boom and bust: more grass makes Kruger less stable. Source: \texttt{01\_zebra\_lions.nb}, ``Boom and Bust''.`

### C10. "1% apart" is really ±1% (lines 314, 319–320, 345–346)

The starts are 1% more lions **and** 1% fewer hyenas, or the reverse.

- Line 314: replace `Two starts 1\% apart end in different worlds` with `Two starts that differ only slightly (1\% more lions and 1\% fewer hyenas, or the reverse) end in different worlds`.
- Line 319–320 caption: replace `1\% more lions (left) or 1\% more hyenas (right)` with `1\% more lions and 1\% fewer hyenas (left), or the reverse (right)`.
- Line 345–346 caption: replace `starts with 1\% more lions (orange) or 1\% more hyenas (green)` with `starts with 1\% more lions and 1\% fewer hyenas (orange) or the reverse (green)`.

### C11. Recovery time and the 117 years (lines 336, 400)

Section 4 cites "117 years (Section 3)", but Section 3 only gives the 80-year half-life.

- Line 336: replace `and $-0.0086$ per year, so half of any disturbance remains after about 80 years.` with `and $-0.0086$ per year, a recovery time of about 117 years ($1/0.0086$): half of any disturbance remains after about 80 years.`
- Line 400: replace `a slowest recovery of about 117 years` with `a slowest recovery time of about 117 years`.

### C12. Show the Kruger-values Poincaré plot (line 442)

The claim "snapshots converge, so no chaos" has no figure. `figures/rain_poincare.pdf` already exists. After line 442 add:

```latex
\begin{figure}[H]
\centering
\includegraphics[width=0.6\textwidth]{figures/rain_poincare.pdf}
\caption{Snapshots of zebra and lions once every rain cycle at Kruger values ($K_0 = 60{,}000$, $\varepsilon_K = 0.05$, $\varepsilon_A = 0.5$), coloured by year. They spiral onto one point (red): Kruger repeats the same response every cycle, so there is no chaos. Source: \texttt{03\_rain.nb}, ``Once-per-cycle snapshot''.}
\label{fig:poincare}
\end{figure}
```

### C13. The wet-map ratio is from a coarse grid (line 427)

The map is 5 × 7 points (ε_K in steps of 0.05, ε_A in steps of 0.15), so "8–10 times" is more precise than it can support. Replace `roughly 8--10 times more than it grows grass` with `roughly ten times more than it grows grass (on a coarse grid of 35 runs)`.

### C14. Tested ranges don't match the tables (Fig. 17, lines 518 and 524)

The tornado uses ε_K 0–0.1, ε_A 0.3–0.9 and ρ 0.21–0.29, but Table 5 says ε_K 0–0.2 and ε_A 0–0.9. At line 518, after `with all six drawn at random together`, add:

```latex
(we keep $\rho$ above $\rho_c$, so the hunters can coexist, and $\varepsilon_A \geq 0.3$ and $\varepsilon_K \leq 0.1$, so zebra still fall in wet years as Mills et al.\ observed)
```

### C15. Hyena survival: say the direction of the bias properly (line 626)

Replace `so it probably makes Kruger's hyenas live too long.` with:

```latex
so it largely leaves out deaths caused by lions; we then attribute 71\% of that already-low death rate to lions, so Kruger's hyenas probably die too slowly in the model.
```

---

## 5. Things I couldn't check

- **References:** I opened Smuts (1976) (abstract: 347 marked, 62 destroyed, at least 708 + 67 lions) and Ferreira & Viljoen (2022) (lions held, hyenas increased). I didn't have `references.bib`, so I couldn't check `amoros2020`, `smuts1978`, `pienaar1985`, `malherbe2014` or `martens2025` against their entries. Send the `.bib` and I'll check each against its source.
- Numbers that need a full re-run (ensembles, Table 6, the period-doubling values 0.08/0.2, the 60-evaluation cost) will change after A1 anyway. Re-copy them from the notebooks after re-running.
