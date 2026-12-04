part of '../main.dart';

class SplashPage extends StatefulWidget {
  final Future<void> appearanceReady;
  final Widget Function() loginPageBuilder;

  const SplashPage({
    super.key,
    required this.appearanceReady,
    required this.loginPageBuilder,
  });

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController entranceController;

  @override
  void initState() {
    super.initState();
    entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
      animationBehavior: AnimationBehavior.preserve,
    )..forward();
    _openLogin();
  }

  Future<void> _openLogin() async {
    await Future.wait<void>([
      widget.appearanceReady,
      Future<void>.delayed(const Duration(milliseconds: 1800)),
    ]);
    if (!mounted) return;
    Navigator.of(context).pushReplacement<void, void>(
      _PreservedPageRoute<void>(
        pageBuilder: (_, __, ___) => widget.loginPageBuilder(),
        transitionsBuilder: (_, animation, __, child) => FadeTransition(
          opacity: animation,
          child: child,
        ),
      ),
    );
  }

  @override
  void dispose() {
    entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = StudifyPalette.of(context);
    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Center(
          child: FadeTransition(
            opacity: entranceController,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.9, end: 1).animate(
                CurvedAnimation(
                  parent: entranceController,
                  curve: Curves.easeOutCubic,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Image.asset(
                  'assets/branding/studify-logo-text.png',
                  width: 300,
                  fit: BoxFit.contain,
                  semanticLabel: 'Studify',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
