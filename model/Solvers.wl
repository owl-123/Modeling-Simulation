(* ::Package:: *)

(* A state is {t, y}: the time and the list of populations.
   f[t] must return a function of the populations. *)

(* RK4: fixed step size h *)
updateRK4 = Function[{f, h}, Function[state,
    Module[{t, y, k1, k2, k3, k4},
     t = state[[1]]; y = state[[2]];
     k1 = f[t] @@ y;
     k2 = f[t + h/2] @@ (y + h/2 k1);
     k3 = f[t + h/2] @@ (y + h/2 k2);
     k4 = f[t + h] @@ (y + h k3);
     {t + h, y + h/6 (k1 + 2 k2 + 2 k3 + k4)}]]];

(* RKF45, adapted from rkf45 in the lecture notebooks. A state is {t, y, h}; the step h adapts so
   the error per step stays below tol (an absolute tolerance, in animals).
   Each stage is built from all earlier stages (beta[[i]] . k), so the sixth stage uses k5 as
   Fehlberg's scheme requires. The copies in Lorenz.nb and Limit Cycles.nb use f3 (k4) there;
   90_numerics.nb, "Order of accuracy", shows that version falls to second order. *)
updateRKF45prime = Function[{f, tol}, Function[state,
    Module[{t, y1, h, beta, alpha, c, cHat, k, TE, err, hNext},
     beta = N[{{2/9}, {1/12, 1/4}, {69/128, -243/128, 135/64},
        {-17/12, 27/4, -27/5, 16/15}, {65/432, -5/16, 13/16, 4/27, 5/144}}];
     alpha = Total /@ beta;
     c = {1/9, 0, 9/20, 16/45, 1/12, 0};
     cHat = {47/450, 0, 12/25, 32/225, 1/30, 6/25};
     {t, y1, h} = state[[1 ;; 3]];
     k = {f[t] @@ y1};
     Do[AppendTo[k, f[t + alpha[[i]] h] @@ (y1 + h beta[[i]] . k)], {i, 5}];
     TE = h (c - cHat) . k;
     err = Max[Abs[TE]];
     hNext = If[err == 0, 2 h, 0.9 h (tol/err)^(1/5)];
     If[err > tol,
      {t, y1, hNext, True},
      {t + h, y1 + h cHat . k, hNext, False}]]]];

updateRKF45 = Function[{f, tol}, Function[state,
    Most[NestWhile[updateRKF45prime[f, tol], Append[state, True], Last]]]];

(* Run a whole simulation from t = 0 to tMax; returns the list of states *)
runRK4[f_, y0_, h_, tMax_] := NestList[updateRK4[f, h], {0., y0}, Round[tMax/h]];
runRKF45[f_, y0_, tol_, tMax_] :=
  NestWhileList[updateRKF45[f, tol], {0., y0, 1.}, #[[1]] < tMax &];
