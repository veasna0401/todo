import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class UpdatePage extends StatefulWidget {
  const UpdatePage({super.key, required this.id});

  final String id;

  @override
  State<UpdatePage> createState() => _UpdatePageState();
}

class _UpdatePageState extends State<UpdatePage> {
  var box;
  var data = [];
  final controller_title = TextEditingController();

  @override
  void initState() {
    super.initState();
    on_read();
  }

  @override
  void dispose() {
    controller_title.dispose();
    super.dispose();
  }

  Future<void> on_read() async {
    var collection = await BoxCollection.open("db", {"box"});
    box = await collection.openBox("box");
    data = await box.get("data") ?? [];
    controller_title.text =
        data.firstWhere((e) => e["id"] == widget.id)["title"];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Update")),
      body: Column(
        children: [
          TextField(controller: controller_title),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: on_update,
                child: const Text("Update"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> on_update() async {
    data.firstWhere((e) => e["id"] == widget.id)["title"] =
        controller_title.text;
    await box.put("data", data);
    if (mounted) Navigator.pop(context, true);
  }
}