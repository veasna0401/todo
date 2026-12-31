import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'update.dart';

Future<void> main() async {
  await Hive.initFlutter();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ToDo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  var collection;
  var box;
  var data = [];

  @override
  void initState() {
    super.initState();
    on_read();
  }

  Future<void> on_read() async {
    collection = await BoxCollection.open("db", {"box"});
    box = await collection.openBox("box");
    data = await box.get("data") ?? [];
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("ToDo")),
      body: ListView(
        children: [
          for (var d in data)
            Row(
              children: [
                Expanded(
                  child: Text(
                    "${d["title"]}",
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
                IconButton(
                  onPressed: () => on_update(d["id"]),
                  icon: const Icon(Icons.edit),
                ),
                IconButton(
                  onPressed: () => on_delete(d["id"]),
                  icon: const Icon(Icons.delete),
                ),
              ],
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: on_create,
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> on_create() async {
    var now = DateTime.now().millisecondsSinceEpoch;
    data.add({"id": "$now", "title": "new todo $now"});
    await box.put("data", data);
    setState(() {});
  }

  Future<void> on_delete(id) async {
    data.removeWhere((e) => e["id"] == id);
    await box.put("data", data);
    setState(() {});
  }

  Future<void> on_update(id) async {
    var changed = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => UpdatePage(id: id)),
    );
    if (changed == true) {
      on_read();
    }
  }
}