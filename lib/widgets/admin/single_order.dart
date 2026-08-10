import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SingleOrder extends StatefulWidget {
  const SingleOrder({super.key, required this.orders, required this.tableNo});
  final int tableNo;
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> orders;

  @override
  State<SingleOrder> createState() => _SingleOrderState();
}

class _SingleOrderState extends State<SingleOrder> {
  void onDelete(String dishName, num price) async {
    try {
      final data = await FirebaseFirestore.instance
          .collection('tables')
          .doc('table${widget.tableNo}')
          .get();
      final oldTotal = data.data()!['total'];
      await FirebaseFirestore.instance
          .collection('tables')
          .doc('table${widget.tableNo}')
          .update({"total": oldTotal - price});
      await FirebaseFirestore.instance
          .collection('tables')
          .doc('table${widget.tableNo}')
          .collection('orders')
          .doc(dishName)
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

    if (mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Dish removed !")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: widget.orders.length,
      itemBuilder: (context, index) {
        final order = widget.orders[index].data();

        return ListTile(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text('${order['dish_name']}',
                  style: Theme.of(context).textTheme.titleMedium),
              Text('${order['quantity']}',
                  style: Theme.of(context).textTheme.titleMedium),
              Text('${order['rate']}',
                  style: Theme.of(context).textTheme.titleMedium),
              Text('${order['price']}',
                  style: Theme.of(context).textTheme.titleMedium)
            ],
          ),
          trailing: IconButton(
            color: Colors.red,
            icon: const Icon(Icons.delete_forever),
            onPressed: () {
              onDelete(order['dish_name'], order['price']);
            },
          ),
        );
      },
    );
  }
}
