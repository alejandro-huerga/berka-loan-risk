# Project Decisions and Data Findings

## 1. Account and Transaction Data

### Dataset coverage

- The dataset contains 4,500 accounts, opened between 1993-01-01 and 1997-12-29.
- No new accounts were opened during 1998.
- Transactions extend through 1998-12-31. December 1998 therefore appears to be a complete month.
- The number of active accounts stabilizes towards the end of the observation period because the account portfolio is closed to new accounts.

### Account opening patterns

The monthly number of new accounts shows noticeable changes around the beginning of 1994 (a decrease) and 1996 (an increase). These changes could reflect bank policy changes or characteristics of the dataset construction.

To investigate whether these changes affected the account distribution, the observation period was divided into yearly phases.

- The proportions of accounts across phases changed by less than 1%, within the expected range of random variation.
- District-level proportions showed differences of approximately 1–2 standard deviations.
- A chi-square test found no evidence of changes in the district distribution across phases (p = 0.52).

No significant temporal or geographical sampling inconsistency was identified.

### Account opening and first transaction

All 4,500 accounts have their first transaction on the same day as their opening date (zero inconsistencies).

The account opening date is therefore used as the account start date.

## 2. Loan Data and Observation Window

### Loan structure and default definition

- Each account has at most one loan.
- The dataset contains 682 loans.
- 76 loans (11.14%) are classified as defaults (statuses B and D).
- Loan payments are exactly equal to `amount / duration`; therefore, `payments` is redundant and excluded from the feature set.

### Account history before the loan

The time between account opening and loan issuance was examined to determine the available historical information.

All loans have at least 90 days of account history before loan issuance. Therefore, a 90-day observation window can be used without excluding loans due to insufficient account history.

An additional 180-day window is evaluated later as a sensitivity analysis.

### Transaction selection

Transactions are included only when they occur within the observation window and strictly before the loan date:

- Transaction date must be earlier than the loan date.
- Transaction date must be greater than or equal to the loan date minus the observation window.

This prevents information recorded after loan issuance from entering the model.

### Minimum transaction activity

Loans with very few transactions may not provide enough information for reliable behavioural features.

An initial threshold of fewer than 5 transactions was considered too restrictive due to the small number of affected loans. A threshold of fewer than 10 transactions was retained instead.

- 38 loans have fewer than 10 transactions, with a default rate of 36.8%.
- The remaining 644 loans have a default rate of 9.6%.

The threshold is exploratory and was selected after inspecting the data.

## 3. Transaction Ordering and Balance Reliability

### Within-day transaction ordering

The transaction ID (`trans_id`) does not reliably represent the chronological order of transactions within a day.

Interest postings (`UROK`, `SANKC. UROK`) have IDs above those of other transactions but are applied first in the balance chain. This was verified using account 31 on 1998-02-28.

Ordering interest postings first improves balance-chain consistency from 41–73% to 82–91%, but does not achieve full consistency.

A cumulative-sum reconstruction also fails to reproduce the recorded balances reliably: only 11.8% of days match.

Consequently, the recorded balance field is used as provided.

Transaction signs were verified against the balance chain:

- `PRIJEM`: credit.
- `VYDAJ` and `VYBER`: debit.

### Balance feature selection

Because within-day ordering cannot be fully recovered, order-dependent features require additional caution.

The primary balance features are:

- `avg_balance`
- `min_balance`
- `max_balance`

These are order-independent and can be calculated reliably.

`last_balance` is retained only as an optional feature with an uncertainty flag.

- 51 of 682 loans (7.5%) have a last-day balance range exceeding 10% of their average balance.
- These cases are flagged because the final balance may depend on the unresolved ordering of transactions within that day.

## 4. Client and District Features

### Age

The minimum observed age at loan issuance is 13.6 years, indicating that some loan owners are recorded as minors.

- 30 of 682 loans (4.4%) have an owner under 18.
- Their default rate is 6.7% (2/30), compared with 11.3% among the remaining loans.

The difference is consistent with random variation given the small number of observations.

Minors are retained and flagged using `is_minor`. It is unclear whether these records represent actual minors or dataset anonymisation.

### District variables

District attributes A12 (1995 unemployment) and A15 (1995 crimes) each contain one missing value.

Only the complete 1996 variables (A13 and A16) are used in the model.

District-level features are retained as contextual information rather than assumed to provide strong individual-level predictive signals.

## 5. Behavioural Features and Exploratory Analysis

### Penalty interest

- 18 loans (2.6%) have penalty-interest postings within the 90-day observation window.
- 16 of these loans defaulted (88.9%).
- The default rate among loans without penalty-interest postings is 9.0%.
- Fisher's exact test gives an odds ratio of 80.5.

The variable `n_negative_balance` is nested within the penalty-interest group and is therefore redundant.

### Low account activity

The low-activity indicator identifies accounts with fewer than 10 transactions in the observation window.

Penalty interest and low activity do not overlap:

- 0 loans are flagged by both indicators.
- Approximately 1 overlap would be expected under independence.

Together, the two indicators flag 56 loans (8.2%), with a default rate of 53.6%. They cover 30 of the 76 defaults (39.5%).

The remaining 626 loans have a default rate of 7.3%.

These are in-sample descriptive results. The activity threshold was selected after inspecting the data and should not be interpreted as an independently validated cutoff.

### Payment-to-income ratio

`payment_to_income` compares the monthly loan payment with estimated monthly account credits.

Extreme values occur because some accounts have very low credit inflows during the observation window (maximum value: 450).

Total credits include all incoming transactions, not exclusively salary. Therefore, this variable is only an approximate measure of payment burden.

The distribution is strongly right-skewed, so a logarithmic transformation is used in the model.

Default rates increase monotonically across its quartiles, from 4.7% to 21.6%.

## 6. Model Evaluation and Selection

### Model comparison

Four feature configurations were evaluated using repeated stratified 5-fold cross-validation (10 repetitions).

The `account_only` model achieved the highest mean ROC-AUC (0.833 ± 0.075) and KS statistic (0.623 ± 0.125) among the evaluated configurations.

The `account_behavior` model, based exclusively on account activity features, achieved:

- ROC-AUC: 0.817 ± 0.072
- KS: 0.577 ± 0.126

### Classification threshold

The `account_only` model achieved its highest mean F1-score among the tested thresholds at 0.2 (0.532).

However, threshold 0.3 provided a similar F1-score (0.526), with higher precision (0.621) and lower recall (0.473).

A threshold of 0.3 was therefore retained as a provisional reference for classification analysis. This threshold has not been independently validated.

### Model selection

`account_only` was selected as the reference model because it achieved the strongest overall discrimination metrics among the evaluated configurations while using only five features.

`account_behavior` was retained as a complementary model to assess the predictive information contained in account activity alone.

### Limitations

- The dataset contains only 682 loans and 76 defaults.
- Cross-validation results have considerable fold-to-fold variability.
- Model configurations and classification thresholds were compared using the same repeated cross-validation procedure. Their reported performance should therefore be interpreted as exploratory rather than as an independent estimate of generalization performance.
- The model is intended for analytical exploration and not for real-world credit decisions.

## 7. Temporal Window Sensitivity Analysis

The reference model was evaluated using both 90-day and 180-day transaction windows.

To ensure a fair comparison, both models were trained and evaluated on the same subset of 600 loans with at least 180 days of account history.

| Metric | 90-day window | 180-day window |
|---|---:|---:|
| AUC | 0.830 ± 0.056 | 0.853 ± 0.047 |
| KS | 0.618 ± 0.094 | 0.634 ± 0.095 |

Classification metrics showed mixed results across thresholds:

- At 0.2, the 90-day window achieved slightly higher precision, recall and F1.
- At 0.3, both windows achieved nearly identical F1 scores.
- At 0.5, the 180-day window achieved higher recall and F1, but lower precision.

**Decision:** Retain the 90-day window as the reference specification. The 180-day window provides a modest improvement in ranking performance, but the differences are small and classification results are mixed. Therefore, the evidence does not establish a clear overall advantage for either window.

The comparison is exploratory and uses repeated cross-validation on the same dataset; it should not be interpreted as independent validation of the performance difference.