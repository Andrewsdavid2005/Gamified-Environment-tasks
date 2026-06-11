import 'package:flutter/material.dart';

class WasteSorterGameScreen extends StatefulWidget {
  const WasteSorterGameScreen({super.key});

  @override
  State<WasteSorterGameScreen> createState() => _WasteSorterGameScreenState();
}

class _WasteSorterGameScreenState extends State<WasteSorterGameScreen> {
  final Color primaryTeal = const Color(0xFF007C89);
  
  int score = 0;
  bool gameOver = false;

  // --- TRASH ITEMS DATA ---
  final List<Map<String, dynamic>> allTrash = [
    {"name": "Banana Peel", "type": "Compost", "icon": Icons.eco, "color": Colors.green},
    {"name": "Plastic Bottle", "type": "Recycle", "icon": Icons.water_drop, "color": Colors.blue},
    {"name": "Newspaper", "type": "Recycle", "icon": Icons.newspaper, "color": Colors.blue},
    {"name": "Apple Core", "type": "Compost", "icon": Icons.apple, "color": Colors.green},
    {"name": "Styrofoam Cup", "type": "Trash", "icon": Icons.local_cafe, "color": Colors.grey},
    {"name": "Soda Can", "type": "Recycle", "icon": Icons.sports_bar, "color": Colors.blue},
    {"name": "Candy Wrapper", "type": "Trash", "icon": Icons.fastfood, "color": Colors.grey},
  ];

  List<Map<String, dynamic>> currentItems = [];

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  void _startGame() {
    setState(() {
      score = 0;
      gameOver = false;
      // Copy and shuffle the items to make it random every time
      currentItems = List.from(allTrash)..shuffle();
    });
  }

  // --- ENGINE: HANDLE DROP LOGIC ---
  void _onItemDropped(Map<String, dynamic> item, String binType) {
    setState(() {
      currentItems.remove(item);
      
      if (item['type'] == binType) {
        // Correct Bin!
        score += 10;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("✅ Correct! ${item['name']} goes in $binType."),
            backgroundColor: Colors.green,
            duration: const Duration(milliseconds: 800),
          ),
        );
      } else {
        // Wrong Bin!
        score -= 5;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ Oops! ${item['name']} belongs in ${item['type']}."),
            backgroundColor: Colors.redAccent,
            duration: const Duration(milliseconds: 800),
          ),
        );
      }

      if (currentItems.isEmpty) {
        gameOver = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        title: const Text("Waste Sorter Pro", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: primaryTeal,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // --- SCOREBOARD ---
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Score", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey)),
                Text(
                  "$score XP", 
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryTeal),
                ),
              ],
            ),
          ),

          // --- GAME PLAY AREA ---
          Expanded(
            child: gameOver 
              ? _buildGameOverScreen()
              : _buildGameBoard(),
          ),

          // --- RECYCLING BINS (DRAG TARGETS) ---
          if (!gameOver)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildBin(binName: "Compost", binColor: Colors.green.shade600, icon: Icons.compost),
                  _buildBin(binName: "Recycle", binColor: Colors.blue.shade600, icon: Icons.recycling),
                  _buildBin(binName: "Trash", binColor: Colors.grey.shade800, icon: Icons.delete),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // --- THE DRAGGABLE TRASH ITEMS ---
  Widget _buildGameBoard() {
    return Center(
      child: currentItems.isNotEmpty
          ? Draggable<Map<String, dynamic>>(
              data: currentItems.first,
              feedback: _buildTrashItem(currentItems.first, isDragging: true),
              childWhenDragging: Opacity(
                opacity: 0.3,
                child: _buildTrashItem(currentItems.first),
              ),
              child: _buildTrashItem(currentItems.first),
            )
          : const SizedBox.shrink(),
    );
  }

  // --- TRASH CARD UI ---
  Widget _buildTrashItem(Map<String, dynamic> item, {bool isDragging = false}) {
    return Material(
      color: Colors.transparent,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: isDragging ? 160 : 140,
        height: isDragging ? 160 : 140,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: item['color'].withOpacity(0.5), width: 3),
          boxShadow: [
            BoxShadow(
              color: item['color'].withOpacity(isDragging ? 0.4 : 0.1),
              blurRadius: isDragging ? 20 : 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item['icon'], size: 50, color: item['color']),
            const SizedBox(height: 10),
            Text(
              item['name'],
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // --- BIN TARGET UI ---
  Widget _buildBin({required String binName, required Color binColor, required IconData icon}) {
    return DragTarget<Map<String, dynamic>>(
      onWillAcceptWithDetails: (data) => true,
      onAcceptWithDetails: (details) {
        _onItemDropped(details.data, binName);
      },
      builder: (context, candidateData, rejectedData) {
        bool isHovered = candidateData.isNotEmpty;
        
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: isHovered ? 100 : 90,
          height: isHovered ? 120 : 110,
          decoration: BoxDecoration(
            color: isHovered ? binColor.withOpacity(0.2) : binColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: binColor, width: isHovered ? 4 : 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: binColor),
              const SizedBox(height: 8),
              Text(
                binName,
                style: TextStyle(fontWeight: FontWeight.bold, color: binColor, fontSize: 14),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- END OF GAME SCREEN ---
  Widget _buildGameOverScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.stars_rounded, size: 100, color: Colors.amber),
          const SizedBox(height: 20),
          const Text("Level Cleared!", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text("You earned $score XP", style: const TextStyle(fontSize: 20, color: Colors.grey)),
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: _startGame,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryTeal,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            ),
            child: const Text("Play Again", style: TextStyle(fontSize: 18, color: Colors.white)),
          ),
        ],
      ),
    );
  }
}