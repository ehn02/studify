import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_confetti/flutter_confetti.dart';
import 'package:studify/main.dart';

void main() {
  test('task data survives local serialization', () {
    final task = PlannerTask(
      id: 'one',
      title: 'Read chapter 3',
      description: 'Take notes',
      category: 'School',
      priority: 'Important but Not Urgent',
      label: 'Assignment',
      dueDate: DateTime(2026, 12, 5),
      completed: true,
      pinned: true,
    );
    final restored = PlannerTask.fromJson(task.toJson());
    expect(restored.title, task.title);
    expect(restored.completed, isTrue);
    expect(restored.pinned, isTrue);
    expect(restored.dueDate, task.dueDate);
  });

  test('local accounts hash passwords and keep separate data keys', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await LocalAccount.create(
        prefs, 'First@Example.com', 'First', 'Secret123!abc');
    await LocalAccount.create(
        prefs, 'second@example.com', 'Second', 'Secret123!abc');

    final first = LocalAccount.read(prefs, 'first@example.com')!;
    final second = LocalAccount.read(prefs, 'second@example.com')!;
    expect(first['passwordHash'], isNot('Secret123!abc'));
    expect(first['passwordHash'], isNot(second['passwordHash']));
    expect(
        await LocalAccount.matches('Secret123!abc', first['salt'] as String,
            first['passwordHash'] as String),
        isTrue);
    expect(
        await LocalAccount.matches(
            'wrong', first['salt'] as String, first['passwordHash'] as String),
        isFalse);
    expect(LocalAccount.dataKey('first@example.com', 'tasks'),
        isNot(LocalAccount.dataKey('second@example.com', 'tasks')));
  });

  test('existing password hashes remain valid', () async {
    expect(
      await LocalAccount.matches(
        'Secret123!abc',
        'Zml4ZWQtc2FsdC1mb3ItdGVzdA==',
        'CJd8KefAaOUDN6u9YVDUofpcfrjJ3G+tghwtd74yxg8=',
      ),
      isTrue,
    );
  });

  testWidgets('navigation and task editor animate between frames',
      (tester) async {
    tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
        tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(
      home: HomePage(
        userName: 'Student',
        email: 'student@example.com',
        onAppearanceChanged: _noopAppearance,
        darkMode: false,
        selectedColor: Color(0xFF0066FF),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tasks').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final tab = find.byKey(const ValueKey<int>(1));
    final tabFade = tester.widget<Opacity>(
      find.ancestor(of: tab, matching: find.byType(Opacity)).first,
    );
    expect(tabFade.opacity, inExclusiveRange(0, 1));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final editorSlide = tester.widget<SlideTransition>(
      find
          .ancestor(
            of: find.byType(TaskEditor),
            matching: find.byType(SlideTransition),
          )
          .first,
    );
    expect(editorSlide.position.value, isNot(Offset.zero));
  });

  testWidgets('completing a task keeps confetti visible during animation',
      (tester) async {
    const email = 'student@example.com';
    SharedPreferences.setMockInitialValues({
      LocalAccount.dataKey(email, 'tasks'): jsonEncode([
        PlannerTask(
          id: 'one',
          title: 'Finish notes',
          description: '',
          category: 'School',
          priority: 'Important but Not Urgent',
          label: 'General',
          dueDate: DateTime(2026, 12, 5),
        ).toJson(),
      ]),
    });
    await tester.pumpWidget(const MaterialApp(
      home: HomePage(
        userName: 'Student',
        email: email,
        onAppearanceChanged: _noopAppearance,
        darkMode: false,
        selectedColor: Color(0xFF0066FF),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tasks').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(Confetti), findsOneWidget);
  });

  testWidgets('profile overlays animate and logout dialog stays light',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(
      home: HomePage(
        userName: 'Student',
        email: 'student@example.com',
        onAppearanceChanged: _noopAppearance,
        darkMode: false,
        selectedColor: Color(0xFF0066FF),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Theme').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    final themeSlide = tester.widget<SlideTransition>(
      find
          .ancestor(
            of: find.text('App color theme'),
            matching: find.byType(SlideTransition),
          )
          .first,
    );
    expect(themeSlide.position.value, isNot(Offset.zero));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('About Studify'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    final aboutSlide = tester.widget<SlideTransition>(
      find
          .ancestor(
            of: find.byType(AboutPage),
            matching: find.byType(SlideTransition),
          )
          .first,
    );
    expect(aboutSlide.position.value, isNot(Offset.zero));
    await tester.pumpAndSettle();
    final about = tester.widget<Scaffold>(find.byType(Scaffold).last);
    expect(about.backgroundColor, isNotNull);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Logout'), 300);
    await tester.tap(find.text('Logout'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    final logoutScale = tester.widget<ScaleTransition>(
      find
          .ancestor(
            of: find.text('Log out?'),
            matching: find.byType(ScaleTransition),
          )
          .first,
    );
    expect(logoutScale.scale.value, inExclusiveRange(0.88, 1));
    final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
    expect(dialog.backgroundColor, Colors.white);
  });

  for (final dark in [false, true]) {
    testWidgets(
        'Studify Blue dialogs use readable surfaces in '
        '${dark ? 'dark' : 'light'} mode', (tester) async {
      SharedPreferences.setMockInitialValues({
        'dark_mode': dark,
        LocalAccount.accountKey('student@example.com'): jsonEncode({
          'name': 'Student',
          'salt': 'Zml4ZWQtc2FsdC1mb3ItdGVzdA==',
          'passwordHash': 'CJd8KefAaOUDN6u9YVDUofpcfrjJ3G+tghwtd74yxg8=',
        }),
      });
      await tester.pumpWidget(const PlannerApp());
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Email address'),
          'student@example.com');
      await tester.enterText(
          find.widgetWithText(TextField, 'Password'), 'Secret123!abc');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(LocalAccount.sessionKey), 'student@example.com');

      await tester.tap(find.text('Profile').last);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Add label'), 300);
      await tester.tap(find.text('Add label'));
      await tester.pumpAndSettle();
      final labelTheme =
          Theme.of(tester.element(find.text('Add custom label')));
      expect(labelTheme.colorScheme.surfaceContainerHigh,
          labelTheme.colorScheme.surface);
      expect(
          labelTheme.colorScheme.onSurface.computeLuminance() >
              labelTheme.colorScheme.surface.computeLuminance(),
          dark);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Home').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Deadline'));
      await tester.tap(find.text('Deadline'));
      await tester.pumpAndSettle();
      final pickerTheme =
          Theme.of(tester.element(find.byType(DatePickerDialog)));
      expect(pickerTheme.colorScheme.surfaceContainerHigh,
          pickerTheme.colorScheme.surface);
    });
  }

  testWidgets('account form switch animates and clears entered text',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: LoginPage(
        onAppearanceChanged: _noopAppearance,
        darkMode: false,
        selectedColor: Color(0xFF0066FF),
      ),
    ));
    await tester.enterText(
      find.widgetWithText(TextField, 'Email address'),
      'student@example.com',
    );
    await tester.tap(find.text('New to Studify? Create account'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    final form =
        tester.widget<SizeTransition>(find.byType(SizeTransition).first);
    expect(form.sizeFactor.value, inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    final email = tester.widget<TextField>(
      find.widgetWithText(TextField, 'Email address'),
    );
    expect(email.controller?.text, isEmpty);
    await tester.ensureVisible(find.text('Already have an account? Sign in'));
    await tester.tap(find.text('Already have an account? Sign in'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(form.sizeFactor.value, inExclusiveRange(0, 1));
  });

  testWidgets('dark mode control animates after switching', (tester) async {
    tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
        tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(
      home: HomePage(
        userName: 'Student',
        email: 'student@example.com',
        onAppearanceChanged: _noopAppearance,
        darkMode: false,
        selectedColor: Color(0xFF0066FF),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    final rotation = tester.widget<Transform>(
      find
          .ancestor(
            of: find.byIcon(Icons.dark_mode_outlined),
            matching: find.byType(Transform),
          )
          .first,
    );
    expect(rotation.transform.storage[0], lessThan(0.99));
  });

  testWidgets('new account starts with Studify Blue', (tester) async {
    SharedPreferences.setMockInitialValues({});
    Color? chosenColor;
    await tester.pumpWidget(MaterialApp(
      home: LoginPage(
        onAppearanceChanged: (color, dark) => chosenColor = color,
        darkMode: false,
        selectedColor: const Color(0xFFDCCBFA),
      ),
    ));
    await tester.tap(find.text('New to Studify? Create account'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.widgetWithText(TextField, 'Full name'), 'New Student');
    await tester.enterText(
        find.widgetWithText(TextField, 'Email address'), 'new@example.com');
    await tester.enterText(
        find.widgetWithText(TextField, 'Password'), 'StrongPassword1!');
    await tester.enterText(
        find.widgetWithText(TextField, 'Confirm password'), 'StrongPassword1!');
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(chosenColor, const Color(0xFF0066FF));
  });

  testWidgets('splash shows wordmark before opening login', (tester) async {
    final appearance = Completer<void>();
    await tester.pumpWidget(MaterialApp(
      home: SplashPage(
        appearanceReady: appearance.future,
        loginPageBuilder: () => const Scaffold(body: Text('Sign in screen')),
      ),
    ));
    expect(find.byType(SplashPage), findsOneWidget);
    final wordmark = tester.widget<Image>(find.byType(Image));
    expect((wordmark.image as AssetImage).assetName,
        'assets/branding/studify-logo-text.png');

    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(SplashPage), findsOneWidget);
    appearance.complete();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Sign in screen'), findsOneWidget);
  });

  testWidgets('saved account opens automatically and logout clears session',
      (tester) async {
    const email = 'student@example.com';
    SharedPreferences.setMockInitialValues({
      LocalAccount.sessionKey: email,
      LocalAccount.accountKey(email): jsonEncode({
        'name': 'Student',
        'salt': 'Zml4ZWQtc2FsdC1mb3ItdGVzdA==',
        'passwordHash': 'CJd8KefAaOUDN6u9YVDUofpcfrjJ3G+tghwtd74yxg8=',
      }),
    });

    await tester.pumpWidget(const PlannerApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Logout'), 300);
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(LocalAccount.sessionKey), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const PlannerApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
  });
}

void _noopAppearance(Color color, bool dark) {}
