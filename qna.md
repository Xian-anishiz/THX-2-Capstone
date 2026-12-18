# Question 1:

Hello! In Q2, you fixed the relaxation rate k = 0.05 and alpha = 1 while fitting D and the Beta parameters by least squares. What made you fix/choose k = 0.05, and did you check if letting k possibly be fitted by some numerical method too affects D collapsing to zero?

Thank you!

## Answer

Thanks for the question!

**Why k = 0.05?** k describes how quickly a latency spike fades back to the normal level. We chose k = 0.05 per minute because it means a spike mostly fades within about 20 minutes. That seemed reasonable next to our 15-minute gap between readings. It was a judgment call, not a value measured from the data. We list it as a limitation ("hand-set constants") in the paper.

**Why α = 1?** α only scales the source term, and the β values already set how big that term is. If α were doubled, the fit would just halve every β and the model would give the same predictions. The data can't tell α and the β values apart, so we fixed α = 1 and let the β values set the scale.

**Did we try fitting k?** We hadn't when we submitted, so we ran the check after your question. It's now in the notebook (Section 6.3, "Sensitivity check"). We used the same least-squares setup and tried it with each day as the training day:

- **With k fixed at different values** (0, 0.01, 0.02, 0.05, 0.1, 0.2, 0.5, 1), D was zero every time, on both days. Changing k only changed the β values.
- **With k fitted alongside D and the β values**, k also went to zero. In other words, the data didn't support the "fade back to normal" effect either.
- **Without the D ≥ 0 rule**, the fit gave a negative D (about −3.3 m²/min when trained on Wednesday, −2.2 on Friday). That is physically meaningless: it would mean the two rooms' latencies push away from each other instead of evening out. The D ≥ 0 rule simply clips this to zero.

**So choosing k is not what makes D go to zero. The data is.** D measures how much latency "spreads" between nearby areas. To see spreading, you need several measured spots close together. We only measured two rooms. Also, the gap in latency between those two rooms had almost no relationship with how latency changed over the next 15 minutes (correlation about −0.03 on Wednesday and −0.21 on Friday). With nothing for D to explain, the fit sets it to zero. Changing or fitting k doesn't fix that. More measurement points (and more days) would.


# Question 2:

Hello! I would like some elaborations on the dates vhosen by the team, do you guys think that certain dates in the data collection also factors in the wifi speed? Additionally, for your results in q1a, you guys mentioned that each person adds ~0.9 ms in latency. Can you guys elaborate on how this was founded based on your latency formula? Thank you)

## Answer

Thanks for the question!

**Why these dates?** We collected on Friday, November 27 and Wednesday, December 9, 2026. **[TEAM: add the reason the dates were chosen, e.g. class schedules / room availability.]** Having two different days also let us train the model on one day and test it on the other.

**Does the date affect Wi-Fi speed?** Probably yes, a bit, but two days isn't enough to say for sure. To compare fairly, we looked only at readings from the same laptop (Windows):

| Room | Avg. latency, Fri Nov 27 | Avg. latency, Wed Dec 9 |
|---|---|---|
| Serials | 51 ms | 42 ms |
| Wellness | 48 ms | 45 ms |

Friday was slower in both rooms. We also tried adding a "which day" switch to the latency formula. With everything else held equal, it said Friday was about 7 ms slower. Upload speed was also clearly higher on Friday, while download speed was about the same on both days.

The catch is that we have exactly one Friday and one Wednesday. A difference between them could be because it's a Friday, or simply because of something that happened that day (an event, network maintenance, more people streaming, and so on). With one day each, we can't tell those apart. That's why our paper lists "day of week" as a limitation, and why we used the second day to test the model instead of as a variable in it. Collecting over more weeks would answer this properly.

**Where does "each person adds ~0.9 ms" come from?** It's read straight off the latency formula from Q1a:

L̂ = 32.82 + 0.012·t + 9.23·r + 0.18·S + **0.94·N** + 26.57·d  (in ms)

N is the estimated number of people nearby. Each variable has its own weight, found by least squares (Householder QR): the weights that make the formula's predictions as close as possible to our 118 measurements. The weight on N is 0.94. So if you take two situations that are the same in everything else (same time, same room, same signal, same laptop) but one has **one more person nearby**, the formula predicts about **0.94 ms more latency**. For example, 10 extra people means about 9 ms more.

How much to trust that number:

- **It held up on each day separately.** Fitting the formula on Friday only gives 0.93 ms per person, and on Wednesday only 0.74 ms. So the direction (more people, slower) is consistent.
- **"Everything else held equal" matters.** If you look at the number of people alone, the link is very weak, because the busier room (Serials) also happens to be the faster room. The formula separates those effects. That's why the 0.94 only makes sense together with the other terms.
- **It's an estimate, not an exact rule.** N was counted by eye, it only ranged from 1 to 26 people, and with a "which day" switch added the weight drops to about 0.7 ms. So read it as "roughly 0.7–0.9 ms per extra person, in these two rooms," not as a law of Wi-Fi.


# Question 3:

## Answer