# Load required packages
library(R.matlab)     # for readMat
library(lme4)         # for lmer()
library(lmerTest)     # for Type III ANOVA with Satterthwaite’s method
library(emmeans)      # for post hoc comparisons

# Load the data and correct structure
file_path <- 'D:/ARKO/DATA/MotorOutputVariability/dataMatrix.mat'
mat_data <- readMat(file_path)
mat <- matrix(unlist(mat_data$dataMatrix), ncol = 4, byrow = FALSE)
df <- data.frame(
  subjectID = as.factor(mat[,1]),
  condition = as.factor(mat[,2]),
  MEP_amplitude = as.numeric(mat[,3]),
  trial = as.integer(mat[,4])
)
str(df)
df$condition <- relevel(df$condition, ref = "Rest")

#######################################################
# Checking for model quality
model_raw <- lmer(MEP_amplitude ~ condition + (1 | subjectID), data = df)
plot(model_raw)                # Residuals vs fitted: check for fan shape
qqnorm(residuals(model_raw))   # QQ-plot
qqline(residuals(model_raw)) # If this fans out then we need to log transform


model_log <- lmer(log(MEP_amplitude) ~ condition + (1 | subjectID), data = df)
plot(model_log)
qqnorm(residuals(model_log))
qqline(residuals(model_log))

## Log transfomred model
#################################################

## FINAL MODEL ON LOG TRANSFORMED MEPS
# Remove Movt onset condition
df <- df[df$condition != "MovtOnset", ]

df$log_MEP <- log(df$MEP_amplitude)
model <- lmer(log_MEP ~ condition + (1 | subjectID), data = df)

summary(model)
anova(model, type = 3,ddf = "Kenward-Roger")

emm <- emmeans(model, pairwise ~ condition, adjust = "bonferroni", lmer.df = "kenward-roger")
print(emm$contrasts)

# Effect size
emm1 <- emmeans(model, ~condition)
(eff1<-eff_size(emm1, sigma = sigma(model), edf = df.residual(model)))

# Effect sizes
library(effectsize)
eta_squared(model, ci = 0.95, alternative = "two.sided")



### Plotting to see the means of log transformed data
library(dplyr)
library(ggplot2)

# Filter and average MEPs per subject per condition
df_avg <- df %>%
  filter(condition %in% c("Rest", "FTV200", "FTV700")) %>%
  group_by(subjectID, condition) %>%
  summarise(MEP_amplitude = mean(MEP_amplitude, na.rm = TRUE), .groups = "drop")

# Plot subject-level means + group means + 95% CI
ggplot(df_avg, aes(x = condition, y = MEP_amplitude)) +
  geom_jitter(width = 0.15, size = 2.5, alpha = 0.6, color = "steelblue") +  # subject means
  stat_summary(fun = mean, geom = "point", size = 4, color = "red") +        # group mean
  stat_summary(fun.data = mean_cl_boot, geom = "errorbar", width = 0.2, color = "red") +  # 95% CI
  theme_minimal() +
  labs(
    title = "Subject-Averaged MEP Amplitude by Condition",
    x = "Condition",
    y = "Mean MEP Amplitude"
  )

