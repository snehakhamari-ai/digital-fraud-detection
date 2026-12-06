# Review 2: Digital Payment Fraud Detection & Risk Scoring

## Project summary

This project is a learning prototype for a bank fraud analyst. It generates synthetic payment transactions, trains Logistic Regression and Random Forest models, compares them, and uses the model with the higher ROC-AUC to assign a 0–100 fraud risk score. A Streamlit dashboard displays transactions and alerts. A Flask API scores new transactions, and SQLite stores customers, transactions, scores, and alert decisions.

**Data and result note:** all transaction data is synthetic. Model metrics are results on a held-out portion of that synthetic dataset. They do not measure performance on real bank transactions.

## 1. Block diagram

```mermaid
flowchart LR
    A[Generate synthetic transactions] --> B[transactions.csv]
    B --> C[Train and compare models]
    C --> D[Selected model and feature columns]
    C --> E[Evaluation metrics and charts]
    C --> F[(SQLite database)]
    G[Analyst] --> H[Streamlit dashboard]
    H --> I[Flask scoring API]
    D --> I
    I --> F
    F --> H
    H --> G
```

## 2. Level-0 data flow diagram

```mermaid
flowchart LR
    Analyst[External entity: Fraud analyst]
    System((0: Fraud detection and risk scoring system))
    Payments[Transaction input form]
    Store[(Fraud database)]
    Model[Trained ML model]

    Analyst -->|Login, filters, review actions, transaction details| System
    System -->|Dashboard, risk score, reasons, alert results| Analyst
    System -->|Transaction features| Model
    Model -->|Fraud probability| System
    System -->|Transactions, risk scores, alert decisions| Store
    Store -->|Saved transactions, scores, pending alerts| System
```

The synthetic-data generator and training script prepare the model and initial database before the analyst opens the dashboard. When a new transaction is submitted, the API validates its fields, scores it, explains the visible risk factors, and saves its result.

## 3. Entity-relationship diagram

```mermaid
erDiagram
    CUSTOMERS ||--o{ TRANSACTIONS : makes
    TRANSACTIONS ||--|| RISK_SCORES : receives
    TRANSACTIONS ||--o| ALERTS : may_create

    CUSTOMERS {
        int customer_id PK
        float average_amount
        string home_city
    }
    TRANSACTIONS {
        int txn_id PK
        int customer_id FK
        float amount
        int hour
        string merchant_type
        string channel
        int location_mismatch
        int new_device
        int txns_last_hour
        float amount_ratio
        int is_new_payee
        int is_fraud
    }
    RISK_SCORES {
        int txn_id PK, FK
        float risk_score
        string risk_level
        string reasons
    }
    ALERTS {
        int alert_id PK
        int txn_id FK
        string status
        string reviewed_by
        datetime action_time
    }
```

The dashboard also creates an `analyst_users` table when it starts. It stores registered viewer usernames and password hashes. The configured analyst account is supplied through environment variables for a hosted deployment.

## 4. Use case diagram

```mermaid
flowchart LR
    Analyst[Analyst]
    Viewer[Registered viewer]
    System((Fraud analyst dashboard))

    Analyst --> Login[Sign in]
    Viewer --> Login
    Analyst --> View[View summary and transactions]
    Viewer --> View
    Analyst --> Filter[Filter and download transactions]
    Viewer --> Filter
    Analyst --> Score[Score a new transaction]
    Viewer --> Score
    Analyst --> Review[Approve, block, or mark alert under review]
    Analyst --> Results[View model metrics and charts]
    Viewer --> Results
    System --- Login
    System --- View
    System --- Filter
    System --- Score
    System --- Review
    System --- Results
```

Registered viewers can inspect and score transactions. Alert decisions are limited to the configured analyst account.

## 5. Speaker notes

### Opening

“Good morning. My project is a Digital Payment Fraud Detection and Risk Scoring System. It is a prototype dashboard that helps an analyst review transactions that may need attention.”

### Problem and goal

“Digital payments are fast and convenient, but unusual transactions can indicate fraud. The prototype uses transaction details to estimate fraud risk, gives a score from 0 to 100, and displays plain-English risk signals so an analyst can review the result.”

### Data

“I use a generated dataset of 20,000 transactions. It includes fields such as amount, hour, merchant type, channel, new device, location mismatch, recent transaction count, and whether the payee is new. The data is synthetic and does not contain real customer transactions.”

### Method

“The training script separates the fraud label from the model inputs, converts merchant and channel categories into numeric columns, and splits the data into training and test sets while keeping the class proportions similar. It trains Logistic Regression and Random Forest with class weighting, then selects the model with the higher ROC-AUC.”

### Dashboard and database

“The Streamlit dashboard shows summary statistics, risk levels, the highest-risk transactions, filters, and a form for scoring a new transaction. The Flask API validates and scores new inputs. SQLite stores customers, transactions, risk scores, and alert review decisions.”

### Evaluation and limitations

“The model results are prototype results on synthetic data, so they should not be interpreted as real-world accuracy. Fraud is the minority class, which can make precision low: some transactions flagged as high risk may be legitimate. A real system would need verified bank data, careful testing, privacy and security controls, and monitoring.”

### Closing

“The prototype demonstrates the complete flow from transaction data to model scoring, explanation, dashboard display, and analyst review. It does not connect to a live bank or make automatic payment decisions.”

## 6. Likely supervisor questions and answers

1. **What problem does your project address?**  
   It demonstrates how a system can prioritize suspicious digital payments for analyst review using a model-based score and understandable risk signals.

2. **What does the risk score mean?**  
   It is the selected model’s estimated fraud probability multiplied by 100. The dashboard labels scores below 40 Low, 40 to below 70 Medium, and 70 or above High. It is a prototype score, not a confirmed probability for real bank traffic.

3. **Where did your data come from?**  
   The project generates synthetic transactions locally. It does not use real bank data or a live payment integration.

4. **Why use synthetic data?**  
   It makes the prototype reproducible and usable without exposing private customer information or requiring external data access. Its limitation is that it may not represent real fraud patterns.

5. **Which input fields are used?**  
   The model uses amount, hour, merchant type, channel, location mismatch, new device, transactions in the last hour, amount ratio, and first payment to a payee. IDs and the fraud label are excluded from model inputs.

6. **Why compare Logistic Regression and Random Forest?**  
   They provide two different approaches: Logistic Regression is a simpler linear model, while Random Forest can learn more complex feature combinations. The training script compares both on the same stratified test split.

7. **Why choose the model by ROC-AUC?**  
   ROC-AUC measures how well a model ranks fraud cases above legitimate cases across different thresholds. It is useful for comparing ranking ability, but it does not replace precision and recall checks.

8. **Why use a stratified split?**  
   Stratification keeps a similar proportion of fraud and legitimate transactions in both the training and test sets, which matters when fraud cases are less common.

9. **What does class imbalance mean here?**  
   It means there are many more legitimate transactions than fraud transactions. A model can appear strong overall while missing fraud or producing many false alerts, so precision and recall should also be considered.

10. **What is precision?**  
    Precision is the share of transactions flagged as fraud that are actually labeled fraud in the test data. Low precision means more false alerts for an analyst to review.

11. **What is recall?**  
    Recall is the share of labeled fraud transactions that the model successfully flags. Higher recall catches more fraud, though it may also increase false alerts.

12. **How are the plain-English reasons generated?**  
    The reasons function checks visible conditions such as a new device, location mismatch, night-time hour, high amount ratio, frequent recent payments, new payee, or crypto/gaming merchant. These are human-readable signals; they are not a full explanation of the model’s internal calculation.

13. **Why is SQLite used?**  
    SQLite is a small local database that requires no separate database server, which makes it suitable for a beginner project and local demonstration.

14. **What happens when an analyst reviews an alert?**  
    The dashboard sends an action to the API. The API checks the action and reviewer details, then saves the status, reviewer name, and timestamp in the alerts table.

15. **What would you improve next?**  
    I would evaluate on verified, representative data; improve fraud precision and recall; add stronger production authentication and audit controls; and connect to a secure, authorized transaction source. This prototype has no live bank integration and is not suitable for real payment decisions.
