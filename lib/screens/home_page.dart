import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../database/database_helper.dart';
import '../services/camera_service.dart';
import '../services/location_service.dart';
import 'history_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final titleController = TextEditingController();
  final descController = TextEditingController();

  File? image;
  Position? position;

  Future<void> ambilFoto() async {
    try {
      final Position currentPosition = await LocationService.getLocation();
      final File? photo = await CameraService.takePicture();

      if (photo != null) {
        setState(() {
          image = photo;
          position = currentPosition;
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> submit() async {
    if (titleController.text.isEmpty ||
        descController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Judul dan Deskripsi wajib diisi"),
        ),
      );
      return;
    }

    if (image == null || position == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Silakan ambil foto terlebih dahulu"),
        ),
      );
      return;
    }

    await DatabaseHelper.insert({
      "title": titleController.text,
      "description": descController.text,
      "imagePath": image!.path,
      "latitude": position!.latitude,
      "longitude": position!.longitude,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("berhasil disimpan"),
      ),
    );

    titleController.clear();
    descController.clear();

    setState(() {
      image = null;
      position = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Pelaporan Lapangan Sederhana",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HistoryPage(),
                ),
              );
            },
          )
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              "Laporkan Kejadian",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              "Isi formulir lalu ambil foto dan lokasi GPS.",
              style: TextStyle(color: Colors.blueGrey),
            ),

            const SizedBox(height: 25),

            Card(
              elevation: 5,
              shadowColor: const Color.fromRGBO(38, 135, 233, 1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.title),
                        labelText: "Judul Laporan",
                      ),
                    ),

                    const SizedBox(height: 15),

                    TextField(
                      controller: descController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.description),
                        labelText: "Deskripsi Kejadian",
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: ambilFoto,
              icon: const Icon(Icons.camera_alt),
              label: const Text("Ambil GPS dan Foto"),
            ),

            const SizedBox(height: 20),

            if (image != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.file(
                  image!,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

            if (position != null)
              Container(
                margin: const EdgeInsets.only(top: 20),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Latitude : ${position!.latitude}\n"
                        "Longitude : ${position!.longitude}",
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 25),

            ElevatedButton.icon(
              onPressed: submit,
              icon: const Icon(Icons.save),
              label: const Text("Simpan Laporan"),
            ),
          ],
        ),
      ),
    );
  }
}