import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// APP
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const IntroScreen(), // Intro screen is first
    );
  }
}

// MODEL
enum Status { todo, inProgress, done }

class Todo {
  String title;
  Status status;
  bool isDone;

  Todo({required this.title, this.status = Status.todo, this.isDone = false});
}

// INTRO SCREEN
class IntroScreen extends StatelessWidget {
  const IntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFFF5F5F5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/todo.png', // Met ton image dans le dossier assets
              height: 250,
            ),
            const SizedBox(height: 30),
            const Text(
              "Task Management & To-Do List",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            const Text(
              "This productive tool is designed to help you better manage your task project-wise conveniently!",
              style: TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurpleAccent,
                padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const TodoScreen()),
                );
              },
              child: const Text(
                "Let's Start",
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            )
          ],
        ),
      ),
    );
  }
}

// TODO SCREEN
class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen>
    with SingleTickerProviderStateMixin {
  List<Todo> tasks = [];
  TextEditingController controller = TextEditingController();

  late TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 3, vsync: this);
  }

  void addTask() {
    if (controller.text.isEmpty) return;
    setState(() {
      tasks.add(Todo(title: controller.text));
      controller.clear();
    });
  }

  void toggleTask(int index) {
    setState(() {
      tasks[index].isDone = !tasks[index].isDone;
      tasks[index].status = tasks[index].isDone ? Status.done : Status.todo;
    });
  }

  void changeStatus(int index, Status newStatus) {
    setState(() {
      tasks[index].status = newStatus;
      tasks[index].isDone = newStatus == Status.done;
    });
  }

  void deleteTask(Todo task) {
    setState(() {
      tasks.remove(task);
    });
  }

  List<Todo> getTasks(Status status) {
    return tasks.where((t) => t.status == status).toList();
  }

  Color getColor(Status status) {
    switch (status) {
      case Status.todo:
        return Colors.orangeAccent;
      case Status.inProgress:
        return Colors.blueAccent;
      case Status.done:
        return Colors.greenAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Today's Tasks",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          TabBar(
            controller: tabController,
            labelColor: Colors.black,
            unselectedLabelColor: Colors.grey,
            indicator: BoxDecoration(
              color: Colors.deepPurpleAccent.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            tabs: const [
              Tab(text: "To Do"),
              Tab(text: "In Progress"),
              Tab(text: "Done"),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: tabController,
              children: [
                buildTaskList(Status.todo),
                buildTaskList(Status.inProgress),
                buildTaskList(Status.done),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.white,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
            ),
            builder: (context) {
              return Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: controller,
                        decoration: InputDecoration(
                          hintText: "Enter task title",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          backgroundColor: Colors.deepPurpleAccent,
                        ),
                        onPressed: () {
                          addTask();
                          Navigator.pop(context);
                        },
                        child: const Text("Add Task"),
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
        backgroundColor: Colors.deepPurpleAccent,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget buildTaskList(Status status) {
    final filtered = getTasks(status);

    if (filtered.isEmpty) {
      return const Center(
        child: Text(
          "No tasks here",
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final task = filtered[index];
        return Dismissible(
          key: Key(task.title),
          background: Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.only(left: 20),
            color: Colors.redAccent,
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          secondaryBackground: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            color: Colors.redAccent,
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) => deleteTask(task),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 5,
                  offset: Offset(0, 3),
                )
              ],
            ),
            child: ListTile(
              leading: CircleAvatar(
                radius: 6,
                backgroundColor: getColor(task.status),
              ),
              title: Text(
                task.title,
                style: TextStyle(
                  decoration: task.isDone ? TextDecoration.lineThrough : null,
                  fontWeight: FontWeight.w500,
                ),
              ),
              trailing: PopupMenuButton<Status>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) {
                  int originalIndex = tasks.indexOf(task);
                  changeStatus(originalIndex, value);
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: Status.todo, child: Text("To Do")),
                  PopupMenuItem(value: Status.inProgress, child: Text("In Progress")),
                  PopupMenuItem(value: Status.done, child: Text("Done")),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}