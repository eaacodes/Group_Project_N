# Decision Tracker

## Decision 1: Summarise goals scored and conceded by home vs away

**Date:** 3 Dec 2026


**First attempt:** `aggregate()` with mean and variance

```r
aggregate(cbind(goals_scored, goals_conceded) ~ home_away, data = a_m,
          FUN = function(x) round(c(mean = mean(x), var = var(x)), 2))
```

**Issue:** The output table is cluttered and hard to read.

---

**Final version:** Build the table from `tapply()` columns with clear labels

```r
goal_summary <- cbind(
  "Scored (mean)"   = tapply(a_m$goals_scored,   a_m$home_away, mean),
  "Scored (var)"    = tapply(a_m$goals_scored,   a_m$home_away, var),
  "Conceded (mean)" = tapply(a_m$goals_conceded, a_m$home_away, mean),
  "Conceded (var)"  = tapply(a_m$goals_conceded, a_m$home_away, var))
round(goal_summary, 2)
```

**Decision:** Report the mean and variance of goals scored and conceded, split by home and away, in a single labelled table.

## Decision 2: EDA figure

**Date:** 3 Dec 2026

**Options considered:** Points and lines by opponent position; bars grouped in fives; bars grouped in sixes; a home-v-away paired plot of goal difference.

**Issue:** Single positions have only one home and one away match each, so a plot by position is too noisy to read. Groups of five don't divide the 24-team league evenly.

---

**Final version:** Grouped bars by quarter of the table (6 places each), with the 8-0 shown as a dotted section

```r
a_m$quarter = cut(a_m$opponent_rank, breaks = c(0,6,12,18,24),
                  labels = c("1st-6th", "7th-12th", "13th-18th", "19th-24th"))
```

**Decision:** Use quarters of the league (24 ÷ 4 = 6 places), which shows both the home/away gap and the effect of opponent strength in one figure. The 8-0 is drawn dotted so its effect on the average is visible without hiding it.

## Decision 3: What to model

**Date:** 3 Dec 2026

**Options considered:** Match result (win/draw/loss); goal difference; goals scored only; goals scored and conceded together.

**Issue:** The result and goal difference throw away information (a 1-0 and a 4-0 count the same, or 3-2 and 1-0 give the same difference). Goals scored alone ignores defence.

---

**Final version:** Model goals scored and goals conceded together.

**Decision:** Goals keep the most information, and win/draw/loss probabilities can still be worked out from the fitted model.

---

## Decision 4: Model type

**Date:** 3 Dec 2026

**Options considered:** Negative binomial; ordinal model on win/draw/loss; linear model on goal difference; Poisson.

**Issue:** Negative binomial is only needed if the variance is much larger than the mean; an ordinal model loses the goal counts; a linear model treats goals as continuous.

---

**Final version:** Poisson model with a log link.

**Decision:** Goals are counts over a fixed time, and the Decision 1 table shows means and variances of similar size, as a Poisson model assumes. The log link keeps expected goals positive and gives effects as rate ratios, which are easy to explain to the club.

---

## Decision 5: One model, two rows per match

**Date:** 3 Dec 2026

**First attempt:** Two separate models, one for goals scored and one for goals conceded.

**Issue:** The brief allows one model per question, and two models can't test whether venue and opponent affect scoring and conceding equally.

---

**Final version:** Stack the data so each match appears twice

```r
team_goals = rbind(
  data.frame(match = a_m$match, opponent_rank = a_m$opponent_rank,
             goals = a_m$goals_scored, scored = 1L, home = a_m$home),
  data.frame(match = a_m$match, opponent_rank = a_m$opponent_rank,
             goals = a_m$goals_conceded, scored = 0L, home = 1L - a_m$home))
```

**Decision:** One model with a scored/conceded indicator, so equal effects can be tested directly.
