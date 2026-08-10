import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddToOrder extends StatefulWidget {
  const AddToOrder({super.key, required this.dish, required this.tableNo});
  final Map<String, dynamic> dish;
  final int tableNo;

  @override
  State<AddToOrder> createState() => _AddToOrderState();
}

class _AddToOrderState extends State<AddToOrder> {
  num price = 0;
  int quantity = 0;
  final _form = GlobalKey<FormState>();
  bool _isAdding = false;

  onAddToOrder() async {
    final isValid = _form.currentState!.validate();

    if (!isValid) {
      return;
    }
    _form.currentState!.save();

    setState(() {
      _isAdding = true;
    });
    try {
      final oldData = await FirebaseFirestore.instance
          .collection('tables')
          .doc('table${widget.tableNo}').collection('orders').doc(widget.dish['dish_name'])
          .get();

      if(oldData.exists){
        if(mounted){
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
            title: const Text("Already orderd !"),
            content: const Text("Please delete existing order to re-order"),
          ),
        );
        }
        setState(() {
          _isAdding = false;
        });
        return;
      }

      

      final data = await FirebaseFirestore.instance
          .collection('tables')
          .doc('table${widget.tableNo}')
          .get();
      final total = data.data()!['total'];

      await FirebaseFirestore.instance
          .collection('tables')
          .doc('table${widget.tableNo}')
          .update({"occupied": true, 'total': total + price});
      await FirebaseFirestore.instance
          .collection('tables')
          .doc('table${widget.tableNo}')
          .collection('orders')
          .doc(widget.dish['dish_name'])
          .set({
        'dish_name': widget.dish['dish_name'],
        'rate': widget.dish['rate'],
        'quantity': quantity,
        'price': price,
      }, SetOptions(merge: false));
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
    setState(() {
      _isAdding = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Item was ordered !")));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.of(context).viewInsets.bottom;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(12, 12, 12, keyboard + 20),
          child: Form(
              key: _form,
              child: Column(
                children: [
                  Text(
                    widget.dish['dish_name'],
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  Row(
                    children: [
                      const SizedBox(
                        width: 70,
                      ),
                      Expanded(
                        child: TextFormField(
                          decoration:
                              const InputDecoration(label: Text("Quantity : ")),
                          keyboardType: TextInputType.number,
                          maxLength: 3,
                          style: const TextStyle(color: Colors.white),
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty ||
                                value.trim() == '0' ||
                                int.tryParse(value) == null) {
                              return 'Invalid';
                            }
                            return null;
                          },
                          onChanged: (value) {
                            if (value.trim().isEmpty ||
                                int.tryParse(value) == null) {
                              setState(() {
                                quantity = 0;
                              });
                              return;
                            }
                            setState(() {
                              quantity = int.tryParse(value)!;
                              price = quantity * (widget.dish['rate']);
                            });
                          },
                          onSaved: (newValue) {
                            quantity = int.parse(newValue!);
                          },
                        ),
                      ),
                      const SizedBox(
                        width: 70,
                      ),
                      Text(
                        "Price : $price",
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge!
                            .copyWith(fontSize: 20, color: Colors.white),
                      ),
                      const SizedBox(
                        width: 70,
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  !_isAdding
                      ? ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .secondaryContainer),
                          onPressed: onAddToOrder,
                          child: const Text(
                            "Add to orders",
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        )
                      : const CircularProgressIndicator()
                ],
              )),
        );
      },
    );
  }
}
