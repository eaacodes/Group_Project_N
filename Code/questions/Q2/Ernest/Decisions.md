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

## Decision 6: Venue coding

**Date:** 3 Dec 2026

**Options considered:** Whether Ashford were at home; whether the team scoring the goals was at home.

**Issue:** Coding by Ashford's venue would need separate home effects for Ashford's goals and their opponents' goals.

---

**Final version:** `home = 1L - a_m$home` for the conceded rows, so venue always refers to the team scoring.

**Decision:** One home effect applies to both teams' goals.

---

## Decision 7: Opponent position, signed

**Date:** 4 Dec 2026

**Options considered:** Plain opponent rank with a scored × position interaction; rank entered positively for goals scored and negatively for goals conceded.

**Issue:** With plain rank and no interaction, a weaker opponent would have to raise both goals scored and goals conceded.

---

**Final version:**

```r
team_goals$position_advantage = ifelse(team_goals$scored == 1,
                                       team_goals$opponent_rank, -team_goals$opponent_rank)
```

**Decision:** One effect means a weaker opponent gives more goals scored and fewer conceded. Final league position is the only measure of opponent strength available; limitation: it is measured at the end of the season, not at the time of each match.

---

## Decision 8: Straight-line position effect

**Date:** 4 Dec 2026

**Options considered:** Constant percentage change per place; a separate effect for each quarter of the table; log rank; quadratic.

**Issue:** Figure 1 hinted the effect might not be constant, but the extra options add parameters and are harder to explain.

---

**Final version:** Constant percentage change per place. Quarters used for the EDA figure only.

**Decision:** Keep the simplest form. A separate check of this assumption was considered but dropped to keep the analysis focused on the marked fit checks.

---


## Decision 9: Selection method

**Date:** 4 Dec 2026

**First attempt:** Read p-values from `summary(full_model)` and drop non-significant terms.

**Issue:** In the full model nothing looked significant, because the terms overlap heavily; R also has no automatic function that drops by largest p-value.

---

**Final version:** Backward elimination by AIC

```r
full_model  = glm(goals ~ scored * home * position_advantage, family = poisson, data = team_goals)
final_model = step(full_model, direction = "backward", test = "Chisq")
```

**Decision:** Start from the full model (all three variables and all interactions) and remove the term whose removal most reduces the AIC, until no removal reduces it further. Main effects kept while any interaction involving them remains (hierarchy principle). Final model: scored/conceded + venue + opponent position.

## Decision 10: Centring opponent position

**Date:** 4 Dec 2026

**First attempt:** Raw opponent rank (Decision 7).

**Issue:** The intercept and the scored/conceded effect then describe an opponent ranked 0th, which doesn't exist (e.g. scored rate ratio 0.41, which can't be interpreted).

---

**Final version:** Measure position from mid-table (12.5, between 12th and 13th)

```r
team_goals$position_advantage = ifelse(team_goals$scored == 1,
                                       team_goals$opponent_rank - 12.5,
                                       -(team_goals$opponent_rank - 12.5))
```

**Decision:** Results compare against an average team. Considered centring on Ashford's own position (9th); chose mid-table as the natural "average opponent". Selection, fit and predictions are unchanged; only the intercept and scored effect change.

---

## Decision 11: The 8-0 win

**Date:** 4 Dec 2026

**Options considered:** Remove it; keep it; keep it and check its influence.

**Issue:** It is far above every other score and could pull the estimates.

---

**Final version:** Kept in the data and shown dotted in Figure 1.

**Decision:** There's no reason to think it's an error. Whether the model's conclusions depend on this one match was left to the model fit stage, since that can only be judged once the final model is chosen.
