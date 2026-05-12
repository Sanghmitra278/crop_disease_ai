import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';

import 'home_pg.dart';

class SelectFruitsAndVeggiesScreen extends StatefulWidget {
  const SelectFruitsAndVeggiesScreen({super.key});

  @override
  _SelectFruitsAndVeggiesScreenState createState() =>
      _SelectFruitsAndVeggiesScreenState();
}

class _SelectFruitsAndVeggiesScreenState
    extends State<SelectFruitsAndVeggiesScreen> {
  final List<Map<String, String>> items = [
    {
      'name': 'Apple',
      'url':
          'https://image.similarpng.com/file/similarpng/very-thumbnail/2020/07/Red-Apple-vector-PNG.png',
    },
    {
      'name': 'Blueberry',
      'url':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQdKDr9sDGv-8MuYCRUECMGvJU-04o7Uq-HSqLglrRf7oX-s25bCfGjq-sJ1pjpz1MTkRM&usqp=CAU',
    },
    {
      'name': 'Cherry',
      'url':
          'https://www.kindpng.com/picc/m/13-134963_cherries-png-image-cherry-png-transparent-png.png',
    },
    {
      'name': 'Corn',
      'url':
          'https://i.pinimg.com/736x/c0/2f/eb/c02feb92941a5fed89ab37d9c6184a7c.jpg',
    },
    {
      'name': 'Cucumber',
      'url':
          'https://media.istockphoto.com/id/91516166/photo/cucumber-slices-on-a-white-background.jpg?s=612x612&w=0&k=20&c=n4R8_HB2qEmTgOU3xlINv1Am2Z_Mt4CuJiITPta58vw=',
    },
    {
      'name': 'Grapes',
      'url':
          'https://static.vecteezy.com/system/resources/thumbnails/036/706/310/small/ai-generated-purple-grapes-with-leaves-on-transparent-background-ai-generated-free-png.png',
    },
    {
      'name': 'Guava',
      'url':
          'https://cdn.pixabay.com/photo/2023/07/16/08/24/guava-8130276_1280.png',
    },
    {
      'name': 'Jamun',
      'url':
          'https://www.freshkartfarms.com/assets/img/product_img/450X450/jamun1.jpg',
    },
    {
      'name': 'Mango',
      'url':
          'https://www.shutterstock.com/image-photo/fresh-alphonso-mango-fruit-green-600nw-2452114047.jpg',
    },
    {
      'name': 'Orange',
      'url':
          'https://i.pinimg.com/736x/3c/bf/ec/3cbfec1259635898efae5b57ea3ddea3.jpg',
    },
    {
      'name': 'Peach',
      'url':
          'https://i.pinimg.com/736x/44/7f/eb/447febe56cfa9fbfd308fbd6749fb114.jpg',
    },

    {
      'name': 'Bell Paper',
      'url':
          'https://toppng.com/uploads/preview/green-pepper-11528337125opsekdm300.png',
    },
    {
      'name': 'Pomegranate',
      'url':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRao0E7VPrlDOQO_rcWau8F9o54HgdrqmZUtA&s',
    },
    {
      'name': 'Potato',
      'url':
          'https://images.rawpixel.com/image_png_800/cHJpdmF0ZS9sci9pbWFnZXMvd2Vic2l0ZS8yMDIzLTAzL3JtNjExYmF0Y2gyLWItcG90YXRvLTAwMS5wbmc.png',
    },
    {
      'name': 'Raspberry',
      'url':
          'https://static.vecteezy.com/system/resources/thumbnails/022/825/587/small_2x/raspberry-fruit-raspberries-on-transparent-background-png.png',
    },
    {
      'name': 'Rice',
      'url':
          'https://media.istockphoto.com/id/519309790/photo/pile-of-raw-basmati-rice-with-a-spoon.jpg?s=612x612&w=0&k=20&c=A9A87HykypkOo5qLMQm6bZjBQn83NE1NHMppw8-6Tnc=',
    },

    {
      'name': 'Soybean',
      'url':
          'https://static.vecteezy.com/system/resources/thumbnails/047/829/838/small/soybeans-on-transparent-background-png.png',
    },
    {
      'name': 'Pumpkin',
      'url':
          'https://w7.pngwing.com/pngs/329/100/png-transparent-pumpkin-calabaza-gourd-bell-pepper-summer-squash-pumpkin-food-melon-scary-pumpkin-thumbnail.png',
    },
    {
      'name': 'Strawberry',
      'url':
          'https://rosepng.com/wp-content/uploads/2023/09/sharia_strawberry_isolated_on_white_background_10484eda-49b2-4277-97d6-82b1accb1279-photoroom-png-photoroom.png',
    },
    {
      'name': 'Tea',
      'url':
          'https://media.istockphoto.com/id/157308877/photo/growing-tea-leaves.jpg?s=612x612&w=0&k=20&c=88qSETCeJX2Y2d3M-8_nYUeizN5V_q17NgA0OG1XLh4=',
    },
    {
      'name': 'Tomato',
      'url':
          'https://img.freepik.com/free-psd/tomato-fruit-isolated-transparent-background_191095-15473.jpg',
    },
    {
      'name': 'Wheat',
      'url':
          'https://static.vecteezy.com/system/resources/thumbnails/055/578/183/small_2x/close-up-view-of-immature-wheat-seeds-natural-environment-high-angle-perspective-photo.jpg',
    },
    // {
    //   'name': 'Others',
    //   'url':
    //       'https://file.aiquickdraw.com/imgcompressed/img/compressed_beabfa265e5adf306d7375219f8ba6b1.webp',
    // },
  ];

  Set<String> selectedItems = {};

  Future<void> toggleSelection(String itemName) async {
    setState(() {
      if (selectedItems.contains(itemName)) {
        selectedItems.remove(itemName);
      } else {
        selectedItems.add(itemName);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Choose your crops',
          style: GoogleFonts.aboreto(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        // centerInTitle : true,
        backgroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: items.map((item) {
            final isSelected = selectedItems.contains(item['name']);

            return GestureDetector(
              onTap: () => toggleSelection(item['name']!),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? Colors.green : Colors.grey.shade300,
                          width: 3,
                        ),
                        boxShadow: isSelected
                            ? [
                          BoxShadow(
                            color: Colors.green.shade100,
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ]
                            : [],
                      ),
                      child: CircleAvatar(
                        backgroundImage: NetworkImage(item['url']!),
                        radius: 30,
                        backgroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item['name']!,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.green.shade700 : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),


      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white54,
        onPressed: () {
          Navigator.push(
            context,
            PageTransition(
              type: PageTransitionType.bottomToTop,
              child: HomePg(),
            ),
          );
          // Navigator.push(
          //   context,
          //   MaterialPageRoute(
          //     builder: (_) => HomePg(
          //       selectedCrops: selectedItems.map((name) {
          //         return items.firstWhere((item) => item['name'] == name);
          //       }).toSet(),
          //     ),
          //   ),
          // );
        },
        shape: CircleBorder(),
        child: Icon(Icons.arrow_forward_ios, color: Colors.green, weight: 5),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
