import 'package:flutter/material.dart';
import 'Helper/database_helper.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {

  final DatabaseHelper dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> historyList = [];
  late var temp = false;

  void fetchHistory() async {
    final data = await dbHelper.getHistory();
    setState(() {
      historyList = data;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('History', style: TextStyle(color: Colors.white),), backgroundColor: Colors.black, leading: BackButton(color: Colors.white,),),
      backgroundColor: Colors.black,
      body: historyList.isEmpty
          ? Center(child: Text("No transfer history yet.", style: TextStyle(color: Colors.white),))
          : ListView.builder(
        itemCount: historyList.length,
        itemBuilder: (context, index) {
          final item = historyList[index];
          if (item['issent'] == 'true') {
            temp = true;
          }
          return ListTile(
            leading: Icon(temp ? Icons.upload : Icons.download, color: Colors.white,),
            title: Text(item['filename'], style: TextStyle(color: Colors.white),),
            subtitle: Text(
              "${temp ? "Sent" : "Received"} • ${item['datetime']}",
              style: TextStyle(color: Colors.white),
            ),
          );
        },
      ),
    );
  }
}
