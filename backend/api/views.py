from django.contrib.auth import authenticate
from django.db.models import Prefetch, Q
from django.utils import timezone
from rest_framework import generics, status, viewsets
from rest_framework.authtoken.models import Token
from rest_framework.decorators import action, api_view, permission_classes
from rest_framework.exceptions import PermissionDenied
from rest_framework.permissions import AllowAny, BasePermission, IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from .chat import generate_reply
from .models import (
    Achievement,
    Activity,
    Assignment,
    ChatMessage,
    ClassSchedule,
    Course,
    Enrollment,
    MoodEntry,
    Notification,
    Resource,
    ResourceState,
    SemesterRecord,
    StudentProfile,
)
from .serializers import (
    AchievementSerializer,
    ActivitySerializer,
    AssignmentSerializer,
    ChatMessageSerializer,
    ClassScheduleSerializer,
    CourseCatalogSerializer,
    EnrollmentSerializer,
    LoginSerializer,
    MeSerializer,
    MoodEntrySerializer,
    NotificationSerializer,
    ResourceSerializer,
    SemesterRecordSerializer,
    StudentProfileSerializer,
    TeacherEnrollmentSerializer,
)


# --- Helpers ---------------------------------------------------------------


def student_of(request) -> StudentProfile:
    """The StudentProfile behind the request, or 403 for non-students."""
    student = getattr(request.user, "student", None)
    if student is None:
        raise PermissionDenied("This endpoint is for student accounts.")
    return student


def notify(student: StudentProfile, title: str, body: str = "", category: str = "system") -> None:
    """Raise a notification, honouring the student's own preferences."""
    if not student.push_notifications:
        return
    if category == "grade" and not student.grade_updates:
        return
    Notification.objects.create(student=student, title=title, body=body, category=category)


class IsTeacher(BasePermission):
    message = "This endpoint is for teacher accounts."

    def has_permission(self, request, view):
        return hasattr(request.user, "teacher")


class StudentScopedViewSet(viewsets.ModelViewSet):
    """Every row this viewset touches belongs to the logged-in student."""

    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return super().get_queryset().filter(student=student_of(self.request))

    def perform_create(self, serializer):
        serializer.save(student=student_of(self.request))


# --- Auth ------------------------------------------------------------------


@api_view(["GET"])
@permission_classes([AllowAny])
def health(_request):
    return Response({"status": "ok"})


class LoginView(APIView):
    """POST {username, password} -> {token, user}.

    Students use their student ID as the username (e.g. 011213045).
    """

    permission_classes = [AllowAny]

    def post(self, request):
        serializer = LoginSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        user = authenticate(
            username=serializer.validated_data["username"].strip(),
            password=serializer.validated_data["password"],
        )
        if user is None:
            return Response(
                {"detail": "Incorrect ID/username or password."},
                status=status.HTTP_401_UNAUTHORIZED,
            )
        if not user.is_active:
            return Response(
                {"detail": "This account is disabled."},
                status=status.HTTP_403_FORBIDDEN,
            )

        token, _ = Token.objects.get_or_create(user=user)
        return Response({"token": token.key, "user": MeSerializer.for_user(user)})


class MeView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        return Response(MeSerializer.for_user(request.user))


class LogoutView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request):
        Token.objects.filter(user=request.user).delete()
        return Response(status=status.HTTP_204_NO_CONTENT)


# --- Student-facing --------------------------------------------------------


class ProfileView(generics.RetrieveUpdateAPIView):
    """GET/PUT/PATCH the logged-in student's own profile."""

    serializer_class = StudentProfileSerializer
    permission_classes = [IsAuthenticated]

    def get_object(self):
        return student_of(self.request)


class EnrollmentViewSet(StudentScopedViewSet):
    """`/courses/` from the app's point of view: the student's own enrolments."""

    queryset = Enrollment.objects.select_related("course", "course__teacher").all()
    serializer_class = EnrollmentSerializer

    def perform_create(self, serializer):
        enrollment = serializer.save(student=student_of(self.request))
        Activity.objects.create(
            student=enrollment.student,
            action="Added course",
            course=enrollment.course.code,
        )

    def perform_update(self, serializer):
        previous_grade = serializer.instance.grade
        enrollment = serializer.save()
        if enrollment.grade and enrollment.grade != previous_grade:
            Activity.objects.create(
                student=enrollment.student,
                action="Grade updated",
                course=enrollment.course.code,
            )
            notify(
                enrollment.student,
                title=f"Grade updated: {enrollment.course.code}",
                body=f"{enrollment.course.name} is now {enrollment.grade}.",
                category="grade",
            )


class CourseCatalogViewSet(viewsets.ReadOnlyModelViewSet):
    """The shared course catalogue, for pickers and teacher screens."""

    queryset = Course.objects.select_related("department", "teacher").all()
    serializer_class = CourseCatalogSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        qs = super().get_queryset()
        department = self.request.query_params.get("department")
        if department:
            qs = qs.filter(department__short_name__iexact=department)
        return qs


class AssignmentViewSet(StudentScopedViewSet):
    queryset = Assignment.objects.select_related("course").all()
    serializer_class = AssignmentSerializer

    def perform_create(self, serializer):
        assignment = serializer.save(student=student_of(self.request))
        notify(
            assignment.student,
            title="New assignment",
            body=f"{assignment.title} ({assignment.course.code}) is due "
            f"{assignment.due_date:%b %d}.",
            category="assignment",
        )

    def perform_update(self, serializer):
        previous_status = serializer.instance.status
        assignment = serializer.save()
        if assignment.status != previous_status:
            Activity.objects.create(
                student=assignment.student,
                action=f"{assignment.status}: {assignment.title}",
                course=assignment.course.code,
            )


class MoodViewSet(StudentScopedViewSet):
    queryset = MoodEntry.objects.all()
    serializer_class = MoodEntrySerializer


class AchievementViewSet(StudentScopedViewSet):
    queryset = Achievement.objects.all()
    serializer_class = AchievementSerializer


class ActivityViewSet(StudentScopedViewSet):
    queryset = Activity.objects.all()
    serializer_class = ActivitySerializer

    def get_queryset(self):
        qs = super().get_queryset()
        limit = self.request.query_params.get("limit")
        # Slicing makes the queryset unfilterable, so only do it for list responses.
        if self.action == "list" and limit and limit.isdigit():
            qs = qs[: int(limit)]
        return qs


class SemesterViewSet(StudentScopedViewSet):
    queryset = SemesterRecord.objects.all()
    serializer_class = SemesterRecordSerializer


class NotificationViewSet(StudentScopedViewSet):
    queryset = Notification.objects.all()
    serializer_class = NotificationSerializer

    @action(detail=False, methods=["post"], url_path="mark-all-read")
    def mark_all_read(self, request):
        Notification.objects.filter(
            student=student_of(request), is_read=False
        ).update(is_read=True)
        return Response({"unread": 0})


class ScheduleViewSet(viewsets.ReadOnlyModelViewSet):
    """The weekly slots for the courses this student is currently taking."""

    queryset = ClassSchedule.objects.select_related("course").all()
    serializer_class = ClassScheduleSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        student = student_of(self.request)
        course_ids = Enrollment.objects.filter(
            student=student, is_current=True
        ).values_list("course_id", flat=True)
        return super().get_queryset().filter(course_id__in=course_ids)


class ResourceViewSet(viewsets.ModelViewSet):
    """Shared library; bookmark/download/opened state is per student."""

    queryset = Resource.objects.all()
    serializer_class = ResourceSerializer
    permission_classes = [IsAuthenticated]

    def get_serializer_context(self):
        context = super().get_serializer_context()
        context["student"] = getattr(self.request.user, "student", None)
        return context

    def get_queryset(self):
        """Supports ?subject=, ?search=, ?bookmarked=1, ?downloaded=1, ?recent=1."""
        student = student_of(self.request)
        qs = super().get_queryset().prefetch_related(
            Prefetch(
                "states",
                queryset=ResourceState.objects.filter(student=student),
            )
        )
        params = self.request.query_params

        subject = params.get("subject")
        if subject and subject != "All":
            qs = qs.filter(subject=subject)

        search = params.get("search")
        if search:
            qs = qs.filter(
                Q(title__icontains=search)
                | Q(description__icontains=search)
                | Q(subject__icontains=search)
                | Q(type__icontains=search)
            )

        truthy = ("1", "true", "True")
        if params.get("bookmarked") in truthy:
            qs = qs.filter(states__student=student, states__is_bookmarked=True)
        if params.get("downloaded") in truthy:
            qs = qs.filter(states__student=student, states__is_downloaded=True)
        if params.get("recent") in truthy:
            qs = qs.filter(
                states__student=student, states__last_opened_at__isnull=False
            ).order_by("-states__last_opened_at")

        return qs

    def _state_for(self, resource) -> ResourceState:
        state, _ = ResourceState.objects.get_or_create(
            student=student_of(self.request), resource=resource
        )
        return state

    @action(detail=True, methods=["post"])
    def bookmark(self, request, pk=None):
        resource = self.get_object()
        state = self._state_for(resource)
        state.is_bookmarked = not state.is_bookmarked
        state.save(update_fields=["is_bookmarked"])
        return Response(self.get_serializer(resource).data)

    @action(detail=True, methods=["post"])
    def download(self, request, pk=None):
        resource = self.get_object()
        state = self._state_for(resource)
        state.is_downloaded = not state.is_downloaded
        state.save(update_fields=["is_downloaded"])
        if state.is_downloaded:
            Activity.objects.create(
                student=state.student,
                action="Downloaded resource",
                course=resource.subject,
            )
        return Response(self.get_serializer(resource).data)

    @action(detail=True, methods=["post"])
    def open(self, request, pk=None):
        resource = self.get_object()
        state = self._state_for(resource)
        state.last_opened_at = timezone.now()
        state.save(update_fields=["last_opened_at"])
        Activity.objects.create(
            student=state.student,
            action=f"Opened {resource.title}",
            course=resource.subject,
        )
        return Response(self.get_serializer(resource).data)


class ChatMessageViewSet(StudentScopedViewSet):
    queryset = ChatMessage.objects.all()
    serializer_class = ChatMessageSerializer

    def create(self, request, *args, **kwargs):
        """Store the user's message, generate an AI reply, return both."""
        student = student_of(request)
        text = (request.data.get("text") or "").strip()
        if not text:
            return Response({"detail": "text is required"}, status=400)

        user_msg = ChatMessage.objects.create(student=student, text=text, is_user=True)
        ai_msg = ChatMessage.objects.create(
            student=student, text=generate_reply(text), is_user=False
        )

        return Response(
            {
                "userMessage": ChatMessageSerializer(user_msg).data,
                "aiMessage": ChatMessageSerializer(ai_msg).data,
            },
            status=201,
        )


# --- Teacher-facing --------------------------------------------------------


class TeacherCourseViewSet(viewsets.ReadOnlyModelViewSet):
    """The courses this teacher teaches."""

    serializer_class = CourseCatalogSerializer
    permission_classes = [IsAuthenticated, IsTeacher]

    def get_queryset(self):
        return (
            Course.objects.select_related("department", "teacher")
            .filter(teacher=self.request.user.teacher)
        )

    @action(detail=True, methods=["get"])
    def students(self, request, pk=None):
        """The gradebook for one course."""
        course = self.get_object()
        enrollments = (
            Enrollment.objects.filter(course=course, is_current=True)
            .select_related("student", "student__department")
            .order_by("student__student_id")
        )
        return Response(TeacherEnrollmentSerializer(enrollments, many=True).data)


class TeacherGradeView(APIView):
    """PATCH {grade} on one enrolment — the teacher's only write into student data."""

    permission_classes = [IsAuthenticated, IsTeacher]

    def patch(self, request, pk):
        try:
            enrollment = Enrollment.objects.select_related(
                "course", "course__teacher", "student"
            ).get(pk=pk)
        except Enrollment.DoesNotExist:
            return Response({"detail": "Not found."}, status=404)

        if enrollment.course.teacher_id != request.user.teacher.id:
            raise PermissionDenied("You do not teach this course.")

        grade = (request.data.get("grade") or "").strip().upper()
        if grade not in Enrollment.GRADE_POINTS:
            return Response(
                {"detail": f"Grade must be one of {sorted(Enrollment.GRADE_POINTS)}."},
                status=400,
            )

        previous, enrollment.grade = enrollment.grade, grade
        enrollment.save(update_fields=["grade"])

        if grade != previous:
            Activity.objects.create(
                student=enrollment.student,
                action="Grade updated",
                course=enrollment.course.code,
            )
            notify(
                enrollment.student,
                title=f"Grade posted: {enrollment.course.code}",
                body=f"{enrollment.course.name} is now {grade}.",
                category="grade",
            )

        return Response(TeacherEnrollmentSerializer(enrollment).data)
