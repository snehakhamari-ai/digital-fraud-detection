# Digital Payment Fraud Detection & Risk Scoring

A prototype fraud analyst dashboard for synthetic UPI, card, and wallet transactions. It trains Logistic Regression and Random Forest models, chooses the better ROC-AUC model, serves scores through Flask, and provides an analyst review dashboard in Streamlit.

This web-based machine-learning prototype complements the repository's earlier Review I rule-based fraud-pattern project; the earlier project history remains in Git.

## Setup and run on Windows with VS Code

## Use on Android and iPhone

The project includes an installable Progressive Web App (PWA), so one hosted link works on Android and iPhone. It is a website that can be added to the phone's Home Screen; this project does not create separate Google Play or Apple App Store packages.

After the app is deployed, open `https://YOUR-APP-NAME.streamlit.app/app/static/pwa/index.html` on your phone. On Android, open the link in Chrome and choose **Install app** or **Add to Home screen**. On iPhone, open the link in Safari, tap **Share**, then **Add to Home Screen**. Open the link in the browser itself, not inside WhatsApp or another in-app browser. The dashboard needs an internet connection. The free Streamlit host may sleep after inactivity and take a short time to wake; its demo database is temporary, so use synthetic data only.

To open the phone layout locally on the same computer, visit `http://localhost:8501/app/static/pwa/index.html`. A phone cannot reach `localhost` on the computer; use the hosted HTTPS link for phone installation.

### Free hosting with Streamlit Community Cloud

This repository can be deployed as a single Streamlit app, with the Flask API started privately inside the dashboard process. Connect the GitHub repository to Streamlit Community Cloud and choose `app.py` as the entry point. Once deployed, use the PWA URL above. The first launch can take a few minutes while the host installs packages and generates the synthetic dataset and model.

### Start the viva demo with a double-click

Open this project folder in File Explorer and double-click `START_DEMO.bat`. It starts the Flask API and Streamlit dashboard in hidden background windows, then opens `http://localhost:8501` in the default browser. The API listens on localhost for this launcher. The local analyst demo login is `analyst` / `fraud-demo`. Use synthetic transactions only. If startup fails, a Windows error message points to the corresponding log file in `logs`.

The manual terminal steps below are available for setup and troubleshooting.

For a beginner-friendly Hinglish walkthrough of the project flow, dashboard demo, saved metrics, and viva answers, see [`VIVA_GUIDE_HINGLISH.md`](VIVA_GUIDE_HINGLISH.md).

Open this project folder in VS Code. In **Terminal → New Terminal**, confirm the terminal is PowerShell and the prompt is in the project folder. Python 3.11 should be installed and available as `py -3.11`.

Create and activate a virtual environment, then install the dependencies:

```powershell
py -3.11 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

The terminal prompt should begin with `(.venv)` after activation. If PowerShell blocks activation, use this command in that terminal, then activate again:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

Generate the synthetic dataset, train both models, and create the database and evaluation files:

```powershell
python generate_data.py
python train.py
```

The generator prints a shape of `(20000, 12)` and a fraud rate near 2%. Training prints precision, recall, F1, ROC-AUC, the selected model, and a count for each risk level. Exact metric values can vary if the generator's random seed or code is changed.

Open a **second VS Code terminal** and activate the same environment there before starting the Flask API:

```powershell
.\.venv\Scripts\Activate.ps1
python api.py
```

The API terminal should report that Flask is serving on `http://127.0.0.1:5000`. Keep it open. In a third terminal, activate the environment and launch Streamlit:

```powershell
.\.venv\Scripts\Activate.ps1
python -m streamlit run app.py
```

Open the local URL printed by Streamlit (normally `http://localhost:8501`). The demo login is username `analyst`, password `fraud-demo`; configure different values with the environment variables described below. Run `train.py` again whenever you regenerate the dataset because training also rebuilds the SQLite tables and clears saved transactions and review decisions.

### Troubleshooting

- **`py` or Python 3.11 is not found:** install Python 3.11, enable the Python launcher during setup, reopen VS Code, and check `py -3.11 --version`.
- **`ModuleNotFoundError`:** activate `.venv` in the terminal where the command is run, then run `python -m pip install -r requirements.txt` again.
- **Streamlit says the database is missing:** run `python generate_data.py` followed by `python train.py` from the project folder.
- **Dashboard cannot connect to the API:** keep the API terminal running and check that `FRAUD_API_URL` is unset or set to `http://127.0.0.1:5000`.
- **Port 5000 or 8501 is already in use:** close the other program using that port before starting this demo.

## Generated files

- `transactions.csv`: 20,000 synthetic transactions and fraud labels.
- `fraud.db`: `customers`, `transactions`, `risk_scores`, and `alerts` tables.
- `model.joblib`: selected model and the exact encoded feature-column list.
- `model_metrics.csv`: precision, recall, F1, and ROC-AUC for both models.
- `confusion_matrix.png` and `roc_curve.png`: test-set evaluation charts.

Fraud labels in new API-scored transactions are unknown and stored as `NULL`. Newly scored transactions with a High risk level are added to the pending alerts queue. Training rebuilds the prototype tables, so rerunning it resets saved demo data and alert decisions.

## API

`POST /score` accepts JSON using the dataset's feature names. Supply either `amount_ratio` or `usual_amount`; the API calculates the ratio when `usual_amount` is supplied. `customer_id` is optional for newly scored transactions.

```json
{
  "customer_id": 42,
  "amount": 4500,
  "usual_amount": 500,
  "hour": 2,
  "merchant_type": "crypto",
  "channel": "UPI",
  "location_mismatch": 1,
  "new_device": 1,
  "txns_last_hour": 4,
  "is_new_payee": 1
}
```

The response contains `txn_id`, `risk_score` (0-100), `risk_level`, and plain-English `reasons`. Risk levels are Low below 40, Medium from 40 to below 70, and High from 70 upward.

- `GET /alerts` returns alerts still awaiting review.
- `POST /alerts/<alert_id>/action` accepts `{"action":"Approved","reviewed_by":"analyst"}`. Actions are `Approved`, `Blocked`, and `Under review`.

## Analyst login

The prototype dashboard defaults to username `analyst` and password `fraud-demo`. Set `FRAUD_ANALYST_USERNAME` and `FRAUD_ANALYST_PASSWORD` in the environment to change them. These prototype credentials are not a production authentication system.

For a local PowerShell session, set credentials before starting Streamlit, for example `$env:FRAUD_ANALYST_USERNAME = "analyst"` and `$env:FRAUD_ANALYST_PASSWORD = "ChooseA1Password"`. Set `FRAUD_REQUIRE_LOGIN=true` to disable the built-in demo login when configured credentials are missing. For alert review API protection, set `FRAUD_REVIEW_API_KEY` in both the API and dashboard terminals to the same value. Optionally set `FRAUD_REQUIRE_REVIEW_KEY=true` in the API terminal to refuse alert actions if no key is configured. Do not put real credentials in source files or commit `.env` files.

The dashboard supports public viewer sign-up. Usernames must be 4–30 characters and may contain letters, numbers, periods, and underscores. Passwords must be at least 4 characters and include an uppercase letter, lowercase letter, and number. Passwords are stored as Werkzeug hashes, not plain text. New accounts can view and score transactions; alert review remains limited to the configured analyst login. Accounts are stored in the dashboard's SQLite database, which is ephemeral on the free Render service, so accounts may be lost when the service restarts or redeploys. These prototype credentials are not production-grade authentication.

Set `FRAUD_API_URL` if the Flask API is hosted somewhere other than `http://127.0.0.1:5000`.

## Public demo deployment (Render)

The root `render.yaml` configures two free Render web services: one for the Flask API and one for the Streamlit dashboard. Each service generates its own synthetic dataset and model during the build. Free services can sleep when idle, and their local SQLite databases are ephemeral; demo transactions and alert decisions can be lost when a service restarts or redeploys. This setup is for a synthetic-data prototype, not real bank transactions.

1. Use the dedicated `digital-fraud-detection` GitHub repository configured as this folder's `origin`. Keep this project separate from the unrelated `house-price-multi-agent-project` repository.
2. Ensure the project source files, `.streamlit/config.toml`, `requirements.txt`, and `render.yaml` are in that repository. Do not upload `.env` files, virtual environments, SQLite databases, or generated model/data files; `.gitignore` excludes these.
3. In Render, choose **New → Blueprint**, connect the new repository, and apply the `render.yaml` configuration.
4. When prompted for secret environment values, set `FRAUD_ANALYST_USERNAME` and `FRAUD_ANALYST_PASSWORD` for `fraud-dashboard`. Set `FRAUD_REVIEW_API_KEY` on **both** `fraud-api` and `fraud-dashboard` to the same long, random value. These values must be entered as Render secrets, not committed to GitHub. Hosted login has no default demo credentials.
5. Once both services are live, share the `https://fraud-dashboard.onrender.com` URL. The API is used by the dashboard; it does not serve the UI.

Anyone with the dashboard link can view the synthetic demo and submit transactions for scoring. Only analysts who know the login credentials can use the dashboard's alert-review buttons. The API requires the separately configured review key for alert actions. Free-tier services may take a little while to wake after inactivity.

## Limitations and honest interpretation

The generated transactions and labels are synthetic, and the reported metrics describe this prototype dataset only. They do not establish how accurately the model would detect fraud in real payment traffic. Fraud is the minority class: low precision can create false-positive alerts for legitimate transactions, while tuning for higher recall can increase the number of alerts an analyst must review. This project has no live bank integration, uses no verified bank fraud labels, and must not make real payment decisions. The reasons shown are simple rule-based signals and are not a complete explanation of the model.
