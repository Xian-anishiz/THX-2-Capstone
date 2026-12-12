// How the data-review fixes change the THX-2 math models
// Compile: typst compile math-model-changes.typ

#set document(title: "THX-2: How the data-review fixes change the math models")
#set page(paper: "a4", margin: 2cm, numbering: "1")
#set text(size: 10.5pt)
#set heading(numbering: "1.1")
#set math.equation(numbering: "(1)")
#show table: set text(size: 9.5pt)

#let note(body) = block(
  fill: luma(240), inset: 8pt, radius: 3pt, width: 100%, body,
)

#align(center)[
  #text(size: 16pt, weight: "bold")[How the data-review fixes change the math models]
  #v(2pt)
  THX-2 · CS 138 Capstone · December 12, 2026
]

This note works through four changes from the Project and Data Review:
+ a *room indicator* in place of the $x, y$ GPS columns,
+ a *device indicator* for the Windows→Linux switch,
+ removing *duplicate rows*,
+ dropping *packet loss* as a regression target.

For each change it shows what happens to the math in all three parts of the study: the least-squares regression (Q1a), the truncated SVD (Q1b) and the reaction–diffusion PDE (Q2). The figures come from the four data tabs (118 rows) as they stand.

= Notation and the facts behind the changes

Samples are indexed $i = 1, dots, m$. Each sample has time $t_i$ (minutes after midnight), GPS coordinates $x_i, y_i$, signal strength $S_i$ (dBm), occupancy $N_i$, and the targets: latency $L_i$, download $T_(d,i)$, upload $T_(u,i)$ and packet loss $P_i$. We add two 0/1 indicator variables:

$ r_i = cases(1 & "if sample" i "was taken in Wellness", 0 & "if it was taken in Serials") quad quad
  d_i = cases(1 & "if sample" i "was measured on Linux", 0 & "if it was measured on Windows") $

#table(
  columns: (auto, 1fr),
  stroke: 0.5pt + luma(180),
  [*Issue*], [*What the data shows*],
  [GPS], [Median room positions: Serials $(-1.2, -39.5)$ m and Wellness $(11.7, 4.7)$ m. Wellness readings still span $x in [-242, 14]$ m and $y in [-20, 504]$ m.],
  [Device], [Average latency: Serials (all Windows) 46.4 ms; Wellness on Windows *46.4 ms*; Wellness on Linux *80.4 ms*. Linux is used only at Wellness, from 13:15 on Friday and from 12:31 on Wednesday.],
  [Duplicates], [Friday Serials 13:30 and 13:47 copy 13:05 and 13:17. Wednesday Serials 12:15, 12:30 and 12:45 copy 12:00 (flagged `slot_row_imputed = yes`).],
  [Packet loss], [113 of 118 readings are 0%. The other 5 are all exactly 3% (1 of 30 pings).],
)

= Q1a: Least squares via Householder QR

== The current model

$ B_k (t, x, y, S, N) = w_0 + w_1 t + w_2 x + w_3 y + w_4 S + w_5 N, quad k in {L, T_d, T_u, P} $ <eq-old>

$ A = mat(1, t_1, x_1, y_1, S_1, N_1; dots.v, dots.v, dots.v, dots.v, dots.v, dots.v; 1, t_m, x_m, y_m, S_m, N_m) in bb(R)^(118 times 6), quad
  w_k = arg min_w norm(A w - b_k)_2, quad R_1 w_k = Q_1^T b_k . $

Measured: $op("rank")(A) = 6$ and $kappa(A) approx 2.1 times 10^4$. In-sample $R^2$ is $0.28$ (latency), $0.14$ (download) and $0.03$ (upload).

== Change 1: room indicator in place of $x, y$

*Why the current columns fail.* A reading's GPS coordinate is its room's fixed position plus noise:
$ x_i = overline(x)_("room"(i)) + epsilon_i^x, quad y_i = overline(y)_("room"(i)) + epsilon_i^y, $
where the noise $epsilon$ reaches hundreds of meters. Only the $overline(x)$ part says anything about where a reading was taken. So $w_2$ and $w_3$ end up fitted mostly to $epsilon$, the noise.

*Why one fixed coordinate per room does not work either.* Give every reading its room's median position. The columns then become
$ bold(x) = overline(x)_S dot bold(1) + (overline(x)_W - overline(x)_S) bold(r), quad
  bold(y) = overline(y)_S dot bold(1) + (overline(y)_W - overline(y)_S) bold(r). $
The three columns $bold(1), bold(x), bold(y)$ now lie in the two-dimensional space $op("span"){bold(1), bold(r)}$. Two values per room carry only one fact ("which room"), so $A$ loses a dimension:
$ op("rank")(A) = 5 < 6 . $
We checked this on the data: Householder QR gives $r_(44) = 0$ (to machine precision), and back substitution would divide by it.

*Fix.* Replace both columns with the single column $bold(r)$:
$ B_k = w_0 + w_1 t + w_2 r + w_3 S + w_4 N, quad A in bb(R)^(m times 5). $
Read $w_2$ as "how many ms (or Mbps) Wellness differs from Serials, with time, signal and occupancy held equal". On the data, the latency $R^2$ rises from $0.28$ to $0.39$ and $w_2 = 20.5$ ms.

== Change 2: device indicator

*The hidden variable.* What we record is the true latency plus a device offset $delta$:
$ L_i^"obs" = L_i^"true" + delta d_i, quad delta approx 80.4 - 46.4 = 34 "ms (raw difference)". $

*What happens if the model leaves $d$ out (omitted-variable bias).* Write the truth as $bold(b) = A bold(w) + delta bold(d) + bold(e)$. Least squares on $A$ alone then gives
$ hat(bold(w)) = (A^T A)^(-1) A^T bold(b) = bold(w) + underbrace((A^T A)^(-1) A^T bold(d), "regression of" d "on the columns of" A) dot delta . $
Linux readings happen only at Wellness ($r = 1$) and only in the afternoon (large $t$), so $bold(d)$ is strongly correlated with $bold(r)$ and $bold(t)$. Most of the device offset therefore gets blamed on $w_r$ ("Wellness is slow") and on $w_t$ ("afternoons are slow").

*Fix.* Add $bold(d)$ as a column:
$ B_k = w_0 + w_1 t + w_2 r + w_3 S + w_4 N + w_5 d, quad A in bb(R)^(m times 6). $
This $A$ still has full rank. Wellness has both Windows and Linux readings, and $d approx r dot bb(1)[t >= t_"switch"]$ is not a linear combination of $bold(1), bold(r), bold(t)$. The measured $kappa(A) approx 2.1 times 10^4$, about the same as before.

#table(
  columns: (auto, auto, auto, auto, auto),
  stroke: 0.5pt + luma(180),
  [*Latency model (118 rows)*], [$w_r$ (ms)], [$w_t$ (ms/min)], [$w_d$ (ms)], [$R^2$],
  [room indicator, no device], [20.5], [0.050], [—], [0.39],
  [room + device], [9.2], [0.012], [26.6], [0.49],
)

The device term absorbs about 27 ms. The "Wellness is slower" effect falls by more than half, and the time-of-day slope falls by a factor of 4. To make predictions or recommendations, set $d = 0$, which means "as measured on Windows", so every room and time is compared on the same device.

== Change 3: removing duplicate rows

Least squares adds up one squared error per row. A row that appears $c_i$ times therefore counts with weight $c_i$:
$ sum_i c_i (bold(a)_i^T bold(w) - b_i)^2 = norm(C^(1/2) (A bold(w) - bold(b)))_2^2, quad C = op("diag")(c_1, dots, c_m), $
and the solution solves $A^T C A bold(w) = A^T C bold(b)$ instead of $A^T A bold(w) = A^T bold(b)$. The current data has $c = 2$ for two Friday Serials readings and $c = 4$ for the Wednesday Serials 12:00 reading. Each copy also has a different, made-up timestamp, which bends the time slope $w_t$.

*Fix.* Drop the five copies, which sets $C = I$: $m = 118 -> 113$. On the full revised model we get $op("rank")(A) = 6$, $kappa(A) approx 2.1 times 10^4$, and $R^2 = 0.49$ (latency), $0.48$ (download) and $0.10$ (upload).

== Change 4: packet loss is no longer a regression target

$P_i in {0, 3}$, and it is 0 in 113 of 118 rows. A linear model $bold(a)_i^T bold(w)$ can only output a smooth value, so it predicts small numbers like $0.2%$ that never occur, and it can predict negative loss. Report the event count instead:
$ k = \#{i : P_i > 0} = 5, quad hat(p)_"reading" = 5 / 118 approx 4.2%, quad hat(p)_"ping" = 5 / (118 dot 30) approx 0.14%. $
The targets become $k in {L, T_d, T_u}$. Each one reuses the same factorization $A = Q R$: $R_1 bold(w)_k = Q_1^T bold(b)_k$.

== Q1a before and after

#table(
  columns: (auto, 1fr, 1fr),
  stroke: 0.5pt + luma(180),
  [], [*Before*], [*After*],
  [Model], [$w_0 + w_1 t + w_2 x + w_3 y + w_4 S + w_5 N$], [$w_0 + w_1 t + w_2 r + w_3 S + w_4 N + w_5 d$],
  [$A$], [$118 times 6$], [$113 times 6$],
  [Targets], [$L, T_d, T_u, P$], [$L, T_d, T_u$ (plus a count of $P$ events)],
  [Latency $R^2$], [0.28], [0.49],
)

= Q1b: Truncated SVD

Current: $X in bb(R)^(2 times 7)$, where $X_(j k)$ is the mean latency of room $j$ in hourly slot $k$ (Friday only). Center it, $X_c = X - mu$, factor $X_c = U Sigma V^T$, and keep rank 1: $X_c approx sigma_1 bold(u)_1 bold(v)_1^T$.

== Room indicator
The rows of $X$ are already the rooms, so the room is built into the matrix and $x, y$ are never used. *No change.* A natural extension is $X in bb(R)^(4 times 7)$ with one row per room and day. It tests whether the same time profile $bold(v)_1$ repeats on both days.

== Device indicator
The Linux readings fill whole cells: Wellness Friday $s_5$ (3 of 4 readings), $s_6$ and $s_7$, and Wellness Wednesday $s_4$ (2 of 3), $s_5$, $s_6$ and $s_7$. The device offset is added to exactly the "Wellness, afternoon" cells:
$ X^"obs" = X^"true" + delta D, quad D_(j k) = "share of Linux readings in cell" (j, k). $
Since $D$ itself looks like "Wellness × afternoon", the strongest pattern $sigma_1 bold(u)_1 bold(v)_1^T$ partly or mostly captures the device. Dropping the Linux readings would leave empty cells, and the SVD needs a complete matrix. *Fix:* correct each reading before averaging, using the device weight from Q1a:
$ tilde(L)_i = L_i - hat(w)_d d_i, quad tilde(X)_(j k) = "mean of" tilde(L)_i "in cell" (j, k), $
then center and factor $tilde(X)$ as before.

== Duplicate rows
Cell means are hardly affected. Friday Serials $s_5$ is $op("mean")(70, 63, 70, 63) = op("mean")(70, 63) = 66.5$ ms, so the Day 1 matrix $X$ is *unchanged*. Wednesday Serials $s_4$ stays 41 ms. Only the reading-count table changes (4 → 2 and 4 → 1). Drop the copies anyway so every section uses the same rows.

== Packet loss
The SVD doesn't use packet loss. *No change.* The 5 events can be shown as a room × slot count table.

= Q2: Reaction–diffusion PDE

Current model and calibration:
$ (partial cal(L)) / (partial t) = D nabla^2 cal(L) + f, quad f = beta_0 + beta_1 N(x, y, t) + beta_2 S(x, y, t), $
$ (L_j^(n+1) - L_j^n) / (Delta t) approx D w_(S W) (L_(j')^(n+1/2) - L_j^(n+1/2)) + beta_0 + beta_1 N_j^(n+1/2) + beta_2 S_j^(n+1/2), quad j in {S, W}, $
solved for $(D, beta_0, beta_1, beta_2)$ by Householder QR. Here $j'$ is the other room.

== Room indicator
The PDE lives on a map, so it needs real positions, and a 0/1 room column can't replace $x, y$ here. What carries over from Change 1 is to give each room *one fixed position* $bold(p)_S, bold(p)_W$, from the median of its clean readings or from a floor plan, and never use per-row GPS. The code already does this: `locs` is hard-coded, so the GPS noise never enters the PDE. The fix is only to state where $bold(p)_S, bold(p)_W$ come from, and that every value between the two rooms is the model's interpolation.

== Device indicator
The device offset is a *measurement* effect. It doesn't create congestion that spreads, so it belongs in the observation equation, not in the source term $f$:
$ L^"obs"_W (t) = cal(L)(bold(p)_W, t) + delta d(t). $
Putting it in $f$ would be wrong: a term $beta_3 d$ in $f$ makes $partial cal(L) \/ partial t$ larger for the whole Linux period, which turns a constant offset into a latency that keeps growing.

The offset currently damages the calibration. At the switch (Friday 13:06 → 13:15, Wednesday 12:14 → 12:31), the Wellness target $Delta L \/ Delta t$ jumps by about $hat(w)_d \/ Delta t approx 26.6 \/ 15 approx 1.8$ ms/min. Least squares has to explain that jump with $D$, $beta_1$ and $beta_2$.

*Fix:* correct the observations wherever they are used, with $tilde(L) = L^"obs" - hat(w)_d d$ and $hat(w)_d$ from Q1a:
- the calibration targets and midpoints,
- the validation comparison on the held-out day.
The initial condition $cal(L)^0$ (9:00, all Windows) is unaffected.

== Duplicate rows
After resampling to the 15-minute grid by $t$ (review item 6), the copies put fake values at fake times:
- Friday Serials becomes $70, 63, 70, 63$ ms, a fake oscillation that adds calibration rows with $Delta L \/ Delta t approx plus.minus 0.47$ ms/min.
- Wednesday Serials stays at 41 ms for 45 minutes, which adds rows with $Delta L = 0$.

*Fix:* drop the copies, then fill the 15-minute grid by linear interpolation between real readings, and say so in the notebook.

== Packet loss
The PDE models latency only. *No change.*

= Summary

#table(
  columns: (auto, 1fr, 1fr, 1fr),
  stroke: 0.5pt + luma(180),
  [*Change*], [*Q1a: least squares*], [*Q1b: SVD*], [*Q2: PDE*],
  [Room indicator], [Replace $x, y$ with $r$. Fixed per-room $x, y$ would make $A$ rank-deficient ($r_(44) = 0$).], [Already built in (rows are rooms). Extend to a $4 times 7$ room-by-day matrix.], [Not applicable: keep fixed positions $bold(p)_S, bold(p)_W$ and never use per-row GPS.],
  [Device indicator], [Add column $d$. It removes omitted-variable bias from $w_r$ and $w_t$. Predict with $d = 0$.], [Subtract $hat(w)_d d_i$ before building $X$.], [Correct the observations, not $f$. Removes a fake ~1.8 ms/min jump from calibration.],
  [Duplicate rows], [Changes the weights from $C != I$ to $C = I$; $m = 113$.], [$X$ unchanged; only the counts change.], [Removes fake oscillations and flat segments on the 15-minute grid.],
  [Packet loss], [Drop as a target; report $k = 5$ events.], [Not used.], [Not used.],
)

#note[
  *Order of work.* The device weight $hat(w)_d$ from Q1a is reused by Q1b and Q2, so do Q1a first (drop duplicates → room and device columns → fit), then pass $hat(w)_d$ to the SVD and PDE sections. Because Linux appears only at Wellness in the afternoon, $hat(w)_d$ is the best estimate this data allows, not a clean measurement. That limitation should be stated in Section 5.4.
]
