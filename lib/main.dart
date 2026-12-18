import 'package:flutter/material.dart';

void main() {
  runApp(const DaylistApp());
}

class DaylistApp extends StatefulWidget {
  const DaylistApp({super.key});

  @override
  State<DaylistApp> createState() => _DaylistAppState();
}

class _DaylistAppState extends State<DaylistApp> {
  late final TaskStore _store;

  @override
  void initState() {
    super.initState();
    _store = TaskStore();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF20233A);
    const violet = Color(0xFF6C63FF);

    return MaterialApp(
      title: 'Daylist',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F7FB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: violet,
          primary: violet,
          secondary: const Color(0xFFFFB36B),
          surface: Colors.white,
        ),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F7FB),
          foregroundColor: ink,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFEDEDF4)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: violet, width: 1.5),
          ),
        ),
      ),
      onGenerateRoute: (settings) {
        if (settings.name == '/new-task') {
          return PageRouteBuilder<void>(
            settings: settings,
            transitionDuration: const Duration(milliseconds: 360),
            pageBuilder: (context, animation, secondaryAnimation) =>
                TaskFormScreen(store: _store),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              final curved = CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              );
              return FadeTransition(
                opacity: curved,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.06),
                    end: Offset.zero,
                  ).animate(curved),
                  child: child,
                ),
              );
            },
          );
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => TaskHomeScreen(store: _store),
        );
      },
      home: TaskHomeScreen(store: _store),
    );
  }
}

class Task {
  const Task({
    required this.id,
    required this.title,
    required this.note,
    required this.category,
    required this.dueDate,
    this.isDone = false,
  });

  final String id;
  final String title;
  final String note;
  final String category;
  final DateTime dueDate;
  final bool isDone;

  Task copyWith({bool? isDone}) => Task(
        id: id,
        title: title,
        note: note,
        category: category,
        dueDate: dueDate,
        isDone: isDone ?? this.isDone,
      );
}

/// Shared app state. Screens subscribe with AnimatedBuilder and rebuild on updates.
class TaskStore extends ChangeNotifier {
  TaskStore()
      : _tasks = [
          Task(
            id: '1',
            title: 'Plan the week',
            note: 'Set priorities and block focus time',
            category: 'Personal',
            dueDate: DateTime.now(),
          ),
          Task(
            id: '2',
            title: 'Review project brief',
            note: 'Add feedback for the design team',
            category: 'Work',
            dueDate: DateTime.now(),
          ),
          Task(
            id: '3',
            title: 'Pick up groceries',
            note: 'Oat milk, berries, and fresh bread',
            category: 'Errands',
            dueDate: DateTime.now(),
          ),
          Task(
            id: '4',
            title: 'Read for 20 minutes',
            note: 'A little progress adds up',
            category: 'Personal',
            dueDate: DateTime.now(),
            isDone: true,
          ),
        ];

  final List<Task> _tasks;
  List<Task> get tasks => List.unmodifiable(_tasks);

  int get completedCount => _tasks.where((task) => task.isDone).length;

  void addTask({
    required String title,
    required String note,
    required String category,
    required DateTime dueDate,
  }) {
    _tasks.insert(
      0,
      Task(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        note: note,
        category: category,
        dueDate: dueDate,
      ),
    );
    notifyListeners();
  }

  void toggleTask(String id) {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index < 0) return;
    _tasks[index] = _tasks[index].copyWith(isDone: !_tasks[index].isDone);
    notifyListeners();
  }

  void removeTask(String id) {
    _tasks.removeWhere((task) => task.id == id);
    notifyListeners();
  }
}

class TaskHomeScreen extends StatefulWidget {
  const TaskHomeScreen({required this.store, super.key});

  final TaskStore store;

  @override
  State<TaskHomeScreen> createState() => _TaskHomeScreenState();
}

class _TaskHomeScreenState extends State<TaskHomeScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateLabel = _weekday(now.weekday).toUpperCase() +
        ', ${_month(now.month).toUpperCase()} ${now.day}';

    return Scaffold(
      body: SafeArea(
        child: AnimatedBuilder(
          animation: widget.store,
          builder: (context, _) {
            final visibleTasks = widget.store.tasks.where((task) {
              if (_filter == 'Active') return !task.isDone;
              if (_filter == 'Done') return task.isDone;
              return true;
            }).toList();

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'daylist',
                            style: TextStyle(
                              color: Color(0xFF24263B),
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                            ),
                          ),
                        ),
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE9E7FF),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(
                            Icons.wb_sunny_rounded,
                            color: Color(0xFF6C63FF),
                            size: 21,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      dateLabel,
                      style: const TextStyle(
                        color: Color(0xFF898B9D),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.6,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 7, 24, 20),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Expanded(
                          child: Text(
                            'Make today\ncount.',
                            style: TextStyle(
                              color: Color(0xFF24263B),
                              fontSize: 34,
                              height: 1.08,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1.6,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Text(
                            '${widget.store.tasks.length} tasks',
                            style: const TextStyle(
                              color: Color(0xFF8A8B9A),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    child: _ProgressCard(
                      completed: widget.store.completedCount,
                      total: widget.store.tasks.length,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 27, 24, 14),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Your tasks',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF25273B),
                            ),
                          ),
                        ),
                        for (final option in ['All', 'Active', 'Done'])
                          Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: _FilterChip(
                              label: option,
                              selected: _filter == option,
                              onTap: () => setState(() => _filter = option),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (visibleTasks.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyState(filter: _filter),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 110),
                    sliver: SliverList.builder(
                      itemCount: visibleTasks.length,
                      itemBuilder: (context, index) {
                        final task = visibleTasks[index];
                        return Padding(
                          key: ValueKey(task.id),
                          padding: const EdgeInsets.only(bottom: 11),
                          child: Dismissible(
                            key: ValueKey('dismiss-${task.id}'),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) => widget.store.removeTask(task.id),
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 24),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFE8E6),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                color: Color(0xFFD95650),
                              ),
                            ),
                            child: _TaskCard(
                              task: task,
                              onToggle: () => widget.store.toggleTask(task.id),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pushNamed('/new-task'),
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
        elevation: 5,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'New task',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : completed / total;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF756CFF), Color(0xFF6258E8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C63FF).withAlpha(56),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Daily progress',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      completed == total && total > 0
                          ? 'Everything is checked off. Nice work!'
                          : 'You’re doing great. Keep it up!',
                      style: TextStyle(
                        color: Colors.white.withAlpha(194),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: animation,
                  child: child,
                ),
                child: Text(
                  '${(progress * 100).round()}%',
                  key: ValueKey(progress),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 7,
                backgroundColor: Colors.white.withAlpha(59),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '$completed of $total tasks completed',
            style: TextStyle(
              color: Colors.white.withAlpha(209),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEAE8FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? const Color(0xFF6258E8)
                : const Color(0xFF9293A2),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.onToggle});

  final Task task;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final categoryColor = _categoryColor(task.category);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.fromLTRB(14, 15, 15, 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: task.isDone ? const Color(0xFFF0EFF8) : Colors.white,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080E1432),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 25,
              height: 25,
              decoration: BoxDecoration(
                color: task.isDone ? const Color(0xFF6C63FF) : Colors.white,
                border: Border.all(
                  color: task.isDone
                      ? const Color(0xFF6C63FF)
                      : const Color(0xFFD9D9E5),
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(9),
              ),
              child: task.isDone
                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 17)
                  : null,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 180),
                  style: TextStyle(
                    color: task.isDone
                        ? const Color(0xFF9B9CA9)
                        : const Color(0xFF2C2E41),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    decoration: task.isDone ? TextDecoration.lineThrough : null,
                  ),
                  child: Text(task.title),
                ),
                const SizedBox(height: 5),
                Text(
                  task.note,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF9899A7),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: categoryColor.withAlpha(28),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    task.category,
                    style: TextStyle(
                      color: categoryColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.drag_indicator_rounded,
              color: Color(0xFFD0D0DB), size: 20),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filter});

  final String filter;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: const Color(0xFFEAE8FF),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(Icons.checklist_rounded,
                  color: Color(0xFF6C63FF), size: 30),
            ),
            const SizedBox(height: 16),
            Text(
              filter == 'Done' ? 'No completed tasks yet' : 'All caught up!',
              style: const TextStyle(
                color: Color(0xFF2C2E41),
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add a task when something new comes up.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF9293A2), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({required this.store, super.key});

  final TaskStore store;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();
  String _category = 'Personal';
  DateTime _dueDate = DateTime.now();

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF6C63FF),
            onPrimary: Colors.white,
            onSurface: Color(0xFF24263B),
          ),
        ),
        child: child!,
      ),
    );
    if (selected != null) setState(() => _dueDate = selected);
  }

  void _saveTask() {
    if (!_formKey.currentState!.validate()) return;
    widget.store.addTask(
      title: _titleController.text.trim(),
      note: _noteController.text.trim().isEmpty
          ? 'No notes added'
          : _noteController.text.trim(),
      category: _category,
      dueDate: _dueDate,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
        ),
        title: const Text(
          'New task',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 30),
            children: [
              const Text(
                'What needs\nto get done?',
                style: TextStyle(
                  color: Color(0xFF24263B),
                  fontSize: 32,
                  height: 1.12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.3,
                ),
              ),
              const SizedBox(height: 28),
              const _FieldLabel('TASK NAME'),
              const SizedBox(height: 9),
              TextFormField(
                controller: _titleController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'e.g. Call the dentist'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Please add a task name'
                    : null,
              ),
              const SizedBox(height: 22),
              const _FieldLabel('NOTES (OPTIONAL)'),
              const SizedBox(height: 9),
              TextFormField(
                controller: _noteController,
                textCapitalization: TextCapitalization.sentences,
                minLines: 3,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Add a little more detail...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 22),
              const _FieldLabel('CATEGORY'),
              const SizedBox(height: 11),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                children: ['Personal', 'Work', 'Errands'].map((category) {
                  final selected = category == _category;
                  final color = _categoryColor(category);
                  return ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    onSelected: (_) => setState(() => _category = category),
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      color: selected ? color : const Color(0xFF77798A),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                    backgroundColor: Colors.white,
                    selectedColor: color.withAlpha(31),
                    side: BorderSide(
                      color: selected ? color.withAlpha(38) : const Color(0xFFEDEDF4),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),
              const _FieldLabel('DUE DATE'),
              const SizedBox(height: 9),
              InkWell(
                onTap: _selectDate,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 17),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEDEDF4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded,
                          size: 18, color: Color(0xFF6C63FF)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${_month(_dueDate.month)} ${_dueDate.day}, ${_dueDate.year}',
                          style: const TextStyle(
                            color: Color(0xFF34364A),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down_rounded,
                          color: Color(0xFF9293A2)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 34),
              SizedBox(
                height: 56,
                child: FilledButton.icon(
                  onPressed: _saveTask,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text(
                    'Add to my list',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF9293A2),
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
      ),
    );
  }
}

Color _categoryColor(String category) {
  switch (category) {
    case 'Work':
      return const Color(0xFF4F8EDE);
    case 'Errands':
      return const Color(0xFFE69A43);
    default:
      return const Color(0xFF8B70D6);
  }
}

String _weekday(int weekday) => const [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ][weekday - 1];

String _month(int month) => const [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ][month - 1];
