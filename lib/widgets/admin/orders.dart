import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:restaurant_billing_system/screens/admin/category_screen.dart';
import 'package:restaurant_billing_system/widgets/admin/print_bill.dart';
import 'package:restaurant_billing_system/widgets/admin/single_order.dart';

class Orders extends StatefulWidget {
  const Orders({super.key, required this.tableNo});

  final int tableNo;

  @override
  State<Orders> createState() => _OrdersState();
}

class _OrdersState extends State<Orders> {
  num total = 0;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection('tables')
          .doc('table${widget.tableNo}')
          .collection('orders')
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
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              children: [
                const Expanded(
                    child: Center(child: Text("Nothing has been oreded."))),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) =>
                            CategoryScreen(tableNo: widget.tableNo),
                      ));
                    },
                    icon: const Icon(Icons.add),
                    label: Text(
                      "Add Dishes",
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final orders = snapshot.data!.docs;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text(
                    "Dish Name",
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 17),
                  ),
                  Text(
                    "Quantity",
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 17),
                  ),
                  Text(
                    "Rate",
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 17),
                  ),
                  Text(
                    "Price",
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 17),
                  ),
                  const Text(
                    "Remove",
                    style: TextStyle(color: Colors.red, fontSize: 17),
                  ),
                ],
              ),
            ),
            Expanded(
                child: SingleOrder(orders: orders, tableNo: widget.tableNo)),
            const SizedBox(height: 12),
            StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection('tables')
                    .doc('table${widget.tableNo}')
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
                  if (!snapshot.hasData) {
                    return const SizedBox();
                  }
                  total = snapshot.data!.data()!['total']; 
                  return Text(
                    "Total : ${snapshot.data!.data()!['total']}",
                    style: Theme.of(context).textTheme.titleMedium,
                  );
                }),
            Padding(
              padding: const EdgeInsets.only(bottom: 12, top: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) =>
                              CategoryScreen(tableNo: widget.tableNo),
                        ));
                      },
                      icon: const Icon(Icons.add),
                      label: Text(
                        "Add Dishes",
                        style: Theme.of(context).textTheme.titleMedium,
                      )),
                  if (orders.isNotEmpty)
                    ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => PrintBill(
                                orders: orders, tableNo: widget.tableNo,total : total),
                          ));
                        },
                        icon: const Icon(Icons.print),
                        label: Text(
                          "Print Bill !",
                          style: Theme.of(context).textTheme.titleMedium,
                        )),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
