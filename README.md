# Studify

![Studify app screenshot](screenshot.png)

Studify is a Flutter task planner created as a final project for the Mobile Development course.

## Features

- Create a local account, sign in, and manage a profile photo. Studify keeps you signed in on this device until you log out. Registration requires a strong password and matching confirmation.
- Add, edit, delete, pin, search, and complete tasks. Completed tasks appear in a collapsible section, and newly completed tasks trigger a two-second confetti effect.
- Organize tasks with School, Personal, and Work categories, custom labels, and four priority levels.
- View active tasks in a priority matrix or browse tasks by due date in the calendar. The calendar flags dates with multiple tasks.
- Review overall and category progress, overdue and upcoming counts, and weekly and monthly progress grouped by task due date.
- Choose from six light color themes, including the default Studify Blue, or enable dark mode. The app also includes animated page transitions and a splash screen.

## Run locally

1. Install Flutter 3.47 or newer. If using VS Code, install the Flutter and Dart extensions.
2. From the project directory, fetch dependencies:

   ```sh
   flutter pub get
   ```

3. Start an emulator or connect a device, then run:

   ```sh
   flutter run
   ```

   For a browser preview, use `flutter run -d chrome`.

## Project structure

`lib/main.dart` starts the app and defines its theme. Task and account models are in `lib/models/`, pages are in `lib/screens/`, reusable effects are in `lib/widgets/`, and brand assets are in `assets/branding/`.

## Made for Final Project in Mobile Development

### Group members

1. Patawaran, Carryl Mariz
2. Alojado, Andrea Nicole
3. Butial, Erin Hannah
4. Dela Cruz, Kurt David
5. Guerrero, Crave Joshley
6. Malaguinio, John Carlos
