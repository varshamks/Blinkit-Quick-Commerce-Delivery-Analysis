# Blinkit Quick-Commerce Delivery Bottleneck Diagnosis

## 1. Project Objective

The objective of this project is to analyze quick-commerce delivery performance and identify operational bottlenecks affecting the 10-minute delivery target.

The analysis uses order, dark-store, cluster, and category data across Bengaluru and Mumbai.

## 2. Dataset Overview

| Metric | Count |
|---|---:|
| Cities | 2 |
| Clusters | 8 |
| Dark stores | 17 |
| Categories | 6 |
| Total orders | 4,947 |

The dataset contains order timing, picking time, riding time, delivery time, order value, and 10-minute delivery compliance.

## 3. Key Findings

### City Performance
- Bengaluru achieved 78.89% delivery compliance.
- Mumbai achieved 74.28% delivery compliance.
- Mumbai has a higher average delivery time of 9.39 minutes compared with Bengaluru's 9.15 minutes.

### Day-Part Performance
- Afternoon achieved the highest compliance at 80.27%.
- Evening had the lowest compliance at 73.94%.
- Evening also had the highest order volume, with 1,961 orders.

### Cluster Performance
- Andheri-Bandra West had the lowest cluster compliance at 52.53%.
- Whitefield-Marathahalli recorded 67.18%.
- South Mumbai performed best at 92.03%.

### Category Performance
- Fresh Produce had the lowest compliance at 73.14%.
- Personal Care had the highest compliance at 80.69%.

### Weekly Trend
- Order volume increased from 560 in Week 1 to 677 in Week 8.
- Compliance declined from 84.29% in Week 1 to 71.64% in Week 8.
- Week 7 recorded the lowest compliance at 67.88%.

### Critical Bottleneck Segments
The three weakest cluster and day-part combinations were:

| Cluster | Day Part | Orders | Compliance |
|---|---|---:|---:|
| Andheri-Bandra West | Evening | 294 | 9.18% |
| Whitefield-Marathahalli | Morning | 151 | 23.84% |
| Koramangala-HSR | Afternoon | 214 | 59.81% |

Andheri-Bandra West during evenings is the highest-priority bottleneck.

## 4. Bottleneck Hypotheses

These are hypotheses for further operational validation, not confirmed causes.

**H1: Peak-hour capacity constraints**

Evening order concentration may create pressure on picking and delivery capacity, particularly in Andheri-Bandra West.

**H2: Store-level operational differences**

The significant performance gap between clusters may indicate differences in staffing, picking processes, or delivery coverage.

**H3: Category-specific picking delays**

Fresh Produce has the lowest category compliance. Product handling, item selection, or availability may contribute to delays and should be investigated.

## 5. Recommended Actions

### Priority 1: Improve Andheri-Bandra West Evening Operations
- Review picker and delivery-partner availability during evening peaks.
- Examine picking and riding time separately.
- Pilot adjusted staffing and workload allocation.

**Expected gain:** Target a 5-percentage-point improvement in 10-minute compliance during the pilot.

### Priority 2: Investigate Whitefield-Marathahalli Morning Operations
- Review morning staffing and order allocation.
- Identify stores and processes contributing most to delays.
- Test improved shift planning.

**Expected gain:** Target a 5-percentage-point improvement in morning compliance.

### Priority 3: Improve Fresh Produce Picking
- Review picking workflows and product availability.
- Identify frequently delayed items.
- Test better shelf organization and replenishment coordination.

**Expected gain:** Target a 3-percentage-point improvement in Fresh Produce compliance.

These are proposed pilot targets, not guaranteed results. Actual gains must be measured after implementation.

## 6. Dashboard Specification

The proposed dashboard contains four sheets.

### Sheet 1: Executive Overview
- Total orders
- Overall 10-minute compliance
- Average delivery time
- City-level comparison
- Weekly compliance trend

### Sheet 2: Cluster and Store Performance
- Cluster-wise compliance
- Store-wise compliance
- Worst-performing clusters
- Stores below network compliance

### Sheet 3: Time-Based Analysis
- Day-part performance
- Hourly order volume
- Hourly delivery compliance
- Weekly performance trend

### Sheet 4: Category and Bottleneck Analysis
- Category-wise compliance
- Late-order percentage
- Worst cluster and day-part combinations
- Priority areas for operational improvement

## 7. SQL and Python Analysis

Python was used to:
- Load and inspect the generated dataset.
- Calculate delivery compliance and average delivery time.
- Analyze performance by day part, hour, cluster, category, and week.
- Identify the three weakest cluster and day-part combinations.
- Reconcile Python totals with MySQL totals.

MySQL was used to:
- Create and populate relational tables.
- Validate data using joins and transactions.
- Perform ten analytical SQL queries.
- Analyze query execution plans and test a composite index.

## 8. Data Validation

Python and MySQL totals matched:

| Metric | Verified Value |
|---|---:|
| Clusters | 8 |
| Dark stores | 17 |
| Categories | 6 |
| Orders | 4,947 |
| Total delivery minutes | 45,822 |
| Total order value | ₹18,26,582 |

No orders with missing store references were found.

## 9. Conclusion