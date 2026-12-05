# Lab3_Robotics_SensorFusion.
1. Data Fusion Architecture
The autonomous rover sensor fusion system is designed to process multiple sensor inputs efficiently while overcoming the problems of high dimensionality and multicollinearity. The simulated dataset consists of 80 observations and 500 sensor features, representing camera pixels, LIDAR distances, IMU readings, and thermal sensor outputs. The sensor features are divided into four blocks, with highly correlated variables generated within each block to represent realistic sensor relationships.

Initially, the sensor data is standardized using the scale() function to bring all features to a common scale. Principal Component Analysis (PCA) is then applied to reduce the original 500 features into 10 principal components, which retain 95.01% of the total variance. These components form a low-dimensional fused state vector that reduces computational complexity while preserving most of the information.

Graphical Lasso is applied to the covariance matrix of the original 500 sensor features using a regularization parameter of 0.1. It estimates a sparse precision matrix, which helps address the singularity problem caused by highly correlated sensor measurements. Finally, Mahalanobis distances are calculated using both the Graphical Lasso precision matrix and the reduced PCA covariance matrix to evaluate the separation of a dangerous obstacle from normal sensor observations.

2. Mahalanobis Distance Formulas

Mahalanobis distance measures how far an observation is from the mean of a multivariate distribution while considering the correlations between variables. In this study, it is used to identify how unusual a dangerous test observation (obstacle) is compared to normal sensor observations.

1. General Mahalanobis Distance

D(x) = sqrt((x - μ)' Σ^(-1) (x - μ))

Where:
- x = Test observation (obstacle).
- μ = Mean vector of sensor observations.
- Σ = Covariance matrix.
- Σ^(-1) = Inverse covariance matrix.
- D(x) = Mahalanobis distance of the observation from the mean.
2. Graphical Lasso Mahalanobis Distance

D_GL = sqrt((x - μ)' Θ_hat (x - μ))

Where:
- Θ_hat = Regularized precision matrix estimated using Graphical Lasso.
- x = Dangerous test observation.
- μ = Mean of the original standardized sensor data.
- D_GL = Mahalanobis distance calculated using the Graphical Lasso precision matrix.
3. PCA Mahalanobis Distance

D_PCA = sqrt((z - z_bar)' S_z^(-1) (z - z_bar))

Where:
- z = PCA scores of the obstacle observation.
- z_bar = Mean of the retained PCA scores.
- S_z = Covariance matrix of the reduced PCA scores.
- S_z^(-1) = Inverse covariance matrix of the reduced PCA scores.
- D_PCA = Mahalanobis distance calculated in the reduced PCA feature space.
  
3. Prototype Evaluation Results
The prototype was implemented in R using a simulated sensor dataset containing 80 observations and 500 features. PCA successfully reduced the original 500 features to 10 principal components while retaining 95.01% of the total variance. This demonstrates that dimensionality reduction can preserve most of the sensor information while significantly reducing the number of variables required for processing.

Graphical Lasso was applied with a regularization parameter of 0.1 to estimate the precision matrix. The Mahalanobis distance of the dangerous obstacle using Graphical Lasso was 24.7543, whereas the distance obtained using PCA was 7.3218. Both methods produced positive distances, indicating that the test observation differs from the normal sensor distribution. However, the distances are calculated in different feature spaces and should not be directly compared as equivalent scores.

Prototype results summary
Parameter	Result
Number of observations	80
Original sensor features	500
Selected PCA components	10
Variance captured	95.01%
Graphical Lasso distance	24.7543
PCA distance	7.3218
Graphical Lasso rho	0.1

4. Conclusion
The prototype successfully demonstrates a hybrid sensor fusion architecture using PCA and Graphical Lasso. PCA reduced the dimensionality from 500 features to 10 components while preserving 95.01% of the total variance. Graphical Lasso provided a regularized precision matrix to handle the high-dimensional covariance estimation problem. The Mahalanobis distance calculations demonstrated how both approaches can identify deviations in sensor observations. Overall, the proposed architecture provides a foundation for efficient sensor processing, improved computational performance, and obstacle detection in autonomous rover systems.
