#import "@preview/xwysyy:0.5.0": *

#show: xwysyy-pre.with(
  theme: "sunset",
  config-info(
    title: [Spatiotemporal Modeling and Optimization of Campus Wi-Fi Congestion via Reaction-Diffusion PDEs and Low-Rank Linear Systems],
    subtitle: [CS 138 Capstone Project],
    author: "THX-2\n Buton, Nario, Patiño, Rimo, Sandig",
    date: datetime.today(),
    institution: "University of the Philippines - Diliman",
  ),
)

#title-slide()
#outline-slide()
= Summary

== Summary

// TODO

The researcher aims to know if latency, download speed, upload speeds, and packet loss can be used to predict DILNET performance on certain locations and time of day. Using methods  

= Background

== Background: Rationale

=== Context:
Heavy student reliance on DILNET in AECH.

=== Problem:
Network performance has unpredictable drops in speed and latency spikes.

=== Goal:
Model Wi-Fi Congestion to identify optimal study areas and time.

== Background: Research Questions

*Question 1: Prediction*

Using 138 methods how accurate can we predict DILNET performance based on time of day, location, signal strength, and occupancy


*Question 2: Optimization*

Using 138 methods, can we estimate DILNET\'s latency on different times of day and location to determine the lowest estimated latency (help decision-based optimal DILNET usage).

== Background: Hypotheses

=== Alternative Hypotheses

==== *$H_a_1$: Prediction* 

At least one of these variables has a significant relationship with at least one performance measure. A Numerical Linear Algebra model built on them predicts relevant performance information.

*$H_a_2$: Optimization* 

At least one of these variables has a significant relationship with at least one performance measure. Partial Differential Equations model built on them can estimate DILNET's latency to determine the lowest estimated latency for certain time and locations to help in decision making.

=== Null Hypothesis
There is no correlation and no predictive capabilities from the models.

= Data Collection

== Data Collection: Set-up

=== Location

AECH Serials and Wellness Room

=== Schedule
2 days; 9:00 A.M - 4:00 P.M. (15 minute collection interval; 4 data points per hour)

=== Tool: Custom Python Script #footnote[GitHub Link: https://github.com/joshdotpatinof/wifi-data-collection-script]
// TODO DEBATING WHETHER TO SHOW PSEUDOCODE
#textbox(
  [*Network Metrics*

  - Signal strength (dBm)
- Average latency (ms)
- Packet loss (%)
- Download throughput (Mbps)
- Upload throughput (Mbps)],

  [*Environmental Data*

  - Time and date
  - Day of the week
  - Collection location
  - Estimated occupancy
  - Geographic coordinates],
)

== Data Collection: Variables of Interest

#textbox(
  [*Independent*
    - Time of day
    - Location
    - Day of week
    - Wi-Fi signal strength
    - Estimated nearby occupancy (number of people)],

  [*Dependent*

    - Average latency (ms)
    - Download throughput (Mbps)
    - Upload throughput (Mbps)
    - Packet loss (%)
],

  [*Controlled*

  - Same Wi-Fi service (DILNET)
  - Same latency test destination
  - Same measurement procedure and number of ping requests
  - Same throughput testing tool and configuration
],
)

= Methods

// insert info

== NLA: Least-Squares System via QR Factorization
#textbox([Goal: Create linear regression equations for each "DILNET Performance" metric])
#align(center)[*DILNET Performance Metrics:*]
#textbox([
  - L = Latency _(ms)_
  - D = Download Throughput _(mbps)_], 
  [- U = Upload Throughput _(mbps)_
  - P = Packet Loss _(%)_])

#textbox([
  #align(center)[*Linear Regression Equations*:
  $
  L = w_(0,l) + w_(1,l) t + w_(2,l) x + w_(3,l) y + w_(4,l) S + w_(5,l) N
  $
  $
  D = w_(0,d) + w_(1,d) t + w_(2,d) x + w_(3,d) y + w_(4,d) S + w_(5,d) N
  $
  $
  U = w_(0,u) + w_(1,u) t + w_(2,u) x + w_(3,u) y + w_(4,u) S + w_(5,u) N
  $
  $
  P = w_(0,p) + w_(1,p) t + w_(2,p) x + w_(3,p) y + w_(4,p) S + w_(5,p) N
  $
]
])

== NLA: Least-Squares via QR Factorization

#align(center)[$A w approx b$]
#textbox([
  $
  underbrace(
    mat(
      delim: "[",
      1, t_1, x_1, y_1, S_1, N_1;
      1, t_2, x_2, y_2, S_2, N_2;
      dots.v, dots.v, dots.v, dots.v, dots.v, dots.v;
      1, t_m, x_m, y_m, S_m, N_m;
    ),
    m times 6
  )
  underbrace(
    mat(
      delim: "[",
      w_(0,k);
      w_(1,k);
      w_(2,k);
      w_(3,k);
      w_(4,k);
      w_(5,k);
    ),
    6 times 1
  )
  approx
  underbrace(
    mat(
      delim: "[",
      b_(1,k);
      b_(2,k);
      dots.v;
      b_(m,k);
    ),
    m times 1
  )
  $
  #align(center)[
    where $m$ is the number of observations and $k in \{l, d, u, p\}$ corresponds to the measured metric ($L$, $D$, $U$, or $P$).
  ]
])

To find the weights ($w$) for each metric, $A$ is QR "factorized". The chosen method is via Householder Transforms. The reason being that the SLE is an *overdetermined* system (i.e. $m >> 6$ or there are too many constraints than there are independent variables).

#align(center)[_Note: Each metric will have its own SLE ($A w_k approx b_k$), where $k$ is the measured metric._]

== NLA: Least-Squares via QR Factorization

To solve for the weights ($w_k$), where $k$ is the measured metric, as stated previously, $A$ _(feature matrix)_ is QR factorized, so the SLE will look like this:

$
  Q R w_k approx b_k
$
$
  R w_k approx Q^T b_k
$

It produces an upper-triangular system, that can be solved via backward substitution. At the end of the procedure, it\'s expected to get values for $w_k$ for each measured metric $k$.


== NLA: Least-Squares via QR Factorization (Day 1 Collection)

Using the data collected from Day 1 (comprising $m = 56$ samples across both Serials and Wellness locations), we computed the Householder QR Factorization of our feature matrix $A in RR^(56 times 6)$ and solved the upper-triangular systems via back-substitution.

=== Obtained Weights ($w_k$)

#align(center)[
  #table(
    columns: (2fr, 1.2fr, 1.2fr, 1.2fr, 1.2fr),
    align: (left, center, center, center, center),
    [*Feature / Weight*], [*Latency ($w_l$)*], [*Download ($w_d$)*], [*Upload ($w_u$)*], [*Packet Loss ($w_p$)*],
    [$w_0$ (Intercept)], [-340.0227], [323.7709], [-508.6058], [-4.0256],
    [$w_1$ ($t_"minutes"$)], [0.3419], [-0.2009], [0.1471], [0.0048],
    [$w_2$ ($x$-coordinate)], [3.9544], [-4.7599], [5.6112], [0.1103],
    [$w_3$ ($y$-coordinate)], [2.8771], [-2.3746], [1.4170], [-0.0207],
    [$w_4$ ($S$: Signal)], [-7.7879], [5.4690], [-10.9182], [-0.0329],
    [$w_5$ ($N$: Occupancy)], [-11.6293], [6.0404], [-7.8608], [-0.1184]
  )
]
== NLA: Least-Squares via QR Factorization (Day 1 Results)
=== Resulting Predictive Equations

$ L(t, x, y, S, N) = -340.0227 + 0.3419 t + 3.9544 x + 2.8771 y - 7.7879 S - 11.6293 N $

$ D(t, x, y, S, N) = 323.7709 - 0.2009 t - 4.7599 x - 2.3746 y + 5.4690 S + 6.0404 N $

$ U(t, x, y, S, N) = -508.6058 + 0.1471 t + 5.6112 x + 1.4170 y - 10.9182 S - 7.8608 N $

$ P(t, x, y, S, N) = -4.0256 + 0.0048 t + 0.1103 x - 0.0207 y - 0.0329 S - 0.1184 N $

\ 


#align(center)[_Note: Packet Loss $(P)$ has to be clipped to $0$, because you can\'t have negative packet loss, so take the max(0, P)_]

== NLA: Truncated SVD - Data Matrix

#align(horizon)[
  All 115 listed readings form four room-date profiles across seven shared time bins. Linux readings are adjusted to the Windows reference with the Q1a coefficient (26.5708 ms); the table shows adjusted mean latency in milliseconds.

  #linebreak()
  
  #table(
    columns: (auto, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
    align: center,
    [*Profile*], [*9 AM*], [*10 AM*], [*11 AM*], [*12 PM*], [*1 PM*], [*2 PM*], [*3 PM*],
    [Fri / Serials], [42.5], [53.8], [43.5], [53.5], [66.5], [44.8], [57.3],
    [Fri / Wellness], [40.3], [41.5], [57.5], [54.2], [47.9], [35.1], [77.7],
    [Wed / Serials], [39.0], [39.3], [42.3], [41.0], [40.5], [45.4], [45.0],
    [Wed / Wellness], [51.3], [48.3], [31.8], [39.4], [50.1], [52.0], [52.6],
  )

  #align(center)[
    $mu = 47.64 " ms"$ is the grand mean of the 28 cells, removed before factorization. Rows are Nov 27 (Friday) and Dec 9 (Wednesday); columns are S1 to S7 (9 AM to 3 PM).
  ]
]

== NLA: Truncated SVD - How the Modes Work

#align(center)[
  $X_c = X - mu quad arrow.r quad X_c = U Sigma V^T$
  #linebreak()
  $hat(X)_k = mu + U_k Sigma_k V_k^T$
]

Here $mu = 47.64 " ms"$ is subtracted from every cell; separate room and time averages are not removed. Columns of $U$ give room-date weights, rows of $V^T$ give time-bin weights, and the singular values order the modes by strength.

#align(center)[
  #table(
    columns: (1fr, 1fr, 1fr),
    align: center,
    [*Mode*], [*Singular value*], [*Energy share (%)*],
    [1], [37.925], [56.9%],
    [2], [24.057], [22.9%],
    [3], [19.570], [15.2%],
    [4], [11.291], [5.0%],
  )
]

Mode 1 is the strongest pattern in the data. It gives the most weight to the Friday Wellness profile (0.923) and the 3 PM bin, S7 (0.815). SVD can reverse both signs together without changing the pattern.

== NLA: Truncated SVD - Choosing the Rank

The rank $k$ approximation keeps the first $k$ modes. The table compares how much centered energy is retained with the relative Frobenius reconstruction error.

#align(center)[
  #table(
    columns: (1fr, 1fr, 1fr),
    align: center,
    [*Rank k*], [*Centered energy retained*], [*Relative error*],
    [1], [56.9%], [65.7%],
    [*2 (selected)*], [*79.8%*], [*44.9%*],
    [3], [95.0%], [22.5%],
    [4], [100.0%], [0.0%],
  )
]

- Rank 2 is a compact two-pattern summary, but its 44.9% error means it does not closely reproduce every cell.
- Rank 3 retains 95.0% of centered energy and lowers the error to 22.5%. For any chosen rank, truncated SVD gives the smallest Frobenius error among rank-$k$ approximations of the centered matrix.

== NLA: Truncated SVD - Two-Day Finding

At S7 (3 PM), the adjusted mean latency is higher at Wellness than at Serials on both collection dates:

#align(center)[
  #table(
    columns: (1.2fr, 1fr, 1fr, 1fr),
    align: center,
    [*Date*], [*Serials (ms)*], [*Wellness (ms)*], [*Difference (ms)*],
    [Nov 27 (Fri)], [57.33], [77.66], [20.33],
    [Dec 9 (Wed)], [45.00], [52.56], [7.56],
  )
]

- This repeated direction is consistent with the leading mode, where S7 has the largest-magnitude time weight and Friday Wellness has the strongest room-date weight.
- The size of the difference changed across the two dates. SVD describes these measurements; it does not test statistical significance or identify causes. More collection dates are needed to assess whether the pattern persists.


== 2D Reaction-Diffusion PDE
#textbox([*Goal:* Estimate DILNET\'s latency on different times of day and locations.])
#textbox([*Method:* Establishing a spatiotemporal map of DILNET latency within AECH ($cal(L)$) using a 2D Reaction-Diffusion PDE:])

$
(partial cal(L))/(partial t) = D((partial^2 cal(L))/(partial x^2) + (partial^2 cal(L))/(partial y^2)) + f(t, N, S)
$

- $cal(L)(t)$ is a matrix wherein each entry represents the latency at a specific $x, y$ coordinate in AECH during a specific time period. Together, all entries form a topological latency map, with each entry changing over time under the influence of $D$ and $f(t, N, S)$.
- The goal is to solve for $cal(L)(t)$ by solving the PDE, using only the values of $cal(L)(0)$, $D$, and $f(t, N, S)$ 

== 2D Reaction-Diffusion PDE

To start solving this PDE, we approximate $L(0)$. 

As mentioned earlier, the dataset only includes periodic measurements in Serials and Wellness. Therefore, the latency measurements for the rest of the coordinates will be interpolated using the Inverse Distance Weighing (IDW) formula:

$ V(x, y) = (sum_(k=1)^M w_k (x, y) V_k) / (sum_(k=1)^M w_k (x, y)) $

$ w_k (x, y) = 1 / (d_k (x, y) + epsilon)^2, quad quad d_k (x, y) = sqrt((x - x_k)^2 + (y - y_k)^2) $



== 2D Reaction-Diffusion PDE
Then, we find $D$ and the coefficients of $f(t, N, S)$.
$
(partial cal(L))/(partial t) = D((partial^2 cal(L))/(partial x^2) + (partial^2 cal(L))/(partial y^2)) + f(t, N, S)
$
$
f(t, N, S) = beta_0 + beta_1N(x, y, t) + beta_2S(x, y, t)
$
- $D$ is the "spatial diffusion coefficient" representing the congestion transfer across the map, which "diffuses" outward like heat from a heat source.
- $f(t, N, S)$ is a "source term" driven by occupancy schedules $N(x, y, t)$ and local signal strength $S(x,y,t)$, which independently affects the change in latency.
To find the best-fit values for $D$ and coefficients $beta$ in $f(t, N, S)$, we will also form a feature matrix using a separate training dataset, approximate the partial derivative terms, then use QR factorization and backward substitution.


== Solving the PDE using Crank-Nicolson Method

Average the spatial term at time steps $n$ and $n+1$:

$
(cal(L)^(n+1) - cal(L)^n)/(Delta t) = D/2 (Delta^2 cal(L)^(n+1) + Delta^2 cal(L)^n) + f^(n+1/2)
$

Move the unknown $cal(L)^(n+1)$ to the left side:

$
(I - (D Delta t)/2 Delta^2) cal(L)^(n+1) = (I + (D Delta t)/2 Delta^2) cal(L)^n + Delta t dot f^(n+1/2)
$

#align(center)[
  _Note: $Delta^2$ is the discrete 2D Laplacian from the finite-difference step, and $f^(n+1/2)$ is the source term at the midpoint of the time step._]

== Solving the PDE using Crank-Nicolson Method

Flatten the grid into a vector. Let $Delta x = Delta y = h$ and $r = (D Delta t)/(2 h^2)$. Each grid node $(i, j)$ gives one equation:

$
(1 + 4r) cal(L)_(i,j)^(n+1) - r (cal(L)_(i+1,j)^(n+1) + cal(L)_(i-1,j)^(n+1) + cal(L)_(i,j+1)^(n+1) + cal(L)_(i,j-1)^(n+1)) = b_(i,j)^n
$

#textbox(
  [*Left-hand side*

  $K = I - (D Delta t)/2 Delta^2$

  - Sparse and symmetric positive definite
  - Built once, since $D$ and $Delta t$ are fixed],
  [*Right-hand side*

  $b^n = (I + (D Delta t)/2 Delta^2) cal(L)^n + Delta t dot f^(n+1/2)$

  - Uses only known values at time $n$
  - Rebuilt at every time step],
)

== Solving the Iterative Equation using Jacobi-Preconditioned CG

Solve $K u = b$, where $u = cal(L)^(n+1)$. Preconditioner: $M = "diag"(K)$. Start with $u_0 = cal(L)^n$.

+ $r_0 = b - K u_0$, $quad z_0 = M^(-1) r_0$, $quad p_0 = z_0$
+ For $k = 0, 1, 2, dots$:
  - $alpha_k = (r_k^T z_k)/(p_k^T K p_k)$
  - $u_(k+1) = u_k + alpha_k p_k$
  - $r_(k+1) = r_k - alpha_k K p_k$
  - Stop if $norm(r_(k+1))_2 / norm(b)_2 < "tol"$
  - $z_(k+1) = M^(-1) r_(k+1)$
  - $beta_k = (r_(k+1)^T z_(k+1))/(r_k^T z_k)$
  - $p_(k+1) = z_(k+1) + beta_k p_k$
+ Set $cal(L)^(n+1) = u_(k+1)$, then advance to the next time step.

== Time-Stepping and Optimization

+ Build $cal(L)^0$ from the measured nodes using IDW.
+ Use the fitted $D$ and $beta_0, beta_1, beta_2$ to define the PDE.
+ For each time step $n = 0, 1, dots$:
  - Form $b^n$ from $cal(L)^n$ and $f^(n+1/2)$
  - Solve $K cal(L)^(n+1) = b^n$ using Jacobi-preconditioned CG
+ Compare $cal(L)(x, y, t)$ with held-out measurements.
+ Find the optimal study spot and time:

$
(x^*, y^*, t^*) = arg min_(x, y, t) cal(L)(x, y, t)
$




= Results

// insert info

= Appendix

== Data
#align(center)[#link("https://docs.google.com/spreadsheets/d/18gRM6w2vUB9jBdIWD0Cg-vZNmm6pH50FB-wMUWoefTg/edit?usp=sharing")[Link to Google Sheets containing data collected :D]]

#end-slide(title: [Thank You!], body: [Questions?])