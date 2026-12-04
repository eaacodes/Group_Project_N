# Decision Tracker

## Decision 1: Summarise goals scored and conceded by home vs away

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
  "Conceded (var)"  = tapply(a_m$goals_conceded, a_m$home_away, var)
)
round(goal_summary, 2)
```

**Decision:** Report the mean and variance of goals scored and conceded, split by home and away, in a single labelled table.


**4 Dec 2026 - The 8-0 win**
Kept in the data, since there's no reason to think it's an error. Shown
separately (dotted) in Figure 1 so its effect on the averages is visible.
Whether the model's conclusions depend on this one match was left to the
model fit stage, since that can only be judged once the final model is chosen.

**4 Dec 2026 - Scope of model fit checks**
Agreed the model fit stage should cover what the marking criteria ask for
(goodness-of-fit test, residuals against fitted values, normal Q-Q plot),
plus the influence of the 8-0 and independence. Further checks were judged
not useful to the club and costly in page space.

**4 Dec 2026 - Independence left for later**
The Poisson model and the win/draw/loss probabilities assume goals scored
and conceded in the same match are independent. This was noted as an
assumption to check at the model fit stage rather than built into the model,
since a simpler model is preferred unless the data show it's needed.
