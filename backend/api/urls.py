from django.urls import include, path
from rest_framework.routers import DefaultRouter

from . import views

router = DefaultRouter()
# "courses" is the student's own enrolments — that is what the app calls a course.
router.register("courses", views.EnrollmentViewSet, basename="course")
router.register("catalog", views.CourseCatalogViewSet, basename="catalog")
router.register("assignments", views.AssignmentViewSet, basename="assignment")
router.register("moods", views.MoodViewSet, basename="mood")
router.register("resources", views.ResourceViewSet, basename="resource")
router.register("achievements", views.AchievementViewSet, basename="achievement")
router.register("schedule", views.ScheduleViewSet, basename="schedule")
router.register("activities", views.ActivityViewSet, basename="activity")
router.register("semesters", views.SemesterViewSet, basename="semester")
router.register("notifications", views.NotificationViewSet, basename="notification")
router.register("chat/messages", views.ChatMessageViewSet, basename="chatmessage")
router.register("teacher/courses", views.TeacherCourseViewSet, basename="teacher-course")

urlpatterns = [
    path("health/", views.health, name="health"),
    # Auth
    path("auth/login/", views.LoginView.as_view(), name="login"),
    path("auth/logout/", views.LogoutView.as_view(), name="logout"),
    path("auth/me/", views.MeView.as_view(), name="me"),
    # Student
    path("profile/", views.ProfileView.as_view(), name="profile"),
    # Teacher
    path(
        "teacher/enrollments/<int:pk>/grade/",
        views.TeacherGradeView.as_view(),
        name="teacher-grade",
    ),
    path("", include(router.urls)),
]
