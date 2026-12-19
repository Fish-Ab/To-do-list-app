import 'package:flutter/material.dart';

void main() => runApp(const TodoApp());

class Todo {
  Todo({
    required this.id,
    required this.title,
    this.note = '',
    this.dueDate,
    this.isDone = false,
  });

  final String id;
  String title;
  String note;
  DateTime? dueDate;
  bool isDone;
}

class TodoApp extends StatefulWidget {
  const TodoApp({super.key});

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  final List<Todo> _todos = [
    Todo(
      id: 'sample-1',
      title: 'Buy groceries',
      note: 'Get fruit, bread, and milk',
      dueDate: DateTime.now().add(const Duration(days: 1)),
    ),
    Todo(
      id: 'sample-2',
      title: 'Read a few pages',
      note: 'Relax with a book before bed',
    ),
  ];

  void _saveTodo(Todo todo) {
    final index = _todos.indexWhere((item) => item.id == todo.id);
    setState(() {
      if (index == -1) {
        _todos.add(todo);
      } else {
        _todos[index] = todo;
      }
    });
  }

  Route<dynamic> _makeRoute(RouteSettings settings) {
    final path = settings.name ?? '/';

    if (path == '/') {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => TodoListScreen(
          todos: _todos,
          onToggle: (todo) => setState(() => todo.isDone = !todo.isDone),
          onDelete: (todo) => setState(() => _todos.remove(todo)),
          onAdd: (context) async {
            final todo = await Navigator.pushNamed<Todo>(context, '/todo/new');
            if (todo != null) _saveTodo(todo);
          },
          onOpen: (context, todo) async {
            final updatedTodo = await Navigator.pushNamed<Todo>(
              context,
              '/todo/${todo.id}',
            );
            if (updatedTodo != null) _saveTodo(updatedTodo);
          },
        ),
      );
    }

    if (path == '/todo/new') {
      return MaterialPageRoute<Todo>(
        settings: settings,
        builder: (_) => TodoDetailScreen(
          todo: null,
          onDelete: () {},
        ),
      );
    }

    if (path.startsWith('/todo/')) {
      final id = path.substring('/todo/'.length);
      Todo? todo;
      for (final item in _todos) {
        if (item.id == id) todo = item;
      }

      if (todo == null) {
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const TodoNotFoundScreen(),
        );
      }

      return MaterialPageRoute<Todo>(
        settings: settings,
        builder: (_) => TodoDetailScreen(
          todo: todo,
          onDelete: () => setState(() => _todos.remove(todo)),
        ),
      );
    }

    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => const TodoNotFoundScreen(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To do list',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6658D3)),
        scaffoldBackgroundColor: const Color(0xFFF7F7FA),
        useMaterial3: true,
      ),
      onGenerateRoute: _makeRoute,
      initialRoute: '/',
    );
  }
}

class TodoListScreen extends StatelessWidget {
  const TodoListScreen({
    required this.todos,
    required this.onToggle,
    required this.onDelete,
    required this.onAdd,
    required this.onOpen,
    super.key,
  });

  final List<Todo> todos;
  final ValueChanged<Todo> onToggle;
  final ValueChanged<Todo> onDelete;
  final ValueChanged<BuildContext> onAdd;
  final void Function(BuildContext, Todo) onOpen;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('To do list')),
      body: todos.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('You have no todos yet.'),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => onAdd(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Add your first todo'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: todos.length,
              itemBuilder: (context, index) {
                final todo = todos[index];
                return Card(
                  child: ListTile(
                    onTap: () => onOpen(context, todo),
                    leading: Checkbox(
                      value: todo.isDone,
                      onChanged: (_) => onToggle(todo),
                    ),
                    title: Text(
                      todo.title,
                      style: TextStyle(
                        decoration:
                            todo.isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: todo.dueDate == null
                        ? null
                        : Text('Due ${formatDate(todo.dueDate!)}'),
                    trailing: IconButton(
                      tooltip: 'Delete todo',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => onDelete(todo),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: todos.isEmpty
          ? null
          : FloatingActionButton(
              onPressed: () => onAdd(context),
              tooltip: 'Add todo',
              child: const Icon(Icons.add),
            ),
    );
  }
}

class TodoDetailScreen extends StatefulWidget {
  const TodoDetailScreen({
    required this.todo,
    required this.onDelete,
    super.key,
  });

  final Todo? todo;
  final VoidCallback onDelete;

  @override
  State<TodoDetailScreen> createState() => _TodoDetailScreenState();
}

class _TodoDetailScreenState extends State<TodoDetailScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  DateTime? _dueDate;

  bool get _canSave => _titleController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.todo?.title ?? '');
    _noteController = TextEditingController(text: widget.todo?.note ?? '');
    _dueDate = widget.todo?.dueDate;
    _titleController.addListener(_titleChanged);
  }

  void _titleChanged() => setState(() {});

  @override
  void dispose() {
    _titleController.removeListener(_titleChanged);
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _chooseDueDate() async {
    final today = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? today,
      firstDate: DateTime(today.year - 5),
      lastDate: DateTime(today.year + 10),
    );
    if (pickedDate != null) setState(() => _dueDate = pickedDate);
  }

  void _save() {
    final todo = widget.todo;
    Navigator.pop(
      context,
      Todo(
        id: todo?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        note: _noteController.text.trim(),
        dueDate: _dueDate,
        isDone: todo?.isDone ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNewTodo = widget.todo == null;

    return Scaffold(
      appBar: AppBar(title: Text(isNewTodo ? 'New todo' : 'Todo details')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'What do you need to do?',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _chooseDueDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(
                _dueDate == null
                    ? 'Choose due date (optional)'
                    : 'Due ${formatDate(_dueDate!)}',
              ),
            ),
            if (_dueDate != null)
              TextButton(
                onPressed: () => setState(() => _dueDate = null),
                child: const Text('Clear due date'),
              ),
            const Spacer(),
            if (!isNewTodo) ...[
              OutlinedButton.icon(
                onPressed: () {
                  widget.onDelete();
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete todo'),
              ),
              const SizedBox(height: 8),
            ],
            FilledButton(
              onPressed: _canSave ? _save : null,
              child: const Text('Save todo'),
            ),
          ],
        ),
      ),
    );
  }
}

class TodoNotFoundScreen extends StatelessWidget {
  const TodoNotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('To do list')),
      body: const Center(child: Text('Todo not found')),
    );
  }
}

String formatDate(DateTime date) => '${date.month}/${date.day}/${date.year}';
