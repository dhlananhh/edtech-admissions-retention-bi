-- ============================================================================
-- PROJECT: EDTECH ADMISSIONS, MARKETING FUNNEL & STUDENT RETENTION ANALYTICS
-- AUTHOR:  Duong Hoang Lan Anh (Business Intelligence Executive Portfolio)
-- ENGINE:  PostgreSQL / Google BigQuery Compatible SQL
-- PURPOSE: Data Cleaning (Deduplication), Funnel Conversion, MoM Growth,
--          Cohort Retention Risk & Source-to-Report Reconciliation
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. DEDUPLICATION & MARKETING FUNNEL CONVERSION BY CHANNEL
-- Skills: CTEs, ROW_NUMBER() Window Function, Multi-table LEFT JOIN, NULLIF
-- ----------------------------------------------------------------------------
WITH deduplicated_leads AS (
    SELECT 
        lead_id,
        student_name,
        phone_number,
        center_id,
        interested_course_id,
        channel_id,
        CAST(created_date AS DATE) AS created_date,
        booked_placement_test,
        attended_demo_class,
        is_enrolled,
        ROW_NUMBER() OVER (
            PARTITION BY phone_number, interested_course_id 
            ORDER BY CAST(created_date AS DATE) ASC, lead_id ASC
        ) AS row_num
    FROM fact_leads
),
clean_leads AS (
    SELECT * 
    FROM deduplicated_leads 
    WHERE row_num = 1
),
channel_summary AS (
    SELECT 
        ch.channel_id,
        ch.channel_name,
        ch.channel_type,
        COUNT(cl.lead_id) AS unique_leads,
        SUM(cl.booked_placement_test) AS placement_tests,
        SUM(cl.attended_demo_class) AS demo_attended,
        SUM(cl.is_enrolled) AS total_enrollments,
        COALESCE(SUM(en.net_tuition_paid), 0) AS net_revenue_vnd,
        MAX(ch.monthly_spend) * 11 AS total_marketing_spend_vnd
    FROM dim_channels ch
    LEFT JOIN clean_leads cl 
        ON ch.channel_id = cl.channel_id
    LEFT JOIN fact_enrollments en 
        ON cl.lead_id = en.lead_id
    GROUP BY ch.channel_id, ch.channel_name, ch.channel_type
)
SELECT 
    channel_name,
    channel_type,
    unique_leads,
    placement_tests,
    demo_attended,
    total_enrollments,
    ROUND(placement_tests * 100.0 / NULLIF(unique_leads, 0), 2) AS lead_to_test_rate_pct,
    ROUND(demo_attended * 100.0 / NULLIF(placement_tests, 0), 2) AS test_to_demo_rate_pct,
    ROUND(total_enrollments * 100.0 / NULLIF(unique_leads, 0), 2) AS overall_conversion_pct,
    ROUND(total_marketing_spend_vnd * 1.0 / NULLIF(total_enrollments, 0), 0) AS cac_vnd,
    ROUND(net_revenue_vnd * 1.0 / NULLIF(total_marketing_spend_vnd, 0), 2) AS roas_ratio
FROM channel_summary
ORDER BY net_revenue_vnd DESC;


-- ----------------------------------------------------------------------------
-- 2. MONTHLY REVENUE GROWTH (MoM), TARGET ATTAINMENT & BRANCH RANKING
-- Skills: CTEs, LAG(), DENSE_RANK(), Running Total SUM() OVER
-- ----------------------------------------------------------------------------
WITH monthly_center_performance AS (
    SELECT 
        c.center_id,
        c.center_name,
        c.district,
        DATE_TRUNC('month', CAST(e.enrollment_date AS DATE)) AS report_month,
        COUNT(e.enrollment_id) AS new_enrollments,
        SUM(e.net_tuition_paid) AS monthly_revenue_vnd,
        MAX(c.target_monthly_revenue) AS monthly_target_vnd
    FROM dim_centers c
    INNER JOIN fact_enrollments e 
        ON c.center_id = e.center_id
    GROUP BY 
        c.center_id, 
        c.center_name, 
        c.district, 
        DATE_TRUNC('month', CAST(e.enrollment_date AS DATE))
)
SELECT 
    center_name,
    district,
    TO_CHAR(report_month, 'YYYY-MM') AS year_month,
    new_enrollments,
    monthly_revenue_vnd,
    LAG(monthly_revenue_vnd) OVER (
        PARTITION BY center_id 
        ORDER BY report_month
    ) AS prev_month_revenue_vnd,
    ROUND(
        (monthly_revenue_vnd - LAG(monthly_revenue_vnd) OVER (PARTITION BY center_id ORDER BY report_month)) * 100.0
        / NULLIF(LAG(monthly_revenue_vnd) OVER (PARTITION BY center_id ORDER BY report_month), 0),
    2) AS mom_growth_pct,
    ROUND(monthly_revenue_vnd * 100.0 / NULLIF(monthly_target_vnd, 0), 2) AS target_attainment_pct,
    DENSE_RANK() OVER (
        PARTITION BY report_month 
        ORDER BY monthly_revenue_vnd DESC
    ) AS monthly_rank,
    SUM(monthly_revenue_vnd) OVER (
        PARTITION BY center_id 
        ORDER BY report_month
    ) AS cumulative_ytd_revenue_vnd
FROM monthly_center_performance
ORDER BY report_month DESC, monthly_rank ASC;


-- ----------------------------------------------------------------------------
-- 3. CLASS UTILIZATION & EARLY STUDENT CHURN RISK DETECTION
-- Skills: Multi-table Joins, Conditional Aggregation, Risk Segmentation
-- ----------------------------------------------------------------------------
WITH attendance_metrics AS (
    SELECT 
        enrollment_id,
        student_id,
        class_id,
        COUNT(attendance_id) AS tracked_sessions,
        SUM(CASE WHEN attendance_status = 'Có mặt (Present)' THEN 1 ELSE 0 END) AS present_count,
        SUM(CASE WHEN attendance_status = 'Vắng không phép (Absent)' THEN 1 ELSE 0 END) AS unexcused_absent_count
    FROM fact_attendance
    GROUP BY enrollment_id, student_id, class_id
)
SELECT 
    e.student_id,
    e.student_name,
    ct.center_name,
    cr.course_name,
    cl.class_code,
    am.present_count,
    am.tracked_sessions,
    ROUND(am.present_count * 100.0 / NULLIF(am.tracked_sessions, 0), 1) AS attendance_rate_pct,
    am.unexcused_absent_count,
    e.is_renewed_next_course,
    e.student_status,
    CASE 
        WHEN (am.present_count * 100.0 / NULLIF(am.tracked_sessions, 0)) < 75.0 
             OR am.unexcused_absent_count >= 3 THEN 'High Risk (Nguy cơ cao)'
        WHEN (am.present_count * 100.0 / NULLIF(am.tracked_sessions, 0)) < 85.0 THEN 'Medium Risk (Cần theo dõi)'
        ELSE 'Healthy (Ổn định)'
    END AS retention_risk_tier
FROM fact_enrollments e
INNER JOIN attendance_metrics am ON e.enrollment_id = am.enrollment_id
INNER JOIN dim_centers ct ON e.center_id = ct.center_id
INNER JOIN dim_courses cr ON e.course_id = cr.course_id
INNER JOIN dim_classes cl ON e.class_id = cl.class_id
ORDER BY attendance_rate_pct ASC, unexcused_absent_count DESC;


-- ----------------------------------------------------------------------------
-- 4. SOURCE-TO-REPORT DATA RECONCILIATION CHECK
-- Purpose: Verify record counts & revenue totals before publishing Power BI
-- ----------------------------------------------------------------------------
SELECT 
    '1. Raw CRM Leads Count' AS validation_metric,
    COUNT(*) AS record_count,
    0 AS total_vnd
FROM fact_leads
UNION ALL
SELECT 
    '2. Deduplicated Unique Leads Count' AS validation_metric,
    COUNT(DISTINCT phone_number || '-' || interested_course_id) AS record_count,
    0 AS total_vnd
FROM fact_leads
UNION ALL
SELECT 
    '3. Total Verified Enrollments & Tuition Paid' AS validation_metric,
    COUNT(*) AS record_count,
    SUM(net_tuition_paid) AS total_vnd
FROM fact_enrollments;