import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:google_fonts/google_fonts.dart';

class TaskManagerPage extends StatefulWidget {
  final Client client;

  TaskManagerPage({required this.client});

  @override
  _TaskManagerPageState createState() => _TaskManagerPageState();
}

class _TaskManagerPageState extends State<TaskManagerPage> {
  final List<Task> _tasks = [];
  final TextEditingController _taskController = TextEditingController();
  DateTime? _selectedDateTime;

  // Initialize Appwrite Account and Database
  late final Account _account;
  late final Databases _databases;
  models.User? _loggedInUser;

  @override
  void initState() {
    super.initState();
    _account = Account(widget.client);
    _databases = Databases(widget.client);
    _getUserData();
  }

  Future<void> _getUserData() async {
    try {
      final user = await _account.get();
      setState(() {
        _loggedInUser = user;
      });
      print('User ID: ${_loggedInUser?.$id}');  // Debugging step
      _loadTasks();
    } catch (e) {
      print('Failed to get user data: $e');
    }
  }

  Future<void> _loadTasks() async {
    if (_loggedInUser == null) {
      print('User not logged in');
      return;
    }

    try {
      final response = await _databases.listDocuments(
        databaseId: '66bd87db001c81a6abea', // Replace with your database ID
        collectionId: '66bd87ea0003778629c9', // Replace with your collection ID
        queries: [
          Query.equal('UserId', _loggedInUser!.$id),
        ],
      );

      setState(() {
        _tasks.clear();
        for (var doc in response.documents) {
          _tasks.add(
            Task(
              id: doc.$id,
              title: doc.data['title'],
              userId: doc.data['UserId'],
              isCompleted: doc.data['isCompleted'],
              dateTime: DateTime.parse(doc.data['schedule']),
            ),
          );
        }
      });
    } catch (e) {
      print('Failed to load tasks: $e');
    }
  }

  Future<void> _addTask(String title, DateTime dateTime) async {
    if (_loggedInUser == null) {
      print('User not logged in');
      return;
    }

    try {
      final response = await _databases.createDocument(
        databaseId: '66bd87db001c81a6abea', // Replace with your database ID
        collectionId: '66bd87ea0003778629c9', // Replace with your collection ID
        documentId: ID.unique(),
        data: {
          'title': title,
          'UserId': _loggedInUser!.$id,  // Correct case-sensitive key
          'isCompleted': false,
          'schedule': dateTime.toIso8601String(),
        },
      );

      setState(() {
        _tasks.add(
          Task(
            id: response.$id,
            title: title,
            userId: _loggedInUser!.$id,
            isCompleted: false,
            dateTime: dateTime,
          ),
        );
      });
    } catch (e) {
      print('Failed to add task to Appwrite: $e');
    }

    _taskController.clear();
  }

  Future<void> _updateTask(int index, String title, DateTime dateTime) async {
    final task = _tasks[index];

    try {
      await _databases.updateDocument(
        databaseId: '66bd87db001c81a6abea', // Replace with your database ID
        collectionId: '66bd87ea0003778629c9', // Replace with your collection ID
        documentId: task.id,
        data: {
          'title': title,
          'schedule': dateTime.toIso8601String(),
          'isCompleted': task.isCompleted,
        },
      );

      setState(() {
        _tasks[index].title = title;
        _tasks[index].dateTime = dateTime;
      });
    } catch (e) {
      print('Failed to update task in Appwrite: $e');
    }
  }

  Future<void> _deleteTask(int index) async {
    final task = _tasks[index];

    try {
      await _databases.deleteDocument(
        databaseId: '66bd87db001c81a6abea', // Replace with your database ID
        collectionId: '66bd87ea0003778629c9', // Replace with your collection ID
        documentId: task.id,
      );

      setState(() {
        _tasks.removeAt(index);
      });
    } catch (e) {
      print('Failed to delete task from Appwrite: $e');
    }
  }

  void _toggleTaskCompletion(int index) async {
    final task = _tasks[index];

    try {
      await _databases.updateDocument(
        databaseId: '66bd87db001c81a6abea', // Replace with your database ID
        collectionId: '66bd87ea0003778629c9', // Replace with your collection ID
        documentId: task.id,
        data: {
          'isCompleted': !task.isCompleted,
        },
      );

      setState(() {
        _tasks[index].isCompleted = !task.isCompleted;
      });
    } catch (e) {
      print('Failed to update task completion in Appwrite: $e');
    }
  }

  void _showAddTaskDialog() {
    _selectedDateTime = null; // Reset date and time selection
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Add New Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _taskController,
                decoration: InputDecoration(hintText: 'Enter task title'),
              ),
              SizedBox(height: 16.0),
              ElevatedButton(
                onPressed: () {
                  _selectDateTime(context);
                },
                child: Text(_selectedDateTime == null
                    ? 'Select Date and Time'
                    : 'Selected: ${DateFormat.yMd().add_jm().format(_selectedDateTime!)}'),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Add'),
              onPressed: () {
                // Check if the title and date/time are selected
                if (_taskController.text.isNotEmpty && _selectedDateTime != null) {
                  _addTask(_taskController.text, _selectedDateTime!);
                  Navigator.of(context).pop();
                } else {
                  // Show warning if date and time are not selected
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating, // Makes it float above the UI
                      backgroundColor: Colors.redAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      content: Row(
                        children: [
                          Icon(Icons.warning, color: Colors.white), // Warning icon
                          SizedBox(width: 10), // Space between icon and text
                          Expanded(
                            child: Text(
                              'Please select a valid date and time for the task.',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      duration: Duration(seconds: 3),
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }


  void _showEditTaskDialog(int index) {
    final task = _tasks[index];
    _taskController.text = task.title;
    _selectedDateTime = task.dateTime;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Edit Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _taskController,
                decoration: InputDecoration(hintText: 'Enter task title'),
              ),
              SizedBox(height: 16.0),
              ElevatedButton(
                onPressed: () {
                  _selectDateTime(context);
                },
                child: Text('Selected: ${DateFormat.yMd().add_jm().format(_selectedDateTime!)}'),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Update'),
              onPressed: () {
                if (_taskController.text.isNotEmpty && _selectedDateTime != null) {
                  _updateTask(index, _taskController.text, _selectedDateTime!);
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _selectDateTime(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (pickedTime != null) {
        setState(() {
          _selectedDateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }
  Widget _buildEmptyNotesView() {
    return Center(

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Replace with your own image asset
          Image.asset(
            'assets/images/task.jpg', // Image shown when no notes
            // fit: BoxFit.cover,
            width: 300,
            height: 300,
          ),
          SizedBox(height: 20),
          Text(
            "                 No Task Yet " +"\n"+
                "Add your Task and keep Track ",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF04152D),
    //   appBar: AppBar(
    //     backgroundColor: Color(0xFFFFFFFF),
    //   //   backgroundColor: Color(0xFFFFF4EEFF),
    //   //   title:Container(
    //   //     color: Color(0xFFFFF4EEFF),
    //   //     child: Row(
    //   //     children: [
    //   //       Container(
    //   //         color: Color(0xFFFFF4EEFF),
    //   //         width: 60, // Set your desired width for the image
    //   //         height: 60, // Set your desired height for the image
    //   //         child: Image.asset(
    //   //           'assets/icons/task_icon.png', // Replace with your image URL
    //   //           fit: BoxFit.contain,
    //   //         ),
    //   //       ),
    //   //       SizedBox(width: 10), // Space between image and text
    //   //       Text(
    //   //         'Task Manager', // Your desired text
    //   //         style: TextStyle(
    //   //           fontSize: 24,          // Font size
    //   //           fontWeight: FontWeight.bold, // Font weight (bold in this case)
    //   //           color: Color(0xFFFF424874),    // Font color
    //   //         ),// Adjust text size as needed
    //   //       ),
    //   //     ],
    //   //   ),
    //   // )
    // ),
      body: _tasks.isEmpty
          ? _buildEmptyNotesView() // Show empty view when no tasks
          : ListView.builder(
        padding: EdgeInsets.symmetric(vertical: 20),
        itemCount: _tasks.length,
        itemBuilder: (context, index) {
          return Dismissible(
            key: Key(_tasks[index].id), // Use task ID as the key
            direction: DismissDirection.endToStart, // Swipe from right to left
            background: Container(
              alignment: Alignment.centerRight,
              padding: EdgeInsets.symmetric(horizontal: 20),
              color: Colors.red, // Background color when swiping
              child: Icon(
                Icons.delete,
                color: Colors.white, // Icon color
              ),
            ),
            onDismissed: (direction) {
              // Delete the task when swiped
              _deleteTask(index);

              // Show a snackbar after deletion
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Task deleted'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: Container(

              margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              padding: EdgeInsets.symmetric(vertical: 2, horizontal: 5), // Optional: Adds spacing around the tile
              decoration: BoxDecoration(

                color:  Color(0xFF04152D), // Background color for the ListTile
                boxShadow: [
                  BoxShadow(

                    color: Colors.white.withOpacity(0.2), // Shadow color
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: Offset(0, 3), // Position of the shadow (x, y)
                  ),
                ],
                borderRadius: BorderRadius.circular(10), // Optional: Rounded corners for a smoother look
              ),
              child: ListTile(
                leading: Checkbox(
                  value: _tasks[index].isCompleted,
                  activeColor: Colors.green, // Color when checked
                  checkColor: Colors.white,
                  onChanged: (bool? value) {
                    _toggleTaskCompletion(index);
                  },
                ),
                title: Text(
                  '${_tasks[index].title}\n${DateFormat.yMd().add_jm().format(_tasks[index].dateTime)}',
                  style: GoogleFonts.poppins(
                    fontSize: 15, // Font size
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    decoration: _tasks[index].isCompleted
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color:  Color(0xFF04152D), // Background color for edit button
                        shape: BoxShape.circle, // Circular background
                      ),
                      child: IconButton(
                        icon: Icon(Icons.edit,
                            color: Colors.white
                        ), // Icon color for edit button
                        onPressed: () {
                          _showEditTaskDialog(index);
                        },
                      ),
                    ),
                    SizedBox(width: 8), // Add some spacing between the buttons
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.red, // Background color for delete button
                        shape: BoxShape.circle, // Circular background
                      ),
                      // child: IconButton(
                      //   icon: Icon(Icons.delete, color: Colors.white), // Icon color for delete button
                      //   onPressed: () {
                      //     _deleteTask(index);
                      //   },
                      // ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        tooltip: 'Add Task',
        child: Icon(Icons.add),
      ),
    );
  }
}

class Task {
  String id;
  String title;
  String userId;
  bool isCompleted;
  DateTime dateTime;

  Task({
    required this.id,
    required this.title,
    required this.userId,
    this.isCompleted = false,
    required this.dateTime,
  });
}
