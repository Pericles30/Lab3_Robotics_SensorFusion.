# Part B: R Deployment - Robotics Sensor Fusion

# 1. Simulate an 80 x 500 Sensor Matrix

set.seed(123)

n <- 80
p <- 500

# Generate correlated sensor features
camera_base <- rnorm(n)
lidar_base <- rnorm(n)
imu_base <- rnorm(n)
thermal_base <- rnorm(n)

sensor_data <- matrix(0, nrow = n, ncol = p)

# Camera pixels (1-200)
for (j in 1:200) {
  sensor_data[, j] <- camera_base + rnorm(n, sd = 0.2)
}

# LIDAR features (201-350)
for (j in 201:350) {
  sensor_data[, j] <- lidar_base + rnorm(n, sd = 0.3)
}

# IMU features (351-450)
for (j in 351:450) {
  sensor_data[, j] <- imu_base + rnorm(n, sd = 0.2)
}

# Thermal features (451-500)
for (j in 451:500) {
  sensor_data[, j] <- thermal_base + rnorm(n, sd = 0.3)
}

colnames(sensor_data) <- paste0("Sensor_", 1:p)

# 2. Standardize Data and Perform PCA

sensor_scaled <- scale(sensor_data)

pca_result <- prcomp(sensor_scaled, center = TRUE, scale. = FALSE)

# Calculate explained variance
explained_variance <- pca_result$sdev^2 / sum(pca_result$sdev^2)

cumulative_variance <- cumsum(explained_variance)

# Scree Plot
plot(explained_variance,
     type = "b",
     main = "Scree Plot of Sensor Data",
     xlab = "Principal Components",
     ylab = "Proportion of Variance Explained")

# Cumulative variance plot
plot(cumulative_variance,
     type = "b",
     main = "Cumulative Explained Variance",
     xlab = "Principal Components",
     ylab = "Cumulative Variance")

abline(h = 0.95, lty = 2)

# Number of components capturing 95% variance
k <- which(cumulative_variance >= 0.95)[1]

cat("Number of components required for 95% variance:", k, "\n")

# 3. Project Data onto First K Principal Components

pca_scores <- pca_result$x[, 1:k]

cat("Dimensions of reduced sensor data:",
    dim(pca_scores), "\n")

# 4. Evaluation Using Mahalanobis Distance

# Install and load Graphical Lasso package
if (!requireNamespace("glasso", quietly = TRUE)) {
  install.packages("glasso")
}

library(glasso)

# Estimate covariance matrix
cov_matrix <- cov(sensor_scaled)

# Apply Graphical Lasso
glasso_result <- glasso(cov_matrix, rho = 0.1)

# Regularized precision matrix
precision_matrix <- glasso_result$wi

# Generate a dangerous test observation
set.seed(456)

obstacle <- sensor_scaled[1, ] +
  rnorm(p, mean = 3, sd = 0.5)

# Mahalanobis distance using Graphical Lasso
mean_sensor <- colMeans(sensor_scaled)

diff_original <- obstacle - mean_sensor

distance_glasso <- sqrt(
  as.numeric(t(diff_original) %*%
               precision_matrix %*%
               diff_original)
)

cat("Mahalanobis Distance using Graphical Lasso:",
    distance_glasso, "\n")

# Mahalanobis distance using PCA reduced scores
obstacle_pca <- predict(
  pca_result,
  newdata = matrix(
    obstacle,
    nrow = 1,
    dimnames = list(NULL, colnames(sensor_data))
  )
)[1, 1:k]

pca_mean <- colMeans(pca_scores)

pca_cov <- cov(pca_scores)

pca_precision <- solve(pca_cov)

diff_pca <- obstacle_pca - pca_mean

distance_pca <- sqrt(
  as.numeric(t(diff_pca) %*%
               pca_precision %*%
               diff_pca)
)

cat("Mahalanobis Distance using PCA:",
    distance_pca, "\n")

# 5. Compare Both Distance Metrics

distance_comparison <- data.frame(
  Method = c("Graphical Lasso", "PCA"),
  Mahalanobis_Distance = c(
    distance_glasso,
    distance_pca
  )
)

print(distance_comparison)

barplot(
  distance_comparison$Mahalanobis_Distance,
  names.arg = distance_comparison$Method,
  main = "Comparison of Mahalanobis Distances",
  xlab = "Methods",
  ylab = "Mahalanobis Distance",
  col = c("skyblue", "orange")
)

# Display final results
cat("\n--- Sensor Fusion Evaluation ---\n")
cat("Original Features:", p, "\n")
cat("Number of Observations:", n, "\n")
cat("Selected PCA Components:", k, "\n")
cat("Variance Captured:",
    round(cumulative_variance[k] * 100, 2), "%\n")
cat("Graphical Lasso Distance:",
    round(distance_glasso, 4), "\n")
cat("PCA Distance:",
    round(distance_pca, 4), "\n")
