import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(MaterialApp(
    home: Home(),
  ));
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final _toDoController = TextEditingController();

  final List<Map<String, dynamic>> _toDoList = [];

  @override
  void initState() {
    super.initState();
    _loadToDoList();
  }

  void _addToDo() {
    final text = _toDoController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _toDoList.add({"title": text, "ok": false});
      _toDoController.clear();
    });

    saveData();
  }

  Future<void> _loadToDoList() async {
    final data = await _readData();
    if (data == null) return;

    final decoded = json.decode(data);
    if (decoded is List) {
      setState(() {
        _toDoList
          ..clear()
          ..addAll(decoded.cast<Map<String, dynamic>>());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Lista de Tarefas"),
        backgroundColor: Colors.blueAccent,
        centerTitle: true,
      ),
      body: Container(
        child: Column(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.fromLTRB(17.0, 1.0, 7.0, 1.0),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _toDoController,
                      decoration: InputDecoration(
                        labelText: "Nova Tarefa",
                        labelStyle: TextStyle(color: Colors.blueAccent),
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _addToDo,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('ADD'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 10.0),
                itemCount: _toDoList.length,
                itemBuilder: (context, index) {
                  return CheckboxListTile(
                    title: Text(_toDoList[index]["title"] ?? ""),
                    value: _toDoList[index]["ok"] ?? false,
                    secondary: CircleAvatar(
                      child: Icon(
                        _toDoList[index]["ok"] == true
                            ? Icons.check
                            : Icons.error,
                      ),
                    ),
                    onChanged: (checked) {
                      setState(() {
                        _toDoList[index]["ok"] = checked ?? false;
                      });
                      saveData();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<File> _getFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File("${directory.path}/data.json");
  }

  Future<File> saveData() async {
    String data = json.encode(_toDoList);
    final file = await _getFile();

    // Ensure the file exists before writing (prevents PathNotFoundException).
    if (!await file.exists()) {
      await file.create(recursive: true);
    }

    return file.writeAsString(data);
  }

  Future<String?> _readData() async {
    try {
      final file = await _getFile();

      // If the file does not exist yet, return null instead of throwing.
      if (!await file.exists()) {
        return null;
      }

      return file.readAsString();
    } catch (e) {
      return null;
    }
  }

  @override
  void dispose() {
    _toDoController.dispose();
    super.dispose();
  }
}
