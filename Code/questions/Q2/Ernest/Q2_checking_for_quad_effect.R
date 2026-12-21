# Check: does the effect of opponent position curve?
quad_model = update(final_model, . ~ . + I(position_advantage^2))
anova(final_model, quad_model, test = "Chisq")
round(c(straight = AIC(final_model), curved = AIC(quad_model)), 1)

# Same check without the 8-0 win (match 46)
quad_no_8_0 = update(final_no_8_0, . ~ . + I(position_advantage^2))
anova(final_no_8_0, quad_no_8_0, test = "Chisq")
round(c(straight = AIC(final_no_8_0), curved = AIC(quad_no_8_0)), 1)

# Home ratio with and without the curve
round(exp(c(straight = coef(final_model)[["home"]], curved = coef(quad_model)[["home"]])), 2)

