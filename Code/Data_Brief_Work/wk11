#Generalised Linear Mixed Models

# install.packages("lme4") in R console

library(lme4)

players <- read.csv("league_players.csv")
players$team <- as.factor(players$team)
players$position <- as.factor(players$position)
players$minutes_k <- players$minutes_played / 1000

round(sort(tapply(players$injured, players$team, mean)), 3)

pois1 <- glmer(prev_injuries ~ (1 | team), data = players, family = poisson())
summary(pois1)

pois2 <- glmer(prev_injuries ~ position + age + (1 | team),
               data = players, family = poisson())
summary(pois2)

pois.glm <- glm(prev_injuries ~ position + age, data = players, family = poisson())
summary(pois.glm)
AIC(pois1); AIC(pois2); AIC(pois.glm)

bin1 <- glmer(injured ~ (1 | team), data = players, family = binomial())
summary(bin1)

bin2 <- glmer(injured ~ position + age + minutes_k + training_load +
                prev_injuries + bmi + (1 | team),
              data = players, family = binomial())
summary(bin2)

bin.glm <- glm(injured ~ position + age + minutes_k + training_load +
                 prev_injuries + bmi, data = players, family = binomial())
summary(bin.glm)
AIC(bin1); AIC(bin2); AIC(bin.glm)

round(exp(fixef(bin2)), 3)
