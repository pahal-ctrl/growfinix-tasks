# Task 1: Instant Grocery Delivery Operations & SLA Tracker

An Excel analytics project that cleans a messy quick-commerce order dataset (Blinkit/Zepto style) and turns it into an interactive dashboard tracking the **10-minute delivery promise (SLA)**, dark-store bottlenecks, peak-hour delays, cancellations and rider efficiency.

> **Data note:** the dataset is **synthetic**. I generated it to look like real quick-commerce data, including deliberate errors, so I could practise realistic cleaning. It is not real company data.

## Business questions answered

1. Are we keeping the 10-minute promise?
2. When do deliveries go wrong (peak-hour delays)?
3. Which dark stores are the bottlenecks?
4. Which riders are the slowest?
5. Why do orders get cancelled?

## Tech stack

Microsoft Excel, Power Query (M code), Pivot Tables, Slicers, Advanced Formulas (XLOOKUP, INDEX-MATCH, AVERAGEIFS, COUNTIFS), Conditional Formatting, Excel charts.

## Project workflow

| Step | What I did |
|---|---|
| 1. Raw data | 50,200 orders, Oct to Nov 2026, 5 cities, 23 dark stores, about 420 riders |
| 2. Cleaning (Power Query) | Removed 750 duplicate orders; fixed city, status and cancellation-reason spellings; trimmed text and fixed capitalisation; converted order values like "₹380" and "Rs. 239" to numbers; parsed 3 timestamp formats; removed about 120 rows with invalid timestamps; replaced impossible values (negative or 99+ items, delivery times over 60 minutes, extreme picking times) with blanks; added `order_hour`, `order_date`, `sla_met` and `delay_min` |
| 3. Analysis (Pivot Tables) | SLA by hour, dark-store performance, cancellation reasons, rider efficiency |
| 4. Lookups | XLOOKUP, INDEX-MATCH and AVERAGEIFS store lookup table |
| 5. Dashboard | KPI cards, peak-hour heat map, charts, leaderboards, SLA status vs target, city filter |
| 6. Insights | Findings and recommendations (below) |

After cleaning, **49,327 orders** remained.

## Key findings

- **Overall SLA is 36.9%.** Only about 1 in 3 orders arrives within 10 minutes. Average delivery time is 11.2 minutes.
- **Rush hours are the problem.** Peak hours (8-9 AM, 12-1 PM, 6-9 PM) average about 25% SLA, against about 52% off-peak. The worst hour is 7 PM at about 20%.
- **Four dark stores are bottlenecks:** DS014 (16.6%), DS020 (17.6%), DS003 (17.9%) and DS008 (18.0%). Their orders take about 283 seconds to pick, against 209 seconds on average.
- **5.4% of orders are cancelled** (2,643 orders). The top reasons are Delivery Delay (30%) and Item Out Of Stock (28%).
- **The slowest riders** (R0015, R0092, R0132) average about 9 minutes per ride against 5.9 minutes overall.

## Recommendations

1. Add pickers at DS014, DS020, DS003 and DS008 during the morning and evening rushes.
2. Pre-stock fast-moving items before the lunch and evening rushes to reduce out-of-stock cancellations.
3. Coach or reassign the slowest riders and review their routes.

## Dashboard features

- Title banner and 5 KPI cards: Total Orders, SLA %, Average Delivery Time, Cancellation Rate, SLA Status (red or green against the target)
- 24-hour SLA heat map with conditional formatting
- Charts: SLA % by hour with target line, lowest-SLA dark stores, cancellations by reason
- Dark-store bottleneck table and slowest-rider table, with flags
- City filter that updates every number, chart and table
- Pivot tables with slicers for city, zone and cancellation reason

## Repository contents

| File or folder | Description |
|---|---|
| `Quick_Commerce_SLA_Dashboard.xlsx` | Final workbook: dashboard, pivots, lookups and clean data |
| `quick_commerce_orders_raw.csv` | Raw messy dataset (before cleaning) |
| `PowerQuery_Cleaning_Code.txt` | Power Query M code used for cleaning |
| `screenshots/` | Dashboard, Power Query steps, pivot tables and lookups |

## How to use

1. Download `Quick_Commerce_SLA_Dashboard.xlsx` and open it in Excel (Microsoft 365 or Excel 2021 or later, for XLOOKUP).
2. Go to the **Dashboard** sheet.
3. Use the **City Filter** (yellow cell) to filter everything, and change the **SLA Target** cell to test a different goal.

## Assumptions

- The 60% SLA target is an assumed figure; change it in the Dashboard.
- Peak hours and the flag thresholds (picking time 15% above average, ride time 20% above average) are assumptions based on the data pattern.

## AI tools used

I used AI assistants to help write Power Query M code and formulas and to brainstorm KPIs. I reviewed and tested every result against the data.


## Author

Pahal D, Data Analytics Intern at Growfinix Technology

`#DataAnalytics #Excel #PowerQuery #Dashboard #Growfinix`
