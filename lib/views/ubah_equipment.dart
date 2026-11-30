import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/equipment_controller.dart';
import '../models/equipment.dart';

class EditequipmentView extends StatefulWidget {
  const EditequipmentView({
    super.key,
    required this.equipment,
  });

  final Equipment equipment;

  @override
  State<EditequipmentView> createState() => _EditequipmentViewState();
}

class _EditequipmentViewState extends State<EditequipmentView> {
  final EquipmentController controller = Get.find();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController imagePathController = TextEditingController();

  @override
  void initState() {
    super.initState();
    nameController.text = widget.equipment.name;
    descriptionController.text = widget.equipment.description;
    imagePathController.text = widget.equipment.imagePath ?? '';
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    imagePathController.dispose();
    super.dispose();
  }

  Future<void> _simpanPerubahan() async {
    final imagePath = imagePathController.text.trim();
    final updatedEquipment = Equipment(
      id: widget.equipment.id,
      name: nameController.text.trim(),
      description: descriptionController.text.trim(),
      imagePath: imagePath.isEmpty ? null : imagePath,
    );

    await controller.updateequipment(
      widget.equipment.id!,
      updatedEquipment,
    );

    if (mounted) {
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Equipment"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Nama"),
            ),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: "Deskripsi"),
            ),
            TextField(
              controller: imagePathController,
              decoration:
                  const InputDecoration(labelText: "Image Path (Opsional)"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _simpanPerubahan,
              child: const Text("Simpan Perubahan"),
            ),
          ],
        ),
      ),
    );
  }
}
