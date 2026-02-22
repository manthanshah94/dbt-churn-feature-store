# 🛒 Customer Churn Prediction Feature Store — dbt + DuckDB

A production-style data pipeline built with **dbt Core** and **DuckDB** that generates 
ML-ready customer features for churn prediction modeling.

> ⚠️ All data in this project is completely synthetic and made up for learning purposes.

## 🏗️ Pipeline Architecture
```
raw_customers ──► stg_customers ──►
raw_orders    ──► stg_orders    ──► int_customer_orders ──►
raw_products  ──► stg_products  ──►                         fct_customer_features
raw_events    ──► stg_events    ──► int_customer_events ──►
```

## 📦 Features Generated

- **RFM Features** — Recency, Frequency, Monetary value
- **Behavioral Features** — Browse-to-cart ratio, engagement score, days since last browse
- **Product Affinity** — Premium buyer flag, unique categories purchased
- **Churn Risk Signals** — is_inactive_60d, is_disengaged, is_one_and_done

## 🛠️ Tech Stack

- [dbt Core](https://www.getdbt.com/) 1.10.1
- [DuckDB](https://duckdb.org/) — local analytical database
- Python 3.10

## 🚀 Setup
```bash
# Clone the repo
git clone https://github.com/YOUR_USERNAME/dbt-churn-feature-store.git
cd dbt-churn-feature-store

# Create virtual environment
python3 -m venv venv
source venv/bin/activate

# Install dependencies
pip install dbt-duckdb pandas

# Load raw data
python3 load_raw_data.py

# Run pipeline
dbt run
dbt test
dbt docs serve
```

## 📊 Models

| Layer | Model | Description |
|-------|-------|-------------|
| Staging | `stg_customers` | Cleaned customer demographics |
| Staging | `stg_orders` | Orders with anomaly detection flags |
| Staging | `stg_products` | Product catalog, unknown products excluded |
| Staging | `stg_events` | Clickstream with engagement scoring |
| Intermediate | `int_customer_orders` | Orders enriched with product details |
| Intermediate | `int_customer_events` | Behavioral aggregates per customer |
| Mart | `fct_customer_features` | 25+ ML-ready churn prediction features |

## 📖 Part of my #LearningInPublic series
Building in public — one data engineering / ML concept per week.