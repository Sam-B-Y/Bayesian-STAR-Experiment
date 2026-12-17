# Multiple comparisons and multilevel models: the Tennessee STAR experiment

In the kindergarten year of the Tennessee STAR experiment, students and teachers in 79 schools were randomly put into small or regular classes within each school, to try to estimate the effect of small class size on student performance. In this implementation, each school gives its own noisy estimate of that effect, and with 79 noisy estimates, some look significant just because of noise. The classical fix (Bonferroni, false discovery rate) widens every interval; Gelman, Hill and Yajima (2012) argue that a multilevel model does better by pulling the estimates toward each other instead. This project tests that argument. On average, small classes raised kindergarten math scores by about 0.18 control-group standard deviations, and the multilevel model gives more reliable school-level claims than the classical corrections, but which individual schools benefited is uncertain.

The full write-up is [report.pdf](report.pdf), produced by [report.Rmd](report.Rmd).

![Classical estimates vs the multilevel model](figures/readme-hero-1.png)

The 79 schools, ordered by their separate (classical) estimate, with 95% intervals: black if the interval excludes 0 (a claim), gray otherwise. Left: each school analyzed on its own. Right: the multilevel model, which pulls every school toward the common mean (dashed line). School 73, the only school where small classes seemed harmful, is in red.

## What is compared

Each school $j$ gives an estimate $y_j$ (the difference in mean math scores between small and regular classes) with a standard error $s_j$, and the true effects $\theta_j$ are estimated with:

- three classical procedures: unadjusted 95% intervals, Bonferroni, and Benjamini–Hochberg (BH);
- M1, independent priors $\theta_j \sim N(0, 1)$, which ignore the other schools;
- M2, shrinkage toward 0, $\theta_j \sim N(0, \tau^2)$;
- M3, the horseshoe prior, made for sparse problems;
- M4, the hierarchical model $\theta_j \sim N(\mu, \tau^2)$, which learns both the common mean $\mu$ and the spread $\tau$ from the data;
- (H), the same hierarchical model fitted to the 5,871 students directly, once with a Gibbs sampler, and once with Stan.

Every procedure "claims" the sign of a school's effect when its interval excludes 0, and a claim is wrong if the sign is wrong. A simulation study with 10 scenarios built around the STAR standard errors (normal effects with different means and spreads, one heavy-tailed scenario, one sparse scenario, one calibrated to STAR, and one with a minority of harmed schools) compares how many correct and wrong claims each procedure makes, along with RMSE, coverage and exaggeration of the claimed effects.

## Main findings

- Classical analysis: unadjusted tests find 17 schools with a positive effect and 1 with a negative one (school 73), Bonferroni 8 and 1, and BH 11 and 1.
- The average effect is 0.18 control-group sd (95% interval 0.08 to 0.28) under the hierarchical model, and it stays at 0.18 under every robustness check (other priors, school-specific standard errors, correlated classmates).
- In the scenario calibrated to STAR, the hierarchical model makes 22.4 correct and 0.12 wrong claims per data set, against 25.9 and 0.27 for unadjusted tests, 16.3 and 0.05 for BH, and 7.3 and 0 for Bonferroni. So, it gives up a few correct claims to halve the wrong ones, while the classical corrections give up many more. Only when most effects are exactly zero do BH and the horseshoe do better.
- Learning the common mean matters since the average effect isn't 0, and with 79 schools the hierarchical model's RMSE is within 2% of an oracle that knows the true mean and spread, except when the effects barely vary.
- The hierarchical model claims 16 schools with a positive effect, and school 73, which is pulled from −1.05 to −0.69 but stays negative. These claims assume students in the same classroom are independent. With a design effect of 2, which a small within-classroom correlation would give, only 9 schools are claimed and school 73's interval includes 0.
- 810 of the 3,081 pairs of schools are confidently ordered by unadjusted tests, 412 by BH, 78 by Bonferroni and 558 by the hierarchical model, which gets under 1% of its orderings wrong in the STAR-like simulation. Still, the ranks themselves are very uncertain: the median 95% rank interval spans 52 of the 79 places.
- The Gibbs sampler and Stan agree within Monte Carlo error, and Stan is about 5 times more efficient per second for the between-school sd.
- School location (inner-city, suburban, rural, urban) explains little of the variation between schools: about 7% on average, with up to about 20% not ruled out.

![Correct and wrong claims in four simulated scenarios](figures/readme-tradeoff-1.png)

Average number of correct and wrong claims per simulated data set of 79 schools (top left is best). Classical procedures are gray squares, the Bayesian models coloured circles, and the hierarchical model M4 the red-orange triangle.

![Partial pooling on STAR](figures/fig-pooling-1.png)

Partial pooling on STAR: each school's classical estimate moves toward the common mean (a), schools with fewer small-class students move more (b), and the between-school sd is learned from the data rather than the prior (c).

## Repository

```
report.Rmd                    analysis and write-up (knits to report.pdf)
report.pdf                    the report
stan/H.stan                   Stan model for the student-level hierarchical model (H)
data/star_k.rds               kindergarten STAR data: 5,871 students in 79 schools
results/sim_results.rds       output of the simulation study
results/model_H_results.rds   output of the Gibbs sampler and Stan runs for (H)
results/session_info.txt      R and package versions used for the saved results
figures/                      figures
```

## Data

`data/star_k.rds` is the kindergarten year of the `STAR` data frame of the R package AER (Kleiber and Zeileis, 2008), with one row per student who was in a STAR class in kindergarten and has a math score. The columns are `school` (the original school identifiers: 79 values between 1 and 80), `small` (1 for a small class, 0 for a regular class with or without an aide), `math` (the math score, standardized with the mean and sd of the regular-class students) and `urbanicity` (the school's location).

## References

Gelman, A., Hill, J. and Yajima, M. (2012). Why we (usually) don't have to worry about multiple comparisons. _Journal of Research on Educational Effectiveness_ 5, 189–211.

Kleiber, C. and Zeileis, A. (2008). _Applied Econometrics with R_. Springer.

Krueger, A. B. (1999). Experimental estimates of education production functions. _Quarterly Journal of Economics_ 114, 497–532.

The full list is at the end of the report.
