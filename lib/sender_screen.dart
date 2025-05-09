import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class SenderScreen extends StatefulWidget {
  const SenderScreen({super.key});

  @override
  State<SenderScreen> createState() => _SenderScreenState();
}

class _SenderScreenState extends State<SenderScreen> {
  String status = "Select a file to send";
  double progress = 0.0;

  Future<void> sendFile(String filePath, String ip) async {
    try {
      final socket = await Socket.connect(ip, 4040);
      final file = File(filePath);
      final filename = file.uri.pathSegments.last;
      final fileSize = await file.length();
      final header = "$filename|$fileSize\n";

      socket.add(header.codeUnits);

      final stream = file.openRead();
      int sentBytes = 0;

      await for (final chunk in stream) {
        socket.add(chunk);
        sentBytes += chunk.length;
        setState(() {
          progress = sentBytes / fileSize;
          status = "Sending: ${(progress * 100).toStringAsFixed(1)}%";
        });
      }

      await socket.flush();
      await socket.close();

      setState(() {
        status = "File sent successfully.";
        progress = 1.0;
      });
    } catch (e) {
      setState(() {
        status = "Error: $e";
      });
    }
  }

  // Future<void> sendFile(String filePath, String ip) async {
  //   try {
  //     final socket = await Socket.connect(ip, 4040);
  //     final file = File(filePath);
  //     final filename = file.uri.pathSegments.last;
  //     final fileBytes = await file.readAsBytes();
  //
  //     final fileSize = fileBytes.length;
  //
  //     // Send filename and file size
  //     socket.write("$filename|$fileSize\n");
  //     socket.add(fileBytes);
  //
  //     await socket.flush();
  //     await socket.close();
  //
  //     setState(() {
  //       status = "File sent successfully.";
  //     });
  //   } catch (e) {
  //     setState(() {
  //       status = "Error: $e";
  //     });
  //   }
  // }

  // Future<void> sendFile(String filePath, String ip) async {
  //   try {
  //     final socket = await Socket.connect(ip, 4040);
  //     final file = File(filePath);
  //     final filename = file.uri.pathSegments.last;
  //     final bytes = await file.readAsBytes();
  //
  //     // Send filename first followed by a separator
  //     socket.write("$filename\n");
  //     socket.add(bytes);
  //
  //     await socket.flush();
  //     await socket.close();
  //
  //     setState(() {
  //       status = "File sent successfully.";
  //     });
  //   } catch (e) {
  //     setState(() {
  //       status = "File Not Found!";
  //     });
  //   }
  // }

  void pickAndSendFile() async {
    final result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.single.path != null) {
      final filePath = result.files.single.path!;
      final ipController = TextEditingController();
      await showDialog(
        context: context,
        builder:
            (_) => AlertDialog(
              title: const Text("Enter Receiver IP"),
              content: TextField(
                controller: ipController,
                decoration: const InputDecoration(hintText: "e.g. 192.168.1.5"),
              ),
              actions: [
                TextButton(
                  child: const Text("Send"),
                  onPressed: () {
                    Navigator.pop(context);
                    sendFile(filePath, ipController.text.trim());
                  },
                ),
              ],
            ),
      );
    } else {
      setState(() {
        status = "No file selected.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Sender", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black26,
        leading: BackButton(color: Colors.white),
      ),
      backgroundColor: Colors.black26,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(status, style: TextStyle(color: Colors.white, fontSize: 16)),
            SizedBox(height: 40),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color.fromARGB(100, 6, 43, 97),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                padding: EdgeInsets.only(top: 40, bottom: 40, left: 40, right: 40)
              ),
              onPressed: pickAndSendFile,
              child: Column(
                children: [
                  Image.asset('assets/images/select.jpg', height: 100),
                  SizedBox(height: 20),
                  Text(
                    "Select and Send File",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
