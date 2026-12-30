#Introduction to GLMs

players <- read.csv("league_players.csv")
matches <- read.csv("ashford_matches.csv")

players$team <- as.factor(players$team)
players$position <- as.factor(players$position)
matches$home_away <- as.factor(matches$home_away)

summary(players)
summary(matches)

classification <- data.frame(
  variable = c("injured", "goals_scored", "goals_conceded",
               "minutes_played", "prev_injuries", "training_load",
               "age", "bmi", "position", "team",
               "home_away", "opponent_rank"),
  type = c("binary (0/1)", "count", "count", "continuous",
           "count", "score 1-5", "continuous", "continuous",
           "categorical", "categorical", "categorical",
           "whole number 1-24"),
  role = c("response", "response", "response",
           "response or explanatory", rep("explanatory", 8)),
  model = c("binomial, logit link", "Poisson, log link",
            "Poisson, log link", "normal, identity link",
            rep("-", 8))
)
classification

mean_var <- function(x) c(n = length(x), mean = mean(x), var = var(x),
                          ratio = var(x) / mean(x))

home <- matches$home_away == "Home"
goals <- rbind(mean_var(matches$goals_scored[home]),
               mean_var(matches$goals_scored[!home]),
               mean_var(matches$goals_conceded[home]),
               mean_var(matches$goals_conceded[!home]))
rownames(goals) <- c("Scored, home", "Scored, away",
                     "Conceded, home", "Conceded, away")
round(goals, 2)

home_scored <- matches$goals_scored[home]
round(mean_var(home_scored[home_scored != 8]), 2)

injury_load <- data.frame(load = 1:5, injured = NA, m = NA)
for (i in 1:5) {
  in_group <- players$training_load == i
  injury_load$injured[i] <- sum(players$injured[in_group])
  injury_load$m[i] <- length(players$injured[in_group])
}
injury_load$prop <- round(injury_load$injured / injury_load$m, 3)
injury_load

plot(injury_load$load, injury_load$prop, pch = 21, bg = "white",
     cex = injury_load$m / 40, xlim = c(0.5, 5.5), ylim = c(0, 0.4),
     xlab = "Training load (1 = low, 5 = high)",
     ylab = "Proportion injured")
text(injury_load$load, injury_load$prop, labels = injury_load$m,
     pos = 4, offset = 1.5, cex = 0.8)

minutes <- rbind(mean_var(players$minutes_played[players$injured == 0]),
                 mean_var(players$minutes_played[players$injured == 1]))
rownames(minutes) <- c("Not injured", "Injured")
round(minutes[, c("n", "mean", "var")], 1)
