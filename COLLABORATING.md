# How we work on this repo

## Every session
1. **Fetch origin, then Pull** in GitHub Desktop *before* opening anything.
2. Do your work.
3. In Mathematica: **Cell > Delete All Output**, then save (keeps notebooks small and diffable).
4. **Commit** with a message that says what changed, e.g. "Stage 0 fixed points".
5. **Push** straight away. Don't leave unpushed work overnight.

## Rules
- **One owner per notebook.** Notebooks can't be merged by git. Never edit the other person's notebook; ask them, or work in your own.
  - Leah: `00_parameters`, `01_zebra_lion`, `02_add_hyenas`, `03_seasonal_rain`
  - Judy: `04_droughts_interventions`, `05_two_zones`, `90_numerics`
- **Shared code lives in `model/*.wl`** (plain text, so git can merge it). Pull right before editing, push right after, and message the other person when you change a function they use.
- **Export every figure** to `figures/` with a descriptive name, e.g. `stage0_hopf_bifurcation.png`.
- **Placeholder parameters are not sourced.** Every value used in the report needs a reference in `00_parameters`.

## If GitHub Desktop says there is a conflict
- In a `.wl` or `.md` file: open it, find the `<<<<<<<` / `=======` / `>>>>>>>` markers, keep the right lines, delete the markers, commit.
- In a `.nb` notebook: don't try to merge. Keep one version and redo the missing changes by hand.
- If unsure, stop and message the other person before committing anything.
