-- ============================================================================
-- PROJECT: EDTECH ADMISSIONS, MARKETING FUNNEL & STUDENT RETENTION ANALYTICS
-- FILE:    01_create_tables.sql
-- ENGINE:  PostgreSQL
-- PURPOSE: Initialize Star Schema tables (4 Dimension tables, 3 Fact tables)
-- ============================================================================

DROP TABLE IF EXISTS fact_attendance CASCADE;
DROP TABLE IF EXISTS fact_enrollments CASCADE;
DROP TABLE IF EXISTS fact_leads CASCADE;
DROP TABLE IF EXISTS dim_classes CASCADE;
DROP TABLE IF EXISTS dim_channels CASCADE;
DROP TABLE IF EXISTS dim_courses CASCADE;
DROP TABLE IF EXISTS dim_centers CASCADE;

-- 1. DIMENSION TABLES
CREATE TABLE dim_centers (
    center_id              VARCHAR(20) PRIMARY KEY,
    center_name            VARCHAR(150) NOT NULL,
    district               VARCHAR(100),
    region                 VARCHAR(100),
    target_monthly_revenue BIGINT NOT NULL
);

CREATE TABLE dim_courses (
    course_id      VARCHAR(20) PRIMARY KEY,
    course_name    VARCHAR(150) NOT NULL,
    program_group  VARCHAR(100),
    duration_weeks INT,
    total_sessions INT,
    tuition_fee    BIGINT NOT NULL
);

CREATE TABLE dim_channels (
    channel_id    VARCHAR(20) PRIMARY KEY,
    channel_name  VARCHAR(150) NOT NULL,
    channel_type  VARCHAR(100),
    monthly_spend BIGINT NOT NULL
);

CREATE TABLE dim_classes (
    class_id      VARCHAR(20) PRIMARY KEY,
    class_code    VARCHAR(50) NOT NULL,
    center_id     VARCHAR(20) REFERENCES dim_centers(center_id),
    course_id     VARCHAR(20) REFERENCES dim_courses(course_id),
    teacher_type  VARCHAR(100),
    schedule_slot VARCHAR(100),
    max_capacity  INT,
    start_date    DATE,
    end_date      DATE,
    class_status  VARCHAR(50)
);

-- 2. FACT TABLES
CREATE TABLE fact_leads (
    lead_id               VARCHAR(20) PRIMARY KEY,
    student_name          VARCHAR(150),
    phone_number          VARCHAR(30),
    center_id             VARCHAR(20) REFERENCES dim_centers(center_id),
    interested_course_id  VARCHAR(20) REFERENCES dim_courses(course_id),
    channel_id            VARCHAR(20) REFERENCES dim_channels(channel_id),
    created_date          DATE,
    booked_placement_test INT DEFAULT 0,
    attended_demo_class   INT DEFAULT 0,
    is_enrolled           INT DEFAULT 0,
    lead_stage            VARCHAR(100),
    counselor_id          VARCHAR(30)
);

CREATE TABLE fact_enrollments (
    enrollment_id          VARCHAR(20) PRIMARY KEY,
    lead_id                VARCHAR(20) REFERENCES fact_leads(lead_id),
    student_id             VARCHAR(20),
    student_name           VARCHAR(150),
    center_id              VARCHAR(20) REFERENCES dim_centers(center_id),
    course_id              VARCHAR(20) REFERENCES dim_courses(course_id),
    class_id               VARCHAR(20) REFERENCES dim_classes(class_id),
    channel_id             VARCHAR(20) REFERENCES dim_channels(channel_id),
    enrollment_date        DATE,
    gross_tuition_fee      BIGINT,
    discount_rate          NUMERIC(5,2),
    net_tuition_paid       BIGINT,
    payment_method         VARCHAR(100),
    is_renewed_next_course INT DEFAULT 0,
    student_status         VARCHAR(50)
);

CREATE TABLE fact_attendance (
    attendance_id     VARCHAR(20) PRIMARY KEY,
    enrollment_id     VARCHAR(20) REFERENCES fact_enrollments(enrollment_id),
    student_id        VARCHAR(20),
    class_id          VARCHAR(20) REFERENCES dim_classes(class_id),
    center_id         VARCHAR(20) REFERENCES dim_centers(center_id),
    session_number    INT,
    session_date      DATE,
    attendance_status VARCHAR(50)
);