import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class WasteSorterGame extends StatefulWidget {
  const WasteSorterGame({super.key});

  @override
  State<WasteSorterGame> createState() => _WasteSorterGameState();
}

class _WasteSorterGameState extends State<WasteSorterGame> {
  final SupabaseClient _supabase = Supabase.instance.client;
  int score = 0;
  bool isGameOver = false;
  bool _isSavingScore = false;

  final List<Map<String, dynamic>> gameItems = [
    {"name": "Plastic Bottle", "type": "Recyclable", "icon": Icons.local_drink_rounded, "color": Colors.blue},
    {"name": "Banana Peel", "type": "Organic", "icon": Icons.eco_rounded, "color": Colors.green},
    {"name": "Aluminum Can", "type": "Recyclable", "icon": Icons.layers_rounded, "color": Colors.blue},
    {"name": "Stale Bread", "type": "Organic", "icon": Icons.bakery_dining_rounded, "color": Colors.green},
    {"name": "Cardboard Box", "type": "Recyclable", "icon": Icons.inventory_2_rounded, "color": Colors.blue},
  ];

  int currentItemIndex = 0;

  void checkAnswer(String selectedCategory) {
    if (gameItems[currentItemIndex]['type'] == selectedCategory) {
      setState(() {
        score += 10;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Correct! +10 XP'), backgroundColor: Colors.green, duration: Duration(milliseconds: 500)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Wrong Bin!'), backgroundColor: Colors.redAccent, duration: Duration(milliseconds: 500)),
      );
    }

    setState(() {
      if (currentItemIndex < gameItems.length - 1) {
        currentItemIndex++;
      } else {
        isGameOver = true;
        _saveScoreToSupabase();
      }
    });
  }

  // --- SAVE SCORE ENGINE ---
  Future<void> _saveScoreToSupabase() async {
    setState(() => _isSavingScore = true);
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      // 1. Fetch current points first
      final currentData = await _supabase.from('profiles').select('eco_points').eq('id', user.id).single();
      int currentPoints = currentData['eco_points'] ?? 0;

      // 2. Upload combined points safely
      await _supabase.from('profiles').update({
        'eco_points': currentPoints + score,
      }).eq('id', user.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('💾 Score synchronized with cloud account!'), backgroundColor: Colors.teal),
        );
      }
    } catch (e) {
      debugPrint("Error syncing game points: $e");
    } finally {
      if (mounted) setState(() => _isSavingScore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentItem = gameItems[currentItemIndex];
    final Color primaryTeal = const Color(0xFF007C89);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Waste Sorter Pro", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: primaryTeal,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: isGameOver
          ? Center(
              child: Card(
                margin: const EdgeInsets.all(24),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.stars_rounded, size: 80, color: Colors.amber),
                      const SizedBox(height: 16),
                      const Text("Game Completed!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text("Total Points Earned: $score XP", style: TextStyle(fontSize: 18, color: primaryTeal, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 24),
                      _isSavingScore 
                        ? const CircularProgressIndicator()
                        : ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(backgroundColor: primaryTeal, foregroundColor: Colors.white),
                            child: const Text("Back to Hub"),
                          )
                    ],
                  ),
                ),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text("Score: $score XP", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Container(
                      width: 200,
                      height: 200,
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(currentItem['icon'], size: 72, color: currentItem['color']),
                          const SizedBox(height: 12),
                          Text(currentItem['name'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  const Text("Sort this item into the correct collection bin:", style: TextStyle(color: Colors.grey)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildBinButton(label: "Organic", color: Colors.green, icon: Icons.delete_rounded),
                      _buildBinButton(label: "Recyclable", color: Colors.blue, icon: Icons.delete_outline_rounded),
                    ],
                  )
                ],
              ),
            ),
    );
  }

  Widget _buildBinButton({required String label, required Color color, required IconData icon}) {
    return SizedBox(
      width: 140,
      height: 100,
      child: ElevatedButton(
        onPressed: () => checkAnswer(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}