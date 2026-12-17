import os
import random
from datetime import datetime, timedelta
import numpy as np
import pandas as pd

# Thiết lập seed cố định để số liệu đồng nhất mỗi lần chạy
np.random.seed(42)
random.seed(42)

OUTPUT_DIR = "edtech_data_output"
os.makedirs(OUTPUT_DIR, exist_ok=True)

# 1. DIM_CENTERS (Danh mục Trung tâm / Chi nhánh tại TP.HCM)
centers_data = [
    {"center_id": "CTR-Q1", "center_name": "Trung tâm Nguyễn Đình Chiểu (Q.1)", "district": "Quận 1", "region": "Khu vực Trung tâm", "target_monthly_revenue": 1800000000},
    {"center_id": "CTR-GV", "center_name": "Trung tâm Quang Trung (Gò Vấp)", "district": "Gò Vấp", "region": "Khu vực Bắc", "target_monthly_revenue": 1500000000},
    {"center_id": "CTR-Q7", "center_name": "Trung tâm Nguyễn Thị Thập (Q.7)", "district": "Quận 7", "region": "Khu vực Nam", "target_monthly_revenue": 1650000000},
    {"center_id": "CTR-TD", "center_name": "Trung tâm Võ Văn Ngân (Thủ Đức)", "district": "Thủ Đức", "region": "Khu vực Đông", "target_monthly_revenue": 1400000000},
    {"center_id": "CTR-TB", "center_name": "Trung tâm Cộng Hòa (Tân Bình)", "district": "Tân Bình", "region": "Khu vực Tây", "target_monthly_revenue": 1450000000},
]
df_centers = pd.DataFrame(centers_data)

# 2. DIM_COURSES (Danh mục Chương trình Đào tạo & Học phí niêm yết)
courses_data = [
    {"course_id": "CRS-JS", "course_name": "Jumpstart (Tiếng Anh Mầm non 3-6 tuổi)", "program_group": "Tiếng Anh Trẻ em", "duration_weeks": 12, "total_sessions": 24, "tuition_fee": 14500000},
    {"course_id": "CRS-SJ", "course_name": "Super Juniors (Tiếng Anh Tiểu học 6-11 tuổi)", "program_group": "Tiếng Anh Thiếu nhi", "duration_weeks": 14, "total_sessions": 28, "tuition_fee": 17200000},
    {"course_id": "CRS-ST", "course_name": "Smart Teens (Tiếng Anh Trung học 11-16 tuổi)", "program_group": "Tiếng Anh Thiếu niên", "duration_weeks": 14, "total_sessions": 28, "tuition_fee": 18500000},
    {"course_id": "CRS-IE", "course_name": "IELTS Success (Luyện thi Quốc tế)", "program_group": "Luyện thi Chứng chỉ", "duration_weeks": 16, "total_sessions": 32, "tuition_fee": 22000000},
    {"course_id": "CRS-GC", "course_name": "Global Communication (Tiếng Anh Giao tiếp)", "program_group": "Tiếng Anh Người lớn", "duration_weeks": 10, "total_sessions": 20, "tuition_fee": 12800000},
]
df_courses = pd.DataFrame(courses_data)

# 3. DIM_CHANNELS (Kênh Marketing & Ngân sách chạy quảng cáo hàng tháng)
channels_data = [
    {"channel_id": "CHN-FB", "channel_name": "Facebook & Instagram Ads", "channel_type": "Paid Digital", "monthly_spend": 180000000},
    {"channel_id": "CHN-GG", "channel_name": "Google Search & YouTube Ads", "channel_type": "Paid Digital", "monthly_spend": 150000000},
    {"channel_id": "CHN-TT", "channel_name": "TikTok Lead Ads", "channel_type": "Paid Digital", "monthly_spend": 95000000},
    {"channel_id": "CHN-EV", "channel_name": "Sự kiện Ngoại khóa Trường học", "channel_type": "Offline Event", "monthly_spend": 120000000},
    {"channel_id": "CHN-RF", "channel_name": "Học viên cũ Giới thiệu (Referral)", "channel_type": "Organic / Referral", "monthly_spend": 25000000},
    {"channel_id": "CHN-WI", "channel_name": "Khách vãng lai (Walk-in)", "channel_type": "Organic / Direct", "monthly_spend": 10000000},
]
df_channels = pd.DataFrame(channels_data)

# 4. DIM_CLASSES (Danh sách Lớp học mở trong năm 2026)
classes_list = []
class_counter = 1
start_base = datetime(2026, 1, 5)
for center in centers_data:
    for course in courses_data:
        for batch in range(1, 5):  # 4 đợt khai giảng mỗi khóa tại mỗi trung tâm = 100 lớp
            open_date = start_base + timedelta(days=(batch - 1) * 75 + random.randint(0, 14))
            end_date = open_date + timedelta(weeks=course["duration_weeks"])
            max_cap = 16 if course["course_id"] != "CRS-IE" else 14
            classes_list.append({
                "class_id": f"CLS-{class_counter:04d}",
                "class_code": f"{center['center_id'].split('-')[1]}-{course['course_id'].split('-')[1]}-K{batch:02d}",
                "center_id": center["center_id"],
                "course_id": course["course_id"],
                "teacher_type": random.choice(["100% Giáo viên Nước ngoài", "Giáo viên Nước ngoài & Việt Nam"]),
                "schedule_slot": random.choice(["T2-T4 (18:00-19:30)", "T3-T5 (18:00-19:30)", "T7-CN (09:00-11:00)", "T7-CN (14:00-16:00)"]),
                "max_capacity": max_cap,
                "start_date": open_date.strftime("%Y-%m-%d"),
                "end_date": end_date.strftime("%Y-%m-%d"),
                "class_status": "Đang học" if end_date >= datetime(2026, 12, 1) else "Đã kết thúc"
            })
            class_counter += 1
df_classes = pd.DataFrame(classes_list)

# 5. FACT_LEADS (6.000 dữ liệu phễu tuyển sinh CRM từ 01/2026 đến 11/2026)
ho_list = ["Nguyễn", "Trần", "Lê", "Phạm", "Hoàng", "Huỳnh", "Phan", "Vũ", "Đặng", "Bùi", "Đỗ", "Hồ", "Ngô", "Dương"]
dem_list = ["Minh", "Hoàng", "Gia", "Bảo", "Ngọc", "Thanh", "Thảo", "Khánh", "Anh", "Phương", "Quốc", "Tuấn", "Xuân"]
ten_list = ["Anh", "Bình", "Châu", "Dũng", "Giang", "Hà", "Hải", "Hân", "Khang", "Khoa", "Khôi", "Lan", "Linh", "Long", "My", "Nam", "Nhi", "Phúc", "Quân", "Thư", "Trang", "Trinh", "Tú", "Vy"]

leads_list = []
enrollments_list = []
attendance_list = []

num_leads = 6000
lead_start_date = datetime(2026, 1, 1)

# Tỷ lệ chuyển đổi theo từng kênh (Referral & Walk-in chuyển đổi cao hơn Paid Ads)
channel_conv_weights = {
    "CHN-FB": (0.52, 0.34, 0.21),  # (Placement Test, Demo Class, Enrolled)
    "CHN-GG": (0.58, 0.40, 0.26),
    "CHN-TT": (0.45, 0.26, 0.15),
    "CHN-EV": (0.62, 0.44, 0.28),
    "CHN-RF": (0.78, 0.65, 0.52),
    "CHN-WI": (0.75, 0.60, 0.48),
}

enroll_counter = 1
att_counter = 1

for i in range(1, num_leads + 1):
    lead_id = f"LD-{i:05d}"
    full_name = f"{random.choice(ho_list)} {random.choice(dem_list)} {random.choice(ten_list)}"
    phone = f"09{random.randint(10000000, 99999999)}"
    center = random.choice(centers_data)
    course = random.choice(courses_data)
    channel = random.choices(
        channels_data,
        weights=[0.30, 0.24, 0.16, 0.14, 0.09, 0.07],
        k=1
    )[0]

    created_dt = lead_start_date + timedelta(days=random.randint(0, 330))
    p_test, p_demo, p_enroll = channel_conv_weights[channel["channel_id"]]

    r_stage = random.random()
    booked_test = 1 if r_stage <= p_test else 0
    attended_demo = 1 if (booked_test == 1 and random.random() <= (p_demo / p_test)) else 0
    is_enrolled = 1 if (attended_demo == 1 and random.random() <= (p_enroll / p_demo)) else 0

    if is_enrolled:
        current_stage = "Đã đóng học phí (Enrolled)"
    elif attended_demo:
        current_stage = "Đã học thử (Demo Attended)"
    elif booked_test:
        current_stage = "Đã thi xếp lớp (Placement Tested)"
    else:
        current_stage = "Tiếp nhận thông tin (New Lead)"

    leads_list.append({
        "lead_id": lead_id,
        "student_name": full_name,
        "phone_number": phone,
        "center_id": center["center_id"],
        "interested_course_id": course["course_id"],
        "channel_id": channel["channel_id"],
        "created_date": created_dt.strftime("%Y-%m-%d"),
        "booked_placement_test": booked_test,
        "attended_demo_class": attended_demo,
        "is_enrolled": is_enrolled,
        "lead_stage": current_stage,
        "counselor_id": f"EC-{center['center_id'].split('-')[1]}-{random.randint(1, 5):02d}"
    })

    # 6. FACT_ENROLLMENTS (Hóa đơn ghi danh & Học phí thực thu)
    if is_enrolled:
        matching_classes = [c for c in classes_list if c["center_id"] == center["center_id"] and c["course_id"] == course["course_id"]]
        chosen_class = random.choice(matching_classes)

        enroll_dt = created_dt + timedelta(days=random.randint(2, 18))
        discount_rate = random.choices([0.0, 0.05, 0.10, 0.15, 0.20], weights=[0.45, 0.20, 0.20, 0.10, 0.05], k=1)[0]
        gross_fee = course["tuition_fee"]
        net_paid = int(gross_fee * (1 - discount_rate))

        # Mô phỏng tỷ lệ tái tục khóa sau (Renewal)
        is_renewed = random.choices([1, 0], weights=[0.62, 0.38], k=1)[0]
        student_status = "Đang theo học" if is_renewed == 1 else random.choices(["Hoàn thành khóa", "Bảo lưu", "Nghỉ ngang"], weights=[0.55, 0.25, 0.20], k=1)[0]

        enrollment_id = f"ENR-{enroll_counter:05d}"
        enrollments_list.append({
            "enrollment_id": enrollment_id,
            "lead_id": lead_id,
            "student_id": f"STU-{enroll_counter:05d}",
            "student_name": full_name,
            "center_id": center["center_id"],
            "course_id": course["course_id"],
            "class_id": chosen_class["class_id"],
            "channel_id": channel["channel_id"],
            "enrollment_date": enroll_dt.strftime("%Y-%m-%d"),
            "gross_tuition_fee": gross_fee,
            "discount_rate": discount_rate,
            "net_tuition_paid": net_paid,
            "payment_method": random.choices(["Chuyển khoản ngân hàng", "Quẹt thẻ POS", "Trả góp 0%", "Tiền mặt"], weights=[0.50, 0.25, 0.18, 0.07], k=1)[0],
            "is_renewed_next_course": is_renewed,
            "student_status": student_status
        })

        # 7. FACT_ATTENDANCE (Dữ liệu điểm danh 12 buổi học mẫu gần nhất cho từng học viên)
        class_start_dt = datetime.strptime(chosen_class["start_date"], "%Y-%m-%d")
        attend_prob = 0.90 if is_renewed == 1 else 0.68  # Học viên nghỉ ngang thường có chuyên cần thấp
        for sess in range(1, 13):
            sess_dt = class_start_dt + timedelta(days=(sess - 1) * 3)
            status = random.choices(["Có mặt (Present)", "Vắng có phép (Excused)", "Vắng không phép (Absent)"], weights=[attend_prob, (1 - attend_prob) * 0.4, (1 - attend_prob) * 0.6], k=1)[0]
            attendance_list.append({
                "attendance_id": f"ATT-{att_counter:06d}",
                "enrollment_id": enrollment_id,
                "student_id": f"STU-{enroll_counter:05d}",
                "class_id": chosen_class["class_id"],
                "center_id": center["center_id"],
                "session_number": sess,
                "session_date": sess_dt.strftime("%Y-%m-%d"),
                "attendance_status": status
            })
            att_counter += 1

        enroll_counter += 1

# Cố tình chèn 15 dòng Lead trùng số điện thoại để thực hành bước Deduplication bằng SQL Window Function
df_leads = pd.DataFrame(leads_list)
duplicates = df_leads.sample(15, random_state=42).copy()
duplicates["lead_id"] = [f"LD-{num_leads + j:05d}" for j in range(1, 16)]
duplicates["created_date"] = (pd.to_datetime(duplicates["created_date"]) + timedelta(days=5)).dt.strftime("%Y-%m-%d")
df_leads = pd.concat([df_leads, duplicates], ignore_index=True)

df_enrollments = pd.DataFrame(enrollments_list)
df_attendance = pd.DataFrame(attendance_list)

# Xuất toàn bộ 7 bảng ra file CSV chuẩn UTF-8-SIG (mở trên Excel không lỗi tiếng Việt)
tables = {
    "dim_centers.csv": df_centers,
    "dim_courses.csv": df_courses,
    "dim_channels.csv": df_channels,
    "dim_classes.csv": df_classes,
    "fact_leads.csv": df_leads,
    "fact_enrollments.csv": df_enrollments,
    "fact_attendance.csv": df_attendance
}

for filename, df in tables.items():
    path = os.path.join(OUTPUT_DIR, filename)
    df.to_csv(path, index=False, encoding="utf-8-sig")
    print(f"Đã xuất {filename}: {len(df):,} dòng")