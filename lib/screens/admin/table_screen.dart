import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:restaurant_billing_system/widgets/admin/orders.dart';

class TableScreen extends StatefulWidget {
  const TableScreen({super.key, required this.tableData});
  final Map<String, dynamic> tableData;

  @override
  State<TableScreen> createState() => _TableScreenState();
}

class _TableScreenState extends State<TableScreen> {
  late int tableNo;
  late bool occupied;
  bool waitingState = false;
  

  void changeOccupancy() async {
    setState(() {
      waitingState = true;
    });
    final data = await FirebaseFirestore.instance
        .collection('tables')
        .doc('table$tableNo')
        .collection('orders')
        .get();
    if (data.size != 0) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            actions: [
              ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text("OK"))
            ],
            title: const Text("Cannot unoccupy !"),
            content: const Text("Table has pending orders ! "),
          ),
        );
      }

      setState(() {
        waitingState = false;
      });
      return;
    }
    await FirebaseFirestore.instance
        .collection('tables')
        .doc('table$tableNo')
        .update({"occupied": !occupied});

    setState(() {
      occupied = !occupied;
      waitingState = false;
    });
  }

  @override
  void initState() {
    super.initState();
    tableNo = widget.tableData['table_no'];
    occupied = widget.tableData['occupied'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Table $tableNo'),
        actions: [
          if (waitingState) const CircularProgressIndicator(),
          if (!waitingState)
            StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection('tables')
                    .doc("table$tableNo")
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return const Center(
                      child: Text("Oops ! : Something went wrong."),
                    );
                  }
                  return TextButton.icon(
                      onPressed: changeOccupancy,
                      icon: Icon(occupied
                          ? Icons.check_box_outlined
                          : Icons.check_box_outline_blank_outlined),
                      label: Text(snapshot.data!.data()!['occupied']
                          ? 'Make unoccupied'
                          : 'Make Occupied'));
                })
        ],
      ),
      body: Orders(tableNo: tableNo),
    );
  }
}
