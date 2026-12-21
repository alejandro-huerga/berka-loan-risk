# Loan Default Risk Analysis — Berka Dataset

## Business question

Which account behaviours in the 90 days before a loan is granted are associated with a subsequent default?

This project explores historical banking data from the PKDD'99 Discovery Challenge to identify financial patterns associated with loan default and build an interpretable baseline classification model.

## Dataset

The Berka dataset (Berka & Sochorova), from the PKDD'99 Discovery Challenge, was accessed through the [CTU Relational Dataset Repository](https://relational.fel.cvut.cz/dataset/Financial).

The dataset contains information on clients, accounts, transactions, loans, and districts. The original data is not included in this repository.

- **682 loans** across 682 distinct accounts.
- **76 defaults** (11.1%), defined as loan status B or D.
- Transaction records covering the period up to December 1998.

## Methodology

The analysis was conducted using **SQL and Python**, following these main steps:

1. **Data exploration and quality checks:** examined the relational structure, missing values, date ranges, loan outcomes, and transaction consistency.
2. **Feature engineering with SQL:** aggregated account transactions over a 90-day window strictly before each loan date.
3. **Behavioural analysis:** constructed indicators of account activity, cash flow, balance variability, and penalty interest.
4. **Model development:** trained a logistic regression classifier using a pipeline with median imputation and standardisation.
5. **Model evaluation:** compared feature sets using repeated stratified 5-fold cross-validation (10 repeats), evaluating AUC, KS statistic, precision, recall, and F1-score.
6. **Temporal sensitivity analysis:** compared 90-day and 180-day observation windows on the 600 loans with sufficient history for both.

## Key findings

### Account behaviour and default

- Loans with fewer than 10 transactions in the 90 days before disbursement had a **36.8% default rate**, compared with **9.6%** for loans with at least 10 transactions (14/38 vs. 62/644).
- Penalty interest was strongly associated with default: 16 of the 18 loans with recorded penalty interest defaulted.
- Default rates increased across quartiles of the payment-to-income ratio, from 4.7% in the lowest quartile to 21.6% in the highest.

### Predictive modelling

The reference logistic regression model used five features related to account activity and financial behaviour, including transaction frequency, penalty interest, balance variability, debit-to-credit ratio, and payment-to-income ratio.

- **AUC:** 0.833 ± 0.075
- **KS statistic:** 0.623 ± 0.125

These results suggest that pre-loan account information contains useful signals for distinguishing between defaulted and non-defaulted loans.

### Observation window sensitivity

Extending the observation window from 90 to 180 days produced a modest improvement in discrimination:

| Metric | 90 days | 180 days |
|---|---:|---:|
| AUC | 0.830 ± 0.056 | 0.853 ± 0.047 |
| KS | 0.618 ± 0.094 | 0.634 ± 0.095 |

The 90-day window was retained for the main analysis, while the 180-day window was used as a sensitivity check.

## Visualisations

### Account activity over time

![Active vs existing accounts](figures/active_vs_existing_accounts.png)

### Default rate by feature quartile

![Default rate by quartile](figures/default_rate_by_quartile.png)

### Payment-to-income ratio

![Payment to income](figures/payment_to_income.png)

### Logistic regression coefficients

![Logistic regression coefficients](figures/logistic_regression_coefficients.png)

### Precision-recall trade-off

![Precision recall threshold](figures/precision_recall_threshold.png)

### Default and non-default score distributions

![KS distribution](figures/ks_distribution.png)

## Tools

- **SQL / SQLite:** data extraction, joins, aggregations, and window-based feature engineering.
- **Python:** pandas, NumPy, Matplotlib, SciPy, and scikit-learn.
- **Environment:** Jupyter Notebook, Git, and GitHub.

## Limitations

- The dataset contains only 682 loans and 76 defaults, limiting the robustness and generalisability of the results.
- Cross-validation results are exploratory; model and feature-set comparisons were conducted using the same repeated folds, rather than an independent test set.
- Observed relationships are associations, not evidence of causation.
- The dataset is historical and should not be considered representative of current lending behaviour.

## How to reproduce

### Requirements

- Python 3
- SQLite (accessed through Python's `sqlite3` module)

### Setup

1. Clone the repository:

   ```bash
   git clone https://github.com/alejandro-huerga/berka-loan-risk.git
   cd berka-loan-risk
   ```

2. Generate the SQLite database:

   The database is not included in this repository. Before running the analysis notebook, you **must** execute the following command from the project root:

   ```bash
   python scripts/create_db.py
   ```

   This script connects to the public CTU MySQL server, downloads the Financial dataset tables, and creates the local SQLite database at `sql/berka.db`.