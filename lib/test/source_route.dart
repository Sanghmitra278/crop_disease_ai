import 'package:flutter/material.dart';
import 'package:heroine/heroine.dart';

class MySourceRoute extends StatelessWidget {
  const MySourceRoute({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leaf Disease Preview')),
      body: Center(
        child: GestureDetector(
          onTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => const MyDestinationSheet(),
            );
          },
          child: Heroine(
            tag: 'leaf-hero',
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ClipOval(
                  child: Image.network(
                    'https://image.similarpng.com/file/similarpng/very-thumbnail/2020/07/Red-Apple-vector-PNG.png',
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Apple Scab',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap to learn more...',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MyDestinationSheet extends StatefulWidget {
  const MyDestinationSheet({super.key});

  @override
  State<MyDestinationSheet> createState() => _MyDestinationSheetState();
}

class _MyDestinationSheetState extends State<MyDestinationSheet> {
  Widget _infoCardSection({
    required IconData icon,
    required String title,
    required List<String> items,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("• ", style: TextStyle(fontSize: 16)),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              children: [
                Heroine(
                  tag: 'leaf-hero',
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          'https://image.similarpng.com/file/similarpng/very-thumbnail/2020/07/Red-Apple-vector-PNG.png',
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Apple Scab',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Padding(
                        padding: EdgeInsets.all(10),
                        child: Text(
                          'Apple scab causes dark lesions on leaves, fruit, and twigs. '
                          'It can lead to fruit drop and yield loss.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                _infoCardSection(
                  icon: Icons.warning_amber_rounded,
                  title: "Symptoms",
                  items: [
                    "Olive-green to brown spots on leaves (often velvety).",
                    "Lesions can appear on fruit causing deformation.",
                    "Premature leaf and fruit drop in severe cases.",
                  ],
                  color: Colors.orange,
                ),
                _infoCardSection(
                  icon: Icons.healing_rounded,
                  title: "Remedies",
                  items: [
                    "Apply preventive fungicides during early season.",
                    "Prune trees for better air circulation.",
                    "Clean up fallen leaves to reduce overwintering spores.",
                  ],
                  color: Colors.green,
                ),
                _infoCardSection(
                  icon: Icons.grass_rounded,
                  title: "Soil Health",
                  items: [
                    "Well-drained soil with good organic matter.",
                    "Avoid over-watering and soggy conditions.",
                    "Maintain balanced soil pH (~6.0-6.5).",
                  ],
                  color: Colors.blue,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
