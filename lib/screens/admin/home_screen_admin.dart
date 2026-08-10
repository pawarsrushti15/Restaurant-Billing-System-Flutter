import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:restaurant_billing_system/widgets/admin/drawer.dart';
import 'package:restaurant_billing_system/widgets/admin/tables.dart';

class HomeScreenAdmin extends StatefulWidget {
  const HomeScreenAdmin({super.key});

  @override
  State<HomeScreenAdmin> createState() => _HomeScreenAdminState();
}

class _HomeScreenAdminState extends State<HomeScreenAdmin> {
  DocumentSnapshot<Map<String, dynamic>>? userData;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AdminDrawer(),
      appBar: AppBar(
        actions: [
          IconButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    actions: [
                      ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: const Text("Cancel")),
                      ElevatedButton(
                          onPressed: () {
                            FirebaseAuth.instance.signOut();
                            Navigator.pop(context);
                          },
                          child: const Text("Log out"))
                    ],
                    title: const Text("Log out"),
                    content: const Text("Do you want to log out ?"),
                  ),
                );
              },
              icon: Icon(
                Icons.exit_to_app,
                color: Theme.of(context).colorScheme.primary,
              ))
        ],
        title: const Text("Restaurant Billing"),
      ),
      body: StreamBuilder(
          stream: FirebaseFirestore.instance
              .collection('tables')
              .orderBy('table_no', descending: false)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            }
            if (snapshot.hasError) {
              return Center(
                  child: Text(
                'Something went wrong !',
                style: Theme.of(context).textTheme.bodyLarge,
              ));
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(
                  child: Text('No tables available !',
                      style: Theme.of(context).textTheme.bodyLarge));
            }
            final tables = snapshot.data!.docs;
            return Tables(tables: tables);
          }),
    );
  }
}
