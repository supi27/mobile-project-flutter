import 'package:flutter/material.dart';
import 'equipment_views01.dart';
import 'workout_schedule_views01.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Home'),
        backgroundColor: const Color.fromARGB(255, 255, 140, 0),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 255, 140, 0),
              ),
              child: Column(
                children: [
                  ClipOval(
                    child: Image.network(
                      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRHk2QOuMUOgIEPucXTfykGDP1WiesAEQc4DO8PfKW5xoG6mbhmN6NOCzg&s=10', // Ganti dengan URL gambar Anda
                      fit: BoxFit.cover, // Memenuhi seluruh area lingkaran
                      width: 90,
                      height: 90,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.school,
                        size: 80,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Admin',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: Icon(Icons.fitness_center),
              title: Text('Equipment'),
              onTap: () {
                // Handle home tap
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => EquipmentView()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.schedule),
              title: Text('Workout Schedule'),
              onTap: () {
                // Handle settings tap
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => WorkoutScheduleView(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      body: Center(
        child: Text(
          'PRAKTIKUM MOBILE SEMESTER 5\n (Alat Fitness dan Jadwal Latihan)',
          style: TextStyle(
            fontSize: 20,
          ),
        ),
      ),
    );
  }
}
