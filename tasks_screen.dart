import 'package:flutter/material.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Active Tasks", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildTaskItem("Use a reusable water bottle", "5 XP", true),
          _buildTaskItem("Shorten shower to 5 mins", "10 XP", false),
          _buildTaskItem("Unplug electronics at night", "15 XP", false),
          _buildTaskItem("Walk instead of drive", "20 XP", false),
        ],
      ),
    );
  }

  Widget _buildTaskItem(String title, String reward, bool isCompleted) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isCompleted ? const Color(0xFF2E8B57) : Colors.white10),
      ),
      child: Row(
        children: [
          Icon(
            isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isCompleted ? const Color(0xFF2E8B57) : Colors.grey,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: isCompleted ? Colors.grey : Colors.white,
                decoration: isCompleted ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          Text(reward, style: const TextStyle(color: Color(0xFF2E8B57), fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}