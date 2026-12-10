### Group Report Write-Up: Question 2 (Second Half - Fit, Diagnostics & Results)

**Model Fit and Diagnostics**  
Starting from the full three-way interaction model (AIC = 238.79, residual deviance = 82.09 on 84 df), backward AIC selection arrived at the additive model `goals ~ scored + home + position_advantage` (AIC = 231.30, residual deviance = 82.60 on 88 df). Compared with the null deviance of 111.39 (91 df), the final model significantly improves fit (Delta D = 28.79 on 3 df, p < 0.001), while dropping the four higher-order terms causes negligible deviance change (Delta D = 0.51 on 4 df, p = 0.973). Dispersion checks show no overdispersion (deviance/df = 0.939; Pearson chi-squared/df = 0.766). Deviance residuals against fitted values show no clear curvature, though the 8-0 win (Match 8, `scored = 1`) has the highest influence (Cook's distance = 0.321); excluding it slightly attenuates estimates (`scored` beta = 0.336, `home` beta = 0.575, `position_advantage` beta = 0.040) without reversing direction. Within-match correlation between `scored` and `conceded` residuals is near zero (r = 0.018 for deviance; r = 0.030 for Pearson), supporting independence when deriving match outcome probabilities.

**Results**  
Table 2 reports the fitted estimates, standard errors, test statistics, rate ratios, and 95% profile confidence intervals for the final Poisson model.

| Term | Estimate (beta) | Std. Error | z-value | p-value | Rate Ratio (exp(beta)) | 95% CI (Rate Ratio) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| Intercept | -0.648 | 0.219 | -2.97 | 0.003 | 0.523 | (0.338, 0.799) |
| `scored` (1 = Ashford) | 0.442 | 0.207 | 2.13 | 0.033 | 1.555 | (1.037, 2.340) |
| `home` (1 = Scoring team home) | 0.678 | 0.214 | 3.17 | 0.002 | 1.970 | (1.299, 3.008) |
| `position_advantage` | 0.053 | 0.015 | 3.55 | <0.001 | 1.055 | (1.024, 1.086) |

*Table 2: Parameter estimates, standard errors, z-statistics, p-values, rate ratios, and 95% confidence intervals for the final Poisson GLM (n = 92 team-match rows across 46 fixtures).*
