-- ============================================================================
-- TRUY VẤN 1: LÀM SẠCH TRÙNG LẶP LEAD & PHÂN TÍCH PHỄU TUYỂN SINH THEO KÊNH
-- Kỹ thuật: CTEs, ROW_NUMBER() OVER (PARTITION BY...), LEFT JOIN, Tỷ lệ chuyển đổi
-- ============================================================================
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
        ) AS rn
    FROM fact_leads
),
clean_leads AS (
    SELECT * FROM deduplicated_leads WHERE rn = 1
),
channel_funnel AS (
    SELECT 
        ch.channel_id,
        ch.channel_name,
        ch.channel_type,
        COUNT(cl.lead_id) AS total_leads,
        SUM(cl.booked_placement_test) AS total_tests,
        SUM(cl.attended_demo_class) AS total_demos,
        SUM(cl.is_enrolled) AS total_enrollments,
        COALESCE(SUM(en.net_tuition_paid), 0) AS total_revenue,
        MAX(ch.monthly_spend) * 11 AS total_11m_spend
    FROM dim_channels ch
    LEFT JOIN clean_leads cl ON ch.channel_id = cl.channel_id
    LEFT JOIN fact_enrollments en ON cl.lead_id = en.lead_id
    GROUP BY ch.channel_id, ch.channel_name, ch.channel_type
)
SELECT 
    channel_name,
    channel_type,
    total_leads,
    total_tests,
    total_demos,
    total_enrollments,
    ROUND(total_tests * 100.0 / NULLIF(total_leads, 0), 2) AS lead_to_test_pct,
    ROUND(total_demos * 100.0 / NULLIF(total_tests, 0), 2) AS test_to_demo_pct,
    ROUND(total_enrollments * 100.0 / NULLIF(total_leads, 0), 2) AS overall_conv_pct,
    ROUND(total_11m_spend / NULLIF(total_enrollments, 0), 0) AS cac_vnd,
    ROUND(total_revenue * 1.0 / NULLIF(total_11m_spend, 0), 2) AS roas_ratio
FROM channel_funnel
ORDER BY total_revenue DESC;


-- ============================================================================
-- TRUY VẤN 2: TĂNG TRƯỞNG DOANH THU THÁNG (MoM) & XẾP HẠNG CHI NHÁNH
-- Kỹ thuật: DATE_TRUNC, LAG() OVER, DENSE_RANK() OVER, SUM() OVER (Running Total)
-- ============================================================================
WITH monthly_center_rev AS (
    SELECT 
        c.center_id,
        c.center_name,
        c.district,
        DATE_TRUNC('month', CAST(e.enrollment_date AS DATE)) AS revenue_month,
        COUNT(e.enrollment_id) AS enrolled_students,
        SUM(e.net_tuition_paid) AS monthly_revenue,
        MAX(c.target_monthly_revenue) AS monthly_target
    FROM dim_centers c
    JOIN fact_enrollments e ON c.center_id = e.center_id
    GROUP BY c.center_id, c.center_name, c.district, DATE_TRUNC('month', CAST(e.enrollment_date AS DATE))
)
SELECT 
    center_name,
    district,
    TO_CHAR(revenue_month, 'YYYY-MM') AS month_str,
    enrolled_students,
    monthly_revenue,
    LAG(monthly_revenue) OVER (PARTITION BY center_id ORDER BY revenue_month) AS prev_month_revenue,
    ROUND(
        (monthly_revenue - LAG(monthly_revenue) OVER (PARTITION BY center_id ORDER BY revenue_month)) * 100.0 
        / NULLIF(LAG(monthly_revenue) OVER (PARTITION BY center_id ORDER BY revenue_month), 0), 
    2) AS mom_growth_pct,
    ROUND(monthly_revenue * 100.0 / monthly_target, 2) AS target_attainment_pct,
    DENSE_RANK() OVER (PARTITION BY revenue_month ORDER BY monthly_revenue DESC) AS monthly_branch_rank,
    SUM(monthly_revenue) OVER (PARTITION BY center_id ORDER BY revenue_month) AS ytd_cumulative_revenue
FROM monthly_center_rev
ORDER BY revenue_month DESC, monthly_branch_rank ASC;


-- ============================================================================
-- TRUY VẤN 3: TỶ LỆ LẤP ĐẦY LỚP HỌC & CẢNH BÁO HỌC VIÊN NGUY CƠ NGHỈ HỌC
-- Kỹ thuật: Multi-table Joins, Conditional Aggregation, Risk Flagging
-- ============================================================================
WITH student_attendance_summary AS (
    SELECT 
        a.enrollment_id,
        a.student_id,
        a.class_id,
        COUNT(a.attendance_id) AS total_tracked_sessions,
        SUM(CASE WHEN a.attendance_status = 'Có mặt (Present)' THEN 1 ELSE 0 END) AS present_sessions,
        SUM(CASE WHEN a.attendance_status = 'Vắng không phép (Absent)' THEN 1 ELSE 0 END) AS unexcused_absences
    FROM fact_attendance a
    GROUP BY a.enrollment_id, a.student_id, a.class_id
)
SELECT 
    e.student_id,
    e.student_name,
    ct.center_name,
    cr.course_name,
    cl.class_code,
    s.present_sessions,
    s.total_tracked_sessions,
    ROUND(s.present_sessions * 100.0 / NULLIF(s.total_tracked_sessions, 0), 1) AS attendance_rate_pct,
    s.unexcused_absences,
    e.student_status,
    CASE 
        WHEN (s.present_sessions * 100.0 / NULLIF(s.total_tracked_sessions, 0)) < 75.0 
             OR s.unexcused_absences >= 3 THEN 'Nguy cơ cao (High Risk)'
        WHEN (s.present_sessions * 100.0 / NULLIF(s.total_tracked_sessions, 0)) < 85.0 THEN 'Cần theo dõi (Medium Risk)'
        ELSE 'Ổn định (Healthy)'
    END AS retention_risk_level
FROM fact_enrollments e
JOIN student_attendance_summary s ON e.enrollment_id = s.enrollment_id
JOIN dim_centers ct ON e.center_id = ct.center_id
JOIN dim_courses cr ON e.course_id = cr.course_id
JOIN dim_classes cl ON e.class_id = cl.class_id
ORDER BY attendance_rate_pct ASC;


-- ============================================================================
-- TRUY VẤN 4: ĐỐI SOÁT SỐ LIỆU NGUỒN TRƯỚC KHI PHÁT HÀNH BÁO CÁO (DATA CHECK)
-- Kỹ thuật: Kiểm tra tính toàn vẹn dữ liệu giữa bảng Leads và Enrollments
-- ============================================================================
SELECT 
    'Tổng số bản ghi Leads gốc' AS check_item, COUNT(*) AS record_count, 0 AS total_amount FROM fact_leads
UNION ALL
SELECT 
    'Số Lead hợp lệ sau loại trùng SĐT' AS check_item, COUNT(DISTINCT phone_number || '-' || interested_course_id), 0 FROM fact_leads
UNION ALL
SELECT 
    'Tổng số giao dịch Ghi danh (Enrollments)' AS check_item, COUNT(*), SUM(net_tuition_paid) FROM fact_enrollments;