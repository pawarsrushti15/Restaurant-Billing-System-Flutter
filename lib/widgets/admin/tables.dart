import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:restaurant_billing_system/data/colors.dart';
import 'package:restaurant_billing_system/screens/admin/table_screen.dart';

class Tables extends StatelessWidget {
  const Tables({super.key, required this.tables});
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> tables;

  @override
  Widget build(BuildContext context) {
    final backColors = colors;
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.1,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20),
      padding: const EdgeInsets.all(24),
      itemCount: tables.length,
      itemBuilder: (context, index) {
        return InkWell(
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (context) =>
                  TableScreen(tableData: tables[index].data()),
            ));
          },
          borderRadius: BorderRadius.circular(20),
          child: Card(
            borderOnForeground: true,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                gradient: LinearGradient(colors: [
                  backColors[index < backColors.length ? index : index % 10]
                      .withOpacity(0.55),
                  backColors[index < backColors.length ? index : index % 10]
                      .withOpacity(0.03)
                ], end: Alignment.bottomRight, begin: Alignment.topLeft),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    'Table ${index + 1}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (tables[index].data()['occupied'])
                    Positioned(
                        bottom: 12,
                        left: 0,
                        right: 0,
                        child: Container(
                            alignment: Alignment.center,
                            color: const Color.fromARGB(142, 244, 67, 54),
                            child: const Text(
                              'Occupied !',
                              style: TextStyle(color: Colors.white),
                            )))
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
