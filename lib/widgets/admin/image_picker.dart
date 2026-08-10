import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImageGetter extends StatefulWidget {
  const ImageGetter({super.key,required this.getImg});

  final Function(File img) getImg;

  @override
  State<ImageGetter> createState() => _ImageGetterState();
}

class _ImageGetterState extends State<ImageGetter> {
  File? image;

  void _takePic() async {
    final imgPicker = ImagePicker();
    final img = await imgPicker.pickImage(source: ImageSource.camera);
    if (img == null) {
      return;
    }
    setState(() {
      image = File(img.path);
      widget.getImg(image!);
    });
  }

  void _choosePhoto() async {
    final imgPicker = ImagePicker();
    final img = await imgPicker.pickImage(source: ImageSource.gallery);
    if (img == null) {
      return;
    }
    setState(() {
      image = File(img.path);
      widget.getImg(image!);
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ElevatedButton.icon(
            onPressed: _takePic,
            icon: const Icon(Icons.camera_alt),
            label: const Text("Take a photo")),
        const SizedBox(
          height: 12,
        ),
        ElevatedButton.icon(
            onPressed: _choosePhoto,
            icon: const Icon(Icons.photo_library),
            label: const Text("Choose from gallery")),
      ],
    );

    if (image != null) {
      content = Stack(
        fit: StackFit.expand,
        alignment: Alignment.center,
        children: [
          Image.file(
            image!,
            fit: BoxFit.cover,
          ),
          Positioned(
            bottom: 5,
            right: 5,
            child: TextButton.icon(
              onPressed: () {
                setState(() {
                  image = null;
                });
              },
              icon: const Icon(Icons.restart_alt),
              label: const Text("Retake"),
            ),
          )
        ],
      );
    }

    return Container(
      width: double.infinity,
      height: 270,
      decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.primary)),
      child: content,
    );
  }
}
