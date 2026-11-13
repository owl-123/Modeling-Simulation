(* ::Package:: *)
(* KrugerModel.wl -- shared equations and parameters.
   Load from a notebook with: Get["model/KrugerModel.wl"]
   Z = zebra (main grazers), L = lions, H = hyenas, t in years.
   Owner of edits: pull before editing, push straight after. *)

(* ---------- Parameters ----------
   PLACEHOLDERS ONLY: not sourced. Replace with referenced values from
   notebooks/00_parameters before anything goes in the report. *)
params0 = <|
  "r"   -> 0.3,    (* zebra intrinsic growth rate, 1/yr        [UNSOURCED] *)
  "K"   -> 30000,  (* zebra carrying capacity, animals          [UNSOURCED] *)
  "aL"  -> 0.001,  (* lion attack rate                          [UNSOURCED] *)
  "hL"  -> 0.05,   (* lion handling time, yr                    [UNSOURCED] *)
  "eL"  -> 0.01,   (* lion conversion efficiency                [UNSOURCED] *)
  "mL"  -> 0.15    (* lion death rate, 1/yr                     [UNSOURCED] *)
|>;

(* ---------- Stage 0: zebra + lions ---------- *)
fTypeII[a_, h_, Z_] := a Z/(1 + a h Z);

stage0RHS[{Z_, L_}, p_Association] := {
  p["r"] Z (1 - Z/p["K"]) - fTypeII[p["aL"], p["hL"], Z] L,
  p["eL"] fTypeII[p["aL"], p["hL"], Z] L - p["mL"] L
};

(* Coexistence fixed point *)
stage0Zstar[p_Association] := p["mL"]/(p["aL"] (p["eL"] - p["mL"] p["hL"]));

(* Dimensionless groups: z = Z/K, l = aL L/r, tau = r t *)
stage0Groups[p_Association] := <|
  "alpha" -> p["aL"] p["hL"] p["K"],
  "beta"  -> p["eL"] p["aL"] p["K"]/p["r"],
  "delta" -> p["mL"]/p["r"]
|>;

(* ---------- Stage 1+: to be added ---------- *)
