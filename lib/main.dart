import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const GomokuApp());
}

class GomokuApp extends StatelessWidget {
  const GomokuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '五子棋',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown, brightness: Brightness.light),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const GomokuGamePage(),
    );
  }
}

class GomokuGamePage extends StatefulWidget {
  const GomokuGamePage({super.key});

  @override
  State<GomokuGamePage> createState() => _GomokuGamePageState();
}

class _GomokuGamePageState extends State<GomokuGamePage> {
  static const int boardSize = 15;
  List<List<int>> board = List.generate(boardSize, (_) => List.filled(boardSize, 0));
  
  bool isPlayerTurn = true; 
  int currentTurnPlayer = 1; 
  
  String gameStatus = "【單人模式】輪到你了，請執黑子落子";
  String difficulty = "普通"; 
  bool isAiMode = true; 

  final List<String> _cheatCodeSequence = [];
  final List<String> _blackSecret = ['5', '2', '6', '9']; 
  final List<String> _whiteSecret = ['1', '3', '1', '1', '4']; 

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      final String character = event.logicalKey.keyLabel;
      
      if (RegExp(r'^[0-9]$').hasMatch(character)) {
        _cheatCodeSequence.add(character);
        
        if (_cheatCodeSequence.length > 4) {
          _cheatCodeSequence.removeAt(0);
        }

        String currentInput = _cheatCodeSequence.join();

        if (currentInput == "5269") {
          _cheatCodeSequence.clear();
          if (!gameStatus.contains("🎉") && !gameStatus.contains("獲勝")) {
            _triggerCheatWin(1); 
          }
        }
        else if (currentInput == "1314") {
          _cheatCodeSequence.clear();
          if (!gameStatus.contains("🎉") && !gameStatus.contains("獲勝")) {
            _triggerCheatWin(2); 
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: const Text('五子棋', style: TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          backgroundColor: Colors.brown[100],
          elevation: 2,
        ),
        body: SafeArea(
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    isAiMode 
                      ? Row(
                          children: [
                            const Text("AI 等級：", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            DropdownButton<String>(
                              value: difficulty,
                              icon: const Icon(Icons.arrow_drop_down, color: Colors.brown),
                              underline: Container(), 
                              style: TextStyle(color: Colors.brown[900], fontWeight: FontWeight.bold, fontSize: 15),
                              onChanged: (String? newValue) {
                                if (newValue != null) {
                                  setState(() {
                                    difficulty = newValue;
                                  });
                                }
                              },
                              items: <String>['新手', '普通', '大師']
                                  .map<DropdownMenuItem<String>>((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            Icon(Icons.people, color: Colors.brown[700], size: 20),
                            const SizedBox(width: 6),
                            const Text("雙人對弈", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.brown)),
                          ],
                        ),
                    Text(
                      gameStatus.contains("🎉") || gameStatus.contains("獲勝") ? "遊戲結束" : "對局中",
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.brown[50],
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    gameStatus,
                    style: TextStyle(
                      fontSize: 16, 
                      fontWeight: FontWeight.bold, 
                      color: gameStatus.contains("🎉") ? Colors.green[700] : (gameStatus.contains("獲勝") ? Colors.red[700] : Colors.brown[800])
                    ),
                  ),
                ),
              ),
              
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6C280),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFB8860B), width: 2), 
                          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return GestureDetector(
                              onTapUp: (details) => _handleBoardTap(details, constraints.maxWidth),
                              child: CustomPaint(
                                painter: GomokuPainter(board: board),
                                size: Size.infinite,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.only(bottom: 30.0, top: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          isAiMode = !isAiMode;
                          _resetGame();
                        });
                      },
                      icon: Icon(isAiMode ? Icons.people : Icons.android),
                      label: Text(isAiMode ? '切換：雙人對打' : '切換：挑戰 AI', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isAiMode ? Colors.blue[700] : Colors.deepOrange[700],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        elevation: 2,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _resetGame,
                      icon: const Icon(Icons.refresh),
                      label: const Text('重新開始', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.brown[700],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        elevation: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleBoardTap(TapUpDetails details, double boardWidth) {
    if (gameStatus.contains("🎉") || gameStatus.contains("獲勝")) return;
    if (isAiMode && !isPlayerTurn) return; 

    final double cellSize = boardWidth / boardSize;
    double adjustedX = details.localPosition.dx - (cellSize / 2);
    double adjustedY = details.localPosition.dy - (cellSize / 2);

    int col = (adjustedX / cellSize).round();
    int row = (adjustedY / cellSize).round();

    if (row < 0) row = 0;
    if (row >= boardSize) row = boardSize - 1;
    if (col < 0) col = 0;
    if (col >= boardSize) col = boardSize - 1;

    if (board[row][col] == 0) {
      if (isAiMode) {
        setState(() {
          board[row][col] = 1; 
          if (_checkWin(row, col, 1)) {
            gameStatus = "恭喜你！你贏了！🎉";
            return;
          }
          isPlayerTurn = false;
          gameStatus = "AI ($difficulty) 思考中...";
        });
        Future.delayed(const Duration(milliseconds: 300), () => _aiMove());
      } else {
        setState(() {
          board[row][col] = currentTurnPlayer;
          if (_checkWin(row, col, currentTurnPlayer)) {
            gameStatus = currentTurnPlayer == 1 ? "恭喜【黑子】獲得勝利！🎉" : "恭喜【白子】獲得勝利！🎉";
            return;
          }
          currentTurnPlayer = currentTurnPlayer == 1 ? 2 : 1;
          gameStatus = currentTurnPlayer == 1 ? "輪到【黑子】落子" : "輪到【白子】落子";
        });
      }
    }
  }

  void _triggerCheatWin(int playerId) {
    setState(() {
      int targetRow = 7; 
      int opponentId = playerId == 1 ? 2 : 1;
      for (int r = 0; r < boardSize; r++) {
        int oppCount = board[r].where((cell) => cell == opponentId).length;
        if (oppCount <= 2) {
          targetRow = r;
          break;
        }
      }
      
      for (int c = 5; c < 10; c++) {
        board[targetRow][c] = playerId;
      }
      
      gameStatus = playerId == 1 
          ? "🔑 黑子啟動密技！【黑子】秒殺獲勝！🎉" 
          : "🔑 白子啟動密技！【白子】反殺獲勝！🎉";
      isPlayerTurn = false;
    });
  }

  void _aiMove() {
    if (gameStatus.contains("🎉") || gameStatus.contains("獲勝") || !isAiMode) return;

    if (difficulty == "新手" && Random().nextDouble() < 0.7) {
      if (_makeRandomMove()) return;
    }

    int maxScore = -1;
    int bestRow = boardSize ~/ 2;
    int bestCol = boardSize ~/ 2;

    for (int r = 0; r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        if (board[r][c] == 0) {
          int attackScore = _evaluatePointWeight(r, c, 2);
          int defenseScore = _evaluatePointWeight(r, c, 1);
          
          int totalScore = 0;
          if (difficulty == "大師") {
            totalScore = attackScore + (defenseScore * 1.3).toInt();
          } else {
            totalScore = attackScore + (defenseScore * 0.9).toInt();
          }

          totalScore += (7 - (r - 7).abs()) + (7 - (c - 7).abs());

          if (totalScore > maxScore) {
            maxScore = totalScore;
            bestRow = r;
            bestCol = c;
          }
        }
      }
    }

    if (board[bestRow][bestCol] == 0) {
      setState(() {
        board[bestRow][bestCol] = 2; 
        if (_checkWin(bestRow, bestCol, 2)) {
          gameStatus = "AI 獲勝了！再接再厲！";
          return;
        }
        isPlayerTurn = true;
        gameStatus = "【單人模式】輪到你了，請執黑子落子";
      });
    }
  }

  bool _makeRandomMove() {
    List<Point> emptyPoints = [];
    for (int r = 0; r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        if (board[r][c] == 0) emptyPoints.add(Point(c, r));
      }
    }
    if (emptyPoints.isNotEmpty) {
      final randomPoint = emptyPoints[Random().nextInt(emptyPoints.length)];
      setState(() {
        board[randomPoint.y.toInt()][randomPoint.x.toInt()] = 2;
        if (_checkWin(randomPoint.y.toInt(), randomPoint.x.toInt(), 2)) {
          gameStatus = "AI 獲勝了！再接再厲！";
        } else {
          isPlayerTurn = true;
          gameStatus = "【單人模式】輪到你了，請執黑子落子";
        }
      });
      return true;
    }
    return false;
  }

  int _evaluatePointWeight(int row, int col, int id) {
    int totalWeight = 0;
    List<int> dr = [1, 0, 1, 1]; 
    List<int> dc = [0, 1, 1, -1];

    for (int i = 0; i < 4; i++) {
      int count = 1;      
      int emptyBefore = 0; 
      int emptyAfter = 0;  

      int r = row + dr[i]; int c = col + dc[i];
      while (r >= 0 && r < boardSize && c >= 0 && c < boardSize && board[r][c] == id) {
        count++; r += dr[i]; c += dc[i];
      }
      if (r >= 0 && r < boardSize && c >= 0 && c < boardSize && board[r][c] == 0) {
        emptyBefore++;
      }

      r = row - dr[i]; c = col - dc[i];
      while (r >= 0 && r < boardSize && c >= 0 && c < boardSize && board[r][c] == id) {
        count++; r -= dr[i]; c -= dc[i];
      }
      if (r >= 0 && r < boardSize && c >= 0 && c < boardSize && board[r][c] == 0) {
        emptyAfter++;
      }

      if (count >= 5) {
        totalWeight += 100000; 
      } else if (count == 4) {
        if (emptyBefore > 0 && emptyAfter > 0) {
          totalWeight += 12000;
        } else if (emptyBefore > 0 || emptyAfter > 0) totalWeight += 3000; 
      } else if (count == 3) {
        if (emptyBefore > 0 && emptyAfter > 0) {
          totalWeight += 4000;
        } else if (emptyBefore > 0 || emptyAfter > 0) totalWeight += 600;  
      } else if (count == 2) {
        if (emptyBefore > 0 && emptyAfter > 0) totalWeight += 500;  
      }
    }
    return totalWeight;
  }

  bool _checkWin(int row, int col, int id) {
    List<int> dr = [1, 0, 1, 1]; 
    List<int> dc = [0, 1, 1, -1];
    for (int i = 0; i < 4; i++) {
      int count = 1;
      int r = row + dr[i]; int c = col + dc[i];
      while (r >= 0 && r < boardSize && c >= 0 && c < boardSize && board[r][c] == id) {
        count++; r += dr[i]; c += dc[i];
      }
      r = row - dr[i]; c = col - dc[i];
      while (r >= 0 && r < boardSize && c >= 0 && c < boardSize && board[r][c] == id) {
        count++; r -= dr[i]; c -= dc[i];
      }
      if (count >= 5) return true;
    }
    return false;
  }

  void _resetGame() {
    setState(() {
      board = List.generate(boardSize, (_) => List.filled(boardSize, 0));
      _cheatCodeSequence.clear();
      if (isAiMode) {
        isPlayerTurn = true;
        gameStatus = "【單人模式】輪到你了，請執黑子落子";
      } else {
        currentTurnPlayer = 1;
        gameStatus = "輪到【黑子】落子";
      }
    });
  }
}

class GomokuPainter extends CustomPainter {
  final List<List<int>> board;
  GomokuPainter({required this.board});

  @override
  void paint(Canvas canvas, Size size) {
    final int boardSize = board.length;
    final double cellSize = size.width / boardSize;
    final linePaint = Paint()..color = const Color(0xFF5C4033)..strokeWidth = 1.2;

    for (int i = 0; i < boardSize; i++) {
      double offset = cellSize / 2 + i * cellSize;
      canvas.drawLine(Offset(cellSize / 2, offset), Offset(size.width - cellSize / 2, offset), linePaint);
      canvas.drawLine(Offset(offset, cellSize / 2), Offset(offset, size.height - cellSize / 2), linePaint);
    }

    final starPaint = Paint()..color = const Color(0xFF5C4033);
    for (int r in [3, 7, 11]) {
      for (int c in [3, 7, 11]) {
        canvas.drawCircle(Offset(cellSize / 2 + c * cellSize, cellSize / 2 + r * cellSize), 3.5, starPaint);
      }
    }

    for (int r = 0; r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        double cx = cellSize / 2 + c * cellSize;
        double cy = cellSize / 2 + r * cellSize;
        double rad = cellSize * 0.42;

        if (board[r][c] == 1) {
          canvas.drawCircle(Offset(cx + 1, cy + 1), rad, Paint()..color = Colors.black26);
          canvas.drawCircle(Offset(cx, cy), rad, Paint()..color = const Color(0xFF1A1A1A));
        } else if (board[r][c] == 2) {
          canvas.drawCircle(Offset(cx + 1, cy + 1), rad, Paint()..color = Colors.black12);
          canvas.drawCircle(Offset(cx, cy), rad, Paint()..color = const Color(0xFFF5F5F5));
          canvas.drawCircle(Offset(cx, cy), rad, Paint()..color = Colors.black38..style = PaintingStyle.stroke..strokeWidth = 1.0);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant GomokuPainter oldDelegate) => true;
}