import 'package:flutter/material.dart';
import '../models/note.dart';
import '../helpers/database_helper.dart';

void main() => runApp(NotesApp());

class NotesApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notes',
      theme: ThemeData(
        primarySwatch: Colors.teal,
      ),
      home: NotesHomePage(),
    );
  }
}

class NotesHomePage extends StatefulWidget {
  @override
  _NotesHomePageState createState() => _NotesHomePageState();
}

class _NotesHomePageState extends State<NotesHomePage> {
  List<Note> _notes = [];
  final _dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  void _loadNotes() async {
    List<Note> notes = await _dbHelper.getNotes();
    setState(() {
      _notes = notes;
    });
  }

  void _addOrUpdateNote({Note? note}) async {
    String title = '';
    String content = '';

    if (note != null) {
      title = note.title;
      content = note.content;
    }

    final result = await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text(note == null ? 'Add Note' : 'Edit Note'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onChanged: (value) => title = value,
                controller: TextEditingController(text: title),
              ),
              SizedBox(height: 10),
              TextField(
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Content',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onChanged: (value) => content = value,
                controller: TextEditingController(text: content),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: Text('Cancel', style: TextStyle(color: Colors.redAccent)),
            ),
            TextButton(
              onPressed: () {
                // Validate title and content
                if (title.trim().isEmpty || content.trim().isEmpty) {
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
                              'Title and content cannot be empty.',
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
                  return;
                }
                Navigator.pop(context, {'title': title, 'content': content});
              },
              child: Text(note == null ? 'Add' : 'Update', style: TextStyle(color: Colors.teal)),
            ),
          ],
        );
      },
    );

    if (result != null) {
      if (note == null) {
        await _dbHelper.insertNote(Note(
          title: result['title'],
          content: result['content'],
        ));
      } else {
        await _dbHelper.updateNote(Note(
          id: note.id,
          title: result['title'],
          content: result['content'],
        ));
      }
      _loadNotes();
    }
  }



  void _deleteNote(Note note) async {
    await _dbHelper.deleteNote(note.id!);
    _loadNotes();
  }

  // Widget to show when there are no notes
  Widget _buildEmptyNotesView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Replace with your own image asset
          Image.asset(
            'assets/images/notes.jpg', // Image shown when no notes
            width: 300,
            height: 300,
          ),
          SizedBox(height: 20),
          Text(
            "            No Notes Yet " +"\n"+
                "Add your Personal Notes ",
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
      backgroundColor: Color(0xFFFFFFFF),
      // appBar: AppBar(
      //   backgroundColor: Color(0xFFFFFFFF),
      //   // title: Row(
      //   //   children: [
      //   //     Container(
      //   //       width: 60, // Set your desired width for the image
      //   //       height: 60, // Set your desired height for the image
      //   //       child: Image.asset(
      //   //         'assets/icons/notes_icon.png', // Replace with your image URL
      //   //         fit: BoxFit.cover,
      //   //       ),
      //   //     ),
      //   //     SizedBox(width: 10), // Space between image and text
      //   //     Text(
      //   //       'Personal Notes', // Your desired text
      //   //       style: TextStyle(fontSize: 25), // Adjust text size as needed
      //   //     ),
      //   //   ],
      //   // ),
      // ),
      body: _notes.isEmpty
          ? _buildEmptyNotesView() // Show empty view when no notes
          : Padding(
        padding: const EdgeInsets.all(8.0),
          child: ListView.builder(
            itemCount: _notes.length,
            itemBuilder: (context, index) {
              return Dismissible(
                key: Key(_notes[index].id.toString()), // Unique key for each note
                direction: DismissDirection.endToStart, // Swipe from right to left
                background: Container(
                  color: Colors.redAccent, // Background color when swiping
                  alignment: Alignment.centerRight,
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Icon(Icons.delete, color: Colors.white), // Icon to show when swiping
                ),
                onDismissed: (direction) {
                  // Remove the note from the database
                  _deleteNote(_notes[index]);

                  // Show a snackbar to confirm deletion
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("${_notes[index].title} deleted"),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 3,
                  child: ListTile(
                    contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    title: Text(
                      _notes[index].title,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        _notes[index].content,
                        style: TextStyle(fontSize: 16, color: Colors.black87),
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.green,size: 25,),
                          onPressed: () => _addOrUpdateNote(note: _notes[index]),
                        ),
                        // IconButton(
                        //   icon: Icon(Icons.delete, color: Colors.redAccent),
                        //   onPressed: () => _deleteNote(_notes[index]),
                        // ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOrUpdateNote(),
        child: Icon(Icons.add, color: Colors.black),
        backgroundColor: Color(0xFFFFE3FDFD),
      ),
    );
  }
}
