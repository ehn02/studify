part of '../main.dart';

class TaskEditor extends StatefulWidget {
  final PlannerTask? task;
  final List<String> labels;

  const TaskEditor({super.key, this.task, required this.labels});

  @override
  State<TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<TaskEditor> {
  late final TextEditingController titleController;
  late final TextEditingController descriptionController;
  late DateTime dueDate;
  late String category;
  late String priority;
  late String label;
  late bool pinned;
  bool titleError = false;

  static const priorities = [
    'Urgent and Important',
    'Important but Not Urgent',
    'Urgent but Not Important',
    'Neither Urgent nor Important',
  ];

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    titleController = TextEditingController(text: task?.title ?? '');
    descriptionController =
        TextEditingController(text: task?.description ?? '');
    dueDate = task?.dueDate ?? DateTime.now();
    category = task?.category ?? 'School';
    priority = task?.priority ?? priorities[1];
    label = task?.label ??
        (widget.labels.isNotEmpty ? widget.labels.first : 'General');
    pinned = task?.pinned ?? false;
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        18,
        18,
        MediaQuery.of(context).viewInsets.bottom + 18,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.task == null ? 'Add Task' : 'Edit Task',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: titleController,
              onChanged: (_) {
                if (titleError && titleController.text.trim().isNotEmpty) {
                  setState(() => titleError = false);
                }
              },
              decoration: InputDecoration(
                labelText: 'Task title',
                errorText:
                    titleError ? 'Enter a task title to continue.' : null,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: const ['School', 'Personal', 'Work']
                  .map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(value),
                      ))
                  .toList(),
              onChanged: (value) =>
                  setState(() => category = value ?? 'School'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: label,
              decoration: const InputDecoration(labelText: 'Label'),
              items: widget.labels
                  .map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(value),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => label = value ?? 'General'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: priority,
              decoration: const InputDecoration(labelText: 'Priority'),
              items: priorities
                  .map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(value),
                      ))
                  .toList(),
              onChanged: (value) =>
                  setState(() => priority = value ?? priorities[1]),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Deadline'),
              subtitle: Text('${dueDate.month}/${dueDate.day}/${dueDate.year}'),
              leading: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: dueDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => dueDate = picked);
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Pin this task'),
              value: pinned,
              onChanged: (value) => setState(() => pinned = value),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                if (titleController.text.trim().isEmpty) {
                  setState(() => titleError = true);
                  return;
                }

                final result = PlannerTask(
                  id: widget.task?.id ??
                      DateTime.now().microsecondsSinceEpoch.toString(),
                  title: titleController.text.trim(),
                  description: descriptionController.text.trim(),
                  category: category,
                  priority: priority,
                  label: label,
                  dueDate: dueDate,
                  pinned: pinned,
                  completed: widget.task?.completed ?? false,
                );

                Navigator.pop(context, result);
              },
              child: const Text('Save Task'),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
