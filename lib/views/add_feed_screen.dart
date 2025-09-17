import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../controllers/add_feed_controller.dart';
import '../controllers/home_controller.dart';

class AddFeedScreen extends StatefulWidget {
  @override
  State<AddFeedScreen> createState() => _AddFeedScreenState();
}

class _AddFeedScreenState extends State<AddFeedScreen> {
  final picker = ImagePicker();
  final TextEditingController descCtrl = TextEditingController();

  Future<void> pickVideo() async {
    final XFile? file = await picker.pickVideo(source: ImageSource.gallery);
    if (file != null) {
      context.read<AddFeedController>().setVideo(File(file.path));
    }
  }

  Future<void> pickImage() async {
    final XFile? file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      context.read<AddFeedController>().setImage(File(file.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    final addCtrl = context.watch<AddFeedController>();
    final homeCtrl = context.read<HomeController>();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Add Feeds", style: TextStyle(color: Colors.white, fontSize: 18)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Center( // center inside the AppBar actions area
              child: SizedBox(
                width: 96, // control width only
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF171717),
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 2), // tiny vertical padding
                    minimumSize: Size(0, 45), // target height ~28
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap, // IMPORTANT: shrink tap target
                    visualDensity: VisualDensity(horizontal: 0, vertical: -3), // compress layout
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18),
                      side: BorderSide(color: Colors.red.shade900, width: 1),),
                  ),
                  onPressed: () async {
                    final ok = await addCtrl.uploadFeed();
                    if (ok) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Uploaded')));
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fill all fields')));
                    }
                  },
                  child: Text("Share Post", style: TextStyle(color: Colors.white, fontSize: 13)),
                ),
              ),
            ),
          ),
        ],

      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          // Video Picker
          GestureDetector(
            onTap: pickVideo,
            child: Container(
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white30, style: BorderStyle.solid),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: addCtrl.pickedVideo == null
                    ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.video_library_outlined, color: Colors.white60, size: 40),
                    SizedBox(height: 8),
                    Text("Select a video from Gallery",
                        style: TextStyle(color: Colors.white70))
                  ],
                )
                    : Text("Video Selected", style: TextStyle(color: Colors.greenAccent)),
              ),
            ),
          ),
          SizedBox(height: 16),

          // Thumbnail Picker
          GestureDetector(
            onTap: pickImage,
            child: Container(
              height: 120,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white30),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: addCtrl.pickedImage == null
                    ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.image_outlined, color: Colors.white60, size: 30),
                    SizedBox(height: 8),
                    Text("Add a Thumbnail",
                        style: TextStyle(color: Colors.white70))
                  ],
                )
                    : ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(addCtrl.pickedImage!, fit: BoxFit.cover, width: double.infinity),
                ),
              ),
            ),
          ),

          SizedBox(height: 24),
          Text("Add Description", style: TextStyle(color: Colors.white, fontSize: 16)),
          SizedBox(height: 8),
          TextField(
            controller: descCtrl,
            maxLines: 4,
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "Write something...",
              hintStyle: TextStyle(color: Colors.white54),
              filled: true,
              fillColor: Colors.white10,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (v) => addCtrl.setDesc(v),
          ),

          SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Categories This Project", style: TextStyle(color: Colors.white, fontSize: 16)),
              TextButton(
                onPressed: () {},
                child: Row(
                  children: [
                    Text("View All", style: TextStyle(color: Colors.white70)),
                    Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white70),
                  ],
                ),
              )
            ],
          ),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: homeCtrl.categories.map((c) {
              final selected = addCtrl.selectedCategories.contains(c.id);
              return ChoiceChip(
                label: Text(c.name),
                labelStyle: TextStyle(color: selected ? Colors.white : Colors.white70),
                selected: selected,
                selectedColor: Colors.red.shade900,
                backgroundColor: Colors.transparent,
                shape: StadiumBorder(side: BorderSide(color: Colors.red.shade900)),
                onSelected: (sel) {
                  final newList = List<int>.from(addCtrl.selectedCategories);
                  if (sel) newList.add(c.id); else newList.remove(c.id);
                  addCtrl.setCategories(newList);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
