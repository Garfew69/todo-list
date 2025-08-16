import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

void main() {
  runApp(const MyApp());
}

// --- Model Todo ---
class Todo {
  String title;
  bool isDone;
  DateTime createdAt;
  DateTime? dueDate;

  Todo({required this.title, this.isDone = false, DateTime? createdAt, this.dueDate})
      : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'isDone': isDone,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
    };
  }

  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      title: map['title'],
      isDone: map['isDone'],
      createdAt: DateTime.parse(map['createdAt']),
      dueDate: map['dueDate'] != null ? DateTime.parse(map['dueDate']) : null,
    );
  }
}

// --- Main App ---
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo Web App',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: Colors.grey[100],
        cardColor: Colors.white,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        buttonTheme: const ButtonThemeData(buttonColor: Colors.teal),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: Colors.grey[900],
        cardColor: Colors.grey[800],
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey[800],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        buttonTheme: const ButtonThemeData(buttonColor: Colors.teal),
      ),
      home: AuthCheck(toggleTheme: _toggleTheme),
    );
  }
}

// --- AuthCheck ---
class AuthCheck extends StatefulWidget {
  final VoidCallback toggleTheme;
  const AuthCheck({super.key, required this.toggleTheme});

  @override
  State<AuthCheck> createState() => _AuthCheckState();
}

class _AuthCheckState extends State<AuthCheck> {
  String? _user;

  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final user = prefs.getString('loggedInUser');
    setState(() {
      _user = user;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_user != null) {
      return TodoListPage(username: _user!, toggleTheme: widget.toggleTheme);
    } else {
      return LoginPage(toggleTheme: widget.toggleTheme);
    }
  }
}

// --- Login Page ---
class LoginPage extends StatefulWidget {
  final VoidCallback toggleTheme;
  const LoginPage({super.key, required this.toggleTheme});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  String _error = "";

  Future<void> _login() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString('users') ?? '{}';
    final Map users = jsonDecode(usersJson);

    final username = _userController.text.trim();
    final password = _passController.text.trim();

    if (users[username] != null && users[username] == password) {
      await prefs.setString('loggedInUser', username);
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => TodoListPage(
                  username: username, toggleTheme: widget.toggleTheme)));
    } else {
      setState(() {
        _error = "ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง";
      });
    }
  }

  void _goSignup() {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => SignupPage(toggleTheme: widget.toggleTheme)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Login"),
        actions: [
          IconButton(
              onPressed: widget.toggleTheme, icon: const Icon(Icons.brightness_6))
        ],
      ),
      body: Center(
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _userController,
                  decoration: const InputDecoration(labelText: "Username"),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passController,
                  decoration: const InputDecoration(labelText: "Password"),
                  obscureText: true,
                ),
                const SizedBox(height: 12),
                if (_error.isNotEmpty)
                  Text(_error, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 12),
                ElevatedButton(onPressed: _login, child: const Text("Login")),
                TextButton(onPressed: _goSignup, child: const Text("สมัครสมาชิก"))
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- Signup Page ---
class SignupPage extends StatefulWidget {
  final VoidCallback toggleTheme;
  const SignupPage({super.key, required this.toggleTheme});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  String _error = "";

  Future<void> _signup() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString('users') ?? '{}';
    final Map users = jsonDecode(usersJson);

    final username = _userController.text.trim();
    final password = _passController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      setState(() {
        _error = "กรุณากรอกข้อมูลให้ครบ";
      });
      return;
    }

    if (users[username] != null) {
      setState(() {
        _error = "ชื่อผู้ใช้นี้มีอยู่แล้ว";
      });
      return;
    }

    users[username] = password;
    await prefs.setString('users', jsonEncode(users));
    await prefs.setString('loggedInUser', username);

    Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (_) =>
                TodoListPage(username: username, toggleTheme: widget.toggleTheme)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Signup"),
        actions: [
          IconButton(
              onPressed: widget.toggleTheme, icon: const Icon(Icons.brightness_6))
        ],
      ),
      body: Center(
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _userController,
                  decoration: const InputDecoration(labelText: "Username"),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passController,
                  decoration: const InputDecoration(labelText: "Password"),
                  obscureText: true,
                ),
                const SizedBox(height: 12),
                if (_error.isNotEmpty)
                  Text(_error, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 12),
                ElevatedButton(onPressed: _signup, child: const Text("สมัครสมาชิก")),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- Todo List Page ---
class TodoListPage extends StatefulWidget {
  final String username;
  final VoidCallback toggleTheme;
  const TodoListPage({super.key, required this.username, required this.toggleTheme});

  @override
  State<TodoListPage> createState() => _TodoListPageState();
}

class _TodoListPageState extends State<TodoListPage> {
  List<Todo> _todos = [];
  final TextEditingController _controller = TextEditingController();
  DateTime? _selectedDateTime;

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final String? todosJson = prefs.getString('todos_${widget.username}');
    if (todosJson != null) {
      final List decoded = jsonDecode(todosJson);
      setState(() {
        _todos = decoded.map((e) => Todo.fromMap(e)).toList();
        _sortTodos();
      });
    }
  }

  Future<void> _saveTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> todosMap = _todos.map((e) => e.toMap()).toList();
    await prefs.setString('todos_${widget.username}', jsonEncode(todosMap));
  }

  void _addTodo() {
    if (_controller.text.isEmpty) return;
    final todo = Todo(title: _controller.text, dueDate: _selectedDateTime);
    setState(() {
      _todos.add(todo);
      _controller.clear();
      _selectedDateTime = null;
      _sortTodos();
    });
    _saveTodos();
  }

  void _toggleDone(int index) {
    setState(() {
      _todos[index].isDone = !_todos[index].isDone;
    });
    _saveTodos();
  }

  void _deleteTodo(int index) {
    setState(() {
      _todos.removeAt(index);
    });
    _saveTodos();
  }

  void _pickDateTime() async {
    DateTime? date = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime.now(),
        lastDate: DateTime(2100));
    if (date != null) {
      TimeOfDay? time =
          await showTimePicker(context: context, initialTime: TimeOfDay.now());
      if (time != null) {
        setState(() {
          _selectedDateTime =
              DateTime(date.year, date.month, date.day, time.hour, time.minute);
        });
      }
    }
  }

  void _sortTodos() {
    _todos.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  String _formatDate(DateTime date) => DateFormat('dd/MM/yyyy HH:mm').format(date);

  Future<void> _signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('loggedInUser');
    Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (_) => LoginPage(toggleTheme: widget.toggleTheme)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Todo - ${widget.username}"),
        actions: [
          IconButton(onPressed: widget.toggleTheme, icon: const Icon(Icons.brightness_6)),
          IconButton(onPressed: _signOut, icon: const Icon(Icons.logout)),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(hintText: "เพิ่มงานใหม่..."),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: _pickDateTime,
                ),
                ElevatedButton(onPressed: _addTodo, child: const Text("เพิ่ม")),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _todos.length,
              itemBuilder: (context, index) {
                final todo = _todos[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: ListTile(
                    title: Text(todo.title,
                        style: TextStyle(
                            decoration: todo.isDone
                                ? TextDecoration.lineThrough
                                : null)),
                    subtitle: todo.dueDate != null
                        ? Text("กำหนดเวลา: ${_formatDate(todo.dueDate!)}")
                        : null,
                    leading: Checkbox(
                      value: todo.isDone,
                      onChanged: (_) => _toggleDone(index),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteTodo(index),
                    ),
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
