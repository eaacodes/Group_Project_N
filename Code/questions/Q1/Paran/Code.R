# Q1: which players are most at risk of injury, and when does training load matter?

# install.packages(c("MASS","arm","lme4")

library(MASS)
library(arm)
library(lme4)

p <- read.csv("League_Players.csv")
p$position <- factor(p$position, levels = c("DEF", "GK", "MID", "FWD"))
p$age_c <- p$age - 25
p$min_k <- p$minutes_played / 1000
p$bmi_c <- p$bmi - 23.5
p$age_grp <- cut(p$age, c(16, 23, 27, 37), labels = c("17-23", "24-27", "28-36"))

nrow(p); mean(p$injured)
rate <- function(f) round(cbind(n = table(f), pct = 100 * tapply(p$injured, f, mean)), 1)
rate(p$position); rate(p$training_load); rate(p$prev_injuries); rate(p$age_grp)
round(100 * tapply(p$injured, list(p$age_grp, p$training_load), mean), 1)
table(p$age_grp, p$training_load)
round(cor(p[, c("age", "minutes_played", "training_load", "prev_injuries", "bmi")]), 2)

png("fig1_eda.png", width = 2000, height = 900, res = 220)
par(mfrow = c(1, 2), mar = c(4.5, 4.5, 2, 1))
cols <- c("grey60", "steelblue", "firebrick")
pct <- 100 * tapply(p$injured, list(p$training_load, p$age_grp), mean)
matplot(1:5, pct, type = "b", pch = 15:17, lty = 1, col = cols, ylim = c(0, 60),
        xlab = "Training load (1 = low, 5 = high)", ylab = "% injured",
        main = "(a) By training load and age")
legend("topleft", legend = levels(p$age_grp), title = "Age", pch = 15:17,
       col = cols, lty = 1, bty = "n", cex = 0.85)
pi_tab <- 100 * tapply(p$injured, p$prev_injuries, mean)
bp <- barplot(pi_tab, col = "grey75", ylim = c(0, 55), xlab = "Injuries in previous 3 seasons",
              ylab = "% injured", main = "(b) By previous injuries")
text(bp, pi_tab + 3, paste0("n=", table(p$prev_injuries)), cex = 0.8)
dev.off()

m_main <- glm(injured ~ position + age_c + min_k + training_load + prev_injuries + bmi_c,
              family = binomial, data = p)
anova(m_main, update(m_main, . ~ . - training_load + factor(training_load)),
      test = "Chisq")
anova(m_main, update(m_main, . ~ . - prev_injuries + factor(prev_injuries)),
      test = "Chisq")

m0 <- glm(injured ~ (position + age_c + min_k + prev_injuries + bmi_c) * training_load,
          family = binomial, data = p)
drop1(m0, test = "Chisq")
m1 <- update(m0, . ~ . - min_k:training_load)
drop1(m1, test = "Chisq")
m2 <- update(m1, . ~ . - min_k)
drop1(m2, test = "Chisq")
m3 <- update(m2, . ~ . - position:training_load)
drop1(m3, test = "Chisq")
m4 <- update(m3, . ~ . - bmi_c:training_load)
drop1(m4, test = "Chisq")
m5 <- update(m4, . ~ . - bmi_c)
drop1(m5, test = "Chisq")
m6 <- update(m5, . ~ . - position)
drop1(m6, test = "Chisq")
fin <- update(m6, . ~ . - prev_injuries:training_load)
drop1(fin, test = "Chisq")
summary(fin)
c(with_prev_load = AIC(m6), final = AIC(fin))
anova(fin, update(fin, . ~ . + I(age_c^2)), test = "Chisq")

anova(fin, m0, test = "Chisq")

n <- nrow(p); cd <- cooks.distance(fin)
max(cd); sum(cd > 4 / n)
top <- order(cd, decreasing = TRUE)[1:5]
p[top, c("age", "training_load", "prev_injuries", "injured")]
round(cbind(all = coef(fin), without_top5 = coef(update(fin, data = p[-top, ]))), 3)

png("fig3_diagnostics.png", width = 2000, height = 900, res = 220)
par(mfrow = c(1, 2), mar = c(4.5, 4.5, 2, 1))
binnedplot(fitted(fin), resid(fin, type = "response"), nclass = 20,
           xlab = "Fitted probability", main = "(a) Binned residuals")
plot(cd, type = "h", xlab = "Player", ylab = "Cook's distance", main = "(b) Cook's distances")
abline(h = 4 / n, lty = 2, col = "red")
dev.off()

g <- glmer(injured ~ age_c * training_load + prev_injuries + (1 | team),
           family = binomial, data = p)
summary(g)
c(GLM = AIC(fin), GLMM = AIC(g))

round(exp(cbind(OR = coef(fin), confint(fin))), 3)

load_at_age <- function(a) {
  m <- glm(injured ~ I(age - a) * training_load + prev_injuries, family = binomial, data = p)
  c(age = a, exp(c(OR = coef(m)[["training_load"]], confint(m)["training_load", ])))
}
round(t(sapply(c(20, 25, 28, 31, 34), load_at_age)), 2)
25 - coef(fin)[["training_load"]] / coef(fin)[["age_c:training_load"]]

ages <- 18:35
curve_or <- t(sapply(ages, load_at_age))
ages[curve_or[, "2.5 %"] > 1]
png("fig2_load_by_age.png", width = 1400, height = 1000, res = 220)
par(mar = c(4.5, 4.5, 1, 1))
plot(ages, curve_or[, "OR"], type = "n", log = "y", ylim = c(0.3, 7),
     xlab = "Age (years)", ylab = "Odds ratio per +1 training load")
polygon(c(ages, rev(ages)), c(curve_or[, "2.5 %"], rev(curve_or[, "97.5 %"])),
        col = adjustcolor("steelblue", 0.3), border = NA)
lines(ages, curve_or[, "OR"], lwd = 2); abline(h = 1, lty = 2)
dev.off()

sapply(c(load3 = 3, load5 = 5), function(L) {
  m <- glm(injured ~ age_c * I(training_load - L) + prev_injuries, family = binomial, data = p)
  round(exp(5 * c(OR = coef(m)[["age_c"]], confint(m)["age_c", ])), 2)
})

nd <- data.frame(age = c(20, 25, 30), training_load = c(5, 3, 5), prev_injuries = c(0, 0, 2))
nd$age_c <- nd$age - 25
pr <- predict(fin, nd, type = "link", se.fit = TRUE)
cbind(nd[, 1:3], round(100 * plogis(cbind(prob = pr$fit, lower = pr$fit - 1.96 * pr$se.fit,
                                          upper = pr$fit + 1.96 * pr$se.fit)), 1))
