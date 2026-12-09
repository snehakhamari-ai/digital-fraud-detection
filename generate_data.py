"""Generate a reproducible educational dataset of synthetic payment records."""

from pathlib import Path

import numpy as np
import pandas as pd


BASE_DIR = Path(__file__).resolve().parent
DATA_PATH = BASE_DIR / "transactions.csv"


def main():
    rng = np.random.default_rng(42)
    count = 20_000

    df = pd.DataFrame(
        {
            "txn_id": np.arange(1, count + 1),
            "customer_id": rng.integers(1, 1501, count),
            "amount": np.round(rng.lognormal(6.0, 1.0, count), 2),
            "hour": rng.integers(0, 24, count),
            "merchant_type": rng.choice(
                ["grocery", "fuel", "food", "shopping", "travel", "gaming", "crypto"],
                count,
                p=[0.25, 0.15, 0.20, 0.20, 0.08, 0.07, 0.05],
            ),
            "channel": rng.choice(["UPI", "card", "wallet"], count, p=[0.55, 0.30, 0.15]),
            "location_mismatch": rng.choice([0, 1], count, p=[0.93, 0.07]),
            "new_device": rng.choice([0, 1], count, p=[0.92, 0.08]),
            "txns_last_hour": rng.poisson(1.0, count),
        }
    )

    customer_average = df.groupby("customer_id")["amount"].transform("mean")
    df["amount_ratio"] = (df["amount"] / customer_average).round(2)
    df["is_new_payee"] = rng.choice([0, 1], count, p=[0.80, 0.20])

    fraud_log_odds = (
        -7.3
        + 0.35 * df["amount_ratio"]
        + 2.6 * df["location_mismatch"]
        + 2.4 * df["new_device"]
        + 1.6 * df["is_new_payee"]
        + 0.8 * df["txns_last_hour"]
        + 1.5 * df["hour"].isin([0, 1, 2, 3])
        + 1.4 * df["merchant_type"].isin(["crypto", "gaming"])
    )
    fraud_probability = 1 / (1 + np.exp(-fraud_log_odds))
    df["is_fraud"] = (rng.random(count) < fraud_probability).astype(int)

    df.to_csv(DATA_PATH, index=False)
    print(df.shape, "fraud rate:", round(df["is_fraud"].mean() * 100, 2), "%")


if __name__ == "__main__":
    main()
