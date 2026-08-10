import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class CategoryAdder extends StatefulWidget {
  const CategoryAdder({super.key});

  @override
  State<CategoryAdder> createState() => _CategoryAdderState();
}

class _CategoryAdderState extends State<CategoryAdder> {
  final form = GlobalKey<FormState>();
  String catName = '';
  bool _isSaving = false;

  void onSaved() async {
    bool isValid = form.currentState!.validate();

    if (!isValid) {
      return;
    }

    form.currentState!.save();
    setState(() {
      _isSaving = true;
    });
    try {
      await FirebaseFirestore.instance
          .collection('menu')
          .doc(catName)
          .set({'name': catName, }, SetOptions(merge: false));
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
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyBoard = MediaQuery.of(context).viewInsets.bottom;
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 20, 20, keyBoard + 50),
          child: Form(
            key: form,
            child: Column(
              children: [
                TextFormField(
                  style: const TextStyle(color: Colors.white),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please Enter Valid Category !";
                    }
                    return null;
                  },
                  decoration:
                      const InputDecoration(label: Text('Category name :')),
                  onSaved: (newValue) {
                    catName = newValue!;
                  },
                ),
                const SizedBox(
                  height: 30,
                ),
                if (_isSaving)
                  const Center(
                    child: CircularProgressIndicator(),
                  ),
                if (!_isSaving)
                  ElevatedButton.icon(
                      onPressed: onSaved,
                      icon: const Icon(Icons.save),
                      label: const Text("Save Category"))
              ],
            ),
          ),
        );
      },
    );
  }
}
