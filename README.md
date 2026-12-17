# EdTech Admissions, Marketing Funnel & Student Retention BI Analytics

![Power BI](https://img.shields.io/badge/Power%20BI-Desktop-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15+-316192?style=for-the-badge&logo=postgresql&logoColor=white)
![Python](https://img.shields.io/badge/Python-Data%20Simulation-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Status](https://img.shields.io/badge/Data%20QA-Verified-16A34A?style=for-the-badge)

**Author:** Duong Hoang Lan Anh (Kensley)  
**Target Domain:** English Language Training & EdTech Operations (Multi-Branch Centers)

An end-to-end Business Intelligence solution built with **PostgreSQL**, **Power BI Desktop**, **DAX**, and **TMDL** to monitor multi-center admissions performance, marketing channel ROI, class utilization, and student retention risk for an English language training organization.

---

## 1. Business Context & Objectives
Multi-branch English language centers generate high volumes of daily CRM leads, placement tests, demo class bookings, tuition enrollments, and session attendance logs. Without a centralized Business Intelligence layer, center managers face delayed visibility into marketing return on investment (ROAS), inconsistent lead deduplication across channels, and late detection of student drop-off risks.

This project delivers an end-to-end BI solution covering:
* **Marketing & Admissions Funnel:** Tracking conversion efficiency from raw CRM leads to placement tests, demo classes, and paid enrollments across 5 branches in Ho Chi Minh City.
* **Revenue & Branch Performance:** Monitoring net tuition revenue, discount impact, monthly growth (MoM), and target attainment.
* **Academic Operations & Retention:** Measuring class capacity utilization (Fill Rate) and flagging students with low attendance rates (< 75%) before course completion.
* **Pre-Release Data Quality Assurance:** Automated reconciliation checks comparing source SQL records against Power BI report totals.

---

## 2. Data Architecture & Star Schema Modeling
The analytical model processes **35,000+ simulated records** structured into a clean **Star Schema** (4 Dimension tables, 3 Fact tables, and a dynamic DAX Date table):

* **Fact Tables:**
  * `fact_leads` (6,015 records including intentional duplicates for SQL cleansing validation)
  * `fact_enrollments` (tuition fees, discounts, payment methods, and next-course renewal flags)
  * `fact_attendance` (session-level student attendance tracking across 100 active classes)
* **Dimension Tables:**
  * `dim_centers` (5 branches across District 1, Go Vap, District 7, Thu Duc, and Tan Binh)
  * `dim_courses` (Jumpstart, Super Juniors, Smart Teens, IELTS Success, Global Communication)
  * `dim_channels` (Facebook Ads, Google Search, TikTok Ads, School Events, Referral, Walk-in)
  * `dim_classes` (class schedules, teacher allocation, and maximum room capacity)

---

## 3. Technical Highlights

### SQL Data Engineering & Analytics (`sql/edtech_bi_analytics_pipeline.sql`)
* **Lead Deduplication:** Applied `ROW_NUMBER() OVER (PARTITION BY phone_number, interested_course_id ORDER BY created_date ASC)` inside **CTEs** to isolate unique prospective students.
* **Time-Series & Ranking:** Used `DATE_TRUNC`, `LAG()`, `DENSE_RANK()`, and running total `SUM() OVER` to calculate Month-over-Month revenue growth and branch rankings.
* **Risk Segmentation:** Built conditional aggregations (`CASE WHEN`) to classify student retention risk into *High Risk*, *Medium Risk*, and *Healthy*.
* **Source-to-Report Audit:** Implemented `UNION ALL` reconciliation queries verifying zero orphan records and exact revenue matching before dashboard release.

### Power BI & DAX Measures (`powerbi/EdTech_Admissions_Retention_Dashboard.pbix`)
* **Marketing & Conversion KPIs:** `Total Unique Leads`, `Lead to Enrollment Rate`, `CAC (Cost Per Acquisition)`, `ROAS`.
* **Financial & Operational KPIs:** `Net Tuition Revenue`, `Average Discount Rate`, `Student Renewal Rate`, `Class Fill Rate`, `Average Attendance Rate`.
* **Self-Service UX:** Configured interactive slicers, drill-through pages from branch level to individual class rosters, and standardized conditional formatting.

---

## 4. Dashboard Architecture & Pages

### Page 1: Executive Overview (`1. Executive Overview`)
* **Interactive Slicers:** Reporting Month (`Year_Month`), District (`district`), and Program Group (`program_group`).
* **Core KPI Cards:** Net Tuition Revenue, Total Enrollments, Conversion Rate, and Renewal Rate.
* **Visualizations:**
  * *Net Tuition Revenue by Center:* Horizontal bar chart ranking branch revenue performance.
  * *Monthly Net Tuition Revenue Trend:* Line chart tracking revenue seasonality and growth trajectory.

![Executive Overview](screenshots/01_Executive_Overview.png)

### Page 2: Admissions & Marketing Funnel (`2. Admissions & Marketing Funnel`)
* **Core KPI Cards:** Total Unique Leads, Customer Acquisition Cost (CAC), and Return on Ad Spend (ROAS).
* **Visualizations:**
  * *Admissions Conversion Funnel:* 4-stage funnel tracking progression from `Total Unique Leads` -> `Placement Tests Booked` -> `Demo Classes Attended` -> `Total Enrollments`.
  * *Marketing Spend & ROAS by Channel:* Combo chart comparing channel expenditure against return efficiency.
  * *Channel Performance Breakdown:* Granular table detailing leads, enrollments, conversion rate, CAC, and ROAS sorted by channel efficiency.

![Admissions & Marketing Funnel](screenshots/02_Admissions_Funnel.png)

### Page 3: Class Operations & Retention Risk (`3. Class Operations & Retention`)
* **Core KPI Cards:** Avg Attendance Rate, Class Utilization Rate, and At-Risk Students (highlighted for immediate academic follow-up).
* **Visualizations:**
  * *Attendance Rate by Program Group:* Column chart comparing student engagement across curriculum levels.
  * *Student Renewal Rate by Center:* Bar chart identifying branch-level retention benchmarks.
  * *Class Operations & At-Risk Monitoring:* Actionable operational table prioritizing classes with high counts of at-risk students and capacity gaps.

![Class Operations & Retention Risk](screenshots/03_Class_Operations_Retention.png)

*(Note: A static PDF version of all three report pages is available in `EdTech_Dashboard_Report.pdf` for quick browser review.)*

---

## 5. Data Modeling & Technical Implementation

### Star Schema Architecture (8 Tables, 10 Relationships)
The semantic model follows Star Schema best practices with single-direction (`1:*`) filtering from dimension tables into three fact tables:
* **Fact Tables:** `fact_leads`, `fact_enrollments`, `fact_attendance`
* **Dimension Tables:** `Dim_Date`, `dim_centers`, `dim_courses`, `dim_channels`, `dim_classes`
* **Automation via TMDL:** All 10 relationships and 14 core DAX measures are version-controlled and deployed programmatically using Tabular Model Definition Language (TMDL) scripts in Power BI Desktop.

---

## 6. End-User Documentation (Bilingual EN / VI)
To empower non-technical center managers and academic coordinators to self-serve insights without ad-hoc data requests, this repository includes a concise bilingual user manual and KPI dictionary:
* [Download Bilingual Power BI Report User Guide (PDF)](docs/01_PowerBI_Report_User_Guide_Bilingual.pdf)

---

## 7. Key DAX Measures (`_Measures`)

| Category | Measure Name | Business Definition |
| :--- | :--- | :--- |
| **Revenue & Volume** | `Net Tuition Revenue` | Total collected tuition net of discounts and refunds (`net_tuition_paid`) |
| **Revenue & Volume** | `Total Enrollments` | Distinct count of confirmed student course enrollments |
| **Marketing Funnel** | `Total Unique Leads` | Deduplicated count of prospective student inquiries |
| **Marketing Funnel** | `Placement Tests Booked` | Distinct count of leads who booked a placement test (`booked_placement_test = 1`) |
| **Marketing Funnel** | `Demo Classes Attended` | Distinct count of leads who attended a demo class (`attended_demo_class = 1`) |
| **Marketing Funnel** | `Lead to Enrollment Rate` | Percentage of unique leads converted into paid enrollments |
| **Marketing Funnel** | `Total Marketing Spend` | Total monthly channel advertising spend (`monthly_spend`) |
| **Marketing Funnel** | `CAC` | Total Marketing Spend divided by Total Enrollments |
| **Marketing Funnel** | `ROAS` | Net Tuition Revenue divided by Total Marketing Spend |
| **Operations & Risk** | `Average Attendance Rate` | Ratio of `Present` sessions to total scheduled student sessions |
| **Operations & Risk** | `Class Utilization Rate` | Ratio of active enrolled students to assumed max class capacity (16 seats/class) |
| **Operations & Risk** | `At-Risk Students` | Count of active students falling below the 75% attendance threshold |
| **Operations & Risk** | `Active Classes` | Distinct count of classes with active student enrollments |
| **Retention** | `Student Renewal Rate` | Percentage of eligible students re-enrolling in subsequent courses (`is_renewed_next_course = 1`) |

---

## 8. How to run this project locally
1. Clone this repository to your local machine.
2. Execute the DDL and seed scripts inside /sql on a local PostgreSQL instance to recreate the source database.
3. Open EdTech_Admissions_Retention_Dashboard.pbix in Power BI Desktop.
4. Update the PostgreSQL data source credentials via Transform data -> Data source settings and click Refresh.

---

## 9. Repository Structure
```text
edtech_bi_project/
├── EdTech_Admissions_Retention_Dashboard.pbix   # Main Power BI Desktop report file (3 pages)
├── EdTech_Dashboard_Report.pdf                  # Exported static PDF report for quick review
├── README.md                                    # Project documentation and technical overview
├── .gitignore                                   # Excludes temporary/backup files
├── screenshots/                                 # High-resolution PNG captures of all report pages
│   ├── 01_Executive_Overview.png
│   ├── 02_Admissions_Funnel.png
│   └── 03_Class_Operations_Retention.png
├── sql/                                         # PostgreSQL schema DDL, seed data & validation queries
│   ├── 01_create_tables.sql
│   ├── 02_seed_data.sql
│   └── 03_validation_queries.sql
└── tmdl/                                        # TMDL scripts for Star Schema relationships & DAX measures
    ├── 01_relationships.tmdl
    └── 02_measures.tmdl
```