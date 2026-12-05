import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/equipment_controller.dart';
import '../models/equipment.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class EquipmentViews extends StatelessWidget {
  EquipmentViews({super.key});
  final EquipmentController controller = Get.put(EquipmentController());

  Future<void> generatePdf(List<Equipment> equipments) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (pw.Context context) {
          return [
            pw.Center(
              child: pw.Text(
                'Laporan Equipment',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 20),
            pw.TableHelper.fromTextArray(
              headers: ['Nama', 'Deskripsi', 'Image Path'],
              columnWidths: {
                0: const pw.FlexColumnWidth(2),
                1: const pw.FlexColumnWidth(3),
                2: const pw.FlexColumnWidth(3),
              },
              data: equipments.isEmpty
                  ? [
                      ['-', 'Tidak ada data equipment', '-'],
                    ]
                  : equipments.map((equipment) {
                      return [
                        equipment.name,
                        equipment.description,
                        equipment.imagePath ?? '-',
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

  Future<void> _showForm(BuildContext context, {Equipment? equipment}) {
    final nameController = TextEditingController(text: equipment?.name);
    final descriptionController = TextEditingController(
      text: equipment?.description,
    );
    final imagePathController = TextEditingController(
      text: equipment?.imagePath ?? '',
    );

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(equipment == null ? 'Tambah Equipment' : 'Ubah Equipment'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: 'Nama'),
              ),
              TextField(
                controller: descriptionController,
                decoration: InputDecoration(labelText: 'Deskripsi'),
              ),
              TextField(
                controller: imagePathController,
                decoration: InputDecoration(labelText: 'Image Path (Opsional)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                final imagePath = imagePathController.text.trim();
                if (equipment == null) {
                  // Tambah data
                  controller
                      .addequipment(
                        Equipment(
                          name: nameController.text,
                          description: descriptionController.text,
                          imagePath: imagePath.isEmpty ? null : imagePath,
                        ),
                      )
                      .then((_) {
                        if (!context.mounted) return;
                        Navigator.of(context).pop();
                      });
                } else {
                  // Ubah data
                  controller
                      .updateequipment(
                        equipment.id!,
                        Equipment(
                          id: equipment.id,
                          name: nameController.text,
                          description: descriptionController.text,
                          imagePath: imagePath.isEmpty ? null : imagePath,
                        ),
                      )
                      .then((_) {
                        if (!context.mounted) return;
                        Navigator.of(context).pop();
                      });
                }
              },
              child: Text(equipment == null ? 'Tambah' : 'Ubah'),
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
        title: Text('Equipment'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () => _showForm(context),
          ),
          IconButton(
            icon: Icon(Icons.print),
            onPressed: () async {
              if (controller.equipmentList.isEmpty) {
                await controller.tangkapDataequipment();
              }
              await generatePdf(controller.equipmentList.toList());
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.equipmentList.isEmpty) {
          return Center(child: Text('Data Equipment Kosong'));
        }
        return ListView.builder(
          itemCount: controller.equipmentList.length,
          itemBuilder: (context, index) {
            final equipment = controller.equipmentList[index];
            return ListTile(
              title: Text(equipment.name),
              subtitle: Text('Deskripsi: ${equipment.description}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.edit),
                    onPressed: () => _showForm(context, equipment: equipment),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete),
                    onPressed: () {
                      controller.deleteequipment(equipment.id!);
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
