import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:restaurant_billing_system/screens/admin/category_screen.dart';

class AdminDrawer extends StatefulWidget {
  const AdminDrawer({super.key});

  @override
  State<AdminDrawer> createState() => _AdminDrawerState();
}

class _AdminDrawerState extends State<AdminDrawer> {
  void delTable(int noTables, bool isOccupied) async {
    if (noTables == 0) {
      return;
    }

    if (isOccupied) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Oops !"),
          content: const Text("Table is occupied cannot remove."),
          actions: [
            ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('OK'))
          ],
        ),
      );
      return;
    }
    try {
      FirebaseFirestore.instance
          .collection('tables')
          .doc('table$noTables')
          .delete();
    } catch (error) {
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
            title: const Text("Something went wrong !"),
            content: Text("Please try again later : $error"),
          ),
        );
      }
    }
  }

  void addTable(int noTables) async {
    try {
      FirebaseFirestore.instance
          .collection('tables')
          .doc('table${noTables + 1}')
          .set({'occupied': false, "table_no": noTables + 1, 'total': 0});
    } catch (error) {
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
            title: const Text("Something went wrong !"),
            content: Text("Please try again later : $error"),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.fromARGB(255, 243, 237, 249),
                  Color.fromARGB(255, 204, 160, 252)
                ],
                end: Alignment.bottomCenter,
                begin: Alignment.topCenter,
              ),
            ),
            child: SizedBox(
                width: double.maxFinite,
                child: Image.asset(
                  'assets/images/logo.png',
                )),
          ),
          StreamBuilder(
              stream:
                  FirebaseFirestore.instance.collection('tables').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                }
                if (snapshot.hasError) {
                  return const Center(child: Text('Something went wrong !'));
                }
                final tables = snapshot.data!.docs;
                int noTables = tables.length;
                return ListTile(
                  leading: IconButton(
                      onPressed: () {
                        int index = noTables - 1;
                        delTable(noTables, tables[index].data()['occupied']);
                      },
                      icon: const Icon(Icons.remove)),
                  title: Text(
                    "Tables : $noTables",
                    textAlign: TextAlign.center,
                  ),
                  trailing: IconButton(
                      onPressed: () {
                        addTable(noTables);
                      },
                      icon: const Icon(Icons.add)),
                );
              }),
          ListTile(
            title: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.edit),
                SizedBox(width: 6),
                Text('Edit Menu', textAlign: TextAlign.center),
              ],
            ),
            onTap: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => const CategoryScreen(),
              ));
            },
          )
        ],
      ),
    );
  }
}
