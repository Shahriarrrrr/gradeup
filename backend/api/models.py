"""Data model for GradeUp.

Everything a student sees is scoped to their own row: profiles, enrolments,
assignments, moods, chat, notifications. Courses and resources are shared
catalogues; the per-student bits (a grade, a bookmark) live in join tables.

Student IDs follow the university convention: DDD YY T NNN
  011 21 3 045
  │   │  │ └── serial within the intake
  │   │  └──── trimester (1=Spring, 2=Summer, 3=Fall)
  │   └─────── intake year (21 = 2021)
  └─────────── department code (see Department.code)
"""
from django.contrib.auth.models import User
from django.db import models
from django.utils import timezone


class Department(models.Model):
    code = models.CharField(max_length=3, unique=True)  # "011"
    name = models.CharField(max_length=200)  # "Computer Science & Engineering"
    short_name = models.CharField(max_length=20)  # "CSE"

    class Meta:
        ordering = ["code"]

    def __str__(self) -> str:
        return f"{self.code} — {self.short_name}"


class Teacher(models.Model):
    user = models.OneToOneField(
        User, on_delete=models.CASCADE, related_name="teacher", null=True, blank=True
    )
    name = models.CharField(max_length=200)
    employee_id = models.CharField(max_length=50, unique=True)
    department = models.ForeignKey(
        Department, on_delete=models.CASCADE, related_name="teachers"
    )
    designation = models.CharField(max_length=100, default="Lecturer")
    email = models.EmailField(blank=True, default="")

    class Meta:
        ordering = ["name"]

    def __str__(self) -> str:
        return f"{self.name} ({self.department.short_name})"


class StudentProfile(models.Model):
    """One row per student, owned by a Django user."""

    TRIMESTERS = [(1, "Spring"), (2, "Summer"), (3, "Fall")]

    user = models.OneToOneField(
        User, on_delete=models.CASCADE, related_name="student", null=True, blank=True
    )
    name = models.CharField(max_length=200, default="")
    email = models.EmailField(default="")
    student_id = models.CharField(max_length=20, unique=True)  # "011213045"
    university = models.CharField(max_length=200, default="United International University")
    department = models.ForeignKey(
        Department, on_delete=models.PROTECT, related_name="students", null=True
    )
    # Parsed out of student_id, kept explicit so queries stay readable.
    intake_year = models.IntegerField(default=2021)  # 2021
    intake_trimester = models.IntegerField(choices=TRIMESTERS, default=3)
    semester = models.IntegerField(default=1)  # trimesters completed + 1
    profile_image = models.CharField(max_length=500, blank=True, default="")
    join_date = models.DateTimeField(default=timezone.now)

    current_gpa = models.FloatField(default=0.0)
    target_gpa = models.FloatField(default=4.0)
    completed_credits = models.IntegerField(default=0)
    total_credits = models.IntegerField(default=140)
    total_study_hours = models.IntegerField(default=0)
    study_streak = models.IntegerField(default=0)
    longest_streak = models.IntegerField(default=0)

    class_rank = models.IntegerField(default=0)
    class_size = models.IntegerField(default=0)

    push_notifications = models.BooleanField(default=True)
    email_notifications = models.BooleanField(default=False)
    grade_updates = models.BooleanField(default=True)
    language = models.CharField(max_length=5, default="en")

    class Meta:
        ordering = ["student_id"]

    @property
    def progress_percentage(self) -> float:
        if not self.total_credits:
            return 0.0
        return (self.completed_credits / self.total_credits) * 100

    @property
    def intake_label(self) -> str:
        """"Fall 2021" — the trimester the student was admitted in."""
        return f"{dict(self.TRIMESTERS)[self.intake_trimester]} {self.intake_year}"

    def __str__(self) -> str:
        return f"{self.student_id} — {self.name}"


class Course(models.Model):
    """Catalogue entry. A student's grade lives on Enrollment, not here."""

    code = models.CharField(max_length=20, unique=True)  # "CSE 2213"
    name = models.CharField(max_length=200)
    credits = models.IntegerField(default=3)
    department = models.ForeignKey(
        Department, on_delete=models.CASCADE, related_name="courses"
    )
    teacher = models.ForeignKey(
        Teacher, on_delete=models.SET_NULL, related_name="courses", null=True, blank=True
    )

    class Meta:
        ordering = ["code"]

    def __str__(self) -> str:
        return f"{self.code} - {self.name}"


class Enrollment(models.Model):
    """A student taking a course in a given trimester, with their grade."""

    student = models.ForeignKey(
        StudentProfile, on_delete=models.CASCADE, related_name="enrollments"
    )
    course = models.ForeignKey(
        Course, on_delete=models.CASCADE, related_name="enrollments"
    )
    trimester = models.CharField(max_length=50, default="")  # "Fall 2024"
    grade = models.CharField(max_length=5, blank=True, default="")
    is_current = models.BooleanField(default=True)

    class Meta:
        ordering = ["course__code"]
        unique_together = [("student", "course", "trimester")]

    GRADE_POINTS = {
        "A": 4.0, "A-": 3.67, "B+": 3.33, "B": 3.0, "B-": 2.67,
        "C+": 2.33, "C": 2.0, "C-": 1.67, "D+": 1.33, "D": 1.0, "F": 0.0,
    }

    @property
    def grade_points(self) -> float:
        return self.GRADE_POINTS.get(self.grade, 0.0)

    def __str__(self) -> str:
        return f"{self.student.student_id} · {self.course.code} · {self.grade or '—'}"


class Assignment(models.Model):
    PRIORITY_CHOICES = [("high", "High"), ("medium", "Medium"), ("low", "Low")]

    student = models.ForeignKey(
        StudentProfile, on_delete=models.CASCADE, related_name="assignments"
    )
    course = models.ForeignKey(
        Course, on_delete=models.CASCADE, related_name="assignments"
    )
    title = models.CharField(max_length=300)
    due_date = models.DateTimeField()
    status = models.CharField(max_length=50, default="Not Started")
    description = models.TextField(blank=True, default="")
    priority = models.CharField(max_length=20, choices=PRIORITY_CHOICES, default="medium")
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["due_date"]

    def __str__(self) -> str:
        return f"{self.title} ({self.student.student_id})"


class MoodEntry(models.Model):
    student = models.ForeignKey(
        StudentProfile, on_delete=models.CASCADE, related_name="moods"
    )
    timestamp = models.DateTimeField(default=timezone.now)
    mood = models.CharField(max_length=50)
    notes = models.TextField(blank=True, null=True)
    tags = models.JSONField(default=list, blank=True)

    class Meta:
        ordering = ["timestamp"]
        verbose_name_plural = "Mood entries"

    def __str__(self) -> str:
        return f"{self.mood} @ {self.timestamp:%Y-%m-%d}"


class Resource(models.Model):
    """Shared library. Bookmark/download/opened state is per student."""

    title = models.CharField(max_length=300)
    description = models.TextField(blank=True, default="")
    type = models.CharField(max_length=50)
    subject = models.CharField(max_length=100)
    url = models.CharField(max_length=500, default="#")
    department = models.ForeignKey(
        Department, on_delete=models.SET_NULL, related_name="resources", null=True, blank=True
    )

    class Meta:
        ordering = ["subject", "title"]

    def __str__(self) -> str:
        return self.title


class ResourceState(models.Model):
    """One student's relationship with one resource."""

    student = models.ForeignKey(
        StudentProfile, on_delete=models.CASCADE, related_name="resource_states"
    )
    resource = models.ForeignKey(
        Resource, on_delete=models.CASCADE, related_name="states"
    )
    is_bookmarked = models.BooleanField(default=False)
    is_downloaded = models.BooleanField(default=False)
    last_opened_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        unique_together = [("student", "resource")]

    def __str__(self) -> str:
        return f"{self.student.student_id} · {self.resource.title}"


class ChatMessage(models.Model):
    student = models.ForeignKey(
        StudentProfile, on_delete=models.CASCADE, related_name="chat_messages"
    )
    text = models.TextField()
    is_user = models.BooleanField(default=True)
    timestamp = models.DateTimeField(default=timezone.now)

    class Meta:
        ordering = ["timestamp"]

    def __str__(self) -> str:
        prefix = "You" if self.is_user else "AI"
        return f"{prefix}: {self.text[:40]}"


class Achievement(models.Model):
    student = models.ForeignKey(
        StudentProfile, on_delete=models.CASCADE, related_name="achievements"
    )
    title = models.CharField(max_length=200)
    description = models.TextField(blank=True, default="")
    icon_path = models.CharField(max_length=300, blank=True, default="")
    unlocked_date = models.DateTimeField(default=timezone.now)
    category = models.CharField(max_length=50, default="gpa")
    points = models.IntegerField(default=10)

    class Meta:
        ordering = ["-unlocked_date"]

    def __str__(self) -> str:
        return self.title


class ClassSchedule(models.Model):
    """A recurring weekly slot for a course. Students see slots for the courses
    they are currently enrolled in."""

    DAY_CHOICES = [
        (1, "Mon"), (2, "Tue"), (3, "Wed"), (4, "Thu"),
        (5, "Fri"), (6, "Sat"), (7, "Sun"),
    ]

    course = models.ForeignKey(
        Course, on_delete=models.CASCADE, related_name="schedule_slots"
    )
    day_of_week = models.IntegerField(choices=DAY_CHOICES)  # matches DateTime.weekday
    time = models.CharField(max_length=50)  # "9:00 AM"
    location = models.CharField(max_length=200, blank=True, default="")

    class Meta:
        ordering = ["day_of_week", "time"]

    @property
    def day(self) -> str:
        return dict(self.DAY_CHOICES).get(self.day_of_week, "")

    def __str__(self) -> str:
        return f"{self.day} {self.time} - {self.course.code}"


class Activity(models.Model):
    student = models.ForeignKey(
        StudentProfile, on_delete=models.CASCADE, related_name="activities"
    )
    action = models.CharField(max_length=200)
    course = models.CharField(max_length=200, blank=True, default="")
    timestamp = models.DateTimeField(default=timezone.now)

    class Meta:
        ordering = ["-timestamp"]
        verbose_name_plural = "Activities"

    def __str__(self) -> str:
        return f"{self.action} - {self.course}"


class SemesterRecord(models.Model):
    """A completed trimester. Drives the GPA trend chart."""

    student = models.ForeignKey(
        StudentProfile, on_delete=models.CASCADE, related_name="semesters"
    )
    name = models.CharField(max_length=50)  # "Fall 2024"
    gpa = models.FloatField(default=0.0)
    credits = models.IntegerField(default=0)
    courses_count = models.IntegerField(default=0)
    order = models.IntegerField(default=0)  # chronological, oldest first

    class Meta:
        ordering = ["order"]

    def __str__(self) -> str:
        return f"{self.student.student_id} · {self.name}: {self.gpa}"


class Notification(models.Model):
    CATEGORY_CHOICES = [
        ("assignment", "Assignment"),
        ("grade", "Grade"),
        ("system", "System"),
    ]

    student = models.ForeignKey(
        StudentProfile, on_delete=models.CASCADE, related_name="notifications"
    )
    title = models.CharField(max_length=200)
    body = models.TextField(blank=True, default="")
    category = models.CharField(max_length=20, choices=CATEGORY_CHOICES, default="system")
    is_read = models.BooleanField(default=False)
    created_at = models.DateTimeField(default=timezone.now)

    class Meta:
        ordering = ["-created_at"]

    def __str__(self) -> str:
        return self.title
