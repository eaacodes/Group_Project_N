# Decision Tracker

## Decision 1: Summarise goals scored and conceded by home vs away

**Date:** 3 Dec 2026


**First attempt:** `aggregate()` with mean and variance

```r
aggregate(cbind(goals_scored, goals_conceded) ~ home_away, data = a_m,
          FUN = function(x) round(c(mean = mean(x), var = var(x)), 2))
```

**Issue:** Hard to read.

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

**Issue:** Single positions have only one home and one away match each, so a plot by position is unclear to read. Groups of five don't divide the 24-team league evenly.

---

**Final version:** Grouped bars by quarter of the table, in 6's, with the 8-0 shown as a dotted section.

```r
a_m$quarter = cut(a_m$opponent_rank, breaks = c(0,6,12,18,24),
                  labels = c("1st-6th", "7th-12th", "13th-18th", "19th-24th"))
```

**Decision:** Use quarters of the league (24 ÷ 4 = 6 places), which shows both the home/away gap and the effect of opponent strength in one figure. Left the 8-0 dotted to show how it changes the average for the bottom ranked teams.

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

**Issue:** Negative binomial is only needed if the variance is much larger than the mean. An ordinal model loses the goal counts and a linear model treats goals as continuous.

---

**Final version:** Poisson model with a log link.

**Decision:** Goals are counts over a fixed time, and the Decision 1 table shows means and variances of similar size, as a Poisson model assumes. The log link keeps expected goals positive and gives effects as rate ratios, which are easy to explain to the club.

---

## Decision 5: One model, two rows per match

**Date:** 3 Dec 2026

**First attempt:** Two separate models, one for goals scored and one for goals conceded.

**Issue:** Can only have one model per question.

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

**Decision:** One effect means a weaker opponent gives more goals scored and fewer conceded. Final league position is the only measure of opponent strength available. A weakness though is that the opponent strength is measured by their final position in the table rather than tracking it by gameweeks.

---

## Decision 8: Straight-line position effect

**Date:** 4 Dec 2026

**Options considered:** Constant percentage change per place; a separate effect for each quarter of the table; log rank; quadratic.

**Issue:** Figure 1 hinted the effect might not be constant, but the extra options add parameters and are harder to explain.

---

**Final version:** Constant percentage change per place. Quarters used for the EDA figure only.

**Decision:** Keeps it simple.

---


## Decision 9: Selection method

**Date:** 4 Dec 2026

**First attempt:** Read p-values from `summary(full_model)` and drop non-significant terms.

**Issue:** Wanted an automatic way to reduce the model, but that can't be done with p values, only AIC.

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

**Issue:** It's their largest result by far and looks influential.

---

**Final version:** Kept in the data and shown dashed in Figure 1.

**Decision:** Has to be kept in. It's not uncommon in football and the impact of that singular result would be decided when doing the model diagnostics and whether it skews the results.

---

**Update:** 21 Dec 2026

**Check:** Cook's distance, then refitting the model without the 8-0.

**Result:** It is influential. Its Cook's distance is 0.32, above the cut-off of 0.10 from the notes, 8/(n - 2p), and the next largest is 0.04.

| Rate ratio | With the 8-0 | Without it | p without it |
|---|---|---|---|
| Home advantage | 1.97 | 1.78 | 0.009 |
| Opponent position (per place) | 1.055 | 1.041 | 0.010 |
| Scored vs conceded | 1.56 | 1.40 | 0.12 |

Home advantage and opponent position are still significant without it, but scored vs conceded isn't.

**Outcome:** Still kept in. An 8-0 is rare, but it's a real result and not an error. The report says which findings change without it.

## Decision 12: Straight line or (quadratic) curve for opponent position

**Date:** 21 Dec 2026

**Options considered:** Keep the straight-line effect, add a squared term, check the squared term with and without the 8-0.

**Issue:** The model assumes each league place has the same effect on expected goals (as a ratio), and that might not be true across the whole league table.

---

**Final version:** Straight-line effect kept.

**Decision:** We added a squared term to the final model to check this.

| Data used | Chi-squared (1 df) | p | AIC, straight line | AIC, curve |
|---|---|---|---|---|
| All 46 matches | 4.26 | 0.039 | 231.3 | 229.0 |
| Without the 8-0 | 1.84 | 0.18 | 219.6 | 219.8 |

The curve fits better with all 46 matches, but this is only due to the 8-0 result, which we already know is influential (Decision 11). So the evidence for it depends on one match and a decision like this shouldn't be based on a singular match. Home advantage is 1.97 either way, so we kept the simpler model.

**Code:** Q2_quadratic_check.R
