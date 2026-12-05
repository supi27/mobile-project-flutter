import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../controllers/workout_schedule_controller.dart';
import '../models/workout_schedule.dart';

class WorkoutScheduleView extends StatelessWidget {
  final WorkoutScheduleController controller = Get.put(
    WorkoutScheduleController(),
  );

  WorkoutScheduleView({super.key});

  Future<void> generatePdf(List<WorkoutSchedule> workoutSchedules) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (pw.Context context) {
          return [
            pw.Center(
              child: pw.Text(
                'Laporan Workout Schedule',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 20),
            pw.TableHelper.fromTextArray(
              headers: ['Hari', 'Kategori', 'Deskripsi'],
              columnWidths: {
                0: const pw.FlexColumnWidth(2),
                1: const pw.FlexColumnWidth(2),
                2: const pw.FlexColumnWidth(4),
              },
              data: workoutSchedules.isEmpty
                  ? [
                      ['-', 'Tidak ada data workout schedule', '-'],
                    ]
                  : workoutSchedules.map((workoutSchedule) {
                      return [
                        workoutSchedule.day,
                        workoutSchedule.category,
                        workoutSchedule.description ?? '-',
                      ];
                    }).toList(),
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  Future<void> _showForm(
    BuildContext context, {
    WorkoutSchedule? workoutSchedule,
  }) {
    final dayController = TextEditingController(text: workoutSchedule?.day);
    final categoryController = TextEditingController(
      text: workoutSchedule?.category,
    );
    final descriptionController = TextEditingController(
      text: workoutSchedule?.description ?? '',
    );

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            workoutSchedule == null
                ? 'Tambah Workout Schedule'
                : 'Ubah Workout Schedule',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: dayController,
                decoration: InputDecoration(labelText: 'Hari'),
              ),
              TextField(
                controller: categoryController,
                decoration: InputDecoration(labelText: 'Kategori'),
              ),
              TextField(
                controller: descriptionController,
                decoration: InputDecoration(labelText: 'Deskripsi (Opsional)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                final description = descriptionController.text.trim();
                if (workoutSchedule == null) {
                  // Tambah data
                  controller
                      .addworkoutschedule(
                        WorkoutSchedule(
                          day: dayController.text,
                          category: categoryController.text,
                          description: description.isEmpty ? null : description,
                        ),
                      )
                      .then((_) {
                        if (!context.mounted) return;
                        Navigator.of(context).pop();
                      });
                } else {
                  // Ubah data
                  controller
                      .updateworkoutschedule(
                        workoutSchedule.id!,
                        WorkoutSchedule(
                          id: workoutSchedule.id,
                          day: dayController.text,
                          category: categoryController.text,
                          description: description.isEmpty ? null : description,
                        ),
                      )
                      .then((_) {
                        if (!context.mounted) return;
                        Navigator.of(context).pop();
                      });
                }
              },
              child: Text(workoutSchedule == null ? 'Tambah' : 'Ubah'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Batal'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Data Workout Schedule"),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () => _showForm(context),
          ),
          IconButton(
            icon: Icon(Icons.print),
            onPressed: () async {
              if (controller.scheduleList.isEmpty) {
                await controller.tangkapDataworkoutschedule();
              }
              await generatePdf(controller.scheduleList.toList());
            },
          ),
        ],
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
                              'https://www.svgrepo.com/show/388505/schedule.svg',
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
                          IconButton(
                            icon: Icon(Icons.edit),
                            onPressed: () => _showForm(
                              context,
                              workoutSchedule: workoutSchedule,
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete),
                            onPressed: () {
                              controller.deleteworkoutschedule(
                                workoutSchedule.id!,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
