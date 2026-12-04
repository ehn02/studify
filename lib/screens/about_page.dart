part of '../main.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = StudifyPalette.of(context);
    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(title: const Text('About Studify')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
              child: Image.asset('assets/branding/studify-logo-icon.png',
                  width: 88, height: 88)),
          const SizedBox(height: 20),
          Center(
              child: ColoredBox(
            color: palette.background,
            child: Image.asset('assets/branding/studify-logo-text.png',
                width: 168, height: 52, fit: BoxFit.contain),
          )),
          const SizedBox(height: 12),
          Text('Plan your day. Make progress.',
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.secondary)),
          const SizedBox(height: 30),
          const _AboutSection(
              icon: Icons.check_circle_outline,
              title: 'Stay on top of tasks',
              body: 'Create, organize, pin, and complete tasks in one place.'),
          const _AboutSection(
              icon: Icons.calendar_month_outlined,
              title: 'See what is ahead',
              body:
                  'Use the calendar and priority matrix to plan your next steps.'),
          const _AboutSection(
              icon: Icons.insights_outlined,
              title: 'Celebrate progress',
              body: 'Track completed work and your monthly progress.'),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('About this project',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  const Text(
                    'Studify was created as a final project for the Mobile Development course.',
                  ),
                  const SizedBox(height: 18),
                  Text('Group Members',
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  const Text(
                    '1. Patawaran, Carryl Mariz\n'
                    '2. Alojado, Andrea Nicole\n'
                    '3. Butial, Erin Hannah\n'
                    '4. Dela Cruz, Kurt David\n'
                    '5. Guerrero, Crave Joshley\n'
                    '6. Malaguinio, John Carloso',
                    style: TextStyle(height: 1.6),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
              'Your account and planner data are saved on this device. '
              'They do not sync across devices.',
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.secondary, fontSize: 12)),
          const SizedBox(height: 8),
          Text('Version 1.0.0',
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.secondary, fontSize: 12)),
        ],
      ),
    );
  }
}

class _AboutSection extends StatelessWidget {
  const _AboutSection(
      {required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final palette = StudifyPalette.of(context);
    return Card(
        child: Padding(
      padding: const EdgeInsets.all(18),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: palette.tint, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: palette.primary)),
        const SizedBox(width: 14),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 5),
          Text(body, style: TextStyle(color: palette.secondary, height: 1.4)),
        ])),
      ]),
    ));
  }
}
