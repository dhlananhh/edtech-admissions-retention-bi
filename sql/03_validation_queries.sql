-- ============================================================================
-- PROJECT: EDTECH ADMISSIONS, MARKETING FUNNEL & STUDENT RETENTION ANALYTICS
-- FILE:    03_validation_queries.sql
-- ENGINE:  PostgreSQL
-- PURPOSE: Source-to-Report Reconciliation & Data Quality Validation
-- ============================================================================

-- 1. OVERALL RECORD COUNT & REVENUE RECONCILIATION
SELECT 
    '1. Raw CRM Leads Count' AS validation_metric,
    COUNT(*) AS record_count,
    0::BIGINT AS total_vnd
FROM fact_leads
UNION ALL
SELECT 
    '2. Deduplicated Unique Leads Count' AS validation_metric,
    COUNT(DISTINCT phone_number || '-' || interested_course_id) AS record_count,
    0::BIGINT AS total_vnd
FROM fact_leads
UNION ALL
SELECT 
    '3. Total Verified Enrollments & Tuition Paid' AS validation_metric,
    COUNT(*) AS record_count,
    SUM(net_tuition_paid) AS total_vnd
FROM fact_enrollments
UNION ALL
SELECT 
    '4. Total Attendance Logs' AS validation_metric,
    COUNT(*) AS record_count,
    0::BIGINT AS total_vnd
FROM fact_attendance;

-- 2. CENTER-LEVEL RECONCILIATION (COMPARE WITH POWER BI PAGE 1)
SELECT 
    c.center_id,
    c.center_name,
    COUNT(DISTINCT e.enrollment_id) AS total_enrollments,
    SUM(e.net_tuition_paid) AS net_tuition_revenue_vnd,
    ROUND(
        SUM(CASE WHEN e.is_renewed_next_course = 1 THEN 1 ELSE 0 END) * 100.0
        / NULLIF(COUNT(e.enrollment_id), 0),
    1) AS renewal_rate_pct
FROM dim_centers c
LEFT JOIN fact_enrollments e ON c.center_id = e.center_id
GROUP BY c.center_id, c.center_name
ORDER BY net_tuition_revenue_vnd DESC;

-- 3. CHECK ATTENDANCE STATUS VALUES (MATCHES POWER BI FILTER)
SELECT 
    attendance_status,
    COUNT(*) AS session_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_share
FROM fact_attendance
GROUP BY attendance_status
ORDER BY session_count DESC;