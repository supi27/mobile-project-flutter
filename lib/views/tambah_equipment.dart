import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/equipment_controller.dart';
import '../models/equipment.dart';

class TambahequipmentView extends StatelessWidget {
  final EquipmentController controller = Get.find();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController imagePathController = TextEditingController();

  TambahequipmentView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Tambah Equipment"),
      ),
      body: SingleChildScrollView( // Menggunakan SingleChildScrollView
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: "Nama"),
            ),
            TextField(
              controller: descriptionController,
              decoration: InputDecoration(labelText: "Deskripsi"),
            ),
            TextField(
              controller: imagePathController,
              decoration: InputDecoration(labelText: "Image Path (Opsional)"),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Menambahkan equipment
                final imagePath = imagePathController.text.trim();
                final equipment = Equipment(
                  name: nameController.text,
                  description: descriptionController.text,
                  imagePath: imagePath.isEmpty ? null : imagePath,
                );
                controller.addequipment(equipment);
                Get.back(); // Kembali ke halaman equipment
              },
              child: Text("Simpan"),
            ),
          ],
        ),
      ),
    );
  }
}