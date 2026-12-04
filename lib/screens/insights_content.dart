part of '../main.dart';

class InsightsContent extends StatelessWidget {
  const InsightsContent({super.key, required this.tasks});

  final List<PlannerTask> tasks;

  @override
  Widget build(BuildContext context) {
    final palette = StudifyPalette.of(context);
    final today = DateUtils.dateOnly(DateTime.now());
    final tomorrow = today.add(const Duration(days: 1));
    final nextWeek = today.add(const Duration(days: 7));
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 7));
    final completed = tasks.where((task) => task.completed).length;
    final overdue = tasks
        .where((task) => !task.completed && task.dueDate.isBefore(today))
        .length;
    final dueToday = tasks
        .where((task) =>
            !task.completed &&
            !task.dueDate.isBefore(today) &&
            task.dueDate.isBefore(tomorrow))
        .length;
    final upcoming = tasks
        .where((task) =>
            !task.completed &&
            !task.dueDate.isBefore(tomorrow) &&
            task.dueDate.isBefore(nextWeek))
        .length;
    final weekTasks = tasks
        .where((task) =>
            !task.dueDate.isBefore(weekStart) && task.dueDate.isBefore(weekEnd))
        .toList();
    final monthTasks = tasks
        .where((task) =>
            task.dueDate.year == today.year &&
            task.dueDate.month == today.month)
        .toList();
    final categoryNames = ['School', 'Personal', 'Work'];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
      children: [
        const Text('Insights',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        Text('A clear view of your workload and progress.',
            style: TextStyle(color: palette.secondary)),
        const SizedBox(height: 20),
        _InsightProgressCard(
            title: 'Overall completion',
            finished: completed,
            total: tasks.length,
            color: palette.primary),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
              child: _InsightCountCard(
                  label: 'Overdue',
                  value: overdue,
                  icon: Icons.priority_high_rounded,
                  color: palette.error)),
          Expanded(
              child: _InsightCountCard(
                  label: 'Due today',
                  value: dueToday,
                  icon: Icons.today_outlined,
                  color: palette.warning)),
        ]),
        Row(children: [
          Expanded(
              child: _InsightCountCard(
                  label: 'Next 7 days',
                  value: upcoming,
                  icon: Icons.event_outlined,
                  color: palette.primary)),
          Expanded(
              child: _InsightCountCard(
                  label: 'Completed',
                  value: completed,
                  icon: Icons.check_circle_outline,
                  color: palette.success)),
        ]),
        const SizedBox(height: 24),
        const Text('Progress by period',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        _InsightProgressCard(
            title: 'This week · due dates',
            finished: weekTasks.where((task) => task.completed).length,
            total: weekTasks.length,
            color: palette.success),
        _InsightProgressCard(
            title: 'This month · due dates',
            finished: monthTasks.where((task) => task.completed).length,
            total: monthTasks.length,
            color: palette.primary),
        const SizedBox(height: 24),
        const Text('By category',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        for (final category in categoryNames)
          _InsightProgressCard(
              title: category,
              finished: tasks
                  .where((task) => task.category == category && task.completed)
                  .length,
              total: tasks.where((task) => task.category == category).length,
              color: category == 'School'
                  ? palette.primary
                  : category == 'Personal'
                      ? palette.success
                      : palette.warning),
        const SizedBox(height: 14),
        Text('Weekly and monthly progress groups tasks by their due date.',
            style: TextStyle(color: palette.secondary, fontSize: 12)),
      ],
    );
  }
}

class _InsightCountCard extends StatelessWidget {
  const _InsightCountCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});
  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = StudifyPalette.of(context);
    return Card(
        child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 23),
        const SizedBox(height: 10),
        Text('$value',
            style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
        Text(label, style: TextStyle(color: palette.secondary, fontSize: 12)),
      ]),
    ));
  }
}

class _InsightProgressCard extends StatelessWidget {
  const _InsightProgressCard(
      {required this.title,
      required this.finished,
      required this.total,
      required this.color});
  final String title;
  final int finished;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = StudifyPalette.of(context);
    final fraction = total == 0 ? 0.0 : finished / total;
    return Card(
        child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Text(title,
                  style: const TextStyle(fontWeight: FontWeight.w700))),
          Text('${(fraction * 100).round()}%',
              style: TextStyle(color: color, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 12),
        LinearProgressIndicator(
            value: fraction,
            minHeight: 8,
            color: color,
            backgroundColor: palette.tint,
            borderRadius: BorderRadius.circular(8)),
        const SizedBox(height: 9),
        Text('$finished of $total completed',
            style: TextStyle(color: palette.secondary, fontSize: 12)),
      ]),
    ));
  }
}
