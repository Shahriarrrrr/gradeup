from django.contrib import admin

from .models import (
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


@admin.register(Department)
class DepartmentAdmin(admin.ModelAdmin):
    list_display = ("code", "short_name", "name")


@admin.register(Teacher)
class TeacherAdmin(admin.ModelAdmin):
    list_display = ("employee_id", "name", "department", "designation", "email")
    list_filter = ("department", "designation")
    search_fields = ("name", "employee_id")


@admin.register(StudentProfile)
class StudentProfileAdmin(admin.ModelAdmin):
    list_display = (
        "student_id",
        "name",
        "department",
        "semester",
        "current_gpa",
        "completed_credits",
    )
    list_filter = ("department", "intake_year", "intake_trimester")
    search_fields = ("student_id", "name", "email")


@admin.register(Course)
class CourseAdmin(admin.ModelAdmin):
    list_display = ("code", "name", "credits", "department", "teacher")
    list_filter = ("department", "teacher")
    search_fields = ("code", "name")


@admin.register(Enrollment)
class EnrollmentAdmin(admin.ModelAdmin):
    list_display = ("student", "course", "trimester", "grade", "is_current")
    list_filter = ("trimester", "is_current", "grade", "course__department")
    search_fields = ("student__student_id", "student__name", "course__code")


@admin.register(Assignment)
class AssignmentAdmin(admin.ModelAdmin):
    list_display = ("title", "student", "course", "due_date", "status", "priority")
    list_filter = ("status", "priority", "course")
    search_fields = ("title", "student__student_id")


@admin.register(MoodEntry)
class MoodEntryAdmin(admin.ModelAdmin):
    list_display = ("student", "mood", "timestamp", "notes")
    list_filter = ("mood",)


@admin.register(Resource)
class ResourceAdmin(admin.ModelAdmin):
    list_display = ("title", "type", "subject", "department")
    list_filter = ("type", "subject", "department")
    search_fields = ("title", "description")


@admin.register(ResourceState)
class ResourceStateAdmin(admin.ModelAdmin):
    list_display = ("student", "resource", "is_bookmarked", "is_downloaded", "last_opened_at")
    list_filter = ("is_bookmarked", "is_downloaded")


@admin.register(ChatMessage)
class ChatMessageAdmin(admin.ModelAdmin):
    list_display = ("__str__", "student", "is_user", "timestamp")
    list_filter = ("is_user",)


@admin.register(Achievement)
class AchievementAdmin(admin.ModelAdmin):
    list_display = ("title", "student", "category", "points", "unlocked_date")
    list_filter = ("category",)


@admin.register(ClassSchedule)
class ClassScheduleAdmin(admin.ModelAdmin):
    list_display = ("course", "day", "time", "location")
    list_filter = ("day_of_week", "course")


@admin.register(Activity)
class ActivityAdmin(admin.ModelAdmin):
    list_display = ("student", "action", "course", "timestamp")


@admin.register(SemesterRecord)
class SemesterRecordAdmin(admin.ModelAdmin):
    list_display = ("student", "name", "gpa", "credits", "courses_count", "order")
    list_filter = ("name",)


@admin.register(Notification)
class NotificationAdmin(admin.ModelAdmin):
    list_display = ("title", "student", "category", "is_read", "created_at")
    list_filter = ("category", "is_read")
