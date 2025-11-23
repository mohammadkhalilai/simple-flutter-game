import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';




class Fruit {
  double x; // Horizontal position
  double y; // Vertical position
  bool isBomb; // Is this a dangerous bomb?
  bool isSliced = false; // Has the player sliced it?

  Fruit({
    required this.x,
    required this.y,
    required this.isBomb,
  });
}

// The main game screen with all the action
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  GameScreenState createState() => GameScreenState();
}

class GameScreenState extends State<GameScreen> {
  // Game configuration
  static const double fruitSize = 60.0; // Size of each fruit
  static const int gameDuration = 60; // Game lasts 60 seconds
  static const double gameBoxPadding = 20.0; // Space around game area
  static const double bombProbability = 0.2; // 20% chance for bombs

  // Game state
  int timeLeft = gameDuration;
  int score = 0;
  int health = 3;
  bool gameOver = false;

  // Game objects
  List<Fruit> fruits = []; // to track all active fruites
  final Random random = Random(); //creates a random number generator

  // Timer controls, Timer class Dart
  Timer? spawnTimer;
  Timer? countdownTimer;

  // Screen dimensions
  late double gameBoxWidth;
  late double gameBoxHeight;

  // Fun fruit emojis to display
  final List<String> fruitEmojis = ['🍎', '🍊', '🍋', '🍉', '🍇', '🍓'];

  @override
  void initState() { // life cycle method runs before the widget appear used in statedull widgets
    super.initState(); //parent class
    // Wait until after first render to get screen size
    WidgetsBinding.instance.addPostFrameCallback((_) { //wait until the layout is complete then can safly get the screen dimensions
      final screenSize = MediaQuery.of(context).size;
      gameBoxWidth = screenSize.width - (gameBoxPadding * 2);
      gameBoxHeight = screenSize.height * 0.7; // Use 70% of screen height
      startGame();
    });
  }

  // Start a fresh game
  void startGame() {
    setState(() {
      // Reset all game state
      score = 0;
      health = 3;
      timeLeft = gameDuration;
      gameOver = false;
      fruits.clear();
    });

    // Spawn new fruits every second
    spawnTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!gameOver) {
        spawnFruits();
      }
    });

    // Countdown the game timer
    countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (timeLeft > 0) {
        setState(() => timeLeft--);
      } else {
        endGame();
      }
    });
  }

  // Create new fruits at random positions
  void spawnFruits() {
    // Spawn between 4-6 fruits each time
    int numFruits = random.nextInt(3) + 4;
    List<Fruit> newFruits = []; // list to hold new fruits

    for (int i = 0; i < numFruits; i++) {
      // Random position within game bounds
      double x = random.nextDouble() * (gameBoxWidth - fruitSize); //ensure the fruite stays complety inside the playable area
      double y = random.nextDouble() * (gameBoxHeight - fruitSize);

      // 20% chance to be a bomb
      bool isBomb = random.nextDouble() < bombProbability; // if the nb that genrated randomly less than 0.2 isbomd else false

      Fruit fruit = Fruit(x: x, y: y, isBomb: isBomb);
      newFruits.add(fruit);

      // Remove fruit after 1.5 seconds if not sliced
      Timer(const Duration(milliseconds: 1500), () { //duration specify how long to what befor runing the timer callback
        if (mounted && !fruit.isSliced) { // mounted: to insure that the widegt is still part of the ui
          setState(() => fruits.remove(fruit));
        }
      });
    }

    setState(() => fruits.addAll(newFruits));
  }

  // Handle player slicing a fruit
  void sliceFruit(Fruit fruit) {
    setState(() {
      fruit.isSliced = true;
      if (fruit.isBomb) {
        health--; // Lose health for hitting bombs
        if (health <= 0) {
          endGame(); // Game over if no health left
        }
      } else {
        score++; // Increase score for slicing fruits
      }

      fruits.remove(fruit);
    });
  }

  // End the current game session
  void endGame() {
    spawnTimer?.cancel(); //stops the timer from running any more scheduled callbacks
    countdownTimer?.cancel();
    setState(() {
      gameOver = true;
      fruits.clear();
    });
  }

  // Reset and start a new game
  void restartGame() {
    spawnTimer?.cancel();
    countdownTimer?.cancel();
    startGame(); // Reuse our start game logic
  }

  @override
  void dispose() {
    // Clean up timers when screen is disposed
    spawnTimer?.cancel();
    countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Fruit Slice',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.orange[700],
      
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)), //round the bottom corners
        ),
      ),
      body: Container( //used to create a background with vertical gradient
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE3F2FD), // Light blue
              Color.fromARGB(255, 16, 61, 61), 
            ],
          ),
        ),
        child: Stack( // allows to place widgets on top of each other at any position on the screen (overlap)
          children: [
            // Decorative background fruits
            Positioned(
              top: 50, // pixel from top
              right: 20, // pixels from right
              child: Opacity(
                opacity: 0.1,
                child: Text('🍎', style: TextStyle(fontSize: 100)),
              ),
            ),
            Positioned(
              bottom: 100,
              left: 30,
              child: Opacity(
                opacity: 0.1,
                child: Text('🍊', style: TextStyle(fontSize: 80)),
              ),
            ),
            Positioned(
              top: 200,
              left: 50,
              child: Opacity(
                opacity: 0.1,
                child: Text('🍋', style: TextStyle(fontSize: 120)),
              ),
            ),

            // Main game column
            Column( // vertical layout that contain the game main ui
              children: [
                // Score and status panel
                _buildStatusPanel(),

                // The actual game play area
                _buildGameArea(),
              ],
            ),

            // Game over overlay (shown when game ends)
            if (gameOver) _buildGameOverOverlay(),
          ],
        ),
      ),
    );
  }

  // Helper method to build the status panel
  Widget _buildStatusPanel() {
    return Container(
      margin: const EdgeInsets.all(16), // add space outside the panel from all sides
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
       
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Current score
          Text(
            'Score: $score',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),
          // Health indicators
          Row(
            children: [
              for (int i = 0; i < health; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Icon(
                    Icons.favorite,
                    color: Colors.red[400], 
                    size: 28,
                  ),
                ),
            ],
          ),

          // Time remaining
          Text(
            'Time: $timeLeft',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.green[800],
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to build the main game area
  Widget _buildGameArea() {
    return Container(
      width: gameBoxWidth,
      height: gameBoxHeight,
      margin: EdgeInsets.all(gameBoxPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.orange, width: 4),
        borderRadius: BorderRadius.circular(15),
       
      ),
      child: Stack(
        children: fruits.map((fruit) => _buildFruit(fruit)).toList(),
      ),
    );
  }

  // Helper method to build a single fruit widget
  Widget _buildFruit(Fruit fruit) {
    return Positioned(
      top: fruit.y,
      left: fruit.x,
      child: GestureDetector( //invisible widget detect the user interaction
        onTap: () => sliceFruit(fruit),
        child: Container(
          width: fruitSize,
          height: fruitSize,
          decoration: BoxDecoration(
            color: fruit.isBomb
                ? Colors.grey[900]
                : Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: fruit.isBomb
                    ? Colors.red// Red glow for bombs
                    : Colors.green, // Green glow for fruits
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Center(
            child: Text(
              fruit.isBomb
                  ? '💣' // Bomb emoji
                  : fruitEmojis[random.nextInt(fruitEmojis.length)], // Random fruit
              style: TextStyle(
                fontSize: fruitSize * 0.7, // Scale emoji to fit
                shadows: [
                  Shadow(
                    blurRadius: 5,
                    color: Colors.black.withOpacity(0.3),
                    offset: const Offset(2, 2),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  // Helper method to build the game over overlay
  Widget _buildGameOverOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.orange[300]!.withOpacity(0.9),
            Colors.red[400]!.withOpacity(0.8),
          ],
        ),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Game Over!',
                style: TextStyle(
                  fontSize: 36,
                  color: Colors.deepOrange,
                  fontWeight: FontWeight.bold,
                
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Final Score: $score',
                style: const TextStyle(
                  fontSize: 28,
                  color: Colors.purple,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: restartGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: const Color.fromARGB(255, 231, 228, 228),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                 
                ),
                child: const Text(
                  'Play Again',
                  style: TextStyle(fontSize: 20),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}