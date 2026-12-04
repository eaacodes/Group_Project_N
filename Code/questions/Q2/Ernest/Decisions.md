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
