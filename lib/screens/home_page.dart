part of '../main.dart';

class HomePage extends StatefulWidget {
  final String userName;
  final String email;
  final void Function(Color, bool) onAppearanceChanged;
  final bool darkMode;
  final Color selectedColor;

  const HomePage({
    super.key,
    required this.userName,
    required this.email,
    required this.onAppearanceChanged,
    required this.darkMode,
    required this.selectedColor,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late final AnimationController pageTransitionController;
  late final AnimationController darkModeIconController;
  Uint8List? profilePhoto;
  final List<PlannerTask> tasks = [];
  final List<String> labels = ['General', 'Assignment', 'Exam', 'Personal'];
  int selectedPage = 0;
  int previousPage = 0;
  String searchText = '';
  late bool darkMode;
  late Color selectedColor;
  DateTime selectedDate = DateTime.now();

  static const priorities = [
    'Urgent and Important',
    'Important but Not Urgent',
    'Urgent but Not Important',
    'Neither Urgent nor Important',
  ];

  @override
  void initState() {
    super.initState();
    pageTransitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
      value: 1,
      animationBehavior: AnimationBehavior.preserve,
    );
    darkModeIconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
      animationBehavior: AnimationBehavior.preserve,
    );
    darkMode = widget.darkMode;
    selectedColor = widget.selectedColor;
    loadTasks();
    loadProfilePhoto();
  }

  @override
  void dispose() {
    pageTransitionController.dispose();
    darkModeIconController.dispose();
    super.dispose();
  }

  Future<void> loadProfilePhoto() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded =
        prefs.getString(LocalAccount.dataKey(widget.email, 'photo')) ??
            prefs.getString('profile_photo_${widget.email}');
    if (encoded == null) return;
    try {
      final bytes = base64Decode(encoded);
      if (mounted) setState(() => profilePhoto = bytes);
    } catch (_) {}
  }

  Future<void> pickProfilePhoto() async {
    try {
      final photo = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          maxWidth: 640,
          maxHeight: 640,
          imageQuality: 75);
      if (photo == null) return;
      final bytes = await photo.readAsBytes();
      if (bytes.length > 2 * 1024 * 1024) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Choose a photo smaller than 2 MB.')));
        }
        return;
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          LocalAccount.dataKey(widget.email, 'photo'), base64Encode(bytes));
      if (mounted) setState(() => profilePhoto = bytes);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not open your photo library.')));
      }
    }
  }

  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(LocalAccount.dataKey(widget.email, 'tasks'));
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw) as List;
        tasks.addAll(decoded.map(
            (item) => PlannerTask.fromJson(Map<String, dynamic>.from(item))));
      } catch (_) {}
    }
    final savedLabels =
        prefs.getStringList(LocalAccount.dataKey(widget.email, 'labels'));
    if (savedLabels != null && savedLabels.isNotEmpty) {
      labels
        ..clear()
        ..addAll(savedLabels);
    }
    if (mounted) setState(() {});
  }

  Future<void> saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      LocalAccount.dataKey(widget.email, 'tasks'),
      jsonEncode(tasks.map((task) => task.toJson()).toList()),
    );
    await prefs.setStringList(
        LocalAccount.dataKey(widget.email, 'labels'), labels);
  }

  List<PlannerTask> get filteredTasks {
    final query = searchText.toLowerCase();
    final result = tasks.where((task) {
      return task.title.toLowerCase().contains(query) ||
          task.description.toLowerCase().contains(query) ||
          task.label.toLowerCase().contains(query);
    }).toList();

    result.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return a.dueDate.compareTo(b.dueDate);
    });
    return result;
  }

  String formatDate(DateTime date) => '${date.month}/${date.day}/${date.year}';

  Future<void> openTaskEditor([PlannerTask? task]) async {
    final result = await Navigator.of(context).push<PlannerTask>(
      _TaskEditorRoute(
        task: task,
        labels: labels,
      ),
    );

    if (result == null) return;
    final index = tasks.indexWhere((item) => item.id == result.id);
    if (index == -1) {
      tasks.add(result);
    } else {
      tasks[index] = result;
    }
    await saveTasks();
    if (mounted) setState(() {});
  }

  Future<void> deleteTask(PlannerTask task) async {
    tasks.removeWhere((item) => item.id == task.id);
    await saveTasks();
    if (mounted) setState(() {});
  }

  Future<void> toggleComplete(PlannerTask task, bool? value) async {
    final justCompleted = !task.completed && value == true;
    setState(() => task.completed = value ?? false);
    if (justCompleted) {
      Confetti.launch(
        context,
        options: ConfettiOptions(
          particleCount: 120,
          spread: 85,
          startVelocity: 35,
          y: 0.45,
          particleDuration: const Duration(seconds: 2),
          colors: [
            darkMode ? StudifyPalette.themeColors.values.first : selectedColor,
            Colors.amber,
            Colors.pinkAccent,
            Colors.greenAccent
          ],
        ),
      );
    }
    await saveTasks();
  }

  Future<void> togglePin(PlannerTask task) async {
    task.pinned = !task.pinned;
    await saveTasks();
    if (mounted) setState(() {});
  }

  void showTaskDetails(PlannerTask task) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(task.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                  'Description: ${task.description.isEmpty ? 'None' : task.description}'),
              const SizedBox(height: 8),
              Text('Category: ${task.category}'),
              Text('Label: ${task.label}'),
              Text('Priority: ${task.priority}'),
              Text('Deadline: ${formatDate(task.dueDate)}'),
              Text('Status: ${task.completed ? 'Completed' : 'Pending'}'),
              Text('Pinned: ${task.pinned ? 'Yes' : 'No'}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              openTaskEditor(task);
            },
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  Widget taskCard(PlannerTask task) {
    final palette = StudifyPalette.of(context);
    final dueSoon = task.dueDate.difference(DateTime.now()).inDays <= 2;
    final overdue = task.dueDate.isBefore(DateTime.now()) && !task.completed;
    final statusColor = task.completed
        ? palette.success
        : overdue
            ? palette.error
            : dueSoon
                ? palette.warning
                : palette.secondary;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: Checkbox(
          value: task.completed,
          onChanged: (value) => toggleComplete(task, value),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: task.completed ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          '${task.category} • ${task.label}  ·  Due ${formatDate(task.dueDate)}',
          style: TextStyle(
              color: statusColor, fontSize: 12, fontWeight: FontWeight.w600),
        ),
        isThreeLine: false,
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') openTaskEditor(task);
            if (value == 'delete') deleteTask(task);
            if (value == 'pin') togglePin(task);
            if (value == 'details') showTaskDetails(task);
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'details', child: Text('Details')),
            const PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(
              value: 'pin',
              child: Text(task.pinned ? 'Unpin' : 'Pin'),
            ),
            const PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
        onTap: () => showTaskDetails(task),
      ),
    );
  }

  Widget dashboardPage() {
    final pending = tasks.where((task) => !task.completed).length;
    final completed = tasks.where((task) => task.completed).length;
    final today = tasks.where((task) {
      return !task.completed &&
          task.dueDate.year == DateTime.now().year &&
          task.dueDate.month == DateTime.now().month &&
          task.dueDate.day == DateTime.now().day;
    }).toList();

    final progress = tasks.isEmpty ? 0.0 : completed / tasks.length;
    return ListView(
      padding: const EdgeInsets.only(top: 20, bottom: 100),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('YOUR SPACE',
                style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.7)),
            const SizedBox(height: 8),
            Text('Good to see you, ${widget.userName.split(' ').first} 👋',
                style:
                    const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            Text('One step at a time. You’ve got this.',
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: StudifyPalette.of(context).primary,
                  borderRadius: BorderRadius.circular(24)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Your progress',
                        style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Text('${(progress * 100).round()}% complete',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 16),
                    LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: Colors.white30,
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8)),
                    const SizedBox(height: 10),
                    Text('$completed of ${tasks.length} tasks finished',
                        style: const TextStyle(color: Colors.white70)),
                  ]),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: summaryCard('To do', pending, Icons.bolt_rounded)),
          Expanded(
              child: summaryCard(
                  'Done', completed, Icons.check_circle_outline_rounded)),
        ]),
        const Padding(
            padding: EdgeInsets.fromLTRB(20, 22, 20, 8),
            child: Text('Due today',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800))),
        if (today.isEmpty)
          const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Text('Nothing due today. Enjoy the breathing room!')),
        ...today.map(taskCard),
        const Padding(
            padding: EdgeInsets.fromLTRB(20, 22, 20, 8),
            child: Text('Coming up',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800))),
        ...filteredTasks
            .where((task) =>
                !task.completed && task.dueDate.isAfter(DateTime.now()))
            .take(5)
            .map(taskCard),
      ],
    );
  }

  Widget summaryCard(String title, int count, IconData icon) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 28),
            const SizedBox(height: 8),
            Text('$count',
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(title),
          ],
        ),
      ),
    );
  }

  Widget tasksPage() {
    final palette = StudifyPalette.of(context);
    final activeTasks = filteredTasks.where((task) => !task.completed).toList();
    final completedTasks =
        filteredTasks.where((task) => task.completed).toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Search tasks, labels, or descriptions',
          ),
          onChanged: (value) => setState(() => searchText = value),
        ),
      ),
      Expanded(
          child: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Row(children: [
              const Expanded(
                  child: Text('To do',
                      style: TextStyle(
                          fontSize: 21, fontWeight: FontWeight.w800))),
              Text('${activeTasks.length} tasks',
                  style: TextStyle(color: palette.secondary)),
            ]),
          ),
          if (activeTasks.isEmpty)
            Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Text(
                    searchText.isEmpty
                        ? 'All clear! Add a task with the + button.'
                        : 'No active tasks match your search.',
                    style: TextStyle(color: palette.secondary))),
          ...activeTasks.map(taskCard),
          const SizedBox(height: 18),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              key: const PageStorageKey('completed-tasks'),
              shape: const Border(),
              collapsedShape: const Border(),
              backgroundColor: palette.surface,
              collapsedBackgroundColor: palette.surface,
              leading: Icon(Icons.check_circle_outline, color: palette.success),
              title: const Text('Completed',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              subtitle: Text('${completedTasks.length} finished',
                  style: TextStyle(color: palette.secondary)),
              children: completedTasks.isEmpty
                  ? [
                      Padding(
                          padding: const EdgeInsets.all(18),
                          child: Text(
                              searchText.isEmpty
                                  ? 'Completed tasks will appear here.'
                                  : 'No completed tasks match your search.',
                              style: TextStyle(color: palette.secondary)))
                    ]
                  : completedTasks.map(taskCard).toList(),
            ),
          ),
        ],
      )),
    ]);
  }

  Widget matrixPage() {
    final palette = StudifyPalette.of(context);
    final activeTasks = tasks.where((task) => !task.completed).toList();
    final accents = [
      palette.error,
      palette.primary,
      palette.warning,
      palette.success
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 90),
      children: [
        const Text('Priority Matrix',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text('Focus on the work that matters most.',
            style: TextStyle(color: palette.secondary)),
        const SizedBox(height: 18),
        for (int i = 0; i < priorities.length; i++)
          Card(
              child: Padding(
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                        color: accents[i], shape: BoxShape.circle)),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(priorities[i],
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15))),
                Text(
                    '${activeTasks.where((task) => task.priority == priorities[i]).length}',
                    style: TextStyle(color: palette.secondary)),
              ]),
              const SizedBox(height: 8),
              ...activeTasks
                  .where((task) => task.priority == priorities[i])
                  .map((task) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: Icon(Icons.circle_outlined, color: accents[i]),
                      title: Text(task.title),
                      subtitle: Text(formatDate(task.dueDate),
                          style: TextStyle(color: palette.secondary)),
                      onTap: () => showTaskDetails(task))),
              if (!activeTasks.any((task) => task.priority == priorities[i]))
                Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('No tasks here yet.',
                        style: TextStyle(color: palette.secondary))),
            ]),
          )),
      ],
    );
  }

  Widget calendarPage() {
    final dayTasks = tasks.where((task) {
      return task.dueDate.year == selectedDate.year &&
          task.dueDate.month == selectedDate.month &&
          task.dueDate.day == selectedDate.day;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Padding(
          padding: EdgeInsets.all(8),
          child: Text('Calendar',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ),
        CalendarDatePicker(
          initialDate: selectedDate,
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
          onDateChanged: (date) => setState(() => selectedDate = date),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text('Tasks for ${formatDate(selectedDate)}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        if (dayTasks.length > 1)
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Several tasks are scheduled for this date.'),
            subtitle: Text('Check their deadlines to avoid conflicts.'),
          ),
        if (dayTasks.isEmpty)
          const ListTile(title: Text('No tasks for this date.')),
        ...dayTasks.map(taskCard),
      ],
    );
  }

  Widget insightsPage() => InsightsContent(tasks: tasks);

  Future<void> addLabel() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add custom label'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Enter label name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty && !labels.contains(result)) {
      setState(() => labels.add(result));
      await saveTasks();
    }
    controller.dispose();
  }

  Widget profilePage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
            child: GestureDetector(
          onTap: pickProfilePhoto,
          child: Stack(clipBehavior: Clip.none, children: [
            CircleAvatar(
                radius: 46,
                backgroundImage:
                    profilePhoto == null ? null : MemoryImage(profilePhoto!),
                child: profilePhoto == null
                    ? const Icon(Icons.person_outline, size: 44)
                    : null),
            Positioned(
                right: -4,
                bottom: -4,
                child: CircleAvatar(
                    radius: 16,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: const Icon(Icons.camera_alt_outlined,
                        color: Colors.white, size: 17))),
          ]),
        )),
        Center(
            child: TextButton.icon(
                onPressed: pickProfilePhoto,
                icon: const Icon(Icons.upload_outlined),
                label: const Text('Upload profile photo'))),
        const SizedBox(height: 10),
        Center(
          child: Text(widget.userName,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        Center(child: Text(widget.email)),
        const SizedBox(height: 20),
        SwitchListTile(
          title: const Text('Dark mode'),
          secondary: AnimatedBuilder(
            animation: darkModeIconController,
            builder: (context, _) => Transform.rotate(
              angle: darkModeIconController.value * 2 * pi,
              child: Icon(darkMode
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined),
            ),
          ),
          value: darkMode,
          onChanged: (value) {
            setState(() => darkMode = value);
            darkModeIconController.forward(from: 0);
            widget.onAppearanceChanged(selectedColor, value);
          },
        ),
        Card(
            child: ListTile(
          leading: const Icon(Icons.palette_outlined),
          title: const Text('Theme'),
          subtitle: Text(darkMode
              ? 'Available in light mode'
              : StudifyPalette.themeColors.entries
                  .firstWhere((entry) => entry.value == selectedColor)
                  .key),
          trailing: const Icon(Icons.chevron_right),
          onTap: darkMode ? null : _showThemeSettings,
        )),
        Card(
            child: ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('About Studify'),
          subtitle: const Text('Features, privacy, and version'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            _PreservedPageRoute<void>(
              pageBuilder: (_, __, ___) => const AboutPage(),
              transitionsBuilder: (_, animation, __, child) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.28, 0),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  )),
                  child: child,
                ),
              ),
            ),
          ),
        )),
        const Divider(),
        const Text('Custom Labels',
            style: TextStyle(fontWeight: FontWeight.bold)),
        ...labels.map((label) => ListTile(
              title: Text(label),
              leading: const Icon(Icons.label_outline),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: labels.length <= 1
                    ? null
                    : () async {
                        setState(() => labels.remove(label));
                        await saveTasks();
                      },
              ),
            )),
        OutlinedButton.icon(
          onPressed: addLabel,
          icon: const Icon(Icons.add),
          label: const Text('Add label'),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Logout'),
          onTap: () async {
            final confirmed = await Navigator.of(context).push<bool>(
              _PreservedPageRoute<bool>(
                opaque: false,
                barrierDismissible: true,
                barrierColor: Colors.black54,
                pageBuilder: (dialogContext, _, __) => Center(
                    child: Theme(
                  data: ThemeData.light(useMaterial3: true).copyWith(
                    colorScheme: ColorScheme.fromSeed(
                        seedColor: const Color(0xFF0066FF)),
                    dialogTheme:
                        const DialogThemeData(backgroundColor: Colors.white),
                  ),
                  child: AlertDialog(
                    backgroundColor: Colors.white,
                    surfaceTintColor: Colors.transparent,
                    title: const Text('Log out?'),
                    content: const Text(
                        'You can sign in again to see your saved tasks.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        child: const Text('Log out'),
                      ),
                    ],
                  ),
                )),
                transitionsBuilder: (_, animation, __, child) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.88, end: 1).animate(
                      CurvedAnimation(
                          parent: animation, curve: Curves.easeOutCubic),
                    ),
                    child: child,
                  ),
                ),
              ),
            );
            if (confirmed != true || !mounted) return;
            final prefs = await SharedPreferences.getInstance();
            await prefs.remove(LocalAccount.sessionKey);
            if (!mounted) return;
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => Theme(
                  data: _appTheme(
                      darkMode, StudifyPalette.themeColors.values.first),
                  child: LoginPage(
                    onAppearanceChanged: widget.onAppearanceChanged,
                    darkMode: darkMode,
                    selectedColor: selectedColor,
                  ),
                ),
              ),
              (route) => false,
            );
          },
        ),
      ],
    );
  }

  void _showThemeSettings() {
    Navigator.of(context).push<void>(_PreservedPageRoute<void>(
      opaque: false,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      pageBuilder: (sheetContext, _, __) => Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.7,
          ),
          child: Material(
            color: Theme.of(sheetContext).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Theme',
                          style: Theme.of(context).textTheme.titleLarge),
                      const Text('App color theme'),
                      ...StudifyPalette.themeColors.entries.map(
                        (entry) => ListTile(
                          leading: CircleAvatar(
                              radius: 14, backgroundColor: entry.value),
                          title: Text(entry.key),
                          trailing: selectedColor == entry.value
                              ? const Icon(Icons.check_circle)
                              : null,
                          onTap: () {
                            setState(() => selectedColor = entry.value);
                            widget.onAppearanceChanged(selectedColor, darkMode);
                            Navigator.pop(sheetContext);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      transitionsBuilder: (_, animation, __, child) => SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
            .animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      dashboardPage(),
      tasksPage(),
      matrixPage(),
      calendarPage(),
      insightsPage(),
      profilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Image.asset('assets/branding/studify-logo-text.png',
            height: 36, width: 128, fit: BoxFit.contain),
      ),
      body: Stack(children: [
        SafeArea(
          child: AnimatedBuilder(
            animation: pageTransitionController,
            child: KeyedSubtree(
              key: ValueKey<int>(selectedPage),
              child: pages[selectedPage],
            ),
            builder: (context, child) {
              final progress =
                  Curves.easeOutCubic.transform(pageTransitionController.value);
              final direction = selectedPage >= previousPage ? 1.0 : -1.0;
              return Opacity(
                opacity: progress,
                child: Transform.translate(
                  offset: Offset(
                      (1 - progress) *
                          direction *
                          MediaQuery.sizeOf(context).width *
                          0.35,
                      0),
                  child: child,
                ),
              );
            },
          ),
        ),
      ]),
      floatingActionButton: selectedPage == 0 || selectedPage == 1
          ? FloatingActionButton(
              onPressed: () => openTaskEditor(),
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedPage,
        onDestinationSelected: (index) {
          if (index == selectedPage) return;
          setState(() {
            previousPage = selectedPage;
            selectedPage = index;
          });
          pageTransitionController.forward(from: 0);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.checklist), label: 'Tasks'),
          NavigationDestination(icon: Icon(Icons.grid_view), label: 'Matrix'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month), label: 'Calendar'),
          NavigationDestination(icon: Icon(Icons.insights), label: 'Insights'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
