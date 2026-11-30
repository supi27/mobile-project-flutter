import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../controllers/equipment_controller.dart';
//import '../models/equipment.dart';
import 'tambah_equipment.dart';
import 'ubah_equipment.dart';

class EquipmentView extends StatelessWidget {
  final EquipmentController controller = Get.put(EquipmentController());

  EquipmentView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Data Equipment"),
        actions: [
          IconButton(
            icon: Icon(Icons.list_alt),
            tooltip: 'Workout Schedule',
            onPressed: () {
              Get.toNamed('/workout_schedules');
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
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return SvgPicture.network(
                                          'https://www.svgrepo.com/show/547249/dumbbell.svg',
                                          width: 42,
                                          height: 42,
                                          semanticsLabel: 'Foto equipment',
                                        );
                                      },
                                    ),
                                  )
                                : SvgPicture.network(
                                    'https://www.svgrepo.com/show/449444/user-graduate.svg',
                                    width: 42,
                                    height: 42,
                                    semanticsLabel: 'Foto equipment',
                                  ),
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
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit),
                                onPressed: () {
                                  Get.to(
                                    () => EditequipmentView(
                                      equipment: equipment,
                                    ),
                                  );
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () {
                                  controller.deleteequipment(equipment.id!);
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
              Get.to(() => TambahequipmentView()); // Navigasi ke halaman tambah equipment
            },
            child: Text("Tambah Equipment"),
          ),
        ],
      ),
    );
  }
}