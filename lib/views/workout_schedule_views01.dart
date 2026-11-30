import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../controllers/workout_schedule_controller.dart';
//import '../models/workout_schedule.dart';
import 'tambah_workout_schedule.dart';
import 'ubah_workout_schedule.dart';

class WorkoutScheduleView extends StatelessWidget {
  final WorkoutScheduleController controller =
      Get.put(WorkoutScheduleController());

  WorkoutScheduleView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Data Workout Schedule"),
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (controller.scheduleList.isEmpty) {
                return Center(child: Text("Tidak ada data workout schedule"));
              }
              return ListView.builder(
                itemCount: controller.scheduleList.length,
                itemBuilder: (context, index) {
                  final workoutSchedule = controller.scheduleList[index];
                  return Card(
                    margin: EdgeInsets.all(10),
                    elevation: 5,
                    child: Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            child: SvgPicture.network(
                              'https://www.svgrepo.com/show/466141/schedule.svg',
                              width: 42,
                              height: 42,
                              semanticsLabel: 'Foto workout schedule',
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  workoutSchedule.day,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                                Text("Kategori: ${workoutSchedule.category}"),
                                Text(
                                  "Deskripsi: ${workoutSchedule.description ?? '-'}",
                                ),
                              ],
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit),
                                onPressed: () {
                                  Get.to(
                                    () => EditWorkoutScheduleView(
                                      workoutSchedule: workoutSchedule,
                                    ),
                                  );
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () {
                                  controller.deleteworkoutschedule(
                                    workoutSchedule.id!,
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
          ElevatedButton(
            onPressed: () {
              Get.to(() => TambahWorkoutScheduleView()); // Navigasi ke halaman tambah workout schedule
            },
            child: Text("Tambah Workout Schedule"),
          ),
        ],
      ),
    );
  }
}