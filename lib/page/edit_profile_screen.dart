import 'dart:io'; // Required for File
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Required for picking images

class EditProfileScreen extends StatefulWidget {
  final String currentName;
  final String currentEmail;
  final String? currentImagePath; // Added to receive existing image path

  const EditProfileScreen({
    super.key,
    required this.currentName,
    required this.currentEmail,
    this.currentImagePath, // Initialize this
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;

  // 1. Image variables
  File? _newImageFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
    _emailController = TextEditingController(text: widget.currentEmail);
    // 2. Load existing image path if it exists
    if (widget.currentImagePath != null) {
      _newImageFile = File(widget.currentImagePath!);
    }
  }

  // 3. Image Picker function
  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      setState(() {
        _newImageFile = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Details")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 4. UI for picking/viewing image
            Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundImage: _newImageFile != null
                      ? FileImage(_newImageFile!) as ImageProvider
                      : const NetworkImage(
                          'https://i.pinimg.com/736x/82/98/ee/8298ee6dab61aecfa3e621547ac4a1a8.jpg',
                        ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: const CircleAvatar(
                      radius: 18,
                      backgroundColor: Color(0xFF00E676),
                      child: Icon(
                        Icons.camera_alt,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00E676),
                ),
                onPressed: () {
                  // 5. Pass name, email, AND the image path back
                  Navigator.pop(context, {
                    'name': _nameController.text,
                    'email': _emailController.text,
                    'imagePath':
                        _newImageFile?.path, // Send the local path back
                  });
                },
                child: const Text("Save Changes"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
