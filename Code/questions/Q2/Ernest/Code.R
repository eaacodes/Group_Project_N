#Q2

#-------------------------------------------------------------------------------
# Setting up the data

# Ashford matches
a_m = read.csv("Data/ashford_matches.csv")

a_m$match = seq_len(nrow(a_m))
# gives a number for each match played against a specific rank
# for example, the matches against rank 1 are 1 & 2 
# matches against rank 2 are 3 & 4
# and it continues to rank 24: 45 & 46

a_m$home = as.integer(a_m$home_away == "Home")
# creating a home / away indicator; With home being 1 and away being 0.

a_m$result = factor(ifelse(a_m$goals_scored > a_m$goals_conceded, "Win",
                           ifelse(a_m$goals_scored == a_m$goals_conceded, "Draw", "Loss")),
                    levels = c("Loss", "Draw", "Win"))
# gives the conditions for wins, draws and losses, adds them to the dataset.

team_goals = rbind(
  data.frame(match = a_m$match, opponent_rank = a_m$opponent_rank,
             goals = a_m$goals_scored, scored = 1L, home = a_m$home),
  data.frame(match = a_m$match, opponent_rank = a_m$opponent_rank,
             goals = a_m$goals_conceded, scored = 0L, home = 1L - a_m$home))
# creates a data frame to store Ashford's goals and the opponent's goals
# so scored = 1L keeps count of Ashford's goals, and scored = 0L being the goals
# the opponents score. Home being 1 shows that the scoring team is at home.

tapply(team_goals$goals, team_goals$scored, sum)
# 0 shows the goals that Ashford has conceded (38), and 1 shows the goals that
# Ashford has scored (60).
table(a_m$result)
# groups the results together, 13 Losses, 11 Draws, 22 Wins
setdiff(1:24, a_m$opponent_rank)
# Finds the rank not mentioned, which would be 9, and that's Ashford's final position

#-------------------------------------------------------------------------------
# EDA

results = table(a_m$home_away, a_m$result)
results
# grouped the results by home and away, tabled 

result_pct = round(100 * prop.table(results, margin = 1))
result_pct
# grouped the results by home and away, tabled & put into percentages

goal_summary = cbind(
  "Scored (mean)" = tapply(a_m$goals_scored, a_m$home_away, mean),
  " Scored (var)"      = tapply(a_m$goals_scored, a_m$home_away, var),
  " Conceded (mean)"   = tapply(a_m$goals_conceded, a_m$home_away, mean),
  " Conceded (var)"    = tapply(a_m$goals_conceded, a_m$home_away, var))
round(goal_summary, 2)
# tabled the mean and variance of goals scored and conceded by home and away

###############################################
# figure 1

#decided between grouped bars in groups of 6, 1-6, 7-12, 13-18, 19-24
#or a grouped goal difference of spots. Paired home-v-away plot

a_m$quarter = cut(a_m$opponent_rank, breaks = c(0,6,12,18,24),
                  labels = c("1st-6th", "7th-12th", "13th-18th", "19th-24th"))
means = function(y, keep = TRUE)
  tapply(y[keep], list(a_m$home_away[keep], a_m$quarter[keep]), mean)[c("Home","Away"), ]
exc_8_0 = a_m$goals_scored < 8

pdf("figure1.pdf", width = 8, height = 3.3)
par(mfrow = c(1,2), mar = c(4.2, 4.2, 2, 0.5))
b = barplot(means(a_m$goals_scored, exc_8_0), beside=TRUE, col=c("steelblue","tomato"),
            ylim=c(0,3.8), cex.names=0.8, main="Goals scored", ylab="Mean goals per match",
            xlab="Opponent's final table position", legend.text=c("Home","Away"),
            args.legend=list(x="topleft",bty="n"))
rect(b[1,4]-0.5, means(a_m$goals_scored, exc_8_0)[1,4],b[1,4]+0.5,
     means(a_m$goals_scored)[1,4], lty=2, border="black")
text(b[1,4], means(a_m$goals_scored)[1,4]+0.15, "incl. 8-0 win")
barplot(means(a_m$goals_conceded), beside=TRUE, col=c("steelblue","tomato"),
        ylim=c(0,3.8), cex.names=0.8, main="Goals conceded", xlab="Opponent's final table position")
par(mfrow = c(1,1))
dev.off()
# saves Figure 1 at a fixed size for the report

round(c(incl = means(a_m$goals_scored)[1,4], excl = means(a_m$goals_scored, exc_8_0)[1,4]), 2)
# home goals vs 19th-24th, with and without the 8-0

# bar graphs of both goals scored and conceded, grouped into quarters, 
# 1st-6th, 7th-12th, 13th-18th, 19th-24th

#-------------------------------------------------------------------------------
# Model Choice

# Each match gives two counts, the goals scored by Ashford and the goals
# conceded by Ashford.
# We count goals as events over a fixed time period (usually 90 mins), so we model
# the number of goals Y_{kj} in match k (with j = scored or conceded)
# Y_{kj} ~ Poisson(mu_{kj}), assuming that the counts are independent, and the
# variance equals the mean. A log link, log(mu_{kj}), keeps expected goals positive
# and gives coefficients that are log rate ratios, meaning that e^beta is the multiplicative
# change in expected goals. Modelling both goals scored and conceded together allows us to 
# test whether venue and opponent position affect Ashford's scoring and conceding equally.

# Selection starts with the full model with three explanatory variables:
# scored/conceded (whether Ashford scored or conceded), 
# venue (whether the team scoring was at home)
# and opponent position (their final position in the league measured from midtable (12.5),
# + for goals scored & - for goals conceded) and all of their interactions. 
# Terms will be removed one at a time using backwards elimination,
# from the highest order down using Akaike Information Criterion (AIC), by removing at each step
# the term that when removed, reduces the AIC the most until no removal reduces the AIC further.
# Main effects will stay as long as any interactions involving them remain, 
# due to principle of hierarchy. 

#-------------------------------------------------------------------------------
# Model Selection

team_goals$position_advantage = ifelse(team_goals$scored == 1,
                                       team_goals$opponent_rank - 12.5,
                                       -(team_goals$opponent_rank - 12.5))

# creates the full model with all interactions
full_model = glm(goals ~ scored * home * position_advantage, family = poisson, data = team_goals)

summary(full_model)

final_model = step(full_model, direction="backward", test = "Chisq")
# Step does backward elimination selection by AIC
#gives the final model output after removing terms until AIC stops reducing.

summary(final_model)

#-------------------------------------------------------------------------------
# Model fit

# Deviance goodness of fit
# Dispersion: sum(Pearson residuals^2) / residual df (degrees of freedom)
# Std dev. res. vs fitted values
# Normal QQ-Plot
# Possibly check with / without the 8-0, outlier, influential point etc
# Check that goals scored and conceded in a match are independent since W/D/L assume so.
# Correlation of residuals for scored vs conceded should be near 0. 

#-------------------------------------------------------------------------------
# Results and their uncertainty
# Rate ratios: exp(cbind(coef(final_model), confint(final_model)))
# Confidence intervals
# Win / Draw / Loss probabilities (dpois())
# Table showing some key results

#-------------------------------------------------------------------------------
# Interpretations

# Ashford expect to score x times higher etc
# Ratios with their CI's
# Explain key findings and how they matter to Ashford

