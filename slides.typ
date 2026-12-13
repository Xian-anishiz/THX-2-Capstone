// THX-2 Capstone — final slides
// Content follows the final poster; every number is checked against
// CS138_THX_2_Capstone.ipynb (the notebook wins where they differ).
// Compile from the repo root:  typst compile slides.typ
// Figures are read from figures/.

#let maroon = rgb("#7b1113")
#let maroon-light = rgb("#fbf3f3")
#let green-light = rgb("#eef4ee")
#let grey-light = rgb("#f4f4f4")
#let ink = rgb("#1f1f1f")
#let muted = rgb("#666666")

#let deck-title = [Spatiotemporal Modeling and Optimization of Campus Wi-Fi Congestion via Reaction-Diffusion PDEs and Low-Rank Linear Systems]
#let fig = "figures/"

#set document(title: "THX-2 Capstone: Campus Wi-Fi Congestion", author: "THX-2")
#set page(
  paper: "presentation-16-9",
  margin: (x: 1.6cm, top: 2.4cm, bottom: 1.4cm),
  fill: white,
  footer: context {
    set text(9pt, fill: muted)
    if counter(page).get().first() > 1 [
      THX-2 · CS 138 Capstone #h(1fr) #text(fill: maroon, counter(page).display())
    ]
  },
)
#set text(font: "New Computer Modern", size: 17pt, fill: ink)
#set par(justify: false, leading: 0.6em)
#set list(marker: text(fill: maroon)[▪], spacing: 0.75em)
#set enum(spacing: 0.75em)
#show math.equation: set text(font: "New Computer Modern Math")
#show strong: set text(fill: maroon)
#set figure(numbering: none, gap: 0.4em)
#show figure.caption: set text(12pt, fill: muted, style: "italic")

// ---------- helpers ----------

#let slide(title, body) = {
  pagebreak(weak: true)
  place(top + left, dy: -1.55cm, block(width: 100%)[
    #text(22pt, weight: "bold", fill: maroon, title)
    #v(-0.45em)
    #line(length: 100%, stroke: 1.2pt + gradient.linear(maroon, white))
  ])
  body
}

#let section(num, name) = {
  pagebreak(weak: true)
  set page(footer: none)
  align(center + horizon)[
    #text(48pt, weight: "bold", fill: maroon.lighten(70%), num)
    #v(-0.4em)
    #block(fill: maroon-light, inset: (x: 3cm, y: 0.6cm), width: 100%,
      text(30pt, weight: "bold", fill: maroon, name))
  ]
}

#let callout(body, fill: maroon-light) = block(
  fill: fill, inset: 0.55em, radius: 4pt, width: 100%, stroke: (left: 3pt + maroon), body,
)

#let tag(q) = box(fill: maroon, inset: (x: 0.4em, y: 0.2em), radius: 3pt,
  text(fill: white, weight: "bold", size: 0.85em, q))

#let img(name, ..args) = image(fig + name, ..args)

// Show the left `frac` of an image whose pixel size is (pw, ph).
#let left-part(name, frac, pw, ph, width) = box(clip: true, width: width,
  height: width / frac * ph / pw,
  place(top + left, image(fig + name, width: width / frac)))

#let node(body, fill: maroon-light) = box(fill: fill, stroke: 0.8pt + maroon,
  radius: 4pt, inset: (x: 0.5em, y: 0.45em), text(13pt, body))
#let arrow = text(16pt, fill: maroon)[#sym.arrow.r]

#let svd-table(..args) = table(
  align: center + horizon, inset: 0.45em, stroke: 0.5pt + rgb("#d9c4c4"),
  fill: (_, y) => if y == 0 { maroon-light } else { none },
  ..args,
)

#let cap(body) = align(center, text(12pt, fill: muted, style: "italic", body))

// =====================================================================
// Title
// =====================================================================
#page(margin: 0pt, footer: none)[
  #block(fill: maroon, width: 100%, inset: (x: 2cm, y: 1.2cm))[
    #align(center, text(28pt, weight: "bold", fill: white, deck-title))
  ]
  #block(fill: maroon-light, width: 100%, inset: (y: 0.5cm),
    align(center, text(20pt, weight: "bold", fill: maroon)[CS 138 Capstone Project · Final Results]))
  #v(0.6cm)
  #align(center)[
    #text(18pt, weight: "bold")[Team THX-2] \
    #v(0.2em)
    Kylian Buton · Christian Kent Nario · Josh Rylie Patiño · Ace Zeus Rimo · Prince Sydric Sandig \
    #v(0.3em)
    #text(14pt, fill: muted)[CS 138: Numerical Methods II · Cluster C6 \
      Department of Computer Science, University of the Philippines Diliman]
  ]
]

// =====================================================================
// Contents
// =====================================================================
#slide[Contents][
  #let item(n, t) = grid(columns: (auto, 1fr), column-gutter: 0.6em, align: horizon,
    box(fill: maroon, radius: 50%, width: 1.5em, height: 1.5em,
      align(center + horizon, text(fill: white, 13pt, n))), t)
  #v(1cm)
  #grid(columns: (1fr, 1fr), row-gutter: 1.1em,
    item("01")[Background & Research Questions], item("04")[Results: Prediction (Q1a, Q1b)],
    item("02")[Data], item("05")[Results: Latency Map (Q2)],
    item("03")[Methodology], item("06")[Conclusions],
  )
]

// =====================================================================
// 01 Background
// =====================================================================
#section("01", "Background")

#slide[Background][
  #grid(columns: (1fr, 1fr), column-gutter: 1cm, row-gutter: 0.7cm,
    callout[*Context.* Students in UP Diliman's Alumni Engineering Centennial Hall (AECH) rely heavily on DILNET for classes, research, and communication.],
    callout[*Problem.* When demand exceeds capacity the network congests: latency rises and throughput drops (Yang et al., 2025; Ilo et al., 2026).],
    callout[*Variation.* Performance can vary with _where_ students are in the building, _when_ they connect, and _how many_ people are nearby (Ghafar et al., 2020; Sultan et al., 2022).],
    callout[*Goal.* Measure that variation in selected AECH rooms and test whether CS 138 methods (NLA and PDEs) model it well enough to guide *when and where* to connect.],
  )
  #v(0.4cm)
  #text(15pt, fill: muted)[Emphasis: whether the methods are suitable and correctly implemented, rather than the raw values from a small dataset.]
]

#slide[Research Questions & Hypotheses][
  #callout[
    #tag[Q1] #h(0.3em) *Prediction (NLA).* How accurately can we predict DILNET performance from time of day, location, signal strength, and occupancy?
  ]
  #v(0.2cm)
  #callout[
    #tag[Q2] #h(0.3em) *Optimization (PDE).* Can we estimate DILNET latency at different times and locations to find the lowest estimated latency?
  ]
  #v(0.3cm)
  #set text(15pt)
  - $H_0$: the variables have no relationship with latency or throughput; models built on them give no predictive information.
  - $H_(a_1)$: an NLA model predicts *held-out* readings better than the training-day mean.
  - $H_(a_2)$: a PDE model built on time and location can estimate latency and identify the lowest-latency times and places.
]

// =====================================================================
// 02 Data
// =====================================================================
#section("02", "Data")

#slide[Data Collection][
  #grid(columns: (1fr, 1.25fr), column-gutter: 0.8cm, align: horizon,
    [
      #set text(16pt)
      - *118 readings* every 15 min, 9 AM – 4 PM, via a custom Python script
      - *Serials* and the *Wellness Room*, AECH
      - *Fri Nov 27* and *Wed Dec 9*, 2026 (28/29 Serials, 29/32 Wellness)
      - Each reading: latency (30 pings to 8.8.8.8), download & upload throughput, signal strength $S$ (dBm), occupancy $N$
      - Packet loss *not modelled*: only 5 of 118 readings are non-zero (all 3%, i.e. 1 of 30 pings)
    ],
    figure(
      left-part("fig01_room-date-latency-profiles.png", 0.5, 3934, 1414, 13cm),
      caption: [Figure 1. Hourly mean latency per room and date (Linux offset removed).],
    ),
  )
]

#slide[A Device Effect in the Data][
  #grid(columns: (1.3fr, 1fr), column-gutter: 0.8cm, align: horizon,
    img("fig-device-offset.png", width: 100%),
    [
      #set text(16pt)
      Wellness readings from about *1:15 PM (Fri)* and *12:30 PM (Wed)* onward were taken on a *Linux laptop*.

      #v(0.3em)
      On Windows both rooms average *46.4 ms*; the Linux readings average *80.4 ms*, about *34 ms higher*.

      #v(0.3em)
      #callout[The model adds a *device indicator* $d$ (1 = Linux, 0 = Windows) so this offset gets its own weight.]
    ],
  )
]

#slide[Deviations from the Proposal & Data Caveats][
  #grid(columns: (1fr, 1fr), column-gutter: 0.8cm,
    [
      *Changed since the proposal*
      #set text(15pt)
      - GPS $x, y$ replaced by a *room indicator* $r$ (indoor GPS scatters tens of metres; 5 rows are 170–560 m off)
      - *Device OS* added as a covariate (each member used their own device)
      - *Packet loss* dropped as a target; reported as event counts
      - TLC dropped; data from Serials and Wellness only
    ],
    [
      *Kept, but reported as limitations*
      #set text(15pt)
      - 20 of 118 throughput values are imputed (median by OS and hour)
      - Speed-test server chosen automatically (4–6 servers per room-day)
      - Access-point switches; two duplicated rows
      - Only one Friday and one Wednesday, so the second day is used for *held-out validation*
    ],
  )
]

// =====================================================================
// 03 Methodology
// =====================================================================
#section("03", "Methodology")

#slide[Pipeline Overview][
  #v(0.8cm)
  #align(center)[
    #grid(columns: 7, column-gutter: 0.35cm, row-gutter: 0.45cm, align: center + horizon,
      grid.cell(rowspan: 3, node(fill: white)[*Collect* \ *118 readings*]),
      arrow, node[Build $A = [1, t, r, S, N, d]$], arrow, node[#tag[Q1a] Householder QR], grid.cell(rowspan: 3, arrow), grid.cell(rowspan: 3, node(fill: white)[*Validate* \ on held-out day]),
      arrow, node[$X$: $4 times 7$ hourly means], arrow, node[#tag[Q1b] Truncated SVD],
      arrow, node[$N$, $S$ per room], arrow, node[#tag[Q2] Crank–Nicolson PDE],
    )
  ]
  #v(1cm)
  #text(15pt)[
    - $t$: minutes after midnight · $r$: room (1 = Wellness, 0 = Serials) · $S$: signal (dBm) · $N$: occupancy · $d$: device (1 = Linux, 0 = Windows)
    - Q1a and Q2 are fitted on one day and tested on the other, in both directions.
  ]
]

#slide[#tag[Q1a] Least Squares via Householder QR][
  For each target (latency, download, upload) fit
  $ B(t, r, S, N, d) = w_0 + w_1 t + w_2 r + w_3 S + w_4 N + w_5 d $
  i.e. the overdetermined system $A w approx b$ with $A in RR^(118 times 6)$.

  #grid(columns: (1fr, 1fr), column-gutter: 0.8cm,
    callout[
      Each reflector $H_i = I - 2 v v^T$ zeroes column $i$ below the diagonal:
      $ R = H_6 dots.c H_1 A, quad Q = H_1 dots.c H_6 $
    ],
    callout[
      One factorization serves all three targets. Solve by *back substitution*:
      $ R w = Q^T b $
    ],
  )
  #v(0.3em)
  #callout(fill: green-light)[
    *Why QR?* It keeps $kappa(A) approx 2.1 times 10^4$; the normal equations would square it to $kappa(A^T A) approx 4.6 times 10^8$.
  ]
]

#slide[#tag[Q1b] Truncated SVD: Data Matrix][
  All 115 listed readings form four room–date profiles across seven shared time bins. Linux readings are adjusted to the Windows reference with the Q1a coefficient ($hat(w)_5 = 26.5708$ ms); the table shows adjusted mean latency $X$ in ms.

  #v(0.3em)
  #align(center, svd-table(
    columns: (auto, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
    [*Profile*], [*9 AM*], [*10 AM*], [*11 AM*], [*12 PM*], [*1 PM*], [*2 PM*], [*3 PM*],
    [Fri / Serials], [42.5], [53.8], [43.5], [53.5], [66.5], [44.8], [57.3],
    [Fri / Wellness], [40.3], [41.5], [57.5], [54.2], [47.9], [35.1], [77.7],
    [Wed / Serials], [39.0], [39.3], [42.3], [41.0], [40.5], [45.4], [45.0],
    [Wed / Wellness], [51.3], [48.3], [31.8], [39.4], [50.1], [52.0], [52.6],
  ))
  #v(0.3em)
  #text(15pt)[$mu = 47.64$ ms is the grand mean of the 28 cells, removed before factorization. Rows are Nov 27 (Friday) and Dec 9 (Wednesday); columns are S1 to S7 (9 AM to 3 PM).]
]

#slide[#tag[Q1b] Truncated SVD: How the Modes Work][
  $ X_c = X - mu quad --> quad X_c = U Sigma V^T, #h(2em) hat(X)_k = mu + U_k Sigma_k V_k^T $

  #text(15.5pt)[Here $mu = 47.64$ ms is subtracted from every cell; separate room and time averages are not removed. Columns of $U$ give room–date weights, rows of $V^T$ give time-bin weights, and the singular values order the modes by strength.]

  #grid(columns: (1fr, 1.2fr), column-gutter: 0.8cm, align: horizon,
    svd-table(
      columns: (auto, 1fr, 1fr),
      [*Mode*], [*Singular value*], [*Energy share*],
      [1], [37.925], [56.9%],
      [2], [24.057], [22.9%],
      [3], [19.570], [15.2%],
      [4], [11.291], [5.0%],
    ),
    callout[
      #set text(15.5pt)
      *Mode 1* is the strongest pattern. It gives the most weight to the *Friday Wellness* profile (0.923) and the *3 PM* bin, S7 (0.815). SVD can reverse both signs together without changing the pattern.
    ],
  )
]

#slide[#tag[Q2] Reaction-Diffusion PDE for the Latency Field][
  Latency field $cal(L)(x, y, t)$ on a $30 times 30$ grid over AECH (about $78 times 80$ m):
  $ (partial cal(L)) / (partial t) = D nabla^2 cal(L) - k (cal(L) - L_"base") + alpha f, #h(2em) f = beta_0 + beta_1 N + beta_2 S $

  #text(15pt)[
    - $D$: diffusion (congestion spreading) · $k$: relaxation toward $L_"base"$ · $f$: source driven by occupancy $N$ and signal $S$
    - Initial field $cal(L)^0$ by inverse-distance weighting from the two rooms; $D, beta_0, beta_1, beta_2$ by least squares on a training day ($D >= 0$); $k = 0.05$ min#super[−1] and $alpha = 1$ fixed
  ]

  *Crank–Nicolson* ($Delta t = 15$ min, 5-point Laplacian $nabla_h^2$, no-flux boundary):
  #text(15pt)[
    $ (I - 1/2 D Delta t nabla_h^2 + 1/2 k Delta t I) cal(L)^(n+1) = (I + 1/2 D Delta t nabla_h^2 - 1/2 k Delta t I) cal(L)^n + Delta t (k L_"base" + alpha f^(n+1\/2)) $
  ]
  #text(15pt, fill: muted)[Each step is a sparse SPD system, solved iteratively (Jacobi and Jacobi-preconditioned CG, checked against a direct solve).]
]

// =====================================================================
// 04 Results: Q1
// =====================================================================
#section("04", "Results: Prediction")

#slide[#tag[Q1a] Fitted Model (All 118 Readings)][
  #figure(img("fig02_fitted-vs-measured.png", width: 100%),
    caption: [Figure 2. Fitted vs measured latency, download, and upload (colour = room, hollow = Linux).])
  #v(-0.3em)
  $ hat(L) = 32.82 + 0.012 t + 9.23 r + 0.18 S + 0.94 N + 26.57 d quad ("ms") $
  #align(center, text(14pt)[Latency $R^2 = 0.48$, RMSE 15.4 ms · Download $R^2 = 0.48$, RMSE 24.1 Mbps · Upload $R^2 = 0.12$, RMSE 17.5 Mbps])
]

#slide[#tag[Q1a] Does It Predict an Unseen Day?][
  #grid(columns: (1fr, 1.1fr), column-gutter: 0.8cm, align: horizon,
    figure(img("fig03_heldout-error-vs-mean.png", width: 100%),
      caption: [Figure 3. Error cut vs guessing the training-day mean.]),
    [
      #set text(15.5pt)
      #callout[
        *Latency: partly predictable.* Beats the mean by *19%* (Fri → Wed, 17.2 vs 21.2 ms) and *17%* (Wed → Fri, 19.4 vs 23.3 ms), though not in every room.
      ]
      #callout(fill: grey-light)[
        *Throughput: not reliably.* Download is only 17% / 6% better; upload is *worse than the mean* in both splits.
      ]
      With other variables equal: Wellness is *~9 ms* slower than Serials, each extra person adds *~0.9 ms*, the Linux device adds *~27 ms*, time adds only ~0.7 ms per hour.
    ],
  )
]

#slide[#tag[Q1a] QR Is Correct and Catches a Modelling Mistake][
  #figure(img("fig04_qr-R-diagonal.png", width: 82%),
    caption: [Figure 4. $|R_(i i)|$ for two designs of $A$ (log scale).])
  #grid(columns: (1fr, 1fr), column-gutter: 0.8cm,
    text(15pt)[
      - Fixed room $(x, y)$: columns $1, x, y$ are dependent, so $|R_(44)| = 0$ (rank 5) and back substitution would divide by zero.
      - Room and device indicators keep full rank 6.
    ],
    text(15pt)[
      - Weights match `numpy.linalg.lstsq` to $approx 10^(-14)$.
      - $norm(Q^T Q - I)_F approx 1.3 times 10^(-14)$, $norm(A - Q R)_F \/ norm(A)_F approx 8.8 times 10^(-16)$.
    ],
  )
]

#slide[#tag[Q1a] Reading the Weights with Care][
  #v(0.3cm)
  - *Signal strength has the wrong sign* (+0.18 ms per dBm for latency, −2.77 Mbps per dBm for download). Signal barely varied (s.d. 2.8 dB), so these weights are poorly determined.
  - *The device weight is confounded.* Linux was only used at Wellness in the afternoon, so $d$ also absorbs any real Wellness-afternoon effect. In the throughput models it is not a device effect at all.
  - *Linear and additive only:* a straight-line time trend, no room-specific effects, no standard errors.
  #v(0.3cm)
  #callout(fill: green-light)[
    *$H_(a_1)$:* supported in the predictive sense for latency (beats the mean on the held-out day). The throughput models give no evidence against $H_0$.
  ]
]

#slide[#tag[Q1b] Truncated SVD: Choosing the Rank][
  The rank-$k$ approximation keeps the first $k$ modes. By *Eckart–Young*, for any $k$ it has the smallest Frobenius error among rank-$k$ approximations of the centered matrix.

  #grid(columns: (1.1fr, 1fr), column-gutter: 0.6cm, align: horizon,
    [
      #svd-table(
        columns: (auto, 1fr, 1fr),
        [*Rank $k$*], [*Centered energy retained*], [*Relative error*],
        [1], [56.9%], [65.7%],
        table.cell(fill: maroon-light)[*2 (selected)*], table.cell(fill: maroon-light)[*79.8%*], table.cell(fill: maroon-light)[*44.9%*],
        [3], [95.0%], [22.5%],
        [4], [100.0%], [0.0%],
      )
      #v(0.2em)
      #set text(14.5pt)
      - Rank 2 is a compact two-pattern summary, but its 44.9% error means it does not closely reproduce every cell.
      - Rank 3 retains 95.0% and lowers the error to 22.5%.
    ],
    figure(img("fig05_svd-energy.png", width: 100%),
      caption: [Figure 5. Variation per SVD pattern.]),
  )
]

#slide[#tag[Q1b] Truncated SVD: Two-Day Finding][
  At S7 (3 PM), the adjusted mean latency is *higher at Wellness than at Serials on both collection dates*:

  #v(0.3em)
  #align(center, svd-table(
    columns: (auto, 1fr, 1fr, 1fr),
    [*Date*], [*Serials (ms)*], [*Wellness (ms)*], [*Difference (ms)*],
    [Nov 27 (Fri)], [57.33], [77.66], [20.33],
    [Dec 9 (Wed)], [45.00], [52.56], [7.56],
  ))
  #v(0.3em)
  #set text(15.5pt)
  - This repeated direction is consistent with the leading mode, where S7 has the largest-magnitude time weight and Friday Wellness has the strongest room–date weight.
  - The size of the difference changed across the two dates. SVD describes these measurements; it does not test statistical significance or identify causes. More collection dates are needed to assess whether the pattern persists.
]

// =====================================================================
// 05 Results: Q2
// =====================================================================
#section("05", "Results: Latency Map")

#slide[#tag[Q2] Predicted Latency Across AECH][
  #figure(img("fig06_pde-latency-maps.png", width: 76%),
    caption: [Figure 6. Spatial latency map for AECH at 9 AM, 12 NN, and 3 PM (trained on Wednesday, run on Friday).])
  #v(-0.2em)
  Calibrated model:
  $ (partial cal(L)) / (partial t) = 7.026 times 10^(-16) nabla^2 cal(L) - 0.05 (cal(L) - 49.59) + f, #h(1.5em) f = 8.195 - 0.04564 N + 0.1278 S $
  #text(14pt, fill: muted)[$D approx 0$ (the bound $D >= 0$ is active), so in practice each point relaxes toward its source term; the structure between rooms comes from the interpolated initial field.]
]

#slide[#tag[Q2] Where and When Is Latency Lowest?][
  #grid(columns: (1fr, 1.35fr), column-gutter: 0.8cm, align: horizon,
    figure(img("fig07_pde-3d-latency-12pm.png", height: 8.6cm),
      caption: [Figure 7. 3D latency map for AECH at 12 PM.]),
    [
      #set text(15.5pt)
      - *Lowest latency changes by time:* Wellness is lower until about 12:45 PM; Serials from 1 PM (afternoon low *43.6 ms at 2:15 PM*).
      - The global minimum (38.0 ms, Wellness, 9 AM) is just the *initial reading*, so the model did not discover it.
      - Corner minima are IDW boundary artifacts. Only two rooms are measured: other map colours are *interpolations*, not measurements.
    ],
  )
]

#slide[#tag[Q2] Is the PDE Accurate?][
  #grid(columns: (1fr, 1fr), column-gutter: 0.8cm,
    callout(fill: green-light)[
      *The numerics work.*
      #set text(15pt)
      - Crank–Nicolson is second order in $Delta t$ (error ratio ≈ 4.1–4.4 per halving) and converges in $h$
      - Iterative solves agree with a direct solve to $10^(-8)$ ms
      - Discretization error ≈ 0.15 ms, far below the model error
    ],
    callout(fill: grey-light)[
      *The model is only partly accurate.*
      #set text(15pt)
      - Wed → Fri: RMSE *17.1* vs 19.7 ms for the other-day mean (better)
      - Fri → Wed: *21.4* vs 19.7 ms (worse)
      - Picks the better room in only 57–64% of time slots
    ],
  )
  #v(0.3cm)
  #text(15pt)[
    - $beta_1 < 0$ (more people, lower latency) contradicts Q1a and should not be interpreted; the PDE has no device variable, so the Wellness afternoon rise may be the Linux offset.
    - *$H_(a_2)$:* consistent in a computational sense (it ranks the rooms over the day), but not statistically supported.
  ]
]

// =====================================================================
// 06 Conclusions
// =====================================================================
#section("06", "Conclusions")

#slide[Conclusions][
  #v(0.2cm)
  #set list(spacing: 0.95em)
  - #tag[Q1a] *Latency is partly predictable; throughput is not.* Householder QR is stable and accurate, and it detects dependent inputs.
  - #tag[Q1b] *Two SVD patterns keep 79.8%* of the variation; Wellness is slower than Serials at 3 PM on both dates.
  - #tag[Q2] *The PDE runs stably and ranks the two rooms over the day* (Wellness before ~12:45 PM, Serials after 1 PM), but is not reliably better than a constant baseline; $D approx 0$ with only two measured spots.
  - *Results are limited to two rooms and two days.* The Wellness afternoon rise coincides with the switch to the Linux laptop.
]

#slide[Recommendations for Future Work][
  #v(0.4cm)
  - Use *one measuring device* (or one per room for the whole day) and fixed measurement spots.
  - Collect *more days*, covering each day of the week, and *more rooms*, so day-of-week and spatial effects (and $D$) can be estimated.
  - Record room positions from a *floor plan* instead of GPS.
  - Measure occupancy and throughput consistently to *avoid imputation*.
]

#slide[References][
  #set text(12.5pt)
  #set par(hanging-indent: 1.5em, leading: 0.5em)
  #set block(spacing: 0.85em)

  Eckart, C., & Young, G. (1936). The approximation of one matrix by another of lower rank. _Psychometrika, 1_(3), 211–218. https://doi.org/10.1007/BF02288367

  Ghafar, A. A., Kassim, M., Ya'acob, N., Mohamad, R., & Rahman, R. A. (2020). QoS of Wi-Fi performance based on signal strength and channel for indoor campus network. _Bulletin of Electrical Engineering and Informatics, 9_(5), 2097–2108. https://doi.org/10.11591/eei.v9i5.2251

  Householder, A. S. (1958). Unitary triangularization of a nonsymmetric matrix. _Journal of the ACM, 5_(4), 339–342. https://doi.org/10.1145/320941.320947

  Ilo, S. F., Nwanebu, O. T., & Nnamdi, H. I. (2026). Effect of network congestion on wireless data transmission. _Iconic Research and Engineering Journals, 10_(2), 3613–3622. https://doi.org/10.64388/irev10i2-1722722

  Sultan, J. M., Osmadi, I. A., & Manap, Z. (2022). Real-time Wi-Fi network performance evaluation. _International Journal of Informatics and Communication Technology (IJ-ICT), 11_(3), 193–205. https://doi.org/10.11591/ijict.v11i3.pp193-205

  Yang, Y., Huang, Q., Liu, Y., Huang, X., Zhang, L., Tian, J., Wang, L., Tian, C., Dou, W., & Chen, G. (2025). APCC: Active precise congestion control for campus wireless networks. _Computer Networks, 270_, 111565. https://doi.org/10.1016/j.comnet.2025.111565
]

// =====================================================================
// Closing
// =====================================================================
#pagebreak(weak: true)
#page(footer: none)[
  #align(center + horizon)[
    #text(40pt, weight: "bold", fill: maroon)[Thank You!]
    #v(0.3em)
    #text(22pt, fill: muted)[Questions?]
  ]
]
