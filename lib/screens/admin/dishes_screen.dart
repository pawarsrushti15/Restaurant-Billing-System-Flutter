import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:restaurant_billing_system/screens/admin/dish_adder_screen.dart';
import 'package:restaurant_billing_system/widgets/admin/add_to_order.dart';
import 'package:transparent_image/transparent_image.dart';

class DishesScreen extends StatefulWidget {
  const DishesScreen({super.key, required this.catName, required this.tableNo});
  final String catName;
  final int tableNo;

  @override
  State<DishesScreen> createState() => _DishesScreenState();
}

class _DishesScreenState extends State<DishesScreen> {
  bool _isDeleting = false;

  void onAddDish(Map<String, dynamic> dish) async {
    showModalBottomSheet(
      useSafeArea: true,
      isScrollControlled: true,
      context: context,
      builder: (context) => AddToOrder(
        dish: dish,
        tableNo: widget.tableNo,
      ),
    );
  }

  void deleteDish(String doc) async {
    setState(() {
      _isDeleting = true;
    });
    try {
      await FirebaseFirestore.instance
          .collection('menu')
          .doc(widget.catName)
          .collection('dishes')
          .doc(doc)
          .delete();
      await FirebaseStorage.instance
          .ref()
          .child('dish_photos')
          .child('${widget.catName}-$doc.jpg')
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

    setState(() {
      _isDeleting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (widget.tableNo < 0)
            TextButton.icon(
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            DishAdderScreen(catName: widget.catName),
                      ));
                },
                icon: const Icon(Icons.add),
                label: const Text("Add Dish"))
        ],
        title: Text(widget.catName),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('menu')
            .doc(widget.catName)
            .collection('dishes')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("No dish available"),
            );
          }
          if (snapshot.hasError) {
            return const Center(
              child: Text("Oops ! : Something went wrong."),
            );
          }
          final dishes = snapshot.data!.docs;
          return ListView.builder(
            itemCount: dishes.length,
            itemBuilder: (context, index) {
              final dish = dishes[index].data();
              final iconColor =
                  dish['type'] == 'veg' ? Colors.green : Colors.red;
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                clipBehavior: Clip.hardEdge,
                child: Stack(
                  children: [
                    FadeInImage(
                      placeholder: MemoryImage(kTransparentImage),
                      image: NetworkImage(dish['image']),
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                        right: 0,
                        left: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          color: Colors.black54,
                          child: Column(
                            children: [
                              const SizedBox(
                                height: 5,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    dish['dish_name'],
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge!
                                        .copyWith(
                                          fontSize: 25,
                                        ),
                                  ),
                                  const SizedBox(width: 12),
                                  Container(
                                    decoration: BoxDecoration(
                                        border: Border.all(color: iconColor)),
                                    height: 17,
                                    width: 17,
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.circle,
                                      color: iconColor,
                                      size: 12,
                                    ),
                                  )
                                ],
                              ),
                              const SizedBox(
                                height: 2,
                              ),
                              Text('${dish['ingredients']}',
                                  style: const TextStyle(
                                      fontSize: 17, color: Colors.white),
                                  textAlign: TextAlign.center),
                              const SizedBox(
                                height: 2,
                              ),
                              Text(
                                'Calories : ${dish['calories']} Kcal \t Rate : ₹ ${dish['rate']}',
                                style: const TextStyle(
                                    fontSize: 17, color: Colors.white),
                              ),
                              if (widget.tableNo > 0)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 5),
                                  child: ElevatedButton.icon(
                                      onPressed: () {
                                        onAddDish(dish);
                                      },
                                      icon: const Icon(Icons.add),
                                      label: const Text("Add dish")),
                                ),
                              if (widget.tableNo < 0)
                                IconButton(
                                    onPressed: _isDeleting
                                        ? () {}
                                        : () {
                                            deleteDish(dish['dish_name']);
                                          },
                                    icon: Icon(
                                      Icons.delete_forever,
                                      color: _isDeleting
                                          ? Colors.transparent
                                          : Colors.red,
                                      size: 35,
                                    )),
                            ],
                          ),
                        ))
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
