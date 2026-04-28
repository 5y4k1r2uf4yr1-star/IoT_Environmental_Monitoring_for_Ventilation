import 'package:flutter/material.dart';
import 'AuthPage.dart';

class Frontpage extends StatefulWidget {
  const Frontpage({super.key});

  @override
  State<Frontpage> createState() => _FrontpageState();
}

class _FrontpageState extends State<Frontpage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // THE NEW GIF IMAGE (Make sure you download a gif and put it in your assets folder!)
          Center(
            child: Image.network('https://upload.wikimedia.org/wikipedia/commons/4/44/Ambox_warning_psycho.gif', width: 200, height: 200, fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // Fallback icon just in case you forget to add the gif to pubspec.yaml
                return Icon(Icons.radar, size: 150, color: Colors.red[900]);
              },
            ),
          ),
          const SizedBox(height: 30),
          Center(
            child: Text('Sanctum Overseer',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.orangeAccent)),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text('IoT Environmental Monitoring for Ventilation',
                style: TextStyle(fontSize: 16, color: Colors.grey[400])),
          ),
          const SizedBox(height: 50),
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[900],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)) // Capsule button
              ),
              onPressed: (){
                ElevatedButton.styleFrom();
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const AuthPage()));
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                child: Text('ENTER SYSTEM', style: TextStyle(fontSize: 20, color: Colors.white, letterSpacing: 2)),
              ),
            ),
          )
        ],
      ),
    );
  }
}