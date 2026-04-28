import 'package:flutter/material.dart';

class AcademicIntegrityPage extends StatefulWidget {
  const AcademicIntegrityPage({super.key});

  @override
  State<AcademicIntegrityPage> createState() => _AcademicIntegrityPageState();
}

class _AcademicIntegrityPageState extends State<AcademicIntegrityPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.red[900],
        title: const Text('Academic Covenant', style: TextStyle(color: Colors.white)),
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          const Center(
            child: Icon(Icons.menu_book, size: 80, color: Colors.orangeAccent),
          ),
          const SizedBox(height: 10),
          const Center(
            child: Text('Declaration of Truth',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
          const SizedBox(height: 30),

          Card(
            color: Colors.grey[900],
            child: const Center(
                child: Padding(
                  padding: EdgeInsets.all(15.0),
                  child: Text(
                    'I, Syakir Zufayri, declare that this assessment is my sole effort.\n\n'
                        'No wholesale copying of code from any resource has been committed. '
                        'All references and external libraries (like Firebase) are properly utilized without claiming false ownership.',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.orangeAccent),
                    textAlign: TextAlign.center,
                  ),
                )
            ),
          )
        ],
      ),
    );
  }
}