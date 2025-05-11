import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'Helper/database_helper.dart';

class ReceiverScreen extends StatefulWidget {
  const ReceiverScreen({super.key});

  @override
  State<ReceiverScreen> createState() => _ReceiverScreenState();
}

class _ReceiverScreenState extends State<ReceiverScreen> {
  String? ipAddress;
  ServerSocket? server;
  double progress = 0.0;
  final DatabaseHelper dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> historyList = [];
  final issent = 'false';
  late var fp = '';

  void fetchHistory() async {
    final data = await dbHelper.getHistory();
    setState(() {
      historyList = data;
    });
  }

  void addNewHistory(String filename, String filepath, String issent) async {
    String now = DateFormat.yMMMd().format(DateTime.now());
    if (historyList.isNotEmpty) {
      await dbHelper.insertHistory(filename, filepath, now, issent);
    }
    fetchHistory();
  }

  @override
  void initState() {
    super.initState();
    requestPermission().then((_) => startServer());
    fetchIP();
    fetchHistory();
  }

  Future<String?> getLocalIpAddress() async {
    for (var interface in await NetworkInterface.list()) {
      for (var addr in interface.addresses) {
        if (addr.type == InternetAddressType.IPv4 &&
            !addr.isLoopback &&
            addr.address.startsWith('192.168')) {
          return addr.address; // typical local IP
        }
      }
    }
    return null;
  }

  void fetchIP() async {
    final ip = await getLocalIpAddress();
    setState(() {
      ipAddress = ip ?? "Not found";
    });
  }

  Future<void> requestPermission() async {
    await Permission.storage.request();
    await Permission.manageExternalStorage.request();
  }

  Future<String> getDownloadPath() async {
    Directory? dir = Directory('/storage/emulated/0/Download');
    if (await dir.exists()) return dir.path;
    return (await getExternalStorageDirectory())!.path;
  }

  Future<void> startServer() async {
    server = await ServerSocket.bind(InternetAddress.anyIPv4, 4040);
    server!.listen((client) async {
      List<int> buffer = [];
      String filename = '';
      int fileSize = 0;
      int receivedBytes = 0;
      bool metadataParsed = false;
      File? file;
      IOSink? sink;

      client.listen(
        (data) async {
          if (!metadataParsed) {
            buffer.addAll(data);
            final index = buffer.indexOf(10); // newline separator
            if (index != -1) {
              // Parse "filename|size"
              final header =
                  String.fromCharCodes(buffer.sublist(0, index)).trim();
              final parts = header.split('|');
              filename = parts[0];
              fileSize = int.parse(parts[1]);
              final fileBytes = buffer.sublist(index + 1);

              final downloadPath = await getDownloadPath();
              fp = downloadPath;
              file = File('$downloadPath/$filename');
              sink = file!.openWrite();

              if (fileBytes.isNotEmpty) {
                sink!.add(fileBytes);
                receivedBytes += fileBytes.length;
                updateProgress(receivedBytes, fileSize);
              }
              metadataParsed = true;
            }
          } else {
            sink?.add(data);
            receivedBytes += data.length;
            updateProgress(receivedBytes, fileSize);
          }
        },
        onDone: () async {
          await sink?.close();
          setState(() {
            ipAddress = "File received: $filename";
            progress = 1.0;
            addNewHistory(filename, fp, issent);
          });
          if (file != null) OpenFile.open(file!.path);
        },
      );
    });

    setState(() async {
      ipAddress = await getLocalIpAddress();
    });
  }

  void updateProgress(int received, int total) {
    setState(() {
      progress = total > 0 ? received / total : 0;
    });
  }

  @override
  void dispose() {
    server?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Receiver", style: TextStyle(color: Colors.white)),
        leading: BackButton(color: Colors.white),
        backgroundColor: Colors.black26,
      ),
      backgroundColor: Colors.black26,
      body: Padding(
        padding: EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'IP Address: $ipAddress',
              style: TextStyle(fontSize: 16, color: Colors.white),
            ),
            SizedBox(height: 20),
            LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.grey[300],
              color: Colors.blue,
            ),
            SizedBox(height: 10),
            Text(
              "${(progress * 100).toStringAsFixed(1)}%",
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

// class ReceiverScreen extends StatefulWidget {
//   const ReceiverScreen({super.key});
//   @override
//   State<ReceiverScreen> createState() => _ReceiverScreenState();
// }
//
// class _ReceiverScreenState extends State<ReceiverScreen> {
//   String? ipAddress;
//   ServerSocket? server;
//
//   @override
//   void initState() {
//     super.initState();
//     requestPermission().then((_) => startServer());
//     fetchIP();
//   }
//
//   Future<String?> getLocalIpAddress() async {
//     for (var interface in await NetworkInterface.list()) {
//       for (var addr in interface.addresses) {
//         if (addr.type == InternetAddressType.IPv4 &&
//             !addr.isLoopback &&
//             addr.address.startsWith('192.168')) {
//           return addr.address; // typical local IP
//         }
//       }
//     }
//     return null;
//   }
//
//   void fetchIP() async {
//     final ip = await getLocalIpAddress();
//     setState(() {
//       ipAddress = ip ?? "Not found";
//     });
//   }
//
//   Future<void> requestPermission() async {
//     await Permission.storage.request();
//     await Permission.manageExternalStorage.request();
//   }
//
//   Future<String> getDownloadPath() async {
//     // Android: /storage/emulated/0/Download
//     Directory? dir = Directory('/storage/emulated/0/Download/');
//     if (await dir.exists()) return dir.path;
//     return (await getExternalStorageDirectory())!.path;
//   }
//
//   Future<void> startServer() async {
//     server = await ServerSocket.bind(InternetAddress.anyIPv4, 4040);
//     server!.listen((client) async {
//       List<int> buffer = [];
//       String filename = '';
//       bool filenameParsed = false;
//       File? file;
//       IOSink? sink;
//
//       client.listen(
//             (data) async {
//           if (!filenameParsed) {
//             buffer.addAll(data);
//             final index = buffer.indexOf(10); // 10 = newline character \n
//             if (index != -1) {
//               filename = String.fromCharCodes(buffer.sublist(0, index)).trim();
//               final fileBytes = buffer.sublist(index + 1);
//
//               final downloadPath = await getDownloadPath();
//               file = File('$downloadPath/$filename');
//               sink = file!.openWrite();
//
//               if (fileBytes.isNotEmpty) {
//                 sink!.add(fileBytes);
//               }
//
//               filenameParsed = true;
//             }
//           } else {
//             sink?.add(data);
//           }
//         },
//         onDone: () async {
//           await sink?.close();
//           setState(() {
//             ipAddress = "File saved as: $filename";
//           });
//           if (file != null) {
//             OpenFile.open(file!.path);
//           }
//         },
//       );
//     });
//
//     setState(() async {
//       ipAddress = await getLocalIpAddress();
//     });
//   }
//
//   @override
//   void dispose() {
//     server?.close();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Receiver")),
//       body: Center(child: Text('IP Address: $ipAddress')),
//     );
//   }
// }
