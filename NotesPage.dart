import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: NotesPage(),
    );
  }
}

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  List<String> notes = [];

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  Future<void> loadNotes() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    notes = prefs.getStringList("notes") ?? [];
    setState(() {});
  }

  Future<void> saveNotes() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setStringList("notes", notes);
  }

  void addNote(String text) {
    notes.add(text);
    saveNotes();
    setState(() {});
  }

  void editNote(int index, String text) {
    notes[index] = text;
    saveNotes();
    setState(() {});
  }

  void deleteNote(int index) {
    notes.removeAt(index);
    saveNotes();
    setState(() {});
  }

  void showNoteDialog({int? index}) {
    TextEditingController controller = TextEditingController();

    if (index != null) {
      controller.text = notes[index];
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(index == null ? "Add Note" : "Edit Note"),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: "Enter note"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  if (index == null) {
                    addNote(controller.text);
                  } else {
                    editNote(index, controller.text);
                  }
                }
                Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Notes App"), centerTitle: true),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showNoteDialog(),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: notes.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              title: Text(notes[index]),
              onTap: () => showNoteDialog(index: index),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => deleteNote(index),
              ),
            ),
          );
        },
      ),
    );
  }
}
