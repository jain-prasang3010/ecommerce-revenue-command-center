import pandas as pd
import datetime as dt

def perform_rfm_analysis(orders_df):
    """Calculates RFM scores to segment E-commerce customers"""
    
    # 1. Calculate Recency, Frequency, and Monetary values
    # Reference date is the day after the last order in the dataset
    snapshot_date = orders_df['order_purchase_timestamp'].max() + dt.timedelta(days=1)
    
    rfm = orders_df.groupby('customer_id').agg({
        'order_purchase_timestamp': lambda x: (snapshot_date - x.max()).days,
        'order_id': 'count',
        'payment_value': 'sum'
    })
    
    # Rename columns for clarity
    rfm.columns = ['Recency', 'Frequency', 'Monetary']
    
    # 2. Assign Scores (1-5) using quantiles
    rfm['R_Score'] = pd.qcut(rfm['Recency'], 5, labels=[5, 4, 3, 2, 1])
    rfm['F_Score'] = pd.qcut(rfm['Frequency'].rank(method='first'), 5, labels=[1, 2, 3, 4, 5])
    rfm['M_Score'] = pd.qcut(rfm['Monetary'], 5, labels=[1, 2, 3, 4, 5])
    
    # 3. Define Segments based on R and F scores
    def segment_customer(df):
        if df['R_Score'] >= 4 and df['F_Score'] >= 4:
            return 'Champions'
        elif df['R_Score'] >= 3 and df['F_Score'] >= 1:
            return 'Loyal Customers'
        elif df['R_Score'] <= 2:
            return 'At Risk'
        else:
            return 'Others'

    rfm['Segment'] = rfm.apply(segment_customer, axis=1)
    return rfm

# Run this and merge it back to your final CSV for Power BI