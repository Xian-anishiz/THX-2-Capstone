// THX-2 Capstone — presentation script (max 15 minutes)
// Follows slides.typ slide by slide. Slide numbers match the compiled deck.
// Timing assumes ~140 words per minute (about 1,960 spoken words, ≈ 14 min; ≈ 15 min at a slower 130 wpm).

#let maroon = rgb("#7b1113")
#let maroon-light = rgb("#fbf3f3")
#let muted = rgb("#666666")

#set document(title: "THX-2 Capstone: Presentation Script", author: "THX-2")
#set page(paper: "a4", margin: (x: 2.2cm, y: 2.2cm), numbering: "1")
#set text(font: "New Computer Modern", size: 11.5pt)
#set par(justify: true, leading: 0.7em)
#show heading.where(level: 1): it => block(below: 0.8em, text(18pt, fill: maroon, it))
#show heading.where(level: 2): it => block(above: 1.4em, below: 0.6em, text(13pt, fill: maroon, it))

#let speakers = (
  ace: "Ace Zeus Rimo",
  kent: "Christian Kent Nario",
  josh: "Josh Rylie Patiño",
  kylian: "Kylian Buton",
  prince: "Prince Sydric Sandig",
)

// One block per slide: slide numbers, title, speaker, target time, spoken text.
#let part(slides, title, who, time, body) = block(
  width: 100%, breakable: true, above: 1em, below: 1em,
)[
  #block(fill: maroon-light, inset: (x: 0.6em, y: 0.45em), radius: 3pt, width: 100%)[
    #text(weight: "bold", fill: maroon)[Slide #slides · #title]
    #h(1fr) #text(10pt)[*#speakers.at(who)* · #time]
  ]
  #pad(left: 0.6em, body)
]

#let cue(body) = text(fill: muted, style: "italic")[[#body]]
#let handoff(who) = align(right, text(10pt, fill: muted, style: "italic")[→ hand over to #speakers.at(who)])

= Presentation Script
#text(fill: muted)[Spatiotemporal Modeling and Optimization of Campus Wi-Fi Congestion via Reaction-Diffusion PDEs and Low-Rank Linear Systems · Team THX-2 · CS 138]

== Speaking order and time budget

#table(
  columns: (auto, 1fr, auto, auto),
  stroke: 0.5pt + rgb("#cccccc"),
  inset: 0.5em,
  table.header([*Speaker*], [*Parts*], [*Slides*], [*Time*]),
  [Ace Zeus Rimo], [Opening, background, research questions; Q1b method and results], [1–5, 13, 20], [≈ 3:35],
  [Christian Kent Nario], [Data collection, device effect, deviations; pipeline overview; Q2 accuracy], [6–11, 24], [≈ 3:30],
  [Josh Rylie Patiño], [Q1a method and all Q1a results], [12, 15–19], [≈ 3:15],
  [Kylian Buton], [Q2 method; recommendations and closing], [14, 27–29], [≈ 1:45],
  [Prince Sydric Sandig], [Q2 latency maps and lowest latency; conclusions], [21–23, 25–26], [≈ 2:00],
  table.hline(stroke: 1pt),
  [], [*Total*], [], [*≈ 14:00*],
)

#text(10pt, fill: muted)[Section divider slides (3, 6, 10, 15, 21, 25) are clicked through by whoever is speaking next. Grey italic text in brackets is a stage cue, not something to read aloud. Say symbols in words: "R squared", "kappa of A", "D greater than or equal to zero".]

#pagebreak()

// =====================================================================
= Script

// ---------- Opening ----------
#part("1–2", "Title, Contents", "ace", "0:25")[
  Good morning/afternoon. We are Team THX-2: Kylian, Kent, Josh, Prince, and I'm Ace. Our capstone is about Wi-Fi congestion here on campus: how DILNET performance changes across rooms and across the day, and whether the methods from CS 138 can model that well enough to tell students *when and where* to connect.

  #cue[Click to Contents.] We'll go through the background, our data, the methods, the results for each research question, and our conclusions.
]

#part("3–4", "Background", "ace", "0:40")[
  Students in the Alumni Engineering Centennial Hall, or AECH, rely heavily on DILNET for classes, research, and communication. When demand exceeds capacity, the network congests: latency goes up and throughput goes down. Earlier studies show that indoor Wi-Fi quality depends on several things at once: signal strength, the surroundings, and how many people are connected.

  So in AECH, the experience can change with *where* you sit, *when* you connect, and *how many* people are around you. Our goal was to measure that variation in two AECH rooms and test whether numerical linear algebra and PDEs can model it. Our focus is on whether the methods are suitable and correctly implemented, not on the raw numbers from a small dataset.
]

#part("5", "Research Questions & Hypotheses", "ace", "0:35")[
  We have two research questions. Question 1 is prediction: how accurately can we predict DILNET performance from time of day, location, signal strength, and occupancy? Question 2 is optimization: can we estimate latency across times and locations and find where and when it is lowest?

  Our null hypothesis is that these variables give no predictive information. H-a-one says an NLA model predicts a *held-out day* better than simply guessing the training-day mean. H-a-two says a PDE model can estimate latency and identify the lowest-latency times and places. Kent will now walk you through our data.
  #handoff("kent")
]

// ---------- Data ----------
#part("6–7", "Data Collection", "kent", "0:50")[
  We collected *118 readings* using a custom Python script, every 15 minutes from 9 AM to 4 PM, in two rooms: Serials and the Wellness Room. We did this on two days, Friday November 27 and Wednesday December 9.

  Each reading records latency from 30 pings, download and upload throughput, signal strength in dBm, and the number of people nearby. We also recorded packet loss, but only 5 of the 118 readings were non-zero, all exactly 3 percent, which is one lost ping. That is too sparse for a regression, so we report it as a count instead.

  The chart shows the hourly mean latency for each room and day. You can already see that the rooms trade places during the day.
]

#part("8", "A Device Effect in the Data", "kent", "0:40")[
  While cleaning the data we found something important. From about 1:15 PM on Friday and 12:30 PM on Wednesday, the Wellness readings were taken on a Linux laptop instead of Windows.

  On Windows, *both* rooms average 46.4 milliseconds. The Linux readings average 80.4, about 34 milliseconds higher. If we ignored this, a model would blame the room or the time of day for what is really the device. So our model includes a *device indicator* $d$: 1 for Linux, 0 for Windows.
]

#part("9", "Deviations from the Proposal", "kent", "0:35")[
  This led to a few changes from our proposal. Indoor GPS turned out to be mostly noise: readings scatter by tens of metres and five rows are 170 to 560 metres away. So we replaced the $x, y$ coordinates with a simple room indicator. We added the device OS as a covariate, dropped packet loss as a target, and dropped TLC as a location.

  We kept every row, and we report the rest as limitations: 20 imputed throughput values, a speed-test server that changes automatically, access-point switches, and only one Friday and one Wednesday. That last point is why we use the second day for validation.
]

#part("10–11", "Pipeline Overview", "kent", "0:30")[
  #cue[Click through the section divider.] Here is the whole pipeline. From the 118 readings we build three things: a feature matrix for Question 1a, solved with Householder QR; a 4-by-7 matrix of hourly means for Question 1b, analysed with a truncated SVD; and occupancy and signal per room for Question 2, which drives a Crank–Nicolson PDE. Everything is then validated on a day the model did not see. Josh will start with Question 1a.
  #handoff("josh")
]

// ---------- Methods ----------
#part("12", "Q1a Method: Least Squares via Householder QR", "josh", "0:45")[
  For Question 1a, we fit one linear model for each target (latency, download, and upload) using six columns: an intercept, time $t$, the room indicator $r$, signal $S$, occupancy $N$, and the device indicator $d$. With 118 readings and 6 unknowns, that's an overdetermined system $A w approx b$.

  We factor $A$ with Householder reflections. Each reflector zeroes one column below the diagonal, giving $A = Q R$, and then we solve $R w = Q^T b$ by back substitution. One factorization serves all three targets.

  Why not the normal equations? Our $A$ has a condition number of about $2 times 10^4$. The normal equations would square that to about $4.6 times 10^8$; QR keeps it at $2 times 10^4$. Ace will now explain the method for Question 1b.
  #handoff("ace")
]

#part("13", "Q1b Method: Truncated SVD", "ace", "0:40")[
  Question 1b asks a different thing: what room-and-time patterns repeat? We build a 4-by-7 matrix $X$. The rows are Serials and Wellness on each of the two days, and the columns are the hours from 9 AM to 3 PM. Before averaging, we shift the Linux readings down by the 26.57 milliseconds from Josh's model, so every cell is on the Windows reference.

  We subtract the grand mean and take the SVD. Keeping the top $k$ singular values gives the best rank-$k$ approximation, by the Eckart–Young theorem, and the singular values tell us how much variation each pattern explains. Kylian will now explain the PDE.
  #handoff("kylian")
]

#part("14", "Q2 Method: Reaction-Diffusion PDE", "kylian", "1:15")[
  For Question 2 we model latency as a field over the whole floor, on a 30-by-30 grid covering about 78 by 80 metres. The PDE has three parts. A diffusion term, $D$ times the Laplacian, lets congestion spread to neighbouring areas. A relaxation term pulls latency back toward a baseline at rate $k$. And a source term $f$ is driven by occupancy and signal strength.

  We only measured two rooms, so the starting field is built by inverse-distance weighting between them. $D$ and the betas are fitted by least squares on one day, with $D$ kept non-negative; $k$ and alpha are fixed at 0.05 and 1.

  We step forward in time with Crank–Nicolson using 15-minute steps, matching our data. Crank–Nicolson is unconditionally stable and second-order accurate in time. Each step gives a sparse, symmetric positive-definite system, which we solve iteratively with Jacobi and Jacobi-preconditioned conjugate gradients, and we checked both against a direct solve. Josh will now present the results for Question 1a.
  #handoff("josh")
]

// ---------- Results Q1a ----------
#part("15–16", "Q1a Fitted Model", "josh", "0:45")[
  #cue[Click through the section divider.] Here is the fitted latency model: 32.82, plus 0.012 times $t$, plus 9.23 times $r$, plus 0.18 times $S$, plus 0.94 times $N$, plus 26.57 times $d$, in milliseconds.

  On all 118 readings, latency has an R squared of 0.48 with an RMSE of 15.4 milliseconds. Download is similar at 0.48, but upload is only 0.12. Each dot is one reading: orange is Wellness, blue is Serials, and hollow dots are the Linux readings.
]

#part("17", "Q1a Held-out Day", "josh", "0:45")[
  But fitting the training data isn't prediction. So we trained on one day and predicted the other, in both directions, and compared against just guessing the training-day mean.

  For latency, the model beats the mean by 19 percent from Friday to Wednesday and 17 percent the other way. So latency is *partly* predictable. For throughput, download is only 17 and 6 percent better, and upload is *worse* than the mean in both splits.

  Holding everything else equal, Wellness is about 9 milliseconds slower than Serials, each extra person adds about 0.9 milliseconds, and the Linux device adds about 27.
]

#part("18", "Q1a QR Check", "josh", "0:35")[
  QR also caught a modelling mistake for us. When we first gave each room a fixed $x, y$ coordinate, the columns 1, $x$, and $y$ became linearly dependent. You can see it on the left: one diagonal entry of $R$ is zero, so back substitution would divide by zero. With room and device indicators, on the right, $A$ has full rank.

  We also confirmed our implementation: the weights match NumPy's `lstsq` to about $10^(-14)$, and $Q^T Q = I$ and $A = Q R$ hold to rounding error.
]

#part("19", "Q1a Reading the Weights", "josh", "0:30")[
  A few cautions. The signal-strength weight has the wrong sign, but signal only varied by about 3 dB, so it isn't reliable. The device weight also absorbs any real Wellness-afternoon effect, because Linux was only used there. So H-a-one is supported for latency in the predictive sense, while the throughput models give no evidence against the null. Ace will now present the results for Question 1b.
  #handoff("ace")
]

// ---------- Results Q1b ----------
#part("20", "Q1b Patterns", "ace", "0:55")[
  On the left is our device-adjusted matrix, with a grand mean of 47.64 milliseconds. On the right is how much variation each pattern explains. The first pattern explains 56.9 percent; two patterns together explain *79.8* percent, and three explain *95.0*.

  Rank 2 is a compact summary, but it still has a 44.9 percent relative error, so we don't present it as a close reconstruction. The strongest pattern is driven by the 3 PM hour and by Friday Wellness. And at 3 PM, Wellness was slower than Serials on *both* days: 77.66 versus 57.33 milliseconds on Friday, and 52.56 versus 45.00 on Wednesday. Prince will now present the results for Question 2.
  #handoff("prince")
]

// ---------- Results Q2 ----------
#part("21–22", "Q2 Latency Maps", "prince", "0:45")[
  #cue[Click through the section divider.] These are the PDE's latency maps for AECH at 9 AM, 12 noon, and 3 PM. Blue is low latency and red is high. Below is the calibrated model.

  Notice that $D$ came out at about $7 times 10^(-16)$, which is essentially zero: the fit hit the lower bound. So in practice each point just relaxes toward its own source term. The shapes between the rooms come from the interpolated starting field, not from measurements.
]

#part("23", "Q2 Where and When Is Latency Lowest?", "prince", "0:45")[
  Now for the optimization question. The lower-latency room changes during the day: Wellness is lower until about 12:45 PM, and Serials is lower from 1 PM, reaching an afternoon low of 43.6 milliseconds at 2:15 PM.

  We want to be honest about two things. The overall minimum, 38 milliseconds at Wellness at 9 AM, is just the first reading we fed in, so the model didn't discover it. And the minima in the map corners are interpolation artifacts. Only the two rooms are measured. Kent will now go over the PDE's accuracy.
  #handoff("kent")
]

#part("24", "Q2 Accuracy", "kent", "0:45")[
  The numerics work. Crank–Nicolson shows second-order convergence in time, with the error dropping about four times per halving of the step. The iterative solvers agree with a direct solve to $10^(-8)$ milliseconds, and the discretization error is about 0.15 milliseconds.

  The *model*, though, is only partly accurate. Trained on Wednesday and run on Friday, its RMSE is 17.1 versus 19.7 for the mean, which is better. The other way it's 21.4 versus 19.7, which is worse. It picks the better room in only 57 to 64 percent of time slots. So H-a-two holds computationally, since the model ranks the rooms over the day, but it isn't statistically supported. Prince will now give our conclusions.
  #handoff("prince")
]

// ---------- Conclusions ----------
#part("25–26", "Conclusions", "prince", "0:50")[
  #cue[Click through the section divider.] To sum up. For Question 1a, latency is partly predictable and throughput is not, and Householder QR proved stable, accurate, and good at catching dependent inputs. For Question 1b, two SVD patterns capture about 80 percent of the variation, and Wellness was slower than Serials at 3 PM on both days. For Question 2, the PDE runs stably and ranks the two rooms over the day, but with only two measured spots it isn't reliably better than a constant baseline.

  All of this is limited to two rooms and two days, and the Wellness afternoon rise coincides with the switch to the Linux laptop. Kylian will now give our recommendations.
  #handoff("kylian")
]

#part("27–29", "Recommendations, References, Closing", "kylian", "0:45")[
  To get a stronger answer, future work should use a single measuring device and fixed spots, collect more days covering every day of the week, measure more rooms so that the diffusion term can actually be estimated, take room positions from a floor plan instead of GPS, and measure occupancy and throughput consistently so nothing has to be imputed.

  #cue[Click to References, then to Thank You.] Our references are on this slide. Thank you for listening. We're happy to take your questions.
]
