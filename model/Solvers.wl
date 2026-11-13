(* ::Package:: *)
(* Solvers.wl -- our own integrators (Judy).
   Load with: Get["model/Solvers.wl"]
   f is a function f[t, y] returning dy/dt as a list. *)

(* Fixed-step classical RK4. Returns a list of {t, y} pairs. *)
rk4[f_, y0_List, {t0_, t1_}, dt_] := Module[{n, step},
  n = Ceiling[(t1 - t0)/dt];
  step[{t_, y_}] := Module[{k1, k2, k3, k4},
    k1 = f[t, y];
    k2 = f[t + dt/2, y + dt k1/2];
    k3 = f[t + dt/2, y + dt k2/2];
    k4 = f[t + dt, y + dt k3];
    {t + dt, y + dt (k1 + 2 k2 + 2 k3 + k4)/6}
  ];
  NestList[step, {t0, y0}, n]
];

(* RKF45 adaptive solver: to be adapted from the course's RKF45.nb *)
