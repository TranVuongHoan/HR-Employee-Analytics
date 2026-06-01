# 4. Report Creation

## Interactive Dashboard

The file `hr_dashboard.html` is a fully self-contained interactive dashboard built with Chart.js. Open it in any web browser — no installation required.

## Dashboard Structure

### Section 1 — Data Quality Crisis
- **Gauge panel:** 52 raw dept variants, 8 negative salaries, 14 age errors, 42 missing scores
- **Chart:** Raw variant count per department after normalization
- **Chart:** Base salary distribution histogram

### Section 2 — Attrition Alert
- **KPI strip:** 21% attrition, breakdown by status
- **Chart:** Attrition rate by department (horizontal bar)
- **Chart:** Attrition rate by age group
- **Chart:** Employment status distribution (doughnut)

### Section 3 — Pay Structure
- **Chart:** Median gross salary by department
- **Chart:** Gender pay comparison (Male vs Female) across metrics
- **Chart:** Bonus breakdown by job level
- **Table:** Top 15 employees by total compensation

### Section 4 — Performance Paradox
- **Chart:** Performance score distribution (histogram)
- **Chart:** Avg performance score by department
- **Chart:** Performance vs salary scatter by level

## Key Metrics Displayed

| KPI | Value |
|-----|-------|
| Total Employees | 500 |
| Attrition Rate | 21.0% |
| Median Gross Salary | 30.1M VND |
| Avg Performance Score | 3.35 / 10 |
| Gender Pay Gap | 13% |
| Missing Perf Scores | 42 (8.4%) |
