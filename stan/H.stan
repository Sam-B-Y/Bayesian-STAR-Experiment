// Model (H): student-level hierarchical model (centred parametrization)
//   Y_ij ~ N(gamma_j + delta_j * T_ij, sigma^2)
//   gamma_j ~ N(mu_g, tau_g^2),  delta_j ~ N(mu_d, tau_d^2)
//   mu_g, mu_d ~ N(0, 1),  tau_g ~ Cauchy+(0, 1),  tau_d ~ Cauchy+(0, 0.5)
//   1 / sigma^2 ~ Gamma(1/2, 1/2), i.e. sigma^2 ~ Inv-Gamma(1/2, 1/2)
data {
  int<lower=1> N;                         // number of students
  int<lower=1> J;                         // number of schools
  array[N] int<lower=1, upper=J> school;  // school of each student, coded 1..J
  vector[N] small;                        // treatment indicator T_ij
  vector[N] y;                            // math score Y_ij
}
parameters {
  real mu_g;               // mean of the school intercepts
  real mu_d;               // mean of the school effects
  real<lower=0> tau_g;     // sd of the school intercepts
  real<lower=0> tau_d;     // sd of the school effects
  real<lower=0> sigma2;    // residual variance
  vector[J] gamma;         // school intercepts
  vector[J] delta;         // school effects of small classes
}
transformed parameters {
  real<lower=0> sigma = sqrt(sigma2);   // residual sd (reported in Section 5 of the report)
}
model {
  mu_g ~ normal(0, 1);           // Stan's normal() takes the sd: A = 1
  mu_d ~ normal(0, 1);
  tau_g ~ cauchy(0, 1);          // with <lower=0> this is the half-Cauchy
  tau_d ~ cauchy(0, 0.5);        // c = 0.5
  sigma2 ~ inv_gamma(0.5, 0.5);  // same as 1 / sigma^2 ~ Gamma(1/2, 1/2)
  gamma ~ normal(mu_g, tau_g);
  delta ~ normal(mu_d, tau_d);
  y ~ normal(gamma[school] + delta[school] .* small, sigma);  // .* is elementwise
}
