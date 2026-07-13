# GradeUp — demo accounts

> **Demo data only.** These passwords are seeded by `manage.py seed` and are
> public knowledge. Change them (or wipe the accounts) before this touches a
> real deployment.

Everyone signs in on the same screen. **Students use their student ID as the
username**; faculty and admins use theirs.

| App     | http://localhost:8080     |
| ------- | ------------------------- |
| Django admin | http://localhost:8080/admin/ |
| API     | http://localhost:8080/api/ |

---

## Students — password `Student@123`

| Student ID (username) | Name            | Dept | Trimester | Intake      |
| --------------------- | --------------- | ---- | --------- | ----------- |
| `011213045`           | Tanvir Hasan    | CSE  | 8         | Fall 2021   |
| `011221012`           | Nusrat Jahan    | CSE  | 6         | Spring 2022 |
| `011232076`           | Zarif Chowdhury | CSE  | 4         | Summer 2023 |
| `012213008`           | Sabbir Ahmed    | EEE  | 8         | Fall 2021   |
| `013221033`           | Mehedi Hasan    | CE   | 6         | Spring 2022 |
| `021203112`           | Farhana Akter   | BBA  | 10        | Fall 2020   |
| `021231027`           | Rafiul Islam    | BBA  | 4         | Spring 2023 |
| `031222019`           | Ayesha Siddika  | ECO  | 5         | Summer 2022 |

Each student has their own courses, grades, assignments, deadlines, GPA history,
mood log, achievements, notifications and chat thread. Signing in as one student
shows **only** that student's data — the API enforces it, not the UI.

## Faculty — password `Teacher@123`

| Username     | Name               | Dept | Designation         | Teaches                            |
| ------------ | ------------------ | ---- | ------------------- | ---------------------------------- |
| `t.nasima`   | Dr. Nasima Akter   | CSE  | Professor           | CSE 2215, CSE 3313                 |
| `t.rakib`    | Md. Rakibul Hasan  | CSE  | Assistant Professor | CSE 1115, CSE 3421                 |
| `t.tanvir`   | Dr. Tanvir Ahmed   | CSE  | Associate Professor | CSE 2213, CSE 4633                 |
| `t.shahidul` | Dr. Shahidul Islam | EEE  | Professor           | EEE 1101, EEE 2101, EEE 3201       |
| `t.farhana`  | Farhana Yasmin     | CE   | Lecturer            | CE 1101, CE 2101, CE 3101          |
| `t.mahbub`   | Dr. Mahbub Rahman  | BBA  | Professor           | BBA 1101, BBA 2101, BBA 3201       |
| `t.sabrina`  | Sabrina Chowdhury  | ECO  | Assistant Professor | ECO 1101, ECO 2101, ECO 3101       |

A teacher signs in to a faculty view: the courses they teach, the roster for
each, and a grade they can post per student. Posting a grade notifies that
student and writes to their activity feed. Teachers can only see and grade
**their own** courses — the API returns 403 if they reach for another's.

Faculty accounts are app-only; they are deliberately **not** Django staff, since
managing records is the administrator's job.

## Administrator — password `Admin@123`

| Username | Role       |
| -------- | ---------- |
| `admin`  | Superuser  |

Full access at `/admin/` — departments, faculty, the course catalogue,
enrolments and every student record. Signing into the app as `admin` shows a
screen pointing at the admin panel rather than a student dashboard.

---

## How a student ID decodes

```
011 21 3 045
│   │  │  └── serial within the intake
│   │  └───── trimester: 1 = Spring, 2 = Summer, 3 = Fall
│   └──────── intake year (21 = 2021)
└──────────── department
```

| Code  | Department                          | Short |
| ----- | ----------------------------------- | ----- |
| `011` | Computer Science & Engineering      | CSE   |
| `012` | Electrical & Electronic Engineering | EEE   |
| `013` | Civil Engineering                   | CE    |
| `021` | Business Administration             | BBA   |
| `031` | Economics                           | ECO   |

So `011213045` is a CSE student, admitted in the Fall 2021 trimester, serial 045.

## Reseeding

```bash
# Docker
docker compose exec backend python manage.py seed --flush

# Local
cd backend && python manage.py seed --flush
```

`--flush` wipes **every** table, including user accounts, and rebuilds the whole
data set. The seed is deterministic: the same command always produces the same
GPAs, streaks and grades.
