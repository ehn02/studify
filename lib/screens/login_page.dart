part of '../main.dart';

class LoginPage extends StatefulWidget {
  final void Function(Color, bool) onAppearanceChanged;
  final bool darkMode;
  final Color selectedColor;

  const LoginPage(
      {super.key,
      required this.onAppearanceChanged,
      required this.darkMode,
      required this.selectedColor});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController formTransitionController;
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();
  bool isRegister = false;
  bool loading = false;
  bool obscurePassword = true;

  @override
  void initState() {
    super.initState();
    formTransitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
      reverseDuration: const Duration(milliseconds: 350),
      animationBehavior: AnimationBehavior.preserve,
    );
  }

  void switchForm() {
    FocusScope.of(context).unfocus();
    nameController.clear();
    emailController.clear();
    passwordController.clear();
    confirmController.clear();
    setState(() {
      isRegister = !isRegister;
      obscurePassword = true;
    });
    if (isRegister) {
      formTransitionController.forward();
    } else {
      formTransitionController.reverse();
    }
  }

  bool get hasMinimumLength => passwordController.text.length >= 12;
  bool get hasUppercase => RegExp(r'[A-Z]').hasMatch(passwordController.text);
  bool get hasLowercase => RegExp(r'[a-z]').hasMatch(passwordController.text);
  bool get hasNumber => RegExp(r'[0-9]').hasMatch(passwordController.text);
  bool get hasSymbol =>
      RegExp(r'[^A-Za-z0-9\s]').hasMatch(passwordController.text);
  bool get hasNoSpaces => !RegExp(r'\s').hasMatch(passwordController.text);
  bool get strongPassword =>
      hasMinimumLength &&
      hasUppercase &&
      hasLowercase &&
      hasNumber &&
      hasSymbol &&
      hasNoSpaces;

  Widget requirement(String label, bool met) {
    final palette = StudifyPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Icon(met ? Icons.check_circle : Icons.circle_outlined,
            size: 17, color: met ? palette.success : palette.secondary),
        const SizedBox(width: 8),
        Text(label,
            style: TextStyle(
                fontSize: 13,
                color: met ? palette.success : palette.secondary)),
      ]),
    );
  }

  Future<void> submit() async {
    final name = nameController.text.trim();
    final email = LocalAccount.normalizedEmail(emailController.text);
    final password = passwordController.text;

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email) ||
        password.isEmpty ||
        (isRegister && name.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Enter a valid email, password, and name when registering.')),
      );
      return;
    }

    if (isRegister && !strongPassword) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content:
              Text('Use a stronger password that meets every requirement.')));
      return;
    }
    if (isRegister && confirmController.text != password) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Passwords do not match.')));
      return;
    }

    setState(() => loading = true);
    try {
      final prefs = await SharedPreferences.getInstance();

      var account = LocalAccount.read(prefs, email);
      final legacyEmail = prefs.getString('user_email');
      final isLegacyAccount = legacyEmail != null &&
          LocalAccount.normalizedEmail(legacyEmail) == email;
      if (isRegister) {
        if (account != null || isLegacyAccount) {
          if (!mounted) return;
          setState(() => loading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('An account already uses this email.')),
          );
          return;
        }
        await LocalAccount.create(prefs, email, name, password);
        account = LocalAccount.read(prefs, email);
      } else if (account != null) {
        final salt = account['salt'];
        final hash = account['passwordHash'];
        if (salt is! String ||
            hash is! String ||
            !await LocalAccount.matches(password, salt, hash)) {
          if (!mounted) return;
          setState(() => loading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Incorrect email or password.')),
          );
          return;
        }
      } else if (isLegacyAccount &&
          prefs.getString('user_password') == password) {
        final oldTasks = prefs.getString('planner_tasks');
        final oldLabels = prefs.getStringList('planner_labels');
        final oldPhoto = prefs.getString('profile_photo_$legacyEmail');
        if (oldTasks != null) {
          await prefs.setString(LocalAccount.dataKey(email, 'tasks'), oldTasks);
        }
        if (oldLabels != null) {
          await prefs.setStringList(
              LocalAccount.dataKey(email, 'labels'), oldLabels);
        }
        if (oldPhoto != null) {
          await prefs.setString(LocalAccount.dataKey(email, 'photo'), oldPhoto);
        }
        await LocalAccount.create(
            prefs, email, prefs.getString('user_name') ?? 'Student', password);
        account = LocalAccount.read(prefs, email);
        await prefs.remove('planner_tasks');
        await prefs.remove('planner_labels');
        await prefs.remove('user_password');
        await prefs.remove('user_email');
        await prefs.remove('user_name');
        await prefs.remove('profile_photo_$legacyEmail');
      } else {
        if (!mounted) return;
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Incorrect email or password.')),
        );
        return;
      }

      final userName = account?['name'] as String? ?? 'Student';
      await prefs.setString(LocalAccount.sessionKey, email);
      if (!mounted) return;
      final accountColor = isRegister
          ? StudifyPalette.themeColors.values.first
          : widget.selectedColor;
      if (isRegister) {
        widget.onAppearanceChanged(accountColor, widget.darkMode);
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomePage(
            userName: userName,
            email: email,
            onAppearanceChanged: widget.onAppearanceChanged,
            darkMode: widget.darkMode,
            selectedColor: accountColor,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Could not save account. Please try again.')),
      );
    }
  }

  @override
  void dispose() {
    formTransitionController.dispose();
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                      child: Image.asset(
                    'assets/branding/studify-logo-text.png',
                    width: 260,
                    height: 104,
                    fit: BoxFit.contain,
                    semanticLabel: 'Studify',
                  )),
                  const SizedBox(height: 26),
                  Text(isRegister ? 'Start your study journey' : 'Welcome back',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 29, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text(
                      isRegister
                          ? 'Create an account to organize what matters.'
                          : 'Sign in and pick up where you left off.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.onSurfaceVariant)),
                  const SizedBox(height: 30),
                  SizeTransition(
                    sizeFactor: CurvedAnimation(
                      parent: formTransitionController,
                      curve: Curves.easeInOutCubic,
                    ),
                    child: FadeTransition(
                      opacity: formTransitionController,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 14),
                          TextField(
                              style: const TextStyle(fontSize: 18),
                              controller: nameController,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                  labelText: 'Full name',
                                  prefixIcon: Icon(Icons.person_outline))),
                          const SizedBox(height: 14),
                        ],
                      ),
                    ),
                  ),
                  TextField(
                      style: const TextStyle(fontSize: 18),
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                          labelText: 'Email address',
                          prefixIcon: Icon(Icons.mail_outline))),
                  const SizedBox(height: 14),
                  TextField(
                      style: const TextStyle(fontSize: 18),
                      controller: passwordController,
                      onChanged: (_) => setState(() {}),
                      obscureText: obscurePassword,
                      onSubmitted: (_) => loading ? null : submit(),
                      decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                              tooltip: obscurePassword
                                  ? 'Show password'
                                  : 'Hide password',
                              onPressed: () => setState(
                                  () => obscurePassword = !obscurePassword),
                              icon: Icon(obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined)))),
                  SizeTransition(
                    sizeFactor: CurvedAnimation(
                      parent: formTransitionController,
                      curve: Curves.easeInOutCubic,
                    ),
                    child: FadeTransition(
                      opacity: formTransitionController,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 14),
                          TextField(
                            controller: confirmController,
                            style: const TextStyle(fontSize: 18),
                            obscureText: obscurePassword,
                            decoration: const InputDecoration(
                              labelText: 'Confirm password',
                              prefixIcon: Icon(Icons.lock_person_outlined),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text('Password requirements',
                              style: TextStyle(
                                  color: colors.onSurface,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14)),
                          const SizedBox(height: 8),
                          requirement(
                              'At least 12 characters', hasMinimumLength),
                          requirement('Uppercase and lowercase letters',
                              hasUppercase && hasLowercase),
                          requirement('At least one number', hasNumber),
                          requirement('At least one symbol', hasSymbol),
                          requirement('No spaces', hasNoSpaces),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  FilledButton(
                      style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(60),
                          textStyle: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                      onPressed: loading ? null : submit,
                      child: Text(loading
                          ? 'Please wait…'
                          : isRegister
                              ? 'Create account'
                              : 'Sign in')),
                  const SizedBox(height: 8),
                  TextButton(
                      style: TextButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                          textStyle: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                      onPressed: loading ? null : switchForm,
                      child: Text(isRegister
                          ? 'Already have an account? Sign in'
                          : 'New to Studify? Create account')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
