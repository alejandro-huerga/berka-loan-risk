# Loan default risk analysis (Berka dataset)

Work in progress. Business question: which account behaviours in the 90 days before
a loan is granted anticipate a later default?

## Data
PKDD'99 Discovery Challenge financial dataset (Berka & Sochorova), accessed via the
CTU Relational Dataset Repository. The data is not included in this repository.

## How to reproduce
1. `pip install -r requirements.txt`
2. `python scripts/create_db.py` (creates `sql/berka.db`)
3. Run the notebooks in `notebooks/`

## Key findings so far
- 682 loans, 11.1% defaults (status B or D); each account has at most one loan.
- Loans with fewer than 10 transactions in the 90 days before disbursement
  default at 36.8% vs 9.6% for the rest (14/38 vs 62/644).