# Decision Tracker

## Decision 1: Model type

**Date:** Early Dec 2026

**Options considered:** Poisson; binomial.

**Issue:** Each player is either injured or not injured, and Poisson is for counts.

**Final version:** Binomial model with a logit link.

**Decision:** It suits a yes/no response, and the results can be given as odds ratios.

## Decision 2: Which variables to keep

**Date:** Early Dec 2026

**First attempt:** Model with age, training load, previous injuries, position, BMI and minutes played.

**Issue:** Position, BMI and minutes played weren't significant.

**Final version:** Took all three out together and compared the two models.

```r
anova(injury_model, full_model, test = "Chisq")
```

**Decision:** Left them out. The model wasn't any worse without them (p = 0.76), and the AIC went down from 542.7 to 535.3.

## Decision 3: Age and training load interaction

**Date:** Early Dec 2026

**Options considered:** Separate effects for age and training load; an interaction between them.

**Issue:** Our question asks if training load matters more with age. Separate effects can't show that.

**Final version:**

```r
injury_model <- glm(injured ~ I(age - 25) * training_load + prev_injuries,
                    family = binomial, data = players)
```

**Decision:** Kept the interaction, as it was significant (p < 0.001).

## Decision 4: How to show the results

**Date:** 23 Dec 2026

**First attempt:** One odds ratio for the interaction (1.12).

**Issue:** Hard to explain to someone who isn't a statistician.

**Final version:** The effect of one extra training load level at three different ages.

| Age | Odds ratio | 95% CI |
|---|---|---|
| 20 | 0.71 | 0.47 to 1.07 |
| 25 | 1.24 | 0.99 to 1.56 |
| 30 | 2.17 | 1.54 to 3.05 |

**Decision:** Used this table because it answers the question directly. The figure also shows the real injury rates next to the fitted ones, so they can be compared.

## Decision 5: Does team matter?

**Date:** 23 Dec 2026

**First attempt:** Mixed model with team as a random effect.

**Issue:** It needs the `lme4` package, which wouldn't load on my laptop.

**Final version:** Added team to the binomial model instead.

```r
anova(injury_model, update(injury_model, ~ . + team), test = "Chisq")
```

**Decision:** Left team out, as there was no evidence that it matters (p = 0.57).

## Decision 6: Unusual players

**Date:** 23 Dec 2026

**Options considered:** Remove them; keep them; keep them and check their influence.

**Final version:** Kept everyone and refitted the model to check.

| Data used | Interaction | p |
|---|---|---|
| All 620 players | 0.111 | < 0.001 |
| Without the most influential player | 0.119 | < 0.001 |
| Without the 71 players with high leverage | 0.086 | 0.055 |

**Decision:** They are real players and not errors, so they stay in. The interaction is weaker without the 71 players, so the report says its size is uncertain.
