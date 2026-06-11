import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'global_state.dart';

class TaskSubmissionScreen extends StatefulWidget {
  const TaskSubmissionScreen({super.key});

  @override
  State<TaskSubmissionScreen> createState() => _TaskSubmissionScreenState();
}

class _TaskSubmissionScreenState extends State<TaskSubmissionScreen> {
  final _descController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  String? _imagePath;
  String selectedTask = "Tree Planting";

  // FIXED: Logic to pick image and refresh UI
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? selected = await _picker.pickImage(source: source);
      if (selected != null) {
        setState(() {
          _imagePath = selected.path;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  void _submitTask() {
    if (_imagePath == null || _descController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please add a photo and description!")),
      );
      return;
    }

    // Sends mission to Teacher Approval Screen
    pendingSubmissions.value = List.from(pendingSubmissions.value)
      ..add({
        'description': _descController.text,
        'path': _imagePath!,
        'xp': selectedTask == "Tree Planting" ? 100 : 50,
        'bio': "Student Submission",
        'time': DateTime.now().toString(),
      });

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Submitted for Teacher Review!")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Submit Mission"), backgroundColor: Colors.green),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // IMAGE PREVIEW
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(15),
              ),
              child: _imagePath == null
                  ? const Icon(Icons.camera_alt, size: 50, color: Colors.grey)
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.file(File(_imagePath!), fit: BoxFit.cover),
                    ),
            ),
            const SizedBox(height: 15),
            
            // CAMERA & GALLERY BUTTONS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera),
                  label: const Text("Camera"),
                ),
                ElevatedButton.icon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text("Gallery"),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(labelText: "Describe your action", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              onPressed: _submitTask,
              child: const Text("Submit Mission"),
            ),
          ],
        ),
      ),
    );
  }
}