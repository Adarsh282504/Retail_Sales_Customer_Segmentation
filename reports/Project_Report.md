# Project Report — Retail Sales & Customer Segmentation (RFM)

## 1) Problem Statement
A mid‑size retailer wants to focus marketing budget on the right customers. We need
to identify high‑value segments and estimate the impact of targeted offers.

## 2) Data
- 50,000+ synthetic transactions (TransactionID, CustomerID, Date, Category, Amount, City, State)
- Cleaned with SQL/Excel; joined into a single fact table

## 3) Methodology
- **RFM modeling:** Recency, Frequency, Monetary computed per customer
- **Scoring:** Each of R, F, M binned into 1–5
- **Segmentation:** Champions, Loyal, Big Spenders, Potential Loyalists, At Risk, Others
- **Visualization:** Tableau dashboard with geography/category/segment filters
- **Simulation:** Simple ROI model for targeted campaign to top segments

## 4) Key Findings (Sample)
- Top 10% customers contribute a large share of revenue (Pareto effect)
- Champions/Loyal are concentrated in certain states/cities
- At‑Risk customers show long recency tails

## 5) Business Recommendations
- Prioritize Champions/Loyal with value‑added benefits & exclusive launches
- Win back At‑Risk with timed discount/reactivation nudges
- Use geographic filters to tailor offers by city/state

## 6) Next Steps
- Test‑vs‑control experiments to validate uplift
- LTV models and churn propensity for proactive retention
- Product affinity (market basket) for cross‑sell combos
