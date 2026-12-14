# Retail Sales Analytics & Executive Dashboard

An end-to-end retail sales analytics portfolio project combining **Python (EDA & Statistical Analysis)**, **SQL (25 Business Interview Queries)**, and **Power BI (Executive Dashboard & DAX)** to uncover revenue drivers, seasonal trends, shipping efficiency, and actionable growth strategies.

---

## Project Overview
This project transforms raw retail transaction data into executive-ready insights. Starting from data ingestion and cleaning in Python, the analysis validates core business KPIs, explores 16+ visual dimensions, cross-checks metrics using 25 analytical SQL queries, and culminates in an interactive Power BI Executive Dashboard.

---

## Business Problem
Retail leadership lacks unified visibility into:
- Which **product categories, sub-categories, and regions** drive top-line revenue.
- How **seasonality** (Q4 holiday spikes vs. Q1 slowdowns) impacts cash flow and inventory planning.
- Whether **shipping tiers** meet delivery SLAs and how **customer segments** contribute to overall order volume and Average Order Value (AOV).

---

## Dataset
- **Source:** Sample Superstore Sales Dataset (`train.csv`)
- **Size:** 9,800 rows × 18 columns (spanning **January 2015 – December 2018**)
- **Key Fields:** `Order ID`, `Order Date`, `Ship Date`, `Ship Mode`, `Customer ID`, `Segment`, `City`, `State`, `Region`, `Category`, `Sub-Category`, `Product Name`, `Sales`

---

## Tools Used
- **Python:** `Pandas`, `NumPy`, `Matplotlib`, `Seaborn` (Jupyter Notebook)
- **SQL:** PostgreSQL / ANSI SQL (`GROUP BY`, `HAVING`, `CASE WHEN`, `CTEs`, `Subqueries`, `RANK`, `DENSE_RANK`, `ROW_NUMBER`, `LAG`, `LEAD`, `NTILE`)
- **BI & Visualization:** Power BI Desktop, DAX
- **Version Control:** Git & GitHub

## Run Locally
From the project root, create and activate a virtual environment, then install the dependencies:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

Run the interactive dashboard with:

```powershell
streamlit run app.py
```

To run the analysis notebook, open `notebook/sales_analysis.ipynb` in VS Code, select the `.venv` Python environment as its kernel, then choose **Run All**. The project dataset is in `data/train.csv`.

---

## Project Structure
```text
retail-sales-analytics/
│
├── data/
│   └── train.csv
├── notebook/
│   └── sales_analysis.ipynb
├── sql/
│   └── analysis.sql
├── dashboard/
│   └── RetailSalesDashboard.pbix
├── images/
│   └── dashboard.png
└── README.md
```

---

## Workflow
1. **Data Cleaning & Preparation (Python):** Handled 11 missing `Postal Code` values, verified 0 exact duplicates, standardized string formatting, converted date columns to `datetime64`, and engineered `Order Year`, `Order Month`, `Order Quarter`, `Day of Week`, and `Shipping Days`.
2. **Exploratory Data Analysis (Python):** Built 16 visualizations covering sales distribution, category/sub-category performance, regional & state heatmaps, YoY/MoM trends, and shipping SLA boxplots.
3. **Data Integrity & SQL Analysis:** Wrote 25 business-focused SQL queries to validate Python findings and answer complex cohort, ranking, and running-total questions.
4. **Executive Dashboarding (Power BI):** Created DAX measures (`Total Sales`, `Total Profit`, `Profit Margin %`, `Total Orders`, `AOV`, `YoY Sales Growth %`) and designed a 16:9 executive dashboard with interactive slicers.

---

## Key Performance Indicators (KPIs)
| Metric | Value |
| :--- | :--- |
| **Total Sales** | `$2,261,536.78` |
| **Total Unique Orders** | `4,922` |
| **Total Unique Customers** | `793` |
| **Total Unique Products** | `1,861` |
| **Average Order Value (AOV)** | `$459.48` |
| **Top Category** | Technology (`$827,455.87` / `36.6%`) |
| **Top Sub-Category** | Phones (`$327,782.45`) |
| **Bottom Sub-Category** | Fasteners (`$3,001.96`) |

---

## Dashboard Preview
![Executive Dashboard Preview](dashboard/image.png)

---

## Key Business Insights
- **Revenue Concentration:** **West (31.4%)** and **East (29.6%)** generate **61%** of total revenue, led by California and New York.
- **Seasonality:** Sales peak sharply in **November and December** every year, while **January–February** experience predictable post-holiday dips.
- **Segment Mix:** **Consumer** accounts for **50.8%** of revenue, followed by **Corporate (30.4%)** and **Home Office (18.8%)**.
- **Logistics Efficiency:** **Standard Class** handles ~60% of all orders, with clean, non-overlapping delivery windows across all four shipping modes.

---

## Future Improvements
- **Margin & Discount Analysis:** Integrate `Profit`, `Discount`, and `Quantity` columns to evaluate profitability and discount erosion.
- **Customer Churn & RFM Segmentation:** Build an RFM (Recency, Frequency, Monetary) scoring model in Python/SQL to target at-risk VIP customers.
- **Automated Pipeline:** Schedule automated data refreshes and Power BI dataset updates via GitHub Actions or Power BI Service.

