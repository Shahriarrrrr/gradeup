"""Seed GradeUp with a realistic, moderate data set.

    python manage.py seed --flush     # wipe everything, then re-seed

Student IDs follow the university convention DDD-YY-T-NNN, e.g. 011213045:
department 011 (CSE), intake year 21 (2021), trimester 3 (Fall), serial 045.

Demo credentials are printed at the end of the run and documented in
CREDENTIALS.md at the repository root.
"""
import random
from datetime import timedelta

from django.contrib.auth.models import User
from django.core.management.base import BaseCommand
from django.db import transaction
from django.utils import timezone

from api.models import (
    Achievement,
    Activity,
    Assignment,
    ChatMessage,
    ClassSchedule,
    Course,
    Department,
    Enrollment,
    MoodEntry,
    Notification,
    Resource,
    ResourceState,
    SemesterRecord,
    StudentProfile,
    Teacher,
)

STUDENT_PASSWORD = "Student@123"
TEACHER_PASSWORD = "Teacher@123"
ADMIN_PASSWORD = "Admin@123"

TRIMESTER_NAMES = {1: "Spring", 2: "Summer", 3: "Fall"}

DEPARTMENTS = [
    ("011", "Computer Science & Engineering", "CSE"),
    ("012", "Electrical & Electronic Engineering", "EEE"),
    ("013", "Civil Engineering", "CE"),
    ("021", "Business Administration", "BBA"),
    ("031", "Economics", "ECO"),
]

# (username, name, employee_id, dept, designation)
TEACHERS = [
    ("t.nasima", "Dr. Nasima Akter", "FAC-1042", "011", "Professor"),
    ("t.rakib", "Md. Rakibul Hasan", "FAC-1088", "011", "Assistant Professor"),
    ("t.tanvir", "Dr. Tanvir Ahmed", "FAC-1103", "011", "Associate Professor"),
    ("t.shahidul", "Dr. Shahidul Islam", "FAC-2011", "012", "Professor"),
    ("t.farhana", "Farhana Yasmin", "FAC-3007", "013", "Lecturer"),
    ("t.mahbub", "Dr. Mahbub Rahman", "FAC-4015", "021", "Professor"),
    ("t.sabrina", "Sabrina Chowdhury", "FAC-5002", "031", "Assistant Professor"),
]

# (code, name, credits, dept, teacher username)
COURSES = [
    # CSE
    ("CSE 1115", "Object Oriented Programming", 3, "011", "t.rakib"),
    ("CSE 2213", "Discrete Mathematics", 3, "011", "t.tanvir"),
    ("CSE 2215", "Data Structures and Algorithms I", 3, "011", "t.nasima"),
    ("CSE 3313", "Database Management Systems", 3, "011", "t.nasima"),
    ("CSE 3421", "Software Engineering", 3, "011", "t.rakib"),
    ("CSE 4633", "Machine Learning", 3, "011", "t.tanvir"),
    # EEE
    ("EEE 1101", "Electrical Circuits I", 3, "012", "t.shahidul"),
    ("EEE 2101", "Electronics I", 3, "012", "t.shahidul"),
    ("EEE 3201", "Power System Analysis", 3, "012", "t.shahidul"),
    # CE
    ("CE 1101", "Engineering Mechanics", 3, "013", "t.farhana"),
    ("CE 2101", "Structural Analysis", 3, "013", "t.farhana"),
    ("CE 3101", "Geotechnical Engineering", 3, "013", "t.farhana"),
    # BBA
    ("BBA 1101", "Principles of Management", 3, "021", "t.mahbub"),
    ("BBA 2101", "Financial Accounting", 3, "021", "t.mahbub"),
    ("BBA 3201", "Corporate Finance", 3, "021", "t.mahbub"),
    # ECO
    ("ECO 1101", "Microeconomics", 3, "031", "t.sabrina"),
    ("ECO 2101", "Macroeconomics", 3, "031", "t.sabrina"),
    ("ECO 3101", "Econometrics", 3, "031", "t.sabrina"),
]

# (student_id, name, dept, semester, current course codes, past trimesters, rank, size)
STUDENTS = [
    (
        "011213045", "Tanvir Hasan", "011", 8,
        ["CSE 3313", "CSE 3421", "CSE 4633", "CSE 2215"], 7, 12, 150,
    ),
    (
        "011221012", "Nusrat Jahan", "011", 6,
        ["CSE 2215", "CSE 2213", "CSE 3313"], 5, 5, 150,
    ),
    (
        "011232076", "Zarif Chowdhury", "011", 4,
        ["CSE 1115", "CSE 2213"], 3, 61, 150,
    ),
    (
        "012213008", "Sabbir Ahmed", "012", 8,
        ["EEE 2101", "EEE 3201", "EEE 1101"], 7, 9, 90,
    ),
    (
        "013221033", "Mehedi Hasan", "013", 6,
        ["CE 2101", "CE 3101"], 5, 22, 70,
    ),
    (
        "021203112", "Farhana Akter", "021", 10,
        ["BBA 3201", "BBA 2101"], 9, 3, 200,
    ),
    (
        "021231027", "Rafiul Islam", "021", 4,
        ["BBA 1101", "BBA 2101"], 3, 88, 200,
    ),
    (
        "031222019", "Ayesha Siddika", "031", 5,
        ["ECO 2101", "ECO 3101", "ECO 1101"], 4, 7, 60,
    ),
]

# (course code, [(day_of_week, time, room)])
SCHEDULE = {
    "CSE 1115": [(1, "9:00 AM", "Room 512"), (3, "9:00 AM", "Lab 3")],
    "CSE 2213": [(2, "11:00 AM", "Room 421")],
    "CSE 2215": [(1, "11:00 AM", "Room 305"), (4, "11:00 AM", "Lab 1")],
    "CSE 3313": [(2, "2:00 PM", "Lab 2"), (5, "2:00 PM", "Room 318")],
    "CSE 3421": [(3, "2:00 PM", "Room 118")],
    "CSE 4633": [(4, "10:00 AM", "Room 405")],
    "EEE 1101": [(1, "10:00 AM", "Room 201")],
    "EEE 2101": [(2, "9:00 AM", "Lab 5")],
    "EEE 3201": [(4, "1:00 PM", "Room 233")],
    "CE 1101": [(1, "1:00 PM", "Room 610")],
    "CE 2101": [(3, "11:00 AM", "Room 611")],
    "CE 3101": [(5, "9:00 AM", "Lab 7")],
    "BBA 1101": [(2, "10:00 AM", "Room 702")],
    "BBA 2101": [(3, "10:00 AM", "Room 705")],
    "BBA 3201": [(4, "2:00 PM", "Room 710")],
    "ECO 1101": [(1, "2:00 PM", "Room 801")],
    "ECO 2101": [(3, "3:00 PM", "Room 803")],
    "ECO 3101": [(5, "11:00 AM", "Room 806")],
}

RESOURCES = [
    ("Data Structures & Algorithms Guide", "Arrays, linked lists, trees and the sorting algorithms you will be asked about.", "Study Guide", "Computer Science", "011"),
    ("Database Design Principles", "Normalization, ER diagrams and SQL optimization techniques.", "Tutorial", "Computer Science", "011"),
    ("Software Engineering Best Practices", "Industry-standard practices across the development lifecycle.", "Article", "Computer Science", "011"),
    ("Machine Learning Fundamentals", "Supervised and unsupervised learning, explained from scratch.", "Video", "Computer Science", "011"),
    ("Java OOP Cheat Sheet", "Inheritance, polymorphism and interfaces on one page.", "Study Guide", "Computer Science", "011"),
    ("Discrete Math Problem Sets", "Practice problems on logic, sets, relations and graph theory.", "Practice", "Mathematics", "011"),
    ("Calculus Problem Sets", "Differential and integral calculus drills with worked solutions.", "Practice", "Mathematics", None),
    ("Circuit Analysis Workbook", "Nodal and mesh analysis, worked example by worked example.", "Practice", "Electrical", "012"),
    ("Semiconductor Physics Notes", "Diodes and transistors for the Electronics I midterm.", "Study Guide", "Electrical", "012"),
    ("Physics Lab Report Template", "The report structure your lab instructor expects.", "Template", "Physics", None),
    ("Structural Analysis Formula Sheet", "Beams, trusses and moment distribution formulas.", "Study Guide", "Civil", "013"),
    ("Soil Mechanics Primer", "Classification, compaction and bearing capacity basics.", "Article", "Civil", "013"),
    ("Financial Accounting Basics", "Journals, ledgers and the balance sheet, step by step.", "Tutorial", "Business", "021"),
    ("Corporate Finance Case Pack", "Valuation and capital-structure cases with solutions.", "Practice", "Business", "021"),
    ("Microeconomics Graph Bank", "Every supply-and-demand graph you will need to draw.", "Study Guide", "Economics", "031"),
    ("Econometrics with R", "Regression, hypothesis testing and diagnostics in R.", "Video", "Economics", "031"),
]

GRADE_LADDER = ["A", "A-", "B+", "B", "B-", "C+", "C"]

MOOD_SCRIPT = [
    (6, "excellent", "Aced the quiz!"),
    (5, "good", "Productive study session"),
    (4, "okay", "Feeling a bit tired"),
    (3, "good", "Got help from the professor"),
    (2, "excellent", "Great group study"),
    (1, "good", "Making steady progress"),
    (0, "good", "Ready for the day"),
]


def trimester_of(dt) -> int:
    """Jan–Apr = Spring (1), May–Aug = Summer (2), Sep–Dec = Fall (3)."""
    if dt.month <= 4:
        return 1
    if dt.month <= 8:
        return 2
    return 3


def trimester_label(year: int, tri: int) -> str:
    return f"{TRIMESTER_NAMES[tri]} {year}"


def previous_trimester(year: int, tri: int):
    return (year - 1, 3) if tri == 1 else (year, tri - 1)


def recent_trimesters(count: int, now) -> list[str]:
    """The `count` trimesters before the current one, oldest first."""
    year, tri = now.year, trimester_of(now)
    labels = []
    for _ in range(count):
        year, tri = previous_trimester(year, tri)
        labels.append(trimester_label(year, tri))
    return list(reversed(labels))


class Command(BaseCommand):
    help = "Seed the database with departments, faculty, courses and students."

    def add_arguments(self, parser):
        parser.add_argument(
            "--flush",
            action="store_true",
            help="Delete ALL existing data (including user accounts) before seeding.",
        )

    @transaction.atomic
    def handle(self, *args, **options):
        if options["flush"]:
            self.stdout.write("Flushing every table (including users)...")
            for model in (
                ResourceState, Notification, Activity, SemesterRecord, Achievement,
                ChatMessage, MoodEntry, Assignment, Enrollment, ClassSchedule,
                Resource, Course, StudentProfile, Teacher, Department,
            ):
                model.objects.all().delete()
            User.objects.all().delete()

        if Department.objects.exists():
            self.stdout.write(
                self.style.WARNING("Data already present; nothing to do. Use --flush to reset.")
            )
            return

        rng = random.Random(20260713)  # deterministic: same seed -> same demo data
        now = timezone.now()
        current_tri = trimester_label(now.year, trimester_of(now))

        # --- Departments ----------------------------------------------------
        departments = {
            code: Department.objects.create(code=code, name=name, short_name=short)
            for code, name, short in DEPARTMENTS
        }

        # --- Admin ----------------------------------------------------------
        User.objects.create_superuser(
            username="admin",
            email="admin@uiu.ac.bd",
            password=ADMIN_PASSWORD,
            first_name="System",
            last_name="Administrator",
        )

        # --- Teachers -------------------------------------------------------
        teachers = {}
        for username, name, employee_id, dept_code, designation in TEACHERS:
            # Not is_staff: faculty work in the app's faculty view, and granting
            # them a Django admin login they have no permissions for would only
            # show them an empty panel. Managing records is the admin's job.
            user = User.objects.create_user(
                username=username,
                email=f"{username.split('.')[1]}@uiu.ac.bd",
                password=TEACHER_PASSWORD,
                first_name=name.split()[-1],
            )
            teachers[username] = Teacher.objects.create(
                user=user,
                name=name,
                employee_id=employee_id,
                department=departments[dept_code],
                designation=designation,
                email=user.email,
            )

        # --- Course catalogue ------------------------------------------------
        courses = {}
        for code, name, credits, dept_code, teacher_username in COURSES:
            courses[code] = Course.objects.create(
                code=code,
                name=name,
                credits=credits,
                department=departments[dept_code],
                teacher=teachers[teacher_username],
            )

        # --- Weekly class schedule -------------------------------------------
        for code, slots in SCHEDULE.items():
            for day, time_label, room in slots:
                ClassSchedule.objects.create(
                    course=courses[code], day_of_week=day, time=time_label, location=room
                )

        # --- Shared resource library ------------------------------------------
        resources = [
            Resource.objects.create(
                title=title,
                description=description,
                type=rtype,
                subject=subject,
                url="#",
                department=departments[dept_code] if dept_code else None,
            )
            for title, description, rtype, subject, dept_code in RESOURCES
        ]

        # --- Students ---------------------------------------------------------
        for (
            student_id, name, dept_code, semester, course_codes, past_count, rank, size
        ) in STUDENTS:
            intake_year = 2000 + int(student_id[3:5])
            intake_tri = int(student_id[5])

            user = User.objects.create_user(
                username=student_id,  # students log in with their student ID
                email=f"{name.split()[0].lower()}{student_id[-3:]}@student.uiu.ac.bd",
                password=STUDENT_PASSWORD,
                first_name=name.split()[0],
                last_name=name.split()[-1],
            )

            student = StudentProfile.objects.create(
                user=user,
                name=name,
                email=user.email,
                student_id=student_id,
                department=departments[dept_code],
                intake_year=intake_year,
                intake_trimester=intake_tri,
                semester=semester,
                join_date=now - timedelta(days=(2026 - intake_year) * 365),
                target_gpa=4.0,
                total_credits=140,
                total_study_hours=rng.randint(120, 480),
                study_streak=rng.randint(2, 14),
                longest_streak=rng.randint(15, 30),
                class_rank=rank,
                class_size=size,
            )

            # Past trimesters -> the GPA trend chart.
            labels = recent_trimesters(past_count, now)
            gpa = rng.uniform(2.9, 3.4)
            total_points = total_credits = 0
            for order, label in enumerate(labels, start=1):
                gpa = min(4.0, max(2.4, gpa + rng.uniform(-0.12, 0.22)))
                credits = rng.choice([9, 12, 12, 15])
                SemesterRecord.objects.create(
                    student=student,
                    name=label,
                    gpa=round(gpa, 2),
                    credits=credits,
                    courses_count=credits // 3,
                    order=order,
                )
                total_points += round(gpa, 2) * credits
                total_credits += credits

            student.current_gpa = round(total_points / total_credits, 2) if total_credits else 0.0
            student.completed_credits = total_credits
            student.save(update_fields=["current_gpa", "completed_credits"])

            # Current enrolments. Grades are only in for some of them — the rest
            # are still being taught, which is what the teacher screen is for.
            for index, code in enumerate(course_codes):
                graded = index < len(course_codes) - 1
                Enrollment.objects.create(
                    student=student,
                    course=courses[code],
                    trimester=current_tri,
                    grade=rng.choice(GRADE_LADDER[:4]) if graded else "",
                    is_current=True,
                )

            # Assignments across their current courses.
            titles = [
                ("Project proposal", "high", 3, "In Progress"),
                ("Lab report 2", "medium", 7, "Not Started"),
                ("Midterm revision sheet", "low", 12, "Not Started"),
                ("Assignment 1", "medium", -4, "Completed"),
            ]
            for i, (title, priority, days, status_label) in enumerate(titles):
                code = course_codes[i % len(course_codes)]
                Assignment.objects.create(
                    student=student,
                    course=courses[code],
                    title=f"{title} — {courses[code].name}",
                    due_date=now + timedelta(days=days),
                    status=status_label,
                    description="",
                    priority=priority,
                )

            # Mood history for the last week.
            for days_ago, mood, note in MOOD_SCRIPT:
                MoodEntry.objects.create(
                    student=student,
                    timestamp=now - timedelta(days=days_ago, hours=rng.randint(0, 6)),
                    mood=mood,
                    notes=note,
                )

            # Achievements, earned against their real numbers.
            if student.current_gpa >= 3.5:
                Achievement.objects.create(
                    student=student,
                    title="Dean's List",
                    description="Held a CGPA above 3.50",
                    category="gpa",
                    points=50,
                    unlocked_date=now - timedelta(days=rng.randint(10, 60)),
                )
            Achievement.objects.create(
                student=student,
                title=f"{student.longest_streak}-Day Streak",
                description=f"Studied {student.longest_streak} days in a row",
                category="streak",
                points=20,
                unlocked_date=now - timedelta(days=rng.randint(1, 20)),
            )
            Achievement.objects.create(
                student=student,
                title="Early Bird",
                description="Submitted an assignment ahead of the deadline",
                category="assignment",
                points=15,
                unlocked_date=now - timedelta(days=rng.randint(2, 30)),
            )

            # Recent activity.
            first_course = courses[course_codes[0]]
            Activity.objects.create(
                student=student, action="Submitted assignment",
                course=first_course.code, timestamp=now - timedelta(hours=rng.randint(1, 10)),
            )
            Activity.objects.create(
                student=student, action="Attended lecture",
                course=courses[course_codes[-1]].code, timestamp=now - timedelta(days=1),
            )
            Activity.objects.create(
                student=student, action="Completed quiz",
                course=first_course.code, timestamp=now - timedelta(days=2),
            )

            # Notifications (a couple unread, so the bell badge has something to show).
            Notification.objects.create(
                student=student,
                title=f"{first_course.code} assignment due soon",
                body=f"Your project proposal for {first_course.name} is due in 3 days.",
                category="assignment",
                created_at=now - timedelta(hours=3),
            )
            Notification.objects.create(
                student=student,
                title="New resource added",
                body="A new study guide was added to your department's library.",
                category="system",
                created_at=now - timedelta(days=1),
            )
            Notification.objects.create(
                student=student,
                title="Welcome to GradeUp",
                body="Track your grades, deadlines and mood in one place.",
                category="system",
                is_read=True,
                created_at=student.join_date,
            )

            # Chat welcome message.
            ChatMessage.objects.create(
                student=student,
                text=f"Hi {student.name.split()[0]}! I'm your AI academic assistant. "
                "Ask me about your GPA, deadlines or study tips.",
                is_user=False,
                timestamp=now - timedelta(minutes=5),
            )

            # A bookmark and a download each, so the library tabs aren't empty.
            own = [r for r in resources if r.department_id == student.department_id]
            picks = own[:2] if len(own) >= 2 else resources[:2]
            ResourceState.objects.create(
                student=student, resource=picks[0],
                is_bookmarked=True, last_opened_at=now - timedelta(days=2),
            )
            ResourceState.objects.create(
                student=student, resource=picks[1],
                is_downloaded=True, last_opened_at=now - timedelta(hours=6),
            )

        self.stdout.write(self.style.SUCCESS("Seed complete."))
        self.stdout.write(
            f"  {Department.objects.count()} departments · "
            f"{Teacher.objects.count()} teachers · "
            f"{Course.objects.count()} courses · "
            f"{StudentProfile.objects.count()} students · "
            f"{Enrollment.objects.count()} enrolments · "
            f"{Assignment.objects.count()} assignments · "
            f"{Resource.objects.count()} resources"
        )
        self.stdout.write("")
        self.stdout.write("  Login with:")
        self.stdout.write(f"    admin      admin / {ADMIN_PASSWORD}")
        self.stdout.write(f"    teacher    t.nasima / {TEACHER_PASSWORD}")
        self.stdout.write(f"    student    011213045 / {STUDENT_PASSWORD}")
        self.stdout.write("  Full list: CREDENTIALS.md")
