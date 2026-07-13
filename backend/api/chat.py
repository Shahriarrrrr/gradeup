"""Rule-based AI assistant replies.

Ported from the Flutter ChatProvider so the backend is the single source of
truth for chat responses. Swap this out for a real LLM call when ready.
"""


def generate_reply(user_message: str) -> str:
    lower = user_message.lower()

    if "gpa" in lower:
        return (
            "Your current GPA is 3.65. You're doing great! To improve further, "
            "focus on your upcoming assignments and consider seeking help from "
            "professors during office hours."
        )
    if "assignment" in lower or "homework" in lower:
        return (
            "You have 3 upcoming assignments. The Database Project is due in 3 days "
            "- I recommend prioritizing that one. Would you like study tips for any "
            "specific subject?"
        )
    if "study" in lower or "tips" in lower:
        return (
            "Here are some effective study tips:\n"
            "• Use the Pomodoro Technique (25 min focus, 5 min break)\n"
            "• Create summary notes after each lecture\n"
            "• Form study groups with classmates\n"
            "• Practice active recall instead of just re-reading"
        )
    if "stress" in lower or "anxiety" in lower:
        return (
            "It's normal to feel stressed during academic studies. Try:\n"
            "• Regular exercise and proper sleep\n"
            "• Breaking large tasks into smaller ones\n"
            "• Taking regular breaks\n"
            "• Talking to friends, family, or counselors\n"
            "• Using relaxation techniques like deep breathing"
        )
    return (
        "That's an interesting question! I'm here to help with your academic journey. "
        "You can ask me about:\n"
        "• Study strategies\n"
        "• GPA and grade tracking\n"
        "• Assignment planning\n"
        "• Stress management\n"
        "• Course recommendations"
    )
