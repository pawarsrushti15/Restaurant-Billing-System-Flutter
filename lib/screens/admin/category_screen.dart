import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:restaurant_billing_system/screens/admin/dishes_screen.dart';
import 'package:restaurant_billing_system/widgets/admin/category_adder.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key, this.tableNo = -1});

  final int tableNo;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  bool _isDeleting = false;

  void deleteCat(String doc) async {
    setState(() {
      _isDeleting = true;
    });
    try {
      final data = await FirebaseFirestore.instance
          .collection('menu')
          .doc(doc)
          .collection('dishes')
          .get();
      if (data.size == 0) {
        await FirebaseFirestore.instance.collection('menu').doc(doc).delete();
      } else {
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
              title: const Text("Cannot delete !"),
              content: const Text("This category is not empty ! "),
            ),
          );
        }
      }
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
                onPressed: () async {
                  await showModalBottomSheet(
                    useSafeArea: true,
                    isScrollControlled: true,
                    context: context,
                    builder: (context) {
                      return const CategoryAdder();
                    },
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text("Add Category"))
        ],
        title: const Text("Menu > Categories"),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('menu').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("No Category present"),
            );
          }
          if (snapshot.hasError) {
            return const Center(
              child: Text("Oops ! : Something went wrong."),
            );
          }
          final cats = snapshot.data!.docs;
          return ListView.builder(
              padding: const EdgeInsets.only(top: 15),
              itemCount: cats.length,
              itemBuilder: (context, index) {
                String categoryName = cats[index].data()['name'];
                return ListTile(
                    contentPadding: const EdgeInsets.only(left: 15),
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => DishesScreen(
                          catName: categoryName,
                          tableNo: widget.tableNo,
                        ),
                      ));
                    },
                    title: Text(categoryName,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge!
                            .copyWith(fontWeight: FontWeight.normal)),
                    leading: widget.tableNo < 0
                        ? IconButton(
                            color: _isDeleting
                                ? Colors.transparent
                                : const Color.fromARGB(126, 244, 67, 54),
                            onPressed: !_isDeleting
                                ? () {
                                    deleteCat(categoryName);
                                  }
                                : () {},
                            icon: const Icon(Icons.delete_forever))
                        : null);
              });
        },
      ),
    );
  }
}
