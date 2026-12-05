import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../controllers/equipment_controller.dart';
import '../models/equipment.dart';

class EquipmentView extends StatelessWidget {
  final EquipmentController controller = Get.put(EquipmentController());

  EquipmentView({super.key});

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
        title: Text("Data Equipment"),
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
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (controller.equipmentList.isEmpty) {
                return Center(child: Text("Tidak ada data equipment"));
              }
              return ListView.builder(
                itemCount: controller.equipmentList.length,
                itemBuilder: (context, index) {
                  final equipment = controller.equipmentList[index];
                  final imageUrl = equipment.imagePath?.trim();
                  final hasImage = imageUrl != null && imageUrl.isNotEmpty;
                  final fallbackIcon = SvgPicture.network(
                    'https://www.svgrepo.com/show/449444/user-graduate.svg',
                    width: 42,
                    height: 42,
                    semanticsLabel: 'Foto equipment',
                  );
                  return Card(
                    margin: EdgeInsets.all(10),
                    elevation: 5,
                    child: Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            child: hasImage
                                ? ClipOval(
                                    child: Image.network(
                                      imageUrl,
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      errorBuilder: (
                                        context,
                                        error,
                                        stackTrace,
                                      ) => fallbackIcon,
                                    ),
                                  )
                                : fallbackIcon,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  equipment.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                                Text("Deskripsi: ${equipment.description}"),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.edit),
                            onPressed: () =>
                                _showForm(context, equipment: equipment),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete),
                            onPressed: () {
                              controller.deleteequipment(equipment.id!);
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
