Empezé generando el dataframe de transacciones y he cambiado el formato de la fecha y agrupado por meses. Enseguida plote el numero de cuentas por mes.

En este primero caso solo estan las cuentas con movimientos asdi que hice lo mismo con el datafram de accounts y a continuación plotee los dos.

He obtenido lo mismo resultado. Es probable que el banco cobre comisiones o tasas todos los meses de modo que siempre hay actividad.

Las cuentas se abren entre el 1 de enero de 1993 y el 29 de diciembre de 1997. No hay aperturas durante 1998.

Las transacciones llegan hasta el 31 de diciembre de 1998. Esto resuelve el aviso que te di sobre el último mes: termina el último día del año, así que diciembre de 1998 parece completo.

La curva se estabiliza porque el último año tiene la cartera cerrada

Al graficar el numero de nuevas cuentas por mes noto un cambio acentuado al empezar 1994 (descenso) y al empezar 1996 (subida). Los cambios suelen ser mas suaves asi que puede ser una nueva politica del banco o como se construyó el dataset.

Para verificar si la proporcion del recuento de cuentas se mantiene, he creado fases divididas por año.

Analizando como cambian las proporciones por año, he notado que se altera menos de 1% lo que esta dentro de la variación aleatoria (ruido)

Después, he analizado por districto, teniendo variaciones entre 1 y 2 sigmas (es normal tener 2 o incluso un poco más ya que el número de muestras es reducido).

Con un test chi2 no hay evidencia de cambios en la distribución por distrito entre fases (χ², p = 0,52)

Para buscar inconsistencias en los datos (si hay movimientos antes de la apertura de la cuenta) y tambien cuentas que tardaron en usarse.

All 4,500 accounts have their first transaction on the same day as their opening date (0 inconsistencies). The opening date is therefore used as the account start date.”

Analizando ahora los prestamos, vemos que cada cuenta tiene como maximo un prestamo

Ademas, vemos que los caracterizados como malos pagadores suman un 11.14%

Analizando la fecha del primer (y unico prestamo de cada cuenta) y la fecha de apertura, he sacado un histograma de cuantos cuentas hay para cada diferencia de dias entre abertura y prestamo

Adicionalmente, se ha notado que no hay ninguna cuenta antes de una diferencia de 90 dias asi que se ha tomado como ventana de analisis

Mezclo la tabla de transacciones con la de prestamos y cojo las que la fecha de transaccion es anterior al prestamo y mayor o igual que el prestamo menos la ventana de fecha (90 dias)

ahora quiero analizar cuantos tienen tan pocos prestamos que no son fiables

usando las cuentas que solo tienen menos de 5 transacciones antes del prestamo observamos que son demasiadas pocas para hacer estadistica asi que me quedo con 10 transacciones

Analizandolas vemos que las que tienen más que 10 les coresponden una tasa de 9.6%, mientras que las de menos de 10 un 36.8.


Within-day transaction order cannot be recovered from trans_id: interest postings (UROK, SANKC. UROK) have IDs above all other transactions but are applied first in the balance chain (verified on account 31, 1998-02-28). Ordering interest first raises balance-chain consistency from 41-73% to 82-91%, but not to 100%. Order-dependent features therefore use the end-of-day balance (cumulative signed amounts), which is order-independent. Signs verified from the balance chain: PRIJEM credit; VYDAJ and VYBER debits.

Balance-chain checks: signs are PRIJEM credit, VYDAJ/VYBER debit. Within-day order cannot be recovered from trans_id (interest postings have IDs above all other transactions but apply first). Interest-first ordering raises chain consistency to 82-91%, not 100%, and a cumulative-sum reconstruction fails (11.8% of days match), so recorded balances are used as given. Order-independent features (counts, sums, mean/min/max balance) are exact; last_balance uses interest-first ordering and its uncertainty is bounded by the same-day balance range.


Dado que el orden influia en los ultimos movimientos, he elegido trabajar con avg_balance, min_balance y max_balance.

51 of 682 loans (7.5%) have a last-day balance range above 10% of their average balance, so last_balance is unreliable for them. Primary balance features are order-independent (avg/min/max); last_balance is kept as a flagged optional feature and tested in a sensitivity analysis.

Al analizar la edad se ha notado un minimo de 13.6 con lo que hay menores y se ha estudido con el objetivo de identificar si son un grupo aislado o relevante

30 of 682 loans (4.4%) have an owner under 18 at loan date (min 13.6 years). They are kept and flagged (is_minor); it is unclear whether this reflects real minors or dataset anonymisation.

30 loans (4.4%) have an owner under 18 at loan date. Default rate 6.7% (2/30) vs 11.3% for the rest, consistent with chance. Kept and flagged; no evidence they behave differently.

District columns A12 and A15 (1995 unemployment and crimes) have one missing value each. Only the 1996 columns (A13, A16), which are complete, are used

18 loans (2.6%) have penalty-interest postings in the 90-day window; 16 defaulted (88.9%) vs 9.0% for the rest (Fisher exact, OR = 80.5). n_negative_balance is nested in this group, so it is redundant

payment_to_income has extreme values caused by near-zero credits in the window (max 450); total_credits includes all inflows, not only salary

Penalty interest (18 loans) and low activity (<10 transactions, 38 loans) do not overlap (0 common loans, 1.0 expected under independence). Together they flag 56 loans (8.2%) with a 53.6% default rate and cover 30 of 76 defaults (39.5%); the remaining 46 defaults sit in a group with a 7.3% rate. In-sample rates; the activity threshold was chosen after inspecting the data

payment_to_income is right-skewed (max 450); the log transform is used in the model. Default rate rises monotonically across quartiles (4.7% to 21.6%).


## Model Evaluation and Selection

### Model comparison

Four feature configurations were evaluated using repeated stratified 5-fold cross-validation (10 repetitions).

The `account_only` model achieved the highest mean ROC-AUC (0.833 ± 0.075) and KS statistic (0.623 ± 0.125), outperforming the other configurations in the current evaluation.

The `account_behavior` model, based exclusively on account activity features, achieved a ROC-AUC of 0.817 ± 0.072 and a KS statistic of 0.577 ± 0.126.

### Classification threshold

The `account_only` model achieved its highest mean F1-score among the tested thresholds at 0.2 (0.532). However, threshold 0.3 provided a similar F1-score (0.526), with higher precision (0.621) and lower recall (0.473).

A threshold of 0.3 was therefore retained as a provisional reference for classification analysis. This threshold has not been independently validated.

### Model selection

`account_only` was selected as the reference model because it achieved the strongest overall discrimination metrics among the evaluated configurations while using only five features.

`account_behavior` was retained as a complementary model to assess the predictive information contained in account activity alone.

### Limitations

- The dataset contains only 682 loans and 76 defaults.
- Cross-validation results have considerable fold-to-fold variability.
- Model configurations and classification thresholds were compared using the same repeated cross-validation procedure. Their reported performance should therefore be interpreted as exploratory rather than as an independent estimate of generalization performance.
- The model is intended for analytical exploration and not for real-world credit decisions.

### Temporal Window Sensitivity Analysis

The reference model was evaluated using both 90-day and 180-day transaction windows. To ensure a fair comparison, both models were trained and evaluated on the same subset of 600 loans with at least 180 days of account history.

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