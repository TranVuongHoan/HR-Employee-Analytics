-- =============================================================
-- 05_HR_Employee_Payroll — SQL Analysis
-- Table: hr_payroll  (500 rows × 49 cols)
-- Dialect: DuckDB / PostgreSQL compatible
-- Note: Department (52 raw → 10 clean), Status (14 → 5), Gender (6 → 2)
-- =============================================================

-- ── SETUP: Normalization CTE ───────────────────────────────────
WITH norm AS (
  SELECT *,
    -- Gender normalization
    CASE
      WHEN Gender IN ('Male','M') THEN 'Nam'
      WHEN Gender IN ('Female','F') THEN 'Female'
      ELSE Gender
    END AS Gender_clean,
    -- Department normalization (52 → 10)
    CASE
      WHEN Department IN ('Sales','Bán hàng','Kinh doanh','Sale') THEN 'Sales'
      WHEN Department IN ('CNTT','IT','Công nghệ','it','Information Technology') THEN 'IT'
      WHEN Department IN ('MKT','marketing','Tiếp thị','MARKETING','Marketing') THEN 'Marketing'
      WHEN Department IN ('Tài chính','finance','FINANCE','Finance','Kế toán','Accounting') THEN 'Finance'
      WHEN Department IN ('LOGISTICS','Logistics','logistics','Kho vận','Supply Chain') THEN 'Logistics'
      WHEN Department IN ('customer service','Chăm sóc KH','Customer Service','CSKH','CS') THEN 'Customer Service'
      WHEN Department IN ('RD','Research & Dev','R&D','r&d','Nghiên cứu','Research','Product Dev') THEN 'R&D'
      WHEN Department IN ('OPERATIONS','Operations','Vận hành','OPS','operations') THEN 'Operations'
      WHEN Department IN ('Human Resources','Nhân sự','hr','NHÂN SỰ','HR','HRM') THEN 'HR'
      WHEN Department IN ('Law','Legal','legal','Pháp chế','LEGAL') THEN 'Legal'
      ELSE Department
    END AS Dept_clean,
    -- Employment status normalization (14 → 5)
    CASE
      WHEN Employment_Status IN ('Đang Làm','Working') THEN 'Active'
      WHEN Employment_Status IN ('Thôi Việc','Nghỉ Việc','Quit') THEN 'Resigned'
      WHEN Employment_Status IN ('Thử Việc','Trial') THEN 'Probation'
      WHEN Employment_Status IN ('Nghỉ Phép Dài') THEN 'On Leave'
      WHEN Employment_Status IN ('Fired') THEN 'Terminated'
      ELSE Employment_Status
    END AS Status_clean,
    -- Clean negative salary
    GREATEST(Base_Salary_VND, 0) AS salary_clean
  FROM hr_payroll
)

-- =============================================================
-- QUERY 1: Overall Workforce KPIs
-- =============================================================
SELECT
  COUNT(*) AS total_employees,
  SUM(CASE WHEN Status_clean = 'Active' THEN 1 ELSE 0 END) AS active,
  SUM(CASE WHEN Status_clean IN ('Resigned','Terminated') THEN 1 ELSE 0 END) AS attrited,
  ROUND(AVG(CASE WHEN Status_clean IN ('Resigned','Terminated') THEN 1.0 ELSE 0 END) * 100, 1) AS attrition_pct,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary_clean) FILTER (WHERE salary_clean > 0) / 1e6, 1) AS median_base_M,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Gross_Salary_VND) / 1e6, 1) AS median_gross_M,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Net_Salary_VND) / 1e6, 1) AS median_net_M,
  ROUND(AVG(Performance_Score), 2) AS avg_perf_score,
  ROUND(AVG("Attendance_%"), 1) AS avg_attendance_pct,
  ROUND(SUM(Total_Compensation_VND) / 1e9, 1) AS total_payroll_B_VND,
  -- Data quality
  SUM(CASE WHEN Base_Salary_VND < 0 THEN 1 ELSE 0 END) AS neg_salary_errors,
  SUM(CASE WHEN Age < 18 THEN 1 ELSE 0 END) AS age_under18_errors,
  COUNT(*) - COUNT(Net_Salary_VND) AS missing_net_salary,
  COUNT(*) - COUNT(Performance_Score) AS missing_perf_score
FROM norm;

-- =============================================================
-- QUERY 2: Employment Status Distribution (normalized)
-- =============================================================
SELECT
  Status_clean,
  COUNT(*) AS count,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) AS pct
FROM norm
GROUP BY Status_clean
ORDER BY count DESC;

-- =============================================================
-- QUERY 3: Department Normalization Audit
-- =============================================================
SELECT
  Dept_clean,
  COUNT(DISTINCT Department) AS raw_variants,
  COUNT(*) AS employees,
  STRING_AGG(DISTINCT Department, ' | ' ORDER BY Department) AS raw_names
FROM norm
GROUP BY Dept_clean
ORDER BY raw_variants DESC;

-- =============================================================
-- QUERY 4: Salary by Department (after normalization)
-- =============================================================
SELECT
  Dept_clean,
  COUNT(*) AS headcount,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary_clean) FILTER (WHERE salary_clean > 0) / 1e6, 1) AS median_base_M,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Gross_Salary_VND) / 1e6, 1) AS median_gross_M,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Net_Salary_VND) / 1e6, 1) AS median_net_M,
  ROUND(MIN(salary_clean) FILTER (WHERE salary_clean > 0) / 1e6, 1) AS min_base_M,
  ROUND(MAX(salary_clean) / 1e6, 1) AS max_base_M,
  ROUND(AVG(Performance_Score), 2) AS avg_perf,
  ROUND(AVG("Attendance_%"), 1) AS avg_attendance,
  ROUND(AVG(CASE WHEN Status_clean IN ('Resigned','Terminated') THEN 1.0 ELSE 0 END) * 100, 1) AS attrition_pct
FROM norm
WHERE salary_clean > 0
GROUP BY Dept_clean
ORDER BY median_gross_M DESC;

-- =============================================================
-- QUERY 5: Salary by Job Level (career progression)
-- =============================================================
SELECT
  Job_Level,
  COUNT(*) AS headcount,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary_clean) FILTER (WHERE salary_clean > 0) / 1e6, 1) AS median_base_M,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Gross_Salary_VND) / 1e6, 1) AS median_gross_M,
  ROUND(AVG(Performance_Bonus_VND) / 1e6, 1) AS avg_perf_bonus_M,
  ROUND(AVG(Tet_Bonus_VND) / 1e6, 1) AS avg_tet_bonus_M,
  ROUND(AVG(PIT_VND) / 1e6, 1) AS avg_pit_M,
  ROUND(AVG(Performance_Score), 2) AS avg_perf,
  ROUND(AVG(Years_of_Service), 1) AS avg_tenure_yrs
FROM norm
GROUP BY Job_Level
ORDER BY median_gross_M;

-- =============================================================
-- QUERY 6: Gender Pay Gap Analysis
-- =============================================================
SELECT
  Gender_clean,
  COUNT(*) AS headcount,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary_clean) FILTER (WHERE salary_clean > 0) / 1e6, 1) AS median_base_M,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Gross_Salary_VND) / 1e6, 1) AS median_gross_M,
  ROUND(AVG(Performance_Score), 2) AS avg_perf,
  ROUND(AVG(Performance_Bonus_VND) / 1e6, 1) AS avg_perf_bonus_M,
  ROUND(AVG(CASE WHEN Status_clean IN ('Resigned','Terminated') THEN 1.0 ELSE 0 END) * 100, 1) AS attrition_pct
FROM norm
WHERE Gender_clean IN ('Male','Female') AND salary_clean > 0
GROUP BY Gender_clean;

-- =============================================================
-- QUERY 7: Gender Pay Gap by Department (is it structural?)
-- =============================================================
SELECT
  Dept_clean,
  Gender_clean,
  COUNT(*) AS n,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Gross_Salary_VND) / 1e6, 1) AS median_gross_M,
  ROUND(AVG(Performance_Score), 2) AS avg_perf
FROM norm
WHERE Gender_clean IN ('Male','Female') AND salary_clean > 0
GROUP BY Dept_clean, Gender_clean
HAVING COUNT(*) >= 5
ORDER BY Dept_clean, Gender_clean;

-- =============================================================
-- QUERY 8: Attrition Analysis by Department, Level, Type
-- =============================================================
SELECT
  Dept_clean,
  Job_Level,
  Employment_Type,
  COUNT(*) AS total,
  SUM(CASE WHEN Status_clean IN ('Resigned','Terminated') THEN 1 ELSE 0 END) AS attrited,
  ROUND(AVG(CASE WHEN Status_clean IN ('Resigned','Terminated') THEN 1.0 ELSE 0 END) * 100, 1) AS attrition_pct,
  ROUND(AVG(Years_of_Service), 1) AS avg_tenure_yrs
FROM norm
GROUP BY Dept_clean, Job_Level, Employment_Type
HAVING COUNT(*) >= 5
ORDER BY attrition_pct DESC
LIMIT 20;

-- =============================================================
-- QUERY 9: Attrition by Age Band
-- 31-35 age group has highest attrition (30.6%)
-- =============================================================
SELECT
  CASE
    WHEN Age BETWEEN 18 AND 25 THEN '18-25'
    WHEN Age BETWEEN 26 AND 30 THEN '26-30'
    WHEN Age BETWEEN 31 AND 35 THEN '31-35'
    WHEN Age BETWEEN 36 AND 40 THEN '36-40'
    WHEN Age BETWEEN 41 AND 45 THEN '41-45'
    WHEN Age BETWEEN 46 AND 50 THEN '46-50'
    ELSE 'Other'
  END AS age_band,
  COUNT(*) AS total,
  SUM(CASE WHEN Status_clean IN ('Resigned','Terminated') THEN 1 ELSE 0 END) AS attrited,
  ROUND(AVG(CASE WHEN Status_clean IN ('Resigned','Terminated') THEN 1.0 ELSE 0 END) * 100, 1) AS attrition_pct,
  ROUND(AVG(salary_clean) FILTER (WHERE salary_clean > 0) / 1e6, 1) AS avg_salary_M,
  ROUND(AVG(Performance_Score), 2) AS avg_perf
FROM norm
WHERE Age >= 18
GROUP BY age_band
ORDER BY age_band;

-- =============================================================
-- QUERY 10: Performance Score Distribution
-- WARNING: 69% score ≤4 (Below Average). C-Level avg only 2.60
-- =============================================================
SELECT
  CASE
    WHEN Performance_Score BETWEEN 0 AND 2 THEN '1-2 (Poor)'
    WHEN Performance_Score BETWEEN 2 AND 4 THEN '2-4 (Below Avg)'
    WHEN Performance_Score BETWEEN 4 AND 6 THEN '4-6 (Average)'
    WHEN Performance_Score BETWEEN 6 AND 8 THEN '6-8 (Good)'
    WHEN Performance_Score BETWEEN 8 AND 10 THEN '8-10 (Excellent)'
  END AS perf_band,
  COUNT(*) AS count,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) AS pct
FROM norm
WHERE Performance_Score IS NOT NULL
GROUP BY perf_band
ORDER BY perf_band;

-- =============================================================
-- QUERY 11: Payroll Cost Structure by Department
-- =============================================================
SELECT
  Dept_clean,
  COUNT(*) AS headcount,
  ROUND(SUM(Gross_Salary_VND) / 1e9, 2) AS total_gross_B,
  ROUND(SUM(Performance_Bonus_VND) / 1e9, 2) AS total_perf_bonus_B,
  ROUND(SUM(Tet_Bonus_VND) / 1e9, 2) AS total_tet_bonus_B,
  ROUND(SUM(Total_Employer_Insurance_VND) / 1e9, 2) AS total_employer_ins_B,
  ROUND(SUM(Total_Compensation_VND) / 1e9, 2) AS total_comp_B,
  ROUND(SUM(Total_Compensation_VND) * 100.0 / SUM(SUM(Total_Compensation_VND)) OVER(), 1) AS pct_of_payroll
FROM norm
GROUP BY Dept_clean
ORDER BY total_comp_B DESC;

-- =============================================================
-- QUERY 12: Employment Type Mix by Department
-- =============================================================
SELECT
  Dept_clean,
  SUM(CASE WHEN Employment_Type = 'Full-time' THEN 1 ELSE 0 END) AS fulltime,
  SUM(CASE WHEN Employment_Type = 'Part-time' THEN 1 ELSE 0 END) AS parttime,
  SUM(CASE WHEN Employment_Type = 'Contract' THEN 1 ELSE 0 END) AS contract,
  SUM(CASE WHEN Employment_Type = 'Intern' THEN 1 ELSE 0 END) AS intern,
  COUNT(*) AS total,
  ROUND(AVG(CASE WHEN Status_clean IN ('Resigned','Terminated') THEN 1.0 ELSE 0 END) * 100, 1) AS attrition_pct
FROM norm
GROUP BY Dept_clean
ORDER BY total DESC;

-- =============================================================
-- QUERY 13: Insurance & Tax Compliance Check
-- =============================================================
SELECT
  Dept_clean,
  Employment_Type,
  COUNT(*) AS n,
  ROUND(AVG(SI_Employee_8pct_VND) / NULLIF(AVG(salary_clean), 0) * 100, 2) AS si_rate_pct,
  ROUND(AVG(HI_Employee_1p5pct_VND) / NULLIF(AVG(salary_clean), 0) * 100, 2) AS hi_rate_pct,
  ROUND(AVG(Total_Employer_Insurance_VND) / NULLIF(AVG(salary_clean), 0) * 100, 2) AS employer_ins_rate_pct,
  SUM(CASE WHEN PIT_VND = 0 THEN 1 ELSE 0 END) AS zero_pit_count
FROM norm
WHERE salary_clean > 0
GROUP BY Dept_clean, Employment_Type
HAVING COUNT(*) >= 5
ORDER BY Dept_clean, Employment_Type;

-- =============================================================
-- QUERY 14: High-Value Employees at Risk (Active, Perf ≥6, High Salary)
-- =============================================================
SELECT
  Employee_ID,
  Dept_clean,
  Job_Level,
  Gender_clean,
  Age,
  ROUND(Years_of_Service, 1) AS tenure_yrs,
  ROUND(salary_clean / 1e6, 1) AS base_M,
  ROUND(Gross_Salary_VND / 1e6, 1) AS gross_M,
  ROUND(Performance_Score, 1) AS perf_score,
  Status_clean
FROM norm
WHERE Status_clean = 'Active'
  AND Performance_Score >= 6
  AND salary_clean > 50e6
ORDER BY Performance_Score DESC, gross_M DESC
LIMIT 20;

-- =============================================================
-- QUERY 15: Data Quality Audit
-- =============================================================
SELECT 'Negative Base Salary' AS issue, COUNT(*) AS count
FROM hr_payroll WHERE Base_Salary_VND < 0
UNION ALL
SELECT 'Age < 18 (data error)', COUNT(*) FROM hr_payroll WHERE Age < 18
UNION ALL
SELECT 'Missing Net_Salary_VND', COUNT(*) - COUNT(Net_Salary_VND) FROM hr_payroll
UNION ALL
SELECT 'Missing Performance_Score', COUNT(*) - COUNT(Performance_Score) FROM hr_payroll
UNION ALL
SELECT 'Missing Attendance_%', COUNT(*) - COUNT("Attendance_%") FROM hr_payroll
UNION ALL
SELECT 'Department raw variants', COUNT(DISTINCT Department) FROM hr_payroll
UNION ALL
SELECT 'Department clean groups', COUNT(DISTINCT Dept_clean) FROM norm
UNION ALL
SELECT 'Gender raw variants', COUNT(DISTINCT Gender) FROM hr_payroll
UNION ALL
SELECT 'Employment_Status raw variants', COUNT(DISTINCT Employment_Status) FROM hr_payroll;

-- =============================================================
-- QUERY 16: Salary Bands Distribution
-- =============================================================
SELECT
  CASE
    WHEN salary_clean < 10e6 THEN '1. <10M (Very Low)'
    WHEN salary_clean < 20e6 THEN '2. 10-20M (Low)'
    WHEN salary_clean < 30e6 THEN '3. 20-30M (Below Avg)'
    WHEN salary_clean < 50e6 THEN '4. 30-50M (Average)'
    WHEN salary_clean < 80e6 THEN '5. 50-80M (Above Avg)'
    WHEN salary_clean < 150e6 THEN '6. 80-150M (High)'
    ELSE '7. >150M (Very High)'
  END AS salary_band,
  COUNT(*) AS count,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) AS pct,
  ROUND(AVG(Performance_Score), 2) AS avg_perf
FROM norm
WHERE salary_clean > 0
GROUP BY salary_band
ORDER BY salary_band;

-- =============================================================
-- QUERY 17: Education Level vs Salary & Performance
-- =============================================================
SELECT
  Education_Level,
  COUNT(*) AS count,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary_clean) FILTER (WHERE salary_clean > 0) / 1e6, 1) AS median_base_M,
  ROUND(AVG(Performance_Score), 2) AS avg_perf,
  ROUND(AVG(CASE WHEN Status_clean IN ('Resigned','Terminated') THEN 1.0 ELSE 0 END) * 100, 1) AS attrition_pct
FROM norm
GROUP BY Education_Level
ORDER BY median_base_M DESC;

-- =============================================================
-- QUERY 18: Performance × Attendance Correlation by Dept
-- =============================================================
SELECT
  Dept_clean,
  ROUND(CORR(Performance_Score, "Attendance_%"), 3) AS perf_attendance_corr,
  ROUND(AVG(Performance_Score), 2) AS avg_perf,
  ROUND(AVG("Attendance_%"), 1) AS avg_attendance,
  COUNT(*) AS n
FROM norm
WHERE Performance_Score IS NOT NULL AND "Attendance_%" IS NOT NULL
GROUP BY Dept_clean
HAVING COUNT(*) >= 10
ORDER BY perf_attendance_corr DESC;

-- =============================================================
-- QUERY 19: C-Level Performance Anomaly
-- C-Level has LOWEST avg performance score (2.60) despite highest salary
-- =============================================================
SELECT
  Job_Level,
  COUNT(*) AS n,
  ROUND(AVG(Performance_Score), 2) AS avg_perf,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary_clean) FILTER (WHERE salary_clean > 0) / 1e6, 1) AS median_base_M,
  ROUND(AVG("Attendance_%"), 1) AS avg_attendance,
  SUM(CASE WHEN Performance_Score < 3 THEN 1 ELSE 0 END) AS below_3_count
FROM norm
GROUP BY Job_Level
ORDER BY median_base_M DESC;

-- =============================================================
-- QUERY 20: Monthly Payroll Snapshot by Pay_Year + Pay_Month
-- =============================================================
SELECT
  Pay_Year,
  Pay_Month,
  COUNT(*) AS employees_paid,
  ROUND(SUM(Gross_Salary_VND) / 1e9, 2) AS total_gross_B,
  ROUND(SUM(Net_Salary_VND) / 1e9, 2) AS total_net_B,
  ROUND(SUM(PIT_VND) / 1e9, 2) AS total_pit_B,
  ROUND(SUM(Total_Employer_Insurance_VND) / 1e9, 2) AS employer_ins_B
FROM norm
WHERE Pay_Year IS NOT NULL
GROUP BY Pay_Year, Pay_Month
ORDER BY Pay_Year, Pay_Month;
