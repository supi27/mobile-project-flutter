import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/workout_schedule_controller.dart';
import '../models/workout_schedule.dart';

class TambahWorkoutScheduleView extends StatelessWidget {
  final WorkoutScheduleController controller = Get.find();

  final TextEditingController dayController = TextEditingController();
  final TextEditingController categoryController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  TambahWorkoutScheduleView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Tambah Workout Schedule"),
      ),
      body: SingleChildScrollView( // Menggunakan SingleChildScrollView
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: dayController,
              decoration: InputDecoration(labelText: "Hari"),
            ),
            TextField(
              controller: categoryController,
              decoration: InputDecoration(labelText: "Kategori"),
            ),
            TextField(
              controller: descriptionController,
              decoration: InputDecoration(labelText: "Deskripsi (Opsional)"),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Menambahkan workout schedule
                final description = descriptionController.text.trim();
                final workoutSchedule = WorkoutSchedule(
                  day: dayController.text.trim(),
                  category: categoryController.text.trim(),
                  description: description.isEmpty ? null : description,
                );
                controller.addworkoutschedule(workoutSchedule);
                Get.back(); // Kembali ke halaman workout schedule
              },
              child: Text("Simpan"),
            ),
          ],
        ),
      ),
    );
  }
}