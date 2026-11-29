# A/B Testing — Landing Page Conversion Analysis

## Power BI dashboard
<img width="1455" height="797" alt="image" src="https://github.com/user-attachments/assets/17dcdf96-b57b-4e4f-9d94-11e51a598afd" />

One-page dashboard highlights the experiment's descriptive results, daily conversion trends, user counts, and data-quality checks.

| Distinct users across full dataset | 290,584 |
| Control conversion rate | 12.11% |
| Treatment conversion rate | 11.96% |
| Absolute lift (treatment − control) | −0.15 percentage points |
| Approximate relative lift | −1.24% |

## Questions answered

1. What is the sample size and conversion rate in each experiment arm?
2. Did treatment have a positive or negative observed conversion lift?
3. How do conversion rates vary by day?
4. Are there duplicate user IDs, cross-arm assignments, or mismatched exposures?
5. Is the estimated effect statistically distinguishable from zero after consistent user-level handling?
6. Should the company retain the old page, test further, or consider rollout?

## Dataset

Source: [Kaggle — A/B Testing (zhangluyuan)](https://www.kaggle.com/datasets/zhangluyuan/ab-testing) 

## Business recommendation (dashboard-only evidence)

- Analyzed a public landing-page experiment using Python and SQL to compare control and treatment conversion rates and audit duplicate user assignments.
- Evaluated conversion-rate difference using a two-proportion Z-test and 95% confidence interval **[insert your verified result and p-value]**.
- Built a one-page Power BI dashboard showing experiment KPIs, conversion trends, and data-quality limitations to support a rollout recommendation.

*The portfolio project analyzes a public dataset and is not evidence of conducting a live business experiment.*

## Manual GitHub upload

No terminal is required. Follow [`GITHUB_UPLOAD_START_HERE.md`](GITHUB_UPLOAD_START_HERE.md) to upload the contents of this package directly through the GitHub website.

## Business questions and recommendations

See [`docs/portfolio_recommendations.md`](docs/portfolio_recommendations.md) for two key questions grounded in the Power BI screenshot.
