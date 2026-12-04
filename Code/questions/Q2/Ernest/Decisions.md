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
