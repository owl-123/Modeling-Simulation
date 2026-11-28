(* ::Package:: *)

(* KrugerModel.wl - parameters and model equations for the Kruger predators project.
   Every notebook loads this file, so each number and equation is defined in one place.
   Load it at the top of a notebook with:
     SetDirectory[NotebookDirectory[]];
     Get["model/KrugerModel.wl"]; Get["model/Solvers.wl"];
   Units: animals and years. Sources are given beside each value. *)


(* ::Section:: *)
(* Stage 0: zebra and lions *)


(* ::Subsection:: *)
(* 1. Real Kruger observations (calibration targets, not model parameters) *)


zebraKruger = {29161, 43450};    (* Kruger plains zebra, counts 2010-2012 (Stears et al. 2016) *)
Zstar = N[Mean[zebraKruger]];    (* target zebra balance: middle of the range = 36,305.5 *)

lionIntake = 7.5;                (* kg meat per lion per day: middle of 5-10 kg (Lion Landscapes n.d.) *)
zebraMass = 140;                 (* kg per zebra excluding gut contents, as assumed by Konno (2014) *)
Cstar = lionIntake*365/zebraMass;  (* zebra eaten per lion per year at balance = 19.55 *)


(* ::Subsection:: *)
(* 2. Parameters estimated from data *)


r = Log[1.223];      (* max zebra growth 22.3%/yr (Duncan et al. 2024), as a continuous rate = 0.201 per year *)
K = 60000;           (* zebra carrying capacity: ASSUMED, above the real count because lions hold zebra below K *)
hL = 0.04;           (* years to handle one zebra: 140 kg at the top intake of 10 kg/day = 14 days *)
mL = -Log[0.803];    (* lion death rate from mean adult female survival 0.803 (Ferreira & Funston 2010) = 0.219 per year *)


(* ::Subsection:: *)
(* 3. Parameters calibrated so the balance point matches Kruger *)


eL = mL/Cstar;                      (* new lions per zebra eaten: lion births = deaths at balance *)
aL = Cstar/(Zstar (1 - hL Cstar));  (* attack rate: kill rate at Zstar equals Cstar *)

Lstar = r/aL (1 - Zstar/K) (1 + aL hL Zstar);  (* lions at balance, about 148 *)
Kcrit = 2 Zstar + 1/(aL hL);                   (* Hopf point: above this K the system cycles, about 82,700 *)


(* ::Section:: *)
(* Stage 1: adding hyenas *)


(* ::Subsection:: *)
(* 4. Data *)


hyenaIntake = 3.9;     (* kg meat per hyena per day, 3.8-4.0 (Henschel & Tilson 1988) *)
hyenaMax = 8.7;        (* kg per hyena per night at large carcasses (Henschel & Tilson 1988) *)
lionMax = 10;          (* kg per lion per day, top of the 5-10 kg range (Lion Landscapes n.d.) *)
phiStar = 0.2;         (* share of lion kills lost to hyenas (Cooper 1991) *)
huntShareH = 0.5;      (* hyenas hunt half their food in Kruger (Pereira et al.), table 1 *)
lionKillShare = 0.71;  (* share of hyena deaths caused by lions (Trinkel & Kastberger 2005) *)
mHtot = -Log[0.86];    (* hyena death rate from adult survival 0.86 (Martens et al. 2025) *)
rho = 0.25;            (* ASSUMED share of deaths from fights within the species; must stay below 0.29 *)


(* ::Subsection:: *)
(* 5. Food at balance *)


B = r Zstar (1 - Zstar/K);       (* zebra born per year = zebra eaten per year, about 2,890 *)
CH = hyenaIntake*365/zebraMass;  (* zebra eaten per hyena per year *)
fL3 = Cstar/(1 - phiStar);       (* zebra killed per lion per year (lions lose phiStar to hyenas) *)
fH3 = huntShareH CH;             (* zebra killed per hyena per year *)
ratioHL = phiStar fL3/((1 - huntShareH) CH);  (* hyenas per lion *)
Lstar3 = B/(fL3 + ratioHL fH3);  (* lions at balance, about 98 *)
Hstar3 = ratioHL Lstar3;         (* hyenas at balance, about 95 *)


(* ::Subsection:: *)
(* 6. Calibrated parameters *)


hL3 = (1 - phiStar) zebraMass/lionMax/365;  (* lion eats only its share of each kill *)
hH = zebraMass/hyenaMax/365;
aL3 = fL3/(Zstar (1 - hL3 fL3));
aH = fH3/(Zstar (1 - hH fH3));
s = phiStar/(1 - phiStar)/Hstar3;   (* so hyenas take phiStar of lion kills at balance *)
eH = mHtot/CH;                      (* hyena births = deaths at balance *)
q = lionKillShare mHtot/Lstar3;     (* lions cause 71% of hyena deaths at balance *)


(* ::Section:: *)
(*Stage 2: rain*)


(* Rain follows a smooth cycle: about 10 wet years then 10 dry years (Mills et al. 1995).
   Rain changes two things: how much grass there is (K) and how easily lions catch zebra in tall grass (aL). Hyenas hunt by chasing in the open, so their attack rate is left unchanged. *)

rainPeriod = 20.;   (* years per wet + dry cycle (Mills et al. 1995) *)
epsK = 0.05;        (* ASSUMED: rain changes K by +/-5%; varied 0-0.2 *)
epsA = 0.5;         (* ASSUMED: rain changes the lion attack rate by +/-50%; varied 0-0.9 *)

(* Stage 2 model: the Stage 1 three-species model with K and aL following the rain.
   R = +1 is the wettest year, R = -1 the driest. *)
rainModel = Function[{K0, eK, eA, T, rr},
   Function[{t, Z, L, H},
    Module[{R, Kt, aLt, gL, gH, p},
     R = Sin[2 Pi t/T];
     Kt = K0 (1 + eK R);
     aLt = aL3 (1 + eA R);
     gL = aLt Z/(1 + aLt hL3 Z);
     gH = aH Z/(1 + aH hH Z);
     p = s H/(1 + s H);
     {r Z (1 - Z/Kt) - gL L - gH H,
      eL (1 - p) gL L - (1 - rr) mL L - rr mL/Lstar3 L^2,
      eH (gH H + p gL L) - (1 - lionKillShare - rr) mHtot H - q L H - rr mHtot/Hstar3 H^2}]]];


(* ::Section:: *)
(*Stage 2 what-if: can rain make the system chaotic?*)


(* Zebra and lions only (Stage 0 model), with more grass than Kruger (above the Hopf point, where the model already cycles), shaken by the same 20-year rain. *)

Kwhatif = 130000.;   (* ASSUMED: well above Kcrit = 82,723, outside Kruger's range *)
eKwhatif = 0.2;      (* ASSUMED: rain changes grass by +/-20% *)
eAwhatif = 0.3;      (* ASSUMED: rain changes lion hunting by +/-30% *)

rainZebraLions = Function[{K0, eK, eA, T},
   Function[{t, Z, L},
    Module[{R, Kt, aLt},
     R = Sin[2 Pi t/T];
     Kt = K0 (1 + eK R);
     aLt = aL (1 + eA R);
     {r Z (1 - Z/Kt) - aLt Z L/(1 + aLt hL Z),
      eL aLt Z L/(1 + aLt hL Z) - mL L}]]];


(* ::Section:: *)
(*Stage 3: random droughts*)


droughtProb = 0.1;   (* chance that a year is a drought: about one per decade, assumed, varied 0.05-0.2 *)
droughtLoss = 0.5;   (* share of grass (K) lost in a drought year, assumed, varied 0.2-0.8 *)

(* The rain model, plus a list `dry` of 0s and 1s: 1 means that year is a drought *)
droughtModel = Function[{K0, eK, eA, T, rr, dLoss, dry},
  Function[{t, Z, L, H}, Module[{R, D, Kt, aLt, gL, gH, p},
    R = Sin[2 Pi t/T];
    D = dry[[Min[Floor[t + 10^-6] + 1, Length[dry]]]];
    Kt = K0 (1 + eK R) (1 - dLoss D);
    aLt = aL3 (1 + eA R);
    gL = aLt Z/(1 + aLt hL3 Z); gH = aH Z/(1 + aH hH Z); p = s H/(1 + s H);
    {r Z (1 - Z/Kt) - gL L - gH H,
     eL (1 - p) gL L - (1 - rr) mL L - rr mL/Lstar3 L^2,
     eH (gH H + p gL L) - (1 - lionKillShare - rr) mHtot H - q L H - rr mHtot/Hstar3 H^2}]]];

(* Which years are droughts: the same seed always gives the same years *)
droughtYears[seed_, prob_, n_] := BlockRandom[SeedRandom[seed]; RandomChoice[{prob, 1 - prob} -> {1, 0}, n]];

(* Rain-settled start: the rain model run for 600 years (30 whole rain cycles) from the Stage 1 balance.
   Drought and management runs start here, on the rain cycle, rather than at the no-rain balance. *)
rainStart := rainStart = runRK4[forSolver[rainModel[K, epsK, epsA, rainPeriod, rho]],
    {Zstar, Lstar3, Hstar3}, 0.1, 600][[-1, 2]];


(* ::Section:: *)
(*Stage 4: management*)


(* Drought model plus: a lion cull of rate cull (per year) until year cullEnd,
   and water points that raise grass by wK and lion attack rate by wA (both assumed) *)
managedModel = Function[{K0, eK, eA, T, rr, dLoss, dry, cull, cullEnd, wK, wA},
  Function[{t, Z, L, H}, Module[{R, D, Kt, aLt, gL, gH, p, c},
    R = Sin[2 Pi t/T];
    D = dry[[Min[Floor[t + 10^-6] + 1, Length[dry]]]];
    Kt = K0 (1 + wK) (1 + eK R) (1 - dLoss D);
    aLt = aL3 (1 + wA) (1 + eA R);
    c = If[t < cullEnd, cull, 0];
    gL = aLt Z/(1 + aLt hL3 Z); gH = aH Z/(1 + aH hH Z); p = s H/(1 + s H);
    {r Z (1 - Z/Kt) - gL L - gH H,
     eL (1 - p) gL L - (1 - rr) mL L - rr mL/Lstar3 L^2 - c L,
     eH (gH H + p gL L) - (1 - lionKillShare - rr) mHtot H - q L H - rr mHtot/Hstar3 H^2}]]];


(* ::Section:: *)
(* The models *)


(* Stage 0, Equation 1 in the report *)
zebraLions = Function[{r, K, aL, hL, eL, mL},
   Function[{t, Z, L},
    {r Z (1 - Z/K) - aL Z L/(1 + aL hL Z),
     eL aL Z L/(1 + aL hL Z) - mL L}]];

(* Stage 1, Equation 4 in the report. Varied parameters: carrying capacity K, scavenging s,
   lion killing of hyenas q and territoriality rr. *)
threeSpecies = Function[{K, s, q, rr},
   Function[{t, Z, L, H},
    Module[{gL, gH, p},
     gL = aL3 Z/(1 + aL3 hL3 Z);   (* zebra killed per lion per year *)
     gH = aH Z/(1 + aH hH Z);      (* zebra killed per hyena per year *)
     p = s H/(1 + s H);            (* share of each lion kill taken by hyenas *)
     {r Z (1 - Z/K) - gL L - gH H,
      eL (1 - p) gL L - (1 - rr) mL L - rr mL/Lstar3 L^2,
      eH (gH H + p gL L) - (1 - lionKillShare - rr) mHtot H - q L H - rr mHtot/Hstar3 H^2}]]];


(* ::Section:: *)
(* Connecting the models to the notebooks and solvers *)


(* The analysis cells use the models with everything in one list, f[r, K, ..., Z, L],
   so the existing notebooks keep working unchanged. *)
f = Function[{r, K, aL, hL, eL, mL, Z, L}, zebraLions[r, K, aL, hL, eL, mL][0, Z, L]];
f3 = Function[{K, s, q, rr, Z, L, H}, threeSpecies[K, s, q, rr][0, Z, L, H]];

(* Our solvers call g[t] @@ {Z, L}: time first, then the populations.
   forSolver turns a model in lecture form, g[t, Z, L], into that shape. *)
forSolver[g_] := Function[t, Function[Null, g[t, ##]]];
