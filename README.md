# Taskify

A colorful, neo-brutalist to-do app built with Flutter and Firebase. Add tasks, set priorities and due dates, and track your progress, with a bold UI of thick borders and hard shadows.

## Screenshots

| Login | Sign Up | New Task |
|-------|---------|----------|
| <img src="docs/screenshots/login.png" width="220"> | <img src="docs/screenshots/signup.png" width="220"> | <img src="docs/screenshots/new_task.png" width="220"> |

| Home |
|------|
| <img src="docs/screenshots/home.png" width="220"> |

## Features

- Email and password authentication with Firebase Auth (sign up and log in)
- Auth gate that routes users to the login or home screen
- Create tasks with a title, description, due date, priority (High / Medium / Low) and card color
- Edit and delete tasks
- Mark tasks as completed or pending
- Undo snackbars for complete and delete actions, with a countdown bar
- Stats cards showing Total, Pending and Completed counts
- Search tasks by title
- Filter by All, Pending or Completed
- Automatic sorting: pending first, then earliest due date, then highest priority
- Live clock and date on the home screen
- Smooth list animations
- "Today" badge for tasks due today

## Tech Stack

- Flutter and Dart
- GetX for state management and dependency injection
- Firebase Authentication
- Cloud Firestore
- google_fonts (Fredoka, Nunito, Poppins)
- flutter_animate

## Project Structure

```
lib/
├── auth/            # auth gate, login and sign-up screens, auth snackbar
├── constants/       # app colors
├── controllers/     # auth_controller, task_controller (GetX)
├── models/          # task_model, user_model
├── screens/         # splash, home, new task
├── widgets/         # task card, live clock, edit dialog, snackbar
├── firebase_options.dart
├── responsiveness.dart
└── main.dart
```

## Getting Started

### Prerequisites

- Flutter SDK (3.x or newer, Dart 3 required)
- A Firebase project

### Setup

1. Clone the repo

```bash
   git clone https://github.com/<your-username>/taskify.git
   cd taskify
```

2. Install dependencies

```bash
   flutter pub get
```

3. Connect your own Firebase project

```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
```

This regenerates `lib/firebase_options.dart` for your project.

4. In the Firebase console, enable **Authentication → Email/Password** and create a **Cloud Firestore** database.

5. Run the app

```bash
   flutter run
```

## Known Issues / Roadmap

- [ ] **Google Sign-In:** the "Sign up with Google" button is in the UI but is not implemented yet and does not work.
- [ ] Undoing a delete re-creates the task with a new ID, and a completed task returns as pending.
- [ ] Push notifications for due-date reminders
- [ ] Dark mode

## Contributing

Pull requests are welcome. For major changes, please open an issue first to discuss what you would like to change.

## Author

Built by **Iman Fatima** ([Innovation By Iman](https://github.com/<your-username>)).