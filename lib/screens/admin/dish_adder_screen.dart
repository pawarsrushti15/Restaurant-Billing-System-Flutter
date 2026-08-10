import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:restaurant_billing_system/widgets/admin/image_picker.dart';

class DishAdderScreen extends StatefulWidget {
  const DishAdderScreen({super.key, required this.catName});
  final String catName;

  @override
  State<DishAdderScreen> createState() {
    return _DishAdderScreenState();
  }
}

class _DishAdderScreenState extends State<DishAdderScreen> {
  final _dishNameController = TextEditingController();
  final _ingredientsController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _rateController = TextEditingController();
  String type = 'veg';
  String dishName = '';
  String ingredients = '';
  String calories = '';
  String rate = '';
  bool _isSaving = false;
  File? image;

  @override
  void dispose() {
    super.dispose();
    _dishNameController.dispose();
    _caloriesController.dispose();
    _ingredientsController.dispose();
    _rateController.dispose();
  }

  void getImg(File img) {
    image = img;
  }

  void _onSave() async {
    dishName = _dishNameController.text;
    ingredients = _ingredientsController.text;
    calories = _caloriesController.text;
    rate = _rateController.text;

    if (dishName.trim().isEmpty) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Input Error ! "),
            content: const Text("Please enter dish name !"),
            actions: [
              ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text("OK")),
            ],
          );
        },
      );
      return;
    } else if (ingredients.trim().isEmpty) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Input Error ! "),
            content: const Text("Please enter ingredients !"),
            actions: [
              ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text("OK")),
            ],
          );
        },
      );
      return;
    } else if (int.tryParse(calories) == null) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Input Error ! "),
            content: const Text("Please enter valid calories !"),
            actions: [
              ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text("OK")),
            ],
          );
        },
      );
      return;
    } else if (int.tryParse(rate) == null) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Input Error ! "),
            content: const Text("Please enter valid rate !"),
            actions: [
              ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text("OK")),
            ],
          );
        },
      );
      return;
    } else if (image == null) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Input Error ! "),
            content: const Text("Please choose photo !"),
            actions: [
              ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text("OK")),
            ],
          );
        },
      );
      return;
    }
    //validation complete

    setState(() {
      _isSaving = true;
    });
    try {
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('dish_photos')
          .child('${widget.catName}-$dishName.jpg');

      await storageRef.putFile(image!);
      final imgUrl = await storageRef.getDownloadURL();

      await FirebaseFirestore.instance
          .collection('menu')
          .doc(widget.catName)
          .collection('dishes')
          .doc(dishName)
          .set({
        'dish_name': dishName,
        'type': type,
        'ingredients': ingredients,
        'calories': int.parse(calories),
        'rate': int.parse(rate),
        'image': imgUrl,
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
      _isSaving = false;
    });
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Dish !")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          children: [
            TextField(
              maxLines: 1,
              style: const TextStyle(color: Colors.white),
              controller: _dishNameController,
              decoration: const InputDecoration(label: Text("Dish Name :")),
            ),
            const SizedBox(
              height: 20,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Radio(
                  value: 'veg',
                  groupValue: type,
                  onChanged: (value) {
                    if (value == null) {
                      return;
                    }
                    setState(() {
                      type = value;
                    });
                  },
                ),
                Text(
                  "Vegetarian",
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall!
                      .copyWith(fontWeight: FontWeight.normal),
                ),
                const SizedBox(
                  width: 50,
                ),
                Radio(
                  value: 'non-veg',
                  groupValue: type,
                  onChanged: (value) {
                    if (value == null) {
                      return;
                    }
                    setState(() {
                      type = value;
                    });
                  },
                ),
                Text(
                  "Non-Vegetarian",
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall!
                      .copyWith(fontWeight: FontWeight.normal),
                )
              ],
            ),
            TextField(
              style: const TextStyle(color: Colors.white),
              controller: _ingredientsController,
              decoration: const InputDecoration(label: Text("ingredients / Description :")),
            ),
            const SizedBox(
              height: 12,
            ),
            TextField(
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              controller: _caloriesController,
              decoration:
                  const InputDecoration(label: Text("Calories (Kcal) :")),
            ),
            const SizedBox(
              height: 12,
            ),
            TextField(
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              controller: _rateController,
              decoration: const InputDecoration(label: Text("Rate (rupees) :")),
            ),
            const SizedBox(
              height: 12,
            ),
            ImageGetter(getImg: getImg),
            const SizedBox(
              height: 18,
            ),
            if (_isSaving) const CircularProgressIndicator(),
            if (!_isSaving)
              ElevatedButton.icon(
                  onPressed: _onSave,
                  icon: const Icon(Icons.save),
                  label: const Text("Save Dish"))
          ],
        ),
      ),
    );
  }
}
