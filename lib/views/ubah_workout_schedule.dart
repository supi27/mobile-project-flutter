import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/workout_schedule_controller.dart';
import '../models/workout_schedule.dart';

class EditWorkoutScheduleView extends StatefulWidget {
  const EditWorkoutScheduleView({super.key, required this.workoutSchedule});

  final WorkoutSchedule workoutSchedule;

  @override
  State<EditWorkoutScheduleView> createState() =>
      _EditWorkoutScheduleViewState();
}

class _EditWorkoutScheduleViewState extends State<EditWorkoutScheduleView> {
  final WorkoutScheduleController controller =
      Get.find<WorkoutScheduleController>();

  late final TextEditingController dayController;
  late final TextEditingController categoryController;
  late final TextEditingController descriptionController;

  @override
  void initState() {
    super.initState();
    dayController = TextEditingController(text: widget.workoutSchedule.day);
    categoryController = TextEditingController(
      text: widget.workoutSchedule.category,
    );
    descriptionController = TextEditingController(
      text: widget.workoutSchedule.description ?? '',
    );
  }

  @override
  void dispose() {
    dayController.dispose();
    categoryController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _simpanPerubahan() async {
    final id = widget.workoutSchedule.id;
    if (id == null) {
      throw StateError('ID workout schedule tidak tersedia.');
    }

    final description = descriptionController.text.trim();
    final updatedWorkoutSchedule = WorkoutSchedule(
      id: id,
      day: dayController.text.trim(),
      category: categoryController.text.trim(),
      description: description.isEmpty ? null : description,
    );

    await controller.updateworkoutschedule(id, updatedWorkoutSchedule);

    if (mounted) {
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah Workout Schedule')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: dayController,
              decoration: const InputDecoration(labelText: 'Day'),
            ),
            TextField(
              controller: categoryController,
              decoration: const InputDecoration(labelText: 'Category'),
            ),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _simpanPerubahan,
              child: const Text('Simpan Perubahan'),
            ),
          ],
        ),
      ),
    );
  }
}
