import 'package:flutter/material.dart';
import 'package:wifiwithftp/history_screen.dart';
import 'package:wifiwithftp/reciver_screen.dart';
import 'package:wifiwithftp/sender_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'P2P File Transfer',
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "P2P File Transfer",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.black12,
      ),
      backgroundColor: Colors.black12,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color.fromARGB(100, 6, 43, 97),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                padding: EdgeInsets.only(
                  top: 40,
                  bottom: 40,
                  left: 60,
                  right: 60,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/images/sender.jpg', height: 100),
                  SizedBox(height: 10),
                  Text(
                    'Send File',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
              onPressed:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SenderScreen()),
                  ),
            ),
            SizedBox(height: 50),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color.fromARGB(100, 6, 43, 97),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                padding: EdgeInsets.only(
                  top: 40,
                  bottom: 40,
                  left: 60,
                  right: 60,
                ),
              ),
              child: Column(
                children: [
                  Image.asset('assets/images/receiver.jpg', height: 100),
                  SizedBox(height: 10),
                  Text(
                    "Receive File",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
              onPressed:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ReceiverScreen()),
                  ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => HistoryScreen()));
        },
        child: Image.asset('assets/images/history.jpg', width: 30,),
        backgroundColor: Color.fromARGB(100, 6, 43, 97),
      ),
    );
  }
}
