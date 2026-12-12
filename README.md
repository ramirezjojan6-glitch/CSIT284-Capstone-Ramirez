# Clinic Visit Log: A School Clinic Queueing System

## Project Overview

Clinic Visit Log is a simple queueing app for a school clinic. Students log a visit by picking their symptom, and the time is recorded automatically. Nurses see the waiting queue, oldest first, and mark each student as "attended" once they've been seen.

**Problem:** Without a system, clinic lines can get messy, and there's no clear record of who arrived first or who has already been seen.

**Intended users:** Students and school nurses.

**Purpose:** To make the clinic queue fair, organized, and easy to manage. The app tracks only the queue, not medical records or medicine inventory, so it stays small and easy to use.

## Project Objectives

- Let students log a clinic visit by selecting their symptom.
- Record the visit time automatically.
- Show nurses the waiting queue, oldest visit first.
- Let nurses mark students as attended.
- Provide separate, role-based access for students and nurses.

## Student Information

| | |
|---|---|
| **Full Name** | Jojan Kaizer Jian A. Ramirez |
| **Course** | CSIT284 (Bachelor of Science in Information Technology) |
| **Year and Section** | 3rd Year, G10 |

## Features

- Role-based login (Student or Nurse)
- Student visit logging with symptom selection
- Automatic visit time recording
- Nurse dashboard with the waiting queue (oldest first)
- Mark students as "attended"
- Input validation and error messages on login and forms

## Technologies Used

- Flutter
- Dart
- Visual Studio Code
- Git and GitHub

The app currently uses dummy data and hardcoded demo accounts. It has no database or external APIs.

## Software Design

The app is built with Flutter and organized by role and responsibility:

```
lib/
├── main.dart
├── authentication/   # auth service (demo login)
├── login/            # login screen with role selector
├── models/           # user and visit data models
├── nurse/            # nurse dashboard and queue
├── repositories/     # data access layer for users and visits
├── screens/          # [shared screens, e.g. student log screen]
├── student/          # student screen for logging visits
└── widgets/          # reusable UI components
```

**Architecture:** The code is layered. UI screens, data models, authentication logic, and data access (repositories) are kept in separate folders (separation of concerns).

**Design pattern:** The Repository pattern. Repository classes handle reading and writing visit and user data, so the screens never touch the data source directly. This also makes it easy to swap the dummy data for a real database later.

**OOP principles applied:**
- *Encapsulation:* data is held in model classes such as the user record and user role.
- *Abstraction:* the auth service and repositories hide their logic from the screens.
- *Reusability:* shared widgets are reused across screens.


## Installation and Setup Instructions

**Requirements:** [Flutter SDK](https://docs.flutter.dev/get-started/install) and an emulator or a connected device.

1. Clone the repository:
   ```
   git clone https://github.com/ramirezjojan6-glitch/CSIT284-Capstone-Ramirez.git
   ```
2. Go into the project folder:
   ```
   cd CSIT284-Capstone-Ramirez/capstone_ramirez
   ```
3. Install dependencies:
   ```
   flutter pub get
   ```
4. Run the app:
   ```
   flutter run
   ```

**Demo accounts:** Select the role first, then log in with one of these:

| Role | ID | Password |
|---|---|---|
| Student | `S1001` | `student123` |
| Student | `S1002` | `student456` |
| Nurse | `N1001` | `nurse123` |

## Screenshots


| Login Screen | Student Screen |
|---|---|
<img width="667" height="944" alt="image" src="https://github.com/user-attachments/assets/18f6f68f-32d7-4900-bb4f-83a81cc6995e" />
<img width="670" height="940" alt="image" src="https://github.com/user-attachments/assets/a233cd4b-1d4c-4d38-b8db-49196a1f4cbf" />


| Nurse Dashboard | Attended Confirmation |
|---|---|
<img width="667" height="944" alt="image" src="https://github.com/user-attachments/assets/80042a90-5112-4389-b820-e3af9b7e2ba1" />
<img width="666" height="942" alt="image" src="https://github.com/user-attachments/assets/7e443ae7-b4df-41ec-a74a-ee739c14bb07" />



## Known Limitations

- Authentication uses hardcoded demo accounts and is not secure.
- Data is dummy data, so visits are not saved after the app closes. [Adjust if this isn't true.]
- No medical records or medicine inventory (by design).
- No notifications for students when it's their turn.

## Future Improvements

- Connect a real database (for example, Firebase) to save visits permanently.
- Add real authentication with proper student and nurse accounts.
- Notify students when it's their turn.
- Add daily or weekly visit summaries for the clinic.
- Add search and filter options for nurses.
