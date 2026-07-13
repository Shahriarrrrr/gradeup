from django.contrib.auth.models import User
from rest_framework import serializers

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
    SemesterRecord,
    StudentProfile,
    Teacher,
)


class DepartmentSerializer(serializers.ModelSerializer):
    shortName = serializers.CharField(source="short_name")

    class Meta:
        model = Department
        fields = ["id", "code", "name", "shortName"]


class StudentProfileSerializer(serializers.ModelSerializer):
    """camelCase keys, matching the Flutter model."""

    studentId = serializers.CharField(source="student_id", read_only=True)
    department = serializers.CharField(source="department.name", read_only=True)
    departmentCode = serializers.CharField(source="department.code", read_only=True)
    departmentShort = serializers.CharField(source="department.short_name", read_only=True)
    intake = serializers.CharField(source="intake_label", read_only=True)
    profileImage = serializers.CharField(source="profile_image", required=False, allow_blank=True)
    joinDate = serializers.DateTimeField(source="join_date", required=False)
    currentGPA = serializers.FloatField(source="current_gpa", required=False)
    targetGPA = serializers.FloatField(source="target_gpa", required=False)
    completedCredits = serializers.IntegerField(source="completed_credits", required=False)
    totalCredits = serializers.IntegerField(source="total_credits", required=False)
    totalStudyHours = serializers.IntegerField(source="total_study_hours", required=False)
    studyStreak = serializers.IntegerField(source="study_streak", required=False)
    longestStreak = serializers.IntegerField(source="longest_streak", required=False)
    classRank = serializers.IntegerField(source="class_rank", required=False)
    classSize = serializers.IntegerField(source="class_size", required=False)
    pushNotifications = serializers.BooleanField(source="push_notifications", required=False)
    emailNotifications = serializers.BooleanField(source="email_notifications", required=False)
    gradeUpdates = serializers.BooleanField(source="grade_updates", required=False)
    progressPercentage = serializers.FloatField(source="progress_percentage", read_only=True)

    class Meta:
        model = StudentProfile
        fields = [
            "id",
            "name",
            "email",
            "studentId",
            "university",
            "department",
            "departmentCode",
            "departmentShort",
            "intake",
            "semester",
            "profileImage",
            "joinDate",
            "currentGPA",
            "targetGPA",
            "completedCredits",
            "totalCredits",
            "totalStudyHours",
            "studyStreak",
            "longestStreak",
            "classRank",
            "classSize",
            "pushNotifications",
            "emailNotifications",
            "gradeUpdates",
            "language",
            "progressPercentage",
        ]


class TeacherSerializer(serializers.ModelSerializer):
    employeeId = serializers.CharField(source="employee_id", read_only=True)
    department = serializers.CharField(source="department.name", read_only=True)
    departmentShort = serializers.CharField(source="department.short_name", read_only=True)

    class Meta:
        model = Teacher
        fields = [
            "id",
            "name",
            "employeeId",
            "department",
            "departmentShort",
            "designation",
            "email",
        ]


class EnrollmentSerializer(serializers.ModelSerializer):
    """What the app calls a "course": the student's own enrolment, flattened.

    Reads and writes the course by its code, so the client never needs to know
    about catalogue primary keys.
    """

    code = serializers.SlugRelatedField(
        source="course", slug_field="code", queryset=Course.objects.all()
    )
    name = serializers.CharField(source="course.name", read_only=True)
    credits = serializers.IntegerField(source="course.credits", read_only=True)
    teacher = serializers.SerializerMethodField()
    semester = serializers.CharField(source="trimester", required=False, allow_blank=True)

    class Meta:
        model = Enrollment
        fields = ["id", "name", "code", "grade", "credits", "semester", "teacher"]

    def get_teacher(self, obj) -> str:
        return obj.course.teacher.name if obj.course.teacher else ""


class CourseCatalogSerializer(serializers.ModelSerializer):
    """The catalogue itself — used by teachers and the course picker."""

    department = serializers.CharField(source="department.short_name", read_only=True)
    teacher = serializers.SerializerMethodField()
    studentCount = serializers.SerializerMethodField()

    class Meta:
        model = Course
        fields = ["id", "code", "name", "credits", "department", "teacher", "studentCount"]

    def get_teacher(self, obj) -> str:
        return obj.teacher.name if obj.teacher else ""

    def get_studentCount(self, obj) -> int:
        return obj.enrollments.filter(is_current=True).count()


class AssignmentSerializer(serializers.ModelSerializer):
    dueDate = serializers.DateTimeField(source="due_date")
    course = serializers.SlugRelatedField(
        slug_field="code", queryset=Course.objects.all()
    )

    class Meta:
        model = Assignment
        fields = ["id", "title", "course", "dueDate", "status", "description", "priority"]


class MoodEntrySerializer(serializers.ModelSerializer):
    class Meta:
        model = MoodEntry
        fields = ["id", "timestamp", "mood", "notes", "tags"]
        extra_kwargs = {"timestamp": {"required": False}}


class ResourceSerializer(serializers.ModelSerializer):
    """Merges the shared resource with the requesting student's own state."""

    isBookmarked = serializers.SerializerMethodField()
    isDownloaded = serializers.SerializerMethodField()
    lastOpenedAt = serializers.SerializerMethodField()

    class Meta:
        model = Resource
        fields = [
            "id",
            "title",
            "description",
            "type",
            "subject",
            "url",
            "isBookmarked",
            "isDownloaded",
            "lastOpenedAt",
        ]

    def _state(self, obj):
        student = self.context.get("student")
        if student is None:
            return None
        # The viewset prefetches states for this student, so this is in-memory.
        for state in obj.states.all():
            if state.student_id == student.id:
                return state
        return None

    def get_isBookmarked(self, obj) -> bool:
        state = self._state(obj)
        return bool(state and state.is_bookmarked)

    def get_isDownloaded(self, obj) -> bool:
        state = self._state(obj)
        return bool(state and state.is_downloaded)

    def get_lastOpenedAt(self, obj):
        state = self._state(obj)
        return state.last_opened_at if state else None


class ChatMessageSerializer(serializers.ModelSerializer):
    isUser = serializers.BooleanField(source="is_user", required=False)

    class Meta:
        model = ChatMessage
        fields = ["id", "text", "isUser", "timestamp"]
        extra_kwargs = {"timestamp": {"required": False}}


class AchievementSerializer(serializers.ModelSerializer):
    iconPath = serializers.CharField(source="icon_path", required=False, allow_blank=True)
    unlockedDate = serializers.DateTimeField(source="unlocked_date", required=False)

    class Meta:
        model = Achievement
        fields = ["id", "title", "description", "iconPath", "unlockedDate", "category", "points"]


class ClassScheduleSerializer(serializers.ModelSerializer):
    dayOfWeek = serializers.IntegerField(source="day_of_week")
    day = serializers.CharField(read_only=True)
    course = serializers.CharField(source="course.name", read_only=True)
    courseCode = serializers.CharField(source="course.code", read_only=True)

    class Meta:
        model = ClassSchedule
        fields = ["id", "dayOfWeek", "day", "course", "courseCode", "time", "location"]


class ActivitySerializer(serializers.ModelSerializer):
    class Meta:
        model = Activity
        fields = ["id", "action", "course", "timestamp"]
        extra_kwargs = {"timestamp": {"required": False}}


class SemesterRecordSerializer(serializers.ModelSerializer):
    coursesCount = serializers.IntegerField(source="courses_count", required=False)

    class Meta:
        model = SemesterRecord
        fields = ["id", "name", "gpa", "credits", "coursesCount", "order"]


class NotificationSerializer(serializers.ModelSerializer):
    isRead = serializers.BooleanField(source="is_read", required=False)
    createdAt = serializers.DateTimeField(source="created_at", required=False)

    class Meta:
        model = Notification
        fields = ["id", "title", "body", "category", "isRead", "createdAt"]


# --- Auth ------------------------------------------------------------------


class LoginSerializer(serializers.Serializer):
    """Students log in with their student ID; staff with their username."""

    username = serializers.CharField()
    password = serializers.CharField(style={"input_type": "password"}, write_only=True)


class MeSerializer(serializers.Serializer):
    """Who am I, and which home screen should the app show?"""

    id = serializers.IntegerField()
    username = serializers.CharField()
    role = serializers.CharField()  # 'student' | 'teacher' | 'admin'
    name = serializers.CharField()
    email = serializers.CharField(allow_blank=True)

    @staticmethod
    def for_user(user: User) -> dict:
        if user.is_superuser or user.is_staff and not hasattr(user, "teacher"):
            role, name = "admin", user.get_full_name() or user.username
        elif hasattr(user, "teacher"):
            role, name = "teacher", user.teacher.name
        elif hasattr(user, "student"):
            role, name = "student", user.student.name
        else:
            role, name = "unknown", user.username
        return {
            "id": user.id,
            "username": user.username,
            "role": role,
            "name": name,
            "email": user.email or "",
        }


# --- Teacher-facing --------------------------------------------------------


class TeacherEnrollmentSerializer(serializers.ModelSerializer):
    """A row in a teacher's gradebook."""

    studentName = serializers.CharField(source="student.name", read_only=True)
    studentId = serializers.CharField(source="student.student_id", read_only=True)
    department = serializers.CharField(
        source="student.department.short_name", read_only=True
    )

    class Meta:
        model = Enrollment
        fields = ["id", "studentName", "studentId", "department", "grade", "trimester"]
