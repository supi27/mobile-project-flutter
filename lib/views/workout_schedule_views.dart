import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/workout_schedule_controller.dart';
import '../models/workout_schedule.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class WorkoutScheduleViews extends StatelessWidget {
  WorkoutScheduleViews({super.key});
  final WorkoutScheduleController controller = Get.put(
    WorkoutScheduleController(),
  );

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
        title: Text('Workout Schedule'),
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
      body: Obx(() {
        if (controller.scheduleList.isEmpty) {
          return Center(child: Text('Data Workout Schedule Kosong'));
        }
        return ListView.builder(
          itemCount: controller.scheduleList.length,
          itemBuilder: (context, index) {
            final workoutSchedule = controller.scheduleList[index];
            return ListTile(
              title: Text(workoutSchedule.day),
              subtitle: Text(
                'Kategori: ${workoutSchedule.category}, Deskripsi: ${workoutSchedule.description ?? '-'}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.edit),
                    onPressed: () =>
                        _showForm(context, workoutSchedule: workoutSchedule),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete),
                    onPressed: () {
                      controller.deleteworkoutschedule(workoutSchedule.id!);
                    },
                  ),
                ],
              ),
            );
          },
        );
      }),
    );
  }
}
