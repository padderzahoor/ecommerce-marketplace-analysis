# E-Commerce Marketplace Health Analysis using SQL

## Business Problem
Online marketplaces must balance growth, operations, and customer satisfaction.
This project analyzes the health of a multi-seller marketplace by examining revenue growth, customer retention, operational performance, customer satisfaction and seller concentration.
The goal is to identify structural risks that could impact long-term marketplace performance.

## Dataset
Dataset: Brazilian E-Commerce Public Dataset by Olist  
Source: Kaggle

## Project Objectives
The objective of this analysis is to evaluate the health of an online marketplace by analyzing key business metrics including:
- Revenue growth
- Seller concentration
- Customer retention
- Customer satisfaction
- Operational reliability

## Key Performance Indicators
| KPI | Description | 
|----|----|
| Revenue Growth | Measures marketplace demand trends |
| Seller Concentration | Identifies dependency on top sellers |
| Late Delivery Rate | Measures operational efficiency |
| Low Review Rate | Indicates customer dissatisfaction |
| 90-Day Retention | Measures customer loyalty | 

## SQL Analysis
The analysis was performed using PostgreSQL. The following techniques were used:
- Window functions
- Joins
- Cohort analysis
- Aggregations
- Date functions
- Conditional aggregation

## Visualizations

### Orders Trend
![Orders Trend](visualizations/orders_trend.png)

### Late Delivery Rate
![Late Delivery](visualizations/late_delivery_rate.png)

### Customer Retention
![Retention](visualizations/retention_trend.png)

## Key Insights
1. Orders increase significantly during November, indicating strong holiday demand.
2. Late delivery rates increase during these peak months, suggesting operational pressure on logistics systems.
3. Late deliveries are associated with lower customer review scores.
4. Customers who experience poor delivery performance show lower repeat purchase behavior.
5. Lower retention may negatively impact revenue growth in subsequent months.

## Business Recommendations
- Increase logistics capacity during holiday demand spikes.
- Improve delivery time predictions.
- Monitor seller performance during peak periods.
- Introduce proactive communication for delayed deliveries.

## Skills Demonstrated

- SQL
- Data analysis
- Cohort analysis
- Business KPI design
- Data storytelling
