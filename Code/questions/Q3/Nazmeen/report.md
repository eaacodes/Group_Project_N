# Is training load reduced for the players most at risk of injury?

## 0. Introduction and data

The first analysis in this report found that injury risk rises with age and with the number of previous injuries, and that an extra unit of training load is associated with a much larger increase in the odds of injury for older players than for younger ones. A natural follow-up is whether clubs already respond to this by giving those players lighter loads. If they do not, the players who stand to lose most from heavy training are being trained as hard as everyone else. We address this using training load as the outcome. It is recorded on a five-point scale for every player in the league, and the explanatory variables are minutes played, position, age and the number of previous injuries, with team used as a sensitivity check. The scale is ordinal: level 1 is lighter than level 2, but nothing in the data says the gaps between levels are equal, and this shapes the choice of model below.

## 1. Exploratory analysis

Training load is concentrated in the middle of the scale, with 20, 133, 239, 158 and 70 players at levels 1 to 5. Level 1 is therefore sparse, which matters later when we check the model. Load is clearly related to playing time: mean minutes rise steadily from 2109 at level 1 to 2802 at level 5, a Spearman correlation of 0.20 (Figure 1, left panel). Load also differs by position, with forwards most often at level 3 or above and defenders most often at level 2 (Figure 1, middle panel). The two groups identified as high risk in the first analysis do not appear to be given lighter loads. These patterns suggest that playing time and position may be associated with the training load players receive. 

Age and previous injuries were also considered to investigate whether players who may be more vulnerable to injury receive lower loads. Among players aged 25 or under, the median age, 35% have a high load (level 4 or 5), compared with 39% of older players. The corresponding figures for players with no, one, and two or more previous injuries are 36%, 35% and 41% (Figure 1, right panel). 

![Figure 1: exploratory analysis of training load](figures/q3_fig1_exploratory.png)

*Figure 1. Minutes played by training load (left), distribution of load by position (middle), and the proportion of players with a high load (4 or 5) by number of previous injuries and age group (right).*

## 2. Choice of model

An ordinal logistic regression model was selected because training load is an ordered categorical response with five possible levels. Although the categories have a natural order, the differences between consecutive levels cannot be assumed to be equal. Therefore, ordinary linear regression would not be appropriate without making an additional equal-spacing assumption. A multinomial model ignores the ordering and needs four sets of coefficients, which is wasteful with only 20 players at level 1.

A proportional-odds model was fitted using a logit link. This model estimates the odds of a player receiving a higher training-load category rather than a lower one. Minutes played and position were included initially, followed by age and previous injuries to investigate whether these additional factors explained training-load differences.

Defenders were used as the reference category for position.

## 3. Model selection

| Model | Parameters | AIC | BIC |
|---|---:|---:|---:|
| Null | 4 | 1747.9 | 1765.6 |
| Minutes | 5 | 1721.8 | 1743.9 |
| **Minutes + position (retained)** | 8 | **1716.1** | 1751.5 |
| Minutes + position + age + previous injuries | 10 | 1716.5 | 1760.8 |
| Minutes × position | 11 | 1718.4 | 1767.1 |

*Table 1. Selection summary for the proportional-odds models.*

Models were compared using AIC and likelihood-ratio tests. Minutes played gave a large improvement over the null model. Adding position improved the model: the AIC decreased from approximately 1721.8 to 1716.1, and the LRT provided evidence that position contributed to explaining training load (p = 0.009). However, BIC, which penalises the extra parameters more heavily, would stop at minutes alone.

Age and previous injuries were then added together. However, this did not significantly improve the model (LRT p = 0.166), and the AIC increased slightly to 1716.5. Therefore, these variables were not retained in the final model.

An interaction between minutes played and position was also investigated but was not supported (LRT p = 0.310). The AIC increased to approximately 1718.9, so the interaction was excluded. The final model therefore included minutes played and position.

## 4. Assessment of fit

The proportional-odds assumption was assessed by comparing the ordinal model with a more flexible multinomial model. The likelihood-ratio test did not provide strong evidence against the proportional-odds assumption (p = 0.135), supporting the use of the ordinal model.

Observed and fitted load distributions agree closely for defenders, midfielders and goalkeepers. The one noticeable discrepancy is for forwards, where the observed proportion of forwards in category 3 was 47.1%, compared with an average fitted proportion of approximately 38.3%.

A sensitivity check adding team as a fixed effect found some evidence of team differences (LRT p = 0.034) but changed the odds ratios very little: the minutes odds ratio moved from 2.02 to 1.95 and the forward odds ratio from 1.97 to 1.88, while the age and previous-injury odds ratios stayed at about 1.03 and 1.10.. However, the AIC increased from approximately 1716.1 to 1725.2, and the estimated effect of minutes played changed only slightly. Our conclusions do not depend on how team is handled.

## 5. Results and interpretation

In the final model, each additional 1,000 minutes played was associated with approximately twice the odds of being in a higher training-load category (odds ratio = 2.02, 95% CI: 1.59–2.56). Since the confidence interval lies entirely above 1, this provides evidence of a positive association between playing time and training load.

Position also matters. Compared with defenders, forwards had approximately 1.97 times the odds of being in a higher training-load category (95% CI: 1.30–2.98). Midfielders had approximately 1.59 times the odds (95% CI: 1.11–2.26). Goalkeepers are not clearly different from defenders (1.21, 95% CI: 0.70-2.07), though with only 62 goalkeepers the interval is wide. In probability terms, a defender who plays 1500 minutes has a 17% chance of a high load (95% CI 12% to 23%), rising to 29% (23% to 34%) at 2500 minutes and 45% (37% to 53%) at 3500. For a forward the corresponding probabilities are 28% (21% to 36%), 44% (36% to 52%) and 61% (50% to 71%) (Figure 2).

| Term | Odds ratio | 95% CI |
|---|---:|---:|
| Per 1000 minutes | 2.02 | 1.59 to 2.56 |
| Forward vs defender | 1.97 | 1.30 to 2.98 |
| Midfielder vs defender | 1.59 | 1.11 to 2.27 |
| Goalkeeper vs defender | 1.21 | 0.70 to 2.07 |
| Per year of age (not retained) | 1.02 | 0.99 to 1.06 |
| Per previous injury (not retained) | 1.10 | 0.96 to 1.25 |

*Table 2. Odds ratios for a higher load category from the proportional-odds model. The last two rows come from the model that also includes age and previous injuries.*

![Figure 2: probability of a high training load by position and minutes played](figures/q3_fig2_high_load_by_position.png)
 
*Figure 2. Estimated probability of a high training load (4 or 5) against minutes played, by position, with 95% intervals.*

The answer to the question is that load is not reduced for the players most at risk. The estimated odds ratio for age is 1.02 per year, so a player ten years older has odds of a higher load of 1.27 times (0.87 to 1.85). The interval does not exclude a modest reduction, but it rules out a reduction in the odds of more than about 13% per decade, which is small relative to the effect of playing time. For previous injuries, two additional injuries are associated with an odds ratio of 1.20 (0.93 to 1.56), which rules out a reduction of more than about 7%. Taken together, the point estimates for both groups are above 1, so a policy of lighter loads for older or previously injured players, if one exists, is not detectable in these data. To make this concrete, a 34-year-old defender with two previous injuries playing 2500 minutes has an estimated 36% chance of a high load, against 26% for a 22-year-old defender with no injury history. The difference is 10 percentage points (95% CI -1 to +22), so the data exclude a reduction larger than about one percentage point. Combined with the first analysis, this suggests the club should consider whether older and previously injured players, for whom additional load carries the greatest injury risk, should have their loads reviewed rather than determined mainly by their playing time and position.

## 6. Limitations

Load and minutes may influence each other, since players who are fit may be given both more training and more matches, and we cannot separate these directions. The results describe league-wide practice and say nothing about Ashford's own policy specifically. The timing of the load measurement relative to any injury is unknown, which limits what can be inferred from comparing this analysis with the first. Finally, load level 1 and the goalkeeper group are small, so estimates involving them are imprecise, and team was handled as a fixed factor rather than a random effect.
