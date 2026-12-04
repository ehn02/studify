# Studify (Flutter + Dart)

## Included
- Login, registration with strong password requirements, and logout
- Animated Studify wordmark splash screen while local appearance settings load
- Local demo accounts with salted password hashes and separate tasks, labels, and profile photos per account
- Add, edit, delete, complete, pin, search, and view task details
- Four-category priority matrix
- School, Personal, and Work task categories
- Daily, weekly, and monthly task views
- Basic possible-conflict warning when multiple tasks on one date have reminder times
- Overall, weekly, and monthly progress summaries
- Studify Blue brand palette in light and dark mode
- Light/dark mode using the supplied Studify brand palettes
- New accounts start with Studify Blue; Dark mode uses the Studify dark palette, and its animated switch overrides the six light mode color choices
- Animated Theme, About, and logout views, animated sign-in and registration forms, page changes, and a slide-up task editor
- On-device profile photo selection and a two-second `flutter_confetti` celebration when a task is completed
- Notification center for upcoming deadlines and saved reminder preferences
- Custom task labels

## Run in VS Code
1. Install Flutter 3.47 or newer and the Flutter/Dart extensions in VS Code.
2. Open this project folder.
3. Open the terminal in VS Code and run:
   `flutter pub get`
4. Start an Android emulator or connect your phone with USB debugging enabled.
5. Run:
   `flutter run`

## Code layout

`lib/main.dart` starts the app and defines its theme using `lib/theme/studify_palette.dart`. The task model lives in `lib/models/`, screens in `lib/screens/`, and the confetti painter in `lib/widgets/`. These files use Dart `part` directives so the existing private page state and callbacks remain scoped to the app library. Brand images are in `assets/`.

The Profile screen links to the About page. Studify uses Plus Jakarta Sans through `google_fonts`; the font may require an initial network download.

Account data stays on this device in SharedPreferences. Existing plaintext demo credentials are converted to a salted hash after the account's next successful login; its saved tasks and labels are moved to that account at the same time. This local demo flow is not production authentication or cloud sync.

## Task organization and insights

The Tasks page shows active tasks first and keeps completed tasks in an expandable Completed section. Unchecking a completed task returns it to the active list. Insights now includes overall, weekly, monthly, and category completion, plus overdue, due today, and upcoming counts. Weekly and monthly progress are based on task due dates, since the current local task model does not record completion timestamps.
