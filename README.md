# 🛒 E-Commerce Analytics Command Center

An enterprise-grade data analytics pipeline and interactive Power BI dashboard designed to process and visualize 50,000+ e-commerce transactions, identifying key revenue drivers, customer purchasing behavior, and inventory health.

![Dashboard Preview](dashboard_preview.png)

## 🎯 Project Objective
To build a complete end-to-end data pipeline demonstrating database architecture (MySQL), data processing (Python/Pandas), and advanced data visualization (Power BI). The resulting dashboard acts as a C-Suite executive command center with modern, app-like navigation.

---

## 📸 Dashboard Gallery

### 1. Executive Summary
High-level C-Suite overview featuring a Monthly Revenue vs. Orders trend line visualization, an AI Decomposition Tree for revenue breakdown, and a Payment Method distribution donut chart.
![Executive Summary](dashboard1.png)

### 2. Customer Intelligence
Marketing deep-dive identifying geographic revenue performance via tiered bar charts, spotting high-value "Whales" via a custom Frequency-vs-Spend scatter plot, and ranking top VIP buyers in a striped neon-matrix.
![Customer Intelligence](dashboard2.png)

### 3. Product Health
Supply chain operations command center featuring an "At Risk" category chart for stockouts and an interactive Decomposition Tree tracking total inventory drops across specific SKUs.
![Product Health](dashboard3.png)

---

## 📂 Project Structure
*   `Dashboard.pbix`: The final interactive Power BI Dashboard.
*   `mysql_setup.sql`: Database schema definition, relational table creation, and data ingestion from CSV files.
*   `queries.sql`: Advanced SQL queries for data extraction, business logic, and identifying Key Performance Indicators (KPIs) (e.g., MoM growth, Pareto Analysis).
*   `data_generator.py`: Python script utilizing Pandas to generate, clean, and format the 50,000+ realistic transaction records across 5 interconnected tables.
*   `analysis.py`: Python script utilizing Pandas to perform RFM (Recency, Frequency, Monetary) analysis for customer segmentation.
*   `data/`: Directory containing the generated raw CSV datasets (`customers.csv`, `products.csv`, `orders.csv`, `order_items.csv`, `order_payments.csv`).

---

## 🛠️ Architecture & Tech Stack
*   **Database Engine:** MySQL (Data Storage, Schema Normalization, Query Optimization).
*   **Data Processing & Analytics:** Python (Pandas, Numpy, Datetime).
*   **Business Intelligence:** Power BI (Data Modeling, DAX, Interactive UI/UX Design).

### 🧩 Data Modeling (The Star Schema)
To ensure sub-second query performance and prevent filtering ambiguity, the data model was strictly architected into a central Star Schema within Power BI:
1.  **Fact Tables:** `orders`, `order_items`, `order_payments`
2.  **Dimension Tables:** `customers`, `products`
3.  **Dedicated Date Dimension:** A dynamic `Calendar` table was generated expressly for accurate time-series analysis and time-intelligence DAX functions.
4.  **Optimized Cardinality:** All bi-directional filtering was removed in favor of 1-to-Many, single-direction relationships from Dimensions to Facts, adhering to BI best practices.

---

## 💻 Technical Highlights & Sample Code

### 🚀 Advanced SQL Analysis
The `queries.sql` file contains complex queries to extract actionable business insights from the relational database.

**Pareto Analysis (80/20 Rule) using CTEs and Window Functions:**
```sql
WITH ProductRevenue AS (
    SELECT 
        oi.product_id,
        p.product_category_name AS category,
        ROUND(SUM(oi.price), 2) AS product_revenue
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.order_status = 'delivered'
    GROUP BY 1, 2
),
RankedProducts AS (
    SELECT 
        product_id,
        category,
        product_revenue,
        SUM(product_revenue) OVER () AS total_revenue,
        ROW_NUMBER() OVER (ORDER BY product_revenue DESC) AS sales_rank,
        COUNT(product_id) OVER () AS total_products
    FROM ProductRevenue
)
-- See queries.sql for the full Pareto and MoM Growth calculations
```

### 🐍 Python Data Processing (RFM Segmentation)
The `analysis.py` script implements RFM (Recency, Frequency, Monetary) analysis to segment the customer base into actionable groups.

```python
# Segment Definition based on R and F scores
def segment_customer(df):
    if df['R_Score'] >= 4 and df['F_Score'] >= 4:
        return 'Champions'
    elif df['R_Score'] >= 3 and df['F_Score'] >= 1:
        return 'Loyal Customers'
    elif df['R_Score'] <= 2:
        return 'At Risk'
    else:
        return 'Others'
```

### 📈 Power BI DAX Formulas
Complex business logic was materialized using DAX within the Power BI data model.

**Average Order Value (AOV)**
```dax
Average Order Value = DIVIDE([Total Revenue], [Total Orders], 0)
```

---

## 🎨 UI/UX Design Principles
To elevate the dashboard beyond default template settings, a strict, modern design system was enforced to mimic a high-end web application:
*   **OLED Deep Slate Canvas** (`#0F172A`) to reduce eye-strain, increase contrast, and modernize the presentation.
*   **Floating Visuals:** All chart backgrounds were removed in favor of transparent overlays inside rounded, subtle containers (`#1E293B`).
*   **Strict Color Palettes:** Information is color-coded using Electric Blue (`#3B82F6`) for primary metrics, and Emerald Green (`#10B981`) for VIP lists and positive trends. Warning metrics utilize a stark Crimson (`#EF4444`).
*   **Mock-App Navigation:** Built a persistent side navigation pane using custom shapes, icons, and page-navigation actions to simulate professional web application routing, providing a seamless user experience.

---
*Built as a comprehensive portfolio project demonstrating full-stack data analysis capabilities.*
