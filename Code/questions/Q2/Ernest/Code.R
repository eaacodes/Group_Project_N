# Q2

## Setting up the data ----

# Ashford matches
a_m = read.csv("Data/ashford_matches.csv")

# gives a number for each match played against a specific rank
# for example, the matches against rank 1 are 1 & 2
# matches against rank 2 are 3 & 4
# and it continues to rank 24: 45 & 46
a_m$match = seq_len(nrow(a_m))

# creating a home / away indicator; With home being 1 and away being 0.
a_m$home = as.integer(a_m$home_away == "Home")

# gives the conditions for wins, draws and losses, adds them to the dataset.
a_m$result = factor(
  ifelse(
    a_m$goals_scored > a_m$goals_conceded,
    "Win",
    ifelse(a_m$goals_scored == a_m$goals_conceded, "Draw", "Loss")
  ),
  levels = c("Loss", "Draw", "Win")
)

# creates a data frame to store Ashford's goals and the opponent's goals
# so scored = 1L keeps count of Ashford's goals, and scored = 0L being the goals
# the opponents score. Home being 1 shows that the scoring team is at home.
team_goals = rbind(
  data.frame(
    match = a_m$match,
    opponent_rank = a_m$opponent_rank,
    goals = a_m$goals_scored,
    scored = 1L,
    home = a_m$home
  ),
  data.frame(
    match = a_m$match,
    opponent_rank = a_m$opponent_rank,
    goals = a_m$goals_conceded,
    scored = 0L,
    home = 1L - a_m$home
  )
)

# 0 shows the goals that Ashford has conceded (38), and 1 shows the goals that
# Ashford has scored (60).
tapply(team_goals$goals, team_goals$scored, sum)

# groups the results together, 13 Losses, 11 Draws, 22 Wins
table(a_m$result)

# Finds the rank not mentioned, which would be 9, and that's Ashford's final position
setdiff(1:24, a_m$opponent_rank)


## EDA ----

# grouped the results by home and away, tabled
results = table(a_m$home_away, a_m$result)
results

# grouped the results by home and away, tabled & put into percentages
result_pct = round(100 * prop.table(results, margin = 1))
result_pct

# tabled the mean and variance of goals scored and conceded by home and away
goal_summary = cbind(
  "Scored (mean)" = tapply(a_m$goals_scored, a_m$home_away, mean),
  " Scored (var)"      = tapply(a_m$goals_scored, a_m$home_away, var),
  " Conceded (mean)"   = tapply(a_m$goals_conceded, a_m$home_away, mean),
  " Conceded (var)"    = tapply(a_m$goals_conceded, a_m$home_away, var)
)
round(goal_summary, 2)


## figure 2 ----

# bar graphs of both goals scored and conceded, grouped into quarters,
# 1st-6th, 7th-12th, 13th-18th, 19th-24th

# decided between grouped bars in groups of 6, 1-6, 7-12, 13-18, 19-24
# or a grouped goal difference of spots. Paired home-v-away plot

a_m$quarter = cut(
  a_m$opponent_rank,
  breaks = c(0, 6, 12, 18, 24),
  labels = c("1st-6th", "7th-12th", "13th-18th", "19th-24th")
)

means = function(y, keep = TRUE)
  tapply(y[keep], list(a_m$home_away[keep], a_m$quarter[keep]), mean)[c("Home", "Away"), ]
exc_8_0 = a_m$goals_scored < 8

# Figure 2 values
round(means(a_m$goals_scored), 2)                  # 3.33 at home to the bottom six
round(means(a_m$goals_scored, exc_8_0), 2)         # 2.40 without the 8-0 win
round(means(a_m$goals_conceded), 2)                # 2.00 away to the top six; home better in 7 of 8 pairs
all(table(a_m$opponent_rank, a_m$home_away) == 1)  # every opponent played once home, once away

pdf(
  "q2_figure1.pdf",
  width = 6.3,
  height = 1.45,
  pointsize = 8
)

par(
  mfrow = c(1, 2),
  mar = c(3.0, 3.4, 1.2, 0.5),
  mgp = c(1.9, 0.55, 0)
)

b = barplot(
  means(a_m$goals_scored, exc_8_0),
  beside = TRUE,
  col = c("steelblue", "tomato"),
  ylim = c(0, 3.8),
  main = "Goals scored by Ashford",
  ylab = "Goals per match",
  xlab = "Opponent's final league position",
  legend.text = c("Home", "Away"),
  args.legend = list(x = "topleft", bty = "n")
)

rect(
  b[1, 4] - 0.5,
  means(a_m$goals_scored, exc_8_0)[1, 4],
  b[1, 4] + 0.5,
  means(a_m$goals_scored)[1, 4],
  lty = 2,
  border = "black"
)

text(b[1, 4] - 0.5, means(a_m$goals_scored)[1, 4] - 0.2, "incl. 8-0 win", pos = 2)
barplot(
  means(a_m$goals_conceded),
  beside = TRUE,
  col = c("steelblue", "tomato"),
  ylim = c(0, 3.8),
  main = "Goals conceded by Ashford",
  xlab = "Opponent's final league position",
  legend.text = c("Home", "Away"),
  args.legend = list(x = "topright", bty = "n")
)
par(mfrow = c(1, 1))
dev.off()


## Model Selection ----

# opponent position measured from midtable (12.5)
# + for goals scored, - for goals conceded
team_goals$position_advantage = ifelse(
  team_goals$scored == 1,
  team_goals$opponent_rank - 12.5,
  -(team_goals$opponent_rank - 12.5)
)

# creates the full model with all interactions
full_model = glm(goals ~ scored * home * position_advantage,
                 family = poisson,
                 data = team_goals)

summary(full_model)

# Step does backward elimination selection by AIC
# gives the final model output after removing terms until AIC stops reducing.
final_model = step(full_model, direction = "backward", test = "Chisq")

summary(final_model)
