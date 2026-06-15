# 🧾 Customer Behaviour Analysis

> Analyzing customer behavior and purchase patterns to identify high-value customers, optimize marketing strategies, and improve business decision-making using **SQL**, **Python**, and **Power BI**.

---

## 📌 Table of Contents

- [Overview](#overview)
- [Business Problem](#business-problem)
- [Business Objective](#business-objective)
- [Dataset](#dataset)
- [Tools & Technologies](#tools--technologies)
- [Project Structure](#project-structure)
- [Data Cleaning & Preparation](#data-cleaning--preparation)
- [Exploratory Data Analysis (EDA)](#exploratory-data-analysis-eda)
- [Research Questions & Key Findings](#research-questions--key-findings)
- [Dashboard](#dashboard)
- [How to Run This Project](#how-to-run-this-project)
- [Final Recommendations](#final-recommendations)
- [Author & Contact](#author--contact)

---

## Overview

This project analyzes **customer purchasing behavior**, spending patterns, and engagement trends to generate actionable business insights for:

- 📈 Revenue growth
- 🔁 Customer retention
- 🎯 Marketing optimization

A complete data pipeline was built using:
- **Python (Pandas)** — Data cleaning and exploratory analysis
- **PostgreSQL** — Data transformation and business querying
- **Power BI** — Interactive dashboarding and visualization

---

## Business Problem

> *How can a retail company understand customer purchasing behaviour to increase revenue, improve customer retention, and optimize marketing strategies?*

Key challenges addressed:

| Problem | Description |
|--------|-------------|
|  Low Customer Retention | Difficulty retaining existing customers |
|  Product Demand Understanding | Unclear which products drive demand |
|  Customer Segmentation | No structured segmentation of customer base |
|  Seasonal Demand Variation | Sales fluctuations across seasons untracked |
|  Payment Behaviour Insights | Payment method preferences not leveraged |

---

## Business Objective

The goal of this project is to answer key business questions such as:

-  Which product categories generate the highest revenue?
-  Do discounts increase customer spending?
-  Which customer segments contribute the most revenue?
-  Are subscription programs effective?
-  How does customer age impact purchasing behavior?
-  Which products receive the best and worst customer ratings?

---

## Dataset

- **Domain:** Retail / E-commerce

### Feature Overview

#### 🔢 Numerical Columns

| Column | Description |
|--------|-------------|
| `Age` | Customer's age |
| `Purchase Amount` | Total amount spent per transaction |
| `Previous Purchases` | Number of past purchases made |
| `Review Rating` | Customer rating for the purchased item |

#### 🔤 Categorical Columns

| Column | Description |
|--------|-------------|
| `Gender` | Customer gender |
| `Category` | Product category (e.g., Electronics, Clothing) |
| `Item Purchased` | Specific item bought |
| `Payment Method` | Mode of payment used |
| `Shipping Type` | Type of delivery/shipping selected |
| `Season` | Season during which the purchase was made |
| `Subscription Status` | Whether the customer has an active subscription |
| `Discount Applied` | Whether a discount was applied to the purchase |

---

## Tools & Technologies

| Tool | Purpose |
|------|---------|
| 🐍 Python | Data Cleaning, EDA |
| 🐼 Pandas | Data Manipulation |
| 🗄️ PostgreSQL | Business Analysis & Querying |
| 📊 Power BI | Interactive Dashboard Visualizations |
| 📓 Jupyter Notebook | Analysis Environment |

---

## Project Structure

```
Customer-Behaviour-Analysis/
│
├── README.md
├── .gitignore
├── requirements.tx
│
├── dataset/                          # Raw csv dataset
│   ├── raw_customer_data.csv
│
├── notebooks/                     # Jupyter notebooks
│   └── customer_behaviour_analysis.ipynb
│
├── scripts/                       # Python scripts
│   ├── ingestion_db.py            # Load data to PostgreSQL
│
├── sql/                           # SQL queries
│   └── business_queries.sql
│
├── dashboard/                     # Power BI dashboard file
│   └── Customer_Behaviour_Dashboard.pbix
│
└── images/                        # Dashboard screenshots
    └── dashboard.png
```

---

## Data Cleaning & Preparation

The dataset was cleaned using **Pandas** before analysis.

### 🔧 Key Data Cleaning Steps

| Step | Action Taken |
|------|-------------|
| 1 | Checked data structure using `info()`, `describe()`, and `head()` |
| 2 | Handled missing values across all columns |
| 3 | Corrected category inconsistencies (e.g., gender values, season labels) |
| 4 | Standardized and renamed column names for SQL compatibility |
| 5 | Removed duplicate customer records |
| 6 | Filled missing `Review Rating` values using product-level averages |
| 7 | Filled missing `Previous Purchases` values with `0` |
| 8 | Validated data types and converted where necessary |

### 📦 Libraries Used

```python
import pandas as pd
import numpy as np
```

---

## Exploratory Data Analysis (EDA)

### 📉 Negative or Zero Values Detected

| Column | Observation |
|--------|-------------|
| Purchase Amount | Some zero-value transactions detected |
| Review Rating | A few entries had null or 0 ratings |
| Previous Purchases | Missing values filled with 0 |

### 🔎 Outliers Identified

- **High Purchase Amounts** — A few transactions were significantly above average
- **Extreme Review Ratings** — Very high and very low ratings flagged for investigation
- **Age Distribution** — A few unusually low/high age entries reviewed

### 📊 Correlation Analysis

| Variable Pair | Correlation | Interpretation |
|---------------|-------------|----------------|
| Purchase Amount & Age | Moderate Positive | Older customers tend to spend more |
| Previous Purchases & Purchase Amount | Positive | Repeat buyers tend to spend more |
| Discount Applied & Purchase Amount | Slightly Positive | Discounts may boost spending |
| Subscription Status & Purchase Amount | Positive | Subscribers tend to spend more |

### 📈 Key EDA Visualizations

- Distribution of customer ages
- Purchase amount by category
- Discount usage vs. average spending
- Revenue by season and gender
- Subscription vs. non-subscription spending trends
- Rating distribution by product category

---

## Research Questions & Key Findings

### 🔍 Analysis Questions

1. Which category generates the highest revenue?
2. Revenue contribution by gender
3. Do discounts increase purchase value?
4. Which customers spend above average despite discounts?
5. Top and bottom rated products
6. Average purchase amount by shipping type
7. Subscriber vs. non-subscriber spending comparison
8. Products with highest discount usage
9. Customer segmentation based on previous purchases
10. Top products within each category
11. Relationship between repeat buyers and subscriptions
12. Revenue contribution by age group

---

### 💡 Key Insights

#### 🛍️ Revenue by Category
**Electronics** generated the highest revenue, followed by Clothing and Footwear.

#### 💸 Discount Impact
Customers who received discounts spent **more on average** compared to non-discount customers — suggesting discounts effectively drive higher order values.

#### 🔔 Subscription Impact
Subscribers showed **significantly higher average spending** than non-subscribers, indicating subscription programs successfully increase customer lifetime value.

#### 👥 Customer Segmentation

| Segment | Description |
|---------|-------------|
| 🏆 Loyal Customers | Highest number of previous purchases — largest and most valuable group |
| 🔄 Repeat Buyers | Mid-range purchase history — good upsell potential |
| 🆕 New Customers | First-time buyers — require engagement strategies |

#### 🎂 Age Analysis
Customers aged **51+** contributed the **highest share of total revenue**, making them the most valuable age demographic.

#### ⭐ Product Ratings
- Electronics generated high revenue but received **comparatively lower customer ratings**
- Clothing and accessories had the **highest average ratings**
- Action required: investigate quality or expectation gaps in Electronics

---

## Dashboard

The **Power BI Dashboard** provides an interactive view of:

- 📦 Revenue by Product Category
- 👥 Customer Segmentation Overview
- 💳 Payment Method Distribution
- 🔔 Subscriber vs. Non-Subscriber Spending
- 🎂 Revenue by Age Group
- 📅 Seasonal Purchase Trends
- ⭐ Product Rating Analysis

![Customer Behaviour Dashboard](images/dashboard1.png)
![Customer Behaviour Dashboard](images/dashboard2.png)

---

## How to Run This Project

### 1. Clone the Repository

```bash
git clone https://github.com/rohit-raja/Customer-Behaviour-Analysis.git
cd Customer-Behaviour-Analysis
```

### 2. Install Required Python Libraries

```bash
pip install -r requirements.txt
```

Or manually:

```bash
pip install pandas numpy matplotlib seaborn sqlalchemy psycopg2
```

### 3. Run Data Cleaning & EDA Notebook

```bash
jupyter notebook
```

Then open:

```
notebooks/data_cleaning_eda.ipynb
```

### 4. Load Cleaned Data into PostgreSQL

- Create a database in PostgreSQL
- Update your connection credentials in the script
- Run the ingestion script:

```bash
python scripts/ingestion_db.py
```

### 5. Run SQL Business Queries

Open in your SQL client (pgAdmin / DBeaver):

```
sql/business_queries.sql
```

Execute queries to generate business insights.

### 6. Open Power BI Dashboard

```
dashboard/Customer_Behaviour_Dashboard.pbix
```

Refresh the data connection if required and explore the interactive dashboard.

---

## 📌 Requirements

| Requirement | Version |
|-------------|---------|
| Python | 3.9+ |
| Jupyter Notebook | Latest |
| PostgreSQL | 13+ |
| pgAdmin / DBeaver | Latest |
| Power BI Desktop | Latest |

---

## Final Recommendations

Based on the analysis, the following actions are recommended:

| # | Recommendation |
|---|----------------|
| 1 |  **Target 51+ age group** with premium product campaigns |
| 2 |  **Expand subscription programs** — subscribers spend significantly more |
| 3 |  **Use strategic discounts** — discount receivers spend more on average |
| 4 |  **Improve Electronics quality/service** — high revenue but low ratings signal risk |
| 5 |  **Invest in loyalty programs** — loyal customers are the largest and most valuable segment |
| 6 |  **Optimize seasonal marketing** — align campaigns with peak purchase seasons |
| 7 |  **Promote high-rated products** — leverage strong ratings in Clothing & Accessories |

---

## Author 

**Rohit Raja**

## Contact

📧 Email: rohitkhan0735@gmail.com

🔗 LinkedIn: https://www.linkedin.com/in/rohitraja01/

🔗 GitHub: https://github.com/rohitraja01

> ⭐ If you found this project helpful, consider giving it a star on GitHub!
