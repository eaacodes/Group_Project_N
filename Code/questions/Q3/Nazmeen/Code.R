################################################################
# QUESTION 3: IS TRAINING LOAD REDUCED FOR PLAYERS MOST AT RISK?
################################################################

# Install packages 
# install.packages("MASS")
# install.packages("nnet")

library(MASS)
library(nnet)

# Import data
players <- read.csv("league_players.csv")

# Remove incomplete observations if any
players <- na.omit(players)

# Prepare variables
players$training_load <- ordered(
  players$training_load,
  levels = 1:5
)

players$position <- factor(players$position)
players$team <- factor(players$team)

# Set defenders as the reference category
players$position <- relevel(players$position, ref = "DEF")

# Rescale minutes so the coefficient represents
# an increase of 1,000 minutes
players$minutes_1000 <- players$minutes_played / 1000


############################################################
# STEP 1: EXPLORATORY DATA ANALYSIS
############################################################

# Number and percentage of players in each load category
load_counts <- table(players$training_load)
load_percentages <- prop.table(load_counts) * 100

load_counts
round(load_percentages, 1)

# Mean minutes played for each training-load category
aggregate(
  minutes_played ~ training_load,
  data = players,
  FUN = mean
)

# Distribution of training load by position
position_load <- prop.table(
  table(players$position, players$training_load),
  margin = 1
)

round(position_load, 3)

# Age groups: split at the median age
median_age <- median(players$age)

players$age_group <- ifelse(
  players$age <= median_age,
  paste0("age <= ", median_age),
  paste0("age > ", median_age)
)

# Previous injury groups
players$injury_group <- cut(
  players$prev_injuries,
  breaks = c(-Inf, 0, 1, Inf),
  labels = c("0 prior", "1 prior", "2+ prior")
)

# High training load = category 4 or 5
players$high_load <- as.numeric(
  players$training_load %in% c("4", "5")
)

# Proportion with high training load by age and injury history
high_load_prop <- with(
  players,
  tapply(
    high_load,
    list(age_group, injury_group),
    mean
  )
)

round(high_load_prop, 3)

# High-load share by age group and by previous injuries separately
round(tapply(players$high_load, players$age_group, mean), 3)
round(tapply(players$high_load, players$injury_group, mean), 3)

# Spearman correlation between training load and minutes played
cor(
  players$minutes_played,
  as.numeric(players$training_load),
  method = "spearman"
)

# Number of players in each position
table(players$position)


############################################################
# THREE EXPLORATORY GRAPHS
############################################################

par(mfrow = c(1, 3), mar = c(5, 4, 4, 2))

# Graph 1: Minutes played by training load
boxplot(
  minutes_played ~ training_load,
  data = players,
  xlab = "Training load",
  ylab = "Minutes played",
  main = "Minutes by load"
)

# Graph 2: Training load by position
barplot(
  t(position_load),
  col = grey.colors(5),
  xlab = "Position",
  ylab = "Proportion",
  main = "Load by position",
  legend.text = paste("load", 1:5),
  args.legend = list(x = "topright", cex = 0.7)
)

# Graph 3: High load by previous injury history and age
barplot(
  high_load_prop,
  beside = TRUE,
  col = grey.colors(2),
  ylim = c(0, 0.5),
  xlab = "Previous injuries",
  ylab = "P(load >= 4)",
  main = "High load by history and age",
  legend.text = rownames(high_load_prop),
  args.legend = list(x = "topright", cex = 0.7)
)

par(mfrow = c(1, 1))


############################################################
# STEP 2: CHOICE OF MODEL
############################################################

# Ordinal logistic regression is appropriate because
# training_load has five ordered categories.

# Null model
m0 <- polr(
  training_load ~ 1,
  data = players,
  method = "logistic",
  Hess = TRUE
)

# Model with minutes played
m1 <- polr(
  training_load ~ minutes_1000,
  data = players,
  method = "logistic",
  Hess = TRUE
)

# Add position
m2 <- polr(
  training_load ~ minutes_1000 + position,
  data = players,
  method = "logistic",
  Hess = TRUE
)

# Add age and previous injuries
m3 <- polr(
  training_load ~ minutes_1000 + position +
    age + prev_injuries,
  data = players,
  method = "logistic",
  Hess = TRUE
)

# Add interaction between minutes and position
m4 <- polr(
  training_load ~ minutes_1000 * position,
  data = players,
  method = "logistic",
  Hess = TRUE
)

# Why not a linear model? Check normality of its residuals
linear_check <- lm(
  as.numeric(training_load) ~ minutes_1000 + position,
  data = players
)

shapiro.test(resid(linear_check))


############################################################
# STEP 3: MODEL SELECTION
############################################################

# Compare AIC values
AIC(m0, m1, m2, m3, m4)

# Compare BIC values
BIC(m0, m1, m2, m3, m4)

# Likelihood-ratio tests for nested models
anova(m0, m1)
anova(m1, m2)
anova(m2, m3)
anova(m2, m4)

# Age and previous injuries tested separately
# (each added to the model with minutes and position)
anova(m2, update(m2, . ~ . + age))
anova(m2, update(m2, . ~ . + prev_injuries))

# Further terms tested on top of the age and previous-injuries model
anova(m3, update(m3, . ~ . + age:prev_injuries))
anova(m3, update(m3, . ~ . + I(age^2)))

# The preferred model is selected using:
# - Lower AIC
# - Likelihood-ratio tests
# - Whether additional variables improve the model

# Final model: minutes played and position
final_model <- m2

summary(final_model)


############################################################
# STEP 4: ASSESSMENT OF MODEL FIT
############################################################

# A. Compare observed and fitted distributions by position

# Predicted probabilities for every player
fitted_probs <- predict(
  final_model,
  type = "probs"
)

# Average fitted probabilities within each position
fitted_by_position <- aggregate(
  as.data.frame(fitted_probs),
  by = list(position = players$position),
  FUN = mean
)

# Observed proportions within each position
observed_by_position <- as.data.frame(
  position_load
)

names(observed_by_position) <- c(
  "position", "training_load", "observed_proportion"
)

observed_by_position

# Display fitted proportions
fitted_by_position

# Observed and expected counts by position
table(players$position, players$training_load)
round(fitted_by_position[, -1] * as.numeric(table(players$position)), 1)


# B. Compare observed and fitted distributions visually

observed_matrix <- t(position_load)

fitted_matrix <- t(
  as.matrix(fitted_by_position[, -1])
)

barplot(
  observed_matrix,
  beside = TRUE,
  main = "Observed training load by position",
  xlab = "Position",
  ylab = "Proportion",
  col = grey.colors(5),
  legend.text = paste("Load", 1:5)
)

barplot(
  fitted_matrix,
  beside = TRUE,
  main = "Fitted training load by position",
  xlab = "Position",
  ylab = "Proportion",
  col = grey.colors(5),
  legend.text = paste("Load", 1:5)
)


# C. Check whether training-load categories are sparse
table(players$training_load)


# D. Compare ordinal and multinomial models
# Multinomial regression does not assume proportional odds.

multinom_model <- multinom(
  training_load ~ minutes_1000 + position,
  data = players,
  trace = FALSE
)

# Compare AIC
AIC(final_model, multinom_model)

# Compare log-likelihoods and parameter counts
logLik(final_model)
logLik(multinom_model)

# Approximate likelihood-ratio comparison
LR_stat <- 2 * (
  as.numeric(logLik(multinom_model)) -
    as.numeric(logLik(final_model))
)

df_difference <- attr(logLik(multinom_model), "df") -
  attr(logLik(final_model), "df")

LR_p_value <- pchisq(
  LR_stat,
  df = df_difference,
  lower.tail = FALSE
)

LR_stat
df_difference
LR_p_value

# Note: this is an approximate comparison, not an exact
# nested-model likelihood-ratio test, because the
# proportional-odds and baseline-category multinomial
# models use different parameterisations.


# E. Check the proportional-odds assumption by examining
# cumulative logits from the multinomial fitted probabilities.

multi_probs <- predict(
  multinom_model,
  type = "probs"
)

# Ensure probabilities are represented as a matrix
multi_probs <- as.matrix(multi_probs)

# Calculate cumulative probabilities for each cut-point
cum_probs <- sapply(
  1:4,
  function(j) rowSums(
    multi_probs[, 1:j, drop = FALSE]
  )
)

# Convert cumulative probabilities to logits
cum_logits <- log(
  cum_probs / (1 - cum_probs)
)

# Examine the fitted cumulative logits
head(cum_logits)

# Compare the cumulative-logit slopes across thresholds
# using separate binary logistic regressions
threshold_models <- lapply(
  1:4,
  function(j) {
    glm(
      as.numeric(players$training_load) <= j ~
        minutes_1000 + position,
      data = players,
      family = binomial
    )
  }
)

lapply(threshold_models, coef)

# Differences in cumulative logits from the multinomial fit.
# Under proportional odds each difference is constant across cut-points.
cum_logit_at <- function(position, minutes_1000) {
  pr <- predict(
    multinom_model,
    newdata = data.frame(
      position = factor(position, levels = levels(players$position)),
      minutes_1000 = minutes_1000
    ),
    type = "probs"
  )
  qlogis(cumsum(pr)[1:4])
}

# Minutes: 3,500 vs 1,500 for a defender
cum_logit_at("DEF", 3.5) - cum_logit_at("DEF", 1.5)

# Position vs defender at 2,500 minutes
cum_logit_at("FWD", 2.5) - cum_logit_at("DEF", 2.5)
cum_logit_at("GK", 2.5) - cum_logit_at("DEF", 2.5)
cum_logit_at("MID", 2.5) - cum_logit_at("DEF", 2.5)


# F. Add team as a fixed effect for sensitivity analysis
team_model <- polr(
  training_load ~ minutes_1000 + position + team,
  data = players,
  method = "logistic",
  Hess = TRUE
)

# Compare AIC
AIC(final_model, team_model)

# Likelihood-ratio test for adding team
anova(final_model, team_model)

# Compare the minutes and position coefficients
coef(final_model)
coef(team_model)

# The same comparison as odds ratios
exp(coef(final_model))
exp(coef(team_model)[c("minutes_1000", "positionFWD",
                       "positionGK", "positionMID")])

# Age and previous-injury odds ratios with team in the model
team_model_full <- polr(
  training_load ~ minutes_1000 + position +
    age + prev_injuries + team,
  data = players,
  method = "logistic",
  Hess = TRUE
)

exp(coef(team_model_full)[c("age", "prev_injuries")])


############################################################
# STEP 5: RESULTS AND UNCERTAINTY
############################################################

# A. Model summary
summary(final_model)

# B. Odds ratios
odds_ratios <- exp(coef(final_model))
odds_ratios

# C. 95% confidence intervals for odds ratios
confidence_intervals <- exp(
  confint(final_model)
)

confidence_intervals

# Combine odds ratios and confidence intervals
results_table <- cbind(
  Odds_Ratio = odds_ratios,
  Lower_95_CI = confidence_intervals[, 1],
  Upper_95_CI = confidence_intervals[, 2]
)

round(results_table, 3)


# D. Include age and previous injuries from the expanded model
# even though they were not retained in the final model.

expanded_coefs <- coef(summary(m3))

expanded_OR <- exp(
  coef(m3)
)

expanded_CI <- exp(
  confint(m3)
)

expanded_results <- cbind(
  Odds_Ratio = expanded_OR,
  Lower_95_CI = expanded_CI[, 1],
  Upper_95_CI = expanded_CI[, 2]
)

round(expanded_results, 3)

# Bounding the terms that were not retained
# Age: odds ratio per 10 years
exp(10 * log(expanded_results["age", ]))

# Previous injuries: odds ratio per 2 injuries
exp(2 * log(expanded_results["prev_injuries", ]))


# E. Predicted probabilities for each position
# at 1,500, 2,500 and 3,500 minutes

prediction_data <- expand.grid(
  minutes_1000 = c(1.5, 2.5, 3.5),
  position = levels(players$position)
)

predicted_probabilities <- predict(
  final_model,
  newdata = prediction_data,
  type = "probs"
)

prediction_data <- cbind(
  prediction_data,
  predicted_probabilities
)

prediction_data


# F. Calculate probability of high training load (4 or 5)

prediction_data$high_load_probability <-
  prediction_data[, "4"] +
  prediction_data[, "5"]

prediction_data[
  , c("minutes_1000", "position", "high_load_probability")
]

# 95% intervals for the predicted high-load probabilities,
# simulated from the estimated coefficients and cut-points
set.seed(2026)

draws <- mvrnorm(
  5000,
  mu = c(coef(final_model), final_model$zeta),
  Sigma = vcov(final_model)
)
colnames(draws) <- c(names(coef(final_model)), names(final_model$zeta))

high_load_draws <- function(position, minutes_1000) {
  eta <- draws[, "minutes_1000"] * minutes_1000 +
    if (position == "DEF") 0 else draws[, paste0("position", position)]
  1 - plogis(draws[, "3|4"] - eta)
}

prediction_data$lower_95 <- NA
prediction_data$upper_95 <- NA

for (i in seq_len(nrow(prediction_data))) {
  d <- high_load_draws(
    as.character(prediction_data$position[i]),
    prediction_data$minutes_1000[i]
  )
  prediction_data$lower_95[i] <- quantile(d, 0.025)
  prediction_data$upper_95[i] <- quantile(d, 0.975)
}

prediction_data[
  , c("minutes_1000", "position", "high_load_probability",
      "lower_95", "upper_95")
]


# G. Plot predicted probability of high training load
# against minutes played, separately by position

plot_data <- expand.grid(
  minutes_1000 = seq(1.5, 3.5, by = 0.1),
  position = levels(players$position)
)

plot_probs <- predict(
  final_model,
  newdata = plot_data,
  type = "probs"
)

plot_data$high_load_probability <-
  plot_probs[, "4"] + plot_probs[, "5"]

plot(
  NA,
  xlim = c(1.5, 3.5),
  ylim = c(0, 1),
  xlab = "Minutes played (thousands)",
  ylab = "Probability of high training load",
  main = "Predicted probability of high load"
)

for (i in seq_along(levels(players$position))) {
  pos <- levels(players$position)[i]
  subset_data <- plot_data[
    plot_data$position == pos,
  ]
  
  # 95% interval band
  band <- sapply(
    subset_data$minutes_1000,
    function(m) quantile(high_load_draws(pos, m), c(0.025, 0.975))
  )
  
  polygon(
    c(subset_data$minutes_1000, rev(subset_data$minutes_1000)),
    c(band[1, ], rev(band[2, ])),
    col = adjustcolor("grey50", alpha.f = 0.2),
    border = NA
  )
  
  lines(
    subset_data$minutes_1000,
    subset_data$high_load_probability,
    lty = i
  )
}

legend(
  "topleft",
  legend = levels(players$position),
  lty = seq_along(levels(players$position)),
  title = "Position"
)


# H. Link to Question 1: highest- vs lowest-risk profile
# (defender playing 2,500 minutes, from the expanded model)

draws3 <- mvrnorm(
  5000,
  mu = c(coef(m3), m3$zeta),
  Sigma = vcov(m3)
)
colnames(draws3) <- c(names(coef(m3)), names(m3$zeta))

high_load_m3 <- function(age, prev_injuries) {
  eta <- draws3[, "minutes_1000"] * 2.5 +
    draws3[, "age"] * age +
    draws3[, "prev_injuries"] * prev_injuries
  1 - plogis(draws3[, "3|4"] - eta)
}

older_injured <- high_load_m3(34, 2)
younger_uninjured <- high_load_m3(22, 0)
difference <- older_injured - younger_uninjured

mean(older_injured)
mean(younger_uninjured)
c(mean(difference), quantile(difference, c(0.025, 0.975)))


############################################################
# STEP 6: INTERPRETATION AND LIMITATIONS
############################################################

# Print the key outputs needed for the report

cat("\nTRAINING LOAD COUNTS:\n")
print(load_counts)

cat("\nTRAINING LOAD PERCENTAGES:\n")
print(round(load_percentages, 1))

cat("\nAIC MODEL COMPARISON:\n")
print(AIC(m0, m1, m2, m3, m4))

cat("\nBIC MODEL COMPARISON:\n")
print(BIC(m0, m1, m2, m3, m4))

cat("\nMODEL SELECTION TESTS:\n")
print(anova(m0, m1))
print(anova(m1, m2))
print(anova(m2, m3))
print(anova(m2, m4))

cat("\nFINAL MODEL ODDS RATIOS AND CIs:\n")
print(round(results_table, 3))

cat("\nEXPANDED MODEL ODDS RATIOS AND CIs:\n")
print(round(expanded_results, 3))

cat("\nPREDICTED HIGH-LOAD PROBABILITIES:\n")
print(
  prediction_data[
    , c("minutes_1000", "position", "high_load_probability",
        "lower_95", "upper_95")
  ]
)

cat("\nTEAM SENSITIVITY CHECK:\n")
print(AIC(final_model, team_model))
print(anova(final_model, team_model))

cat("\nSESSION INFORMATION:\n")
sessionInfo()

