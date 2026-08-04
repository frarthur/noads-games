import 'dart:async';

import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_ui/game_ui.dart';

import '../yams_game.dart';
import '../yams_state.dart';

class YamsScreen extends StatefulWidget {
  final YamsGame game;

  const YamsScreen({super.key, required this.game});

  @override
  State<YamsScreen> createState() => _YamsScreenState();
}

class _YamsScreenState extends State<YamsScreen>
    with SingleTickerProviderStateMixin {
  StreamSubscription<GameState>? _subscription;
  late YamsState _currentState;
  bool _showPause = false;
  Map<String, int> _potentialScores = {};
  late TabController _tabController;
  late ScrollController _categoryScrollController;
  late ScrollController _scoresScrollController;
  bool _scrollSyncing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _categoryScrollController = ScrollController();
    _scoresScrollController = ScrollController();
    _categoryScrollController.addListener(_onCategoryScroll);
    _scoresScrollController.addListener(_onScoresScroll);
    _currentState = YamsState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      diceValues: List.filled(YamsGame.diceCount, -1),
      lockedDice: List.filled(YamsGame.diceCount, false),
      rollsLeft: YamsGame.maxRolls,
      scores: {for (var c in YamsGame.allCategories) c: null},
      bonus: 0,
      totalScore: 0,
    );
    _subscription = widget.game.stateStream.listen((s) {
      if (mounted) {
        setState(() {
          _currentState = s as YamsState;
          _showPause = false;
          _refreshPotentialScores();
          if (_currentState.isTwoPlayer) {
            _tabController.animateTo(_currentState.currentPlayer - 1);
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _tabController.dispose();
    _categoryScrollController.dispose();
    _scoresScrollController.dispose();
    super.dispose();
  }

  void _refreshPotentialScores() {
    _potentialScores = widget.game.computePotentialScores();
  }

  bool get _isRealDice => widget.game.isRealDice;

  void _onCategoryScroll() {
    if (_scrollSyncing) return;
    _scrollSyncing = true;
    if (_scoresScrollController.hasClients) {
      _scoresScrollController.jumpTo(_categoryScrollController.offset);
    }
    _scrollSyncing = false;
  }

  void _onScoresScroll() {
    if (_scrollSyncing) return;
    _scrollSyncing = true;
    if (_categoryScrollController.hasClients) {
      _categoryScrollController.jumpTo(_scoresScrollController.offset);
    }
    _scrollSyncing = false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (_isRealDice) {
      return GameScreenWrapper(
        title: 'Yams — Vrais Des',
        scoreWidget: _buildMultiPlayerScoreWidget(colorScheme),
        onPause: () {},
        child: Stack(
          children: [
            _buildRealDiceScoreGrid(colorScheme, theme),
            if (_currentState.status == GameStatus.won)
              _buildGameOverOverlay(colorScheme, theme),
          ],
        ),
      );
    }

    return GameScreenWrapper(
      title: 'Yams',
      scoreWidget: _buildScoreWidget(colorScheme),
      onPause: () {
        widget.game.pause();
        setState(() => _showPause = true);
      },
      child: Stack(
        children: [
          Column(
            children: [
              if (_currentState.isTwoPlayer) _buildPlayerIndicator(colorScheme),
              const SizedBox(height: 8),
              _buildDiceRow(colorScheme),
              const SizedBox(height: 12),
              if (!_isRealDice) _buildRollButton(colorScheme),
              if (_isRealDice) _buildRealDiceHint(colorScheme),
              const SizedBox(height: 8),
              if (_currentState.diceValues.contains(-1) == false && !_isRealDice)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    'Choose a category to score',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              if (_isRealDice)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    'Tap a category to enter your score',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              SizedBox(height: _currentState.isTwoPlayer ? 0 : 8),
              if (_currentState.isTwoPlayer)
                Expanded(child: _buildTwoPlayerScoreArea(colorScheme, theme))
              else
                Expanded(child: _buildScoreGrid(colorScheme, theme)),
            ],
          ),
          if (_showPause)
            GamePauseOverlay(
              onResume: () {
                widget.game.resume();
                setState(() => _showPause = false);
              },
              onRestart: () {
                widget.game.start();
                setState(() => _showPause = false);
              },
              onQuit: () {
                widget.game.dispose();
                Navigator.of(context).pop();
              },
            ),
          if (_currentState.status == GameStatus.won)
            _buildGameOverOverlay(colorScheme, theme),
        ],
      ),
    );
  }

  Widget _buildMultiPlayerScoreWidget(ColorScheme colorScheme) {
    final names = _currentState.playerNames;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final columnCount =
            names.length > 4 && maxWidth > 0
                ? maxWidth ~/ 100
                : names.length;
        final displayNames =
            columnCount >= names.length ? names : names.sublist(0, columnCount);

        return SizedBox(
          height: 28,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: displayNames.length,
            itemBuilder: (context, i) {
              final total = widget.game.getPlayerTotal(i);
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.center,
                child: Text(
                  '${displayNames[i]}: $total',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildRealDiceScoreGrid(ColorScheme colorScheme, ThemeData theme) {
    final players = _currentState.playerNames;
    final allScores = _currentState.allPlayerScores;
    const colWidth = 100.0;
    const labelColWidth = 90.0;

    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 4, right: 4),
      child: Column(
        children: [
          _buildPlayerHeaderRow(
            players,
            colWidth,
            colorScheme,
            theme,
            allScores,
          ),
          const SizedBox(height: 4),
          const Divider(height: 1),
          Expanded(
            child: Row(
              children: [
                SizedBox(
                  width: labelColWidth,
                  child: _buildCategoryLabelsColumn(theme),
                ),
                Container(
                  width: 1,
                  color: colorScheme.outline.withValues(alpha: 0.2),
                ),
                Expanded(
                  child: GestureDetector(
                    onHorizontalDragUpdate: (_) {},
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(players.length, (i) {
                          return _buildPlayerScoreColumn(
                            i,
                            allScores.length > i ? allScores[i] : {},
                            players[i],
                            colWidth,
                            colorScheme,
                            theme,
                          );
                        }),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerHeaderRow(
    List<String> players,
    double colWidth,
    ColorScheme colorScheme,
    ThemeData theme,
    List<Map<String, int?>> allScores,
  ) {
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          const SizedBox(width: 90),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ...List.generate(players.length, (i) {
                    final total = widget.game.getPlayerTotal(i);
                    return GestureDetector(
                      onLongPress:
                          players.length > 1
                              ? () => _confirmRemovePlayer(i)
                              : null,
                      child: Container(
                        width: colWidth,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              players[i],
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                            Text(
                              '$total',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  SizedBox(
                    width: 52,
                    child: IconButton(
                      icon: const Icon(Icons.add_circle_outline, size: 24),
                      onPressed: () => _showAddPlayerDialog(),
                      tooltip: 'Add player',
                      color: colorScheme.primary,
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

  Widget _buildCategoryLabelsColumn(ThemeData theme) {
    return ListView(
      controller: _categoryScrollController,
      physics: const ClampingScrollPhysics(),
      children: [
        _buildLabelSectionHeader('Upper', theme),
        ...YamsGame.upperCategories.map(
          (cat) => _buildLabelCell(_formatCategoryNameFr(cat), theme),
        ),
        _buildLabelCell('Bonus (≥63)', theme),
        const SizedBox(height: 8),
        _buildLabelSectionHeader('Lower', theme),
        ...YamsGame.lowerCategories.map(
          (cat) => _buildLabelCell(_formatCategoryNameFr(cat), theme),
        ),
        const SizedBox(height: 4),
        const Divider(height: 1),
        _buildLabelCell('Total', theme),
      ],
    );
  }

  Widget _buildLabelSectionHeader(String title, ThemeData theme) {
    return Container(
      height: 32,
      padding: const EdgeInsets.only(left: 8),
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: theme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildLabelCell(String label, ThemeData theme) {
    return Container(
      height: 40,
      padding: const EdgeInsets.only(left: 8),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.1),
          ),
        ),
      ),
      child: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildPlayerScoreColumn(
    int playerIndex,
    Map<String, int?> scores,
    String playerName,
    double colWidth,
    ColorScheme colorScheme,
    ThemeData theme,
  ) {
    final bonus = _computeBonusForScores(scores);
    final total = _computeTotalForScores(scores, bonus);

    return SizedBox(
      width: colWidth,
      child: ListView(
        controller: _scoresScrollController,
        physics: const ClampingScrollPhysics(),
        children: [
          const SizedBox(height: 32),
          ...YamsGame.upperCategories.map(
            (cat) => _buildScoreCell(
              cat,
              scores[cat],
              playerIndex,
              playerName,
              colorScheme,
              theme,
            ),
          ),
          _buildBonusCell(bonus, colorScheme, theme),
          const SizedBox(height: 8),
          const SizedBox(height: 32),
          ...YamsGame.lowerCategories.map(
            (cat) => _buildScoreCell(
              cat,
              scores[cat],
              playerIndex,
              playerName,
              colorScheme,
              theme,
            ),
          ),
          const SizedBox(height: 4),
          const Divider(height: 1),
          _buildTotalCell(total, colorScheme, theme),
        ],
      ),
    );
  }

  Widget _buildScoreCell(
    String category,
    int? score,
    int playerIndex,
    String playerName,
    ColorScheme colorScheme,
    ThemeData theme,
  ) {
    final canInteract = _currentState.status == GameStatus.playing;
    final isFilled = score != null;

    return GestureDetector(
      onTap:
          canInteract
              ? () => _showRealDiceScorePicker(
                category,
                _formatCategoryNameFr(category),
                score,
                playerIndex,
                playerName,
              )
              : null,
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isFilled
              ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.4)
              : null,
          border: Border(
            bottom: BorderSide(
              color: colorScheme.outline.withValues(alpha: 0.1),
            ),
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          isFilled ? '$score' : '-',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: isFilled ? FontWeight.bold : FontWeight.normal,
            color: isFilled
                ? colorScheme.onSurface
                : colorScheme.onSurface.withValues(alpha: 0.3),
          ),
        ),
      ),
    );
  }

  Widget _buildBonusCell(int bonus, ColorScheme colorScheme, ThemeData theme) {
    final achieved = bonus > 0;
    return Container(
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: achieved
            ? colorScheme.primaryContainer.withValues(alpha: 0.3)
            : null,
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.1),
          ),
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        achieved ? '+35' : '0',
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: achieved ? colorScheme.primary : null,
        ),
      ),
    );
  }

  Widget _buildTotalCell(int total, ColorScheme colorScheme, ThemeData theme) {
    return Container(
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '$total',
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: colorScheme.primary,
        ),
      ),
    );
  }

  int _computeBonusForScores(Map<String, int?> scores) {
    var upperSum = 0;
    for (final cat in YamsGame.upperCategories) {
      upperSum += scores[cat] ?? 0;
    }
    return upperSum >= YamsGame.upperBonusThreshold ? YamsGame.upperBonus : 0;
  }

  int _computeTotalForScores(Map<String, int?> scores, int bonus) {
    var total = bonus;
    for (final val in scores.values) {
      total += val ?? 0;
    }
    return total;
  }

  void _showAddPlayerDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ajouter un joueur'),
        content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(hintText: 'Nom du joueur')),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Annuler')),
          FilledButton(onPressed: () { final n = controller.text.trim(); if (n.isNotEmpty) { widget.game.addPlayer(n); Navigator.of(ctx).pop(); setState(() {}); } }, child: const Text('Ajouter')),
        ],
      ),
    );
  }

  void _confirmRemovePlayer(int index) {
    final name = _currentState.playerNames[index];
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Remove Player'),
          content: Text('Remove "$name" and their scores?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                widget.game.removePlayer(index);
                Navigator.of(ctx).pop();
                setState(() {});
              },
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
  }

  void _showRealDiceScorePicker(
    String category,
    String label,
    int? currentScore,
    int playerIndex,
    String playerName,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return _RealDiceScorePicker(
          category: category,
          label: label,
          currentScore: currentScore,
          playerName: playerName,
          colorScheme: colorScheme,
          theme: theme,
          onScoreSelected: (score) {
            widget.game.setPlayerScore(playerIndex, category, score);
            setState(() {});
          },
          onClear: currentScore != null
              ? () {
                  widget.game.setPlayerScore(playerIndex, category, null);
                  Navigator.of(ctx).pop();
                  setState(() {});
                }
              : null,
        );
      },
    );
  }

  String _formatCategoryNameFr(String category) {
    switch (category) {
      case 'ones':
        return '1';
      case 'twos':
        return '2';
      case 'threes':
        return '3';
      case 'fours':
        return '4';
      case 'fives':
        return '5';
      case 'sixes':
        return '6';
      case 'threeOfAKind':
        return 'Brelan';
      case 'fourOfAKind':
        return 'Carre';
      case 'fullHouse':
        return 'Full';
      case 'smallStraight':
        return 'P. Suite';
      case 'largeStraight':
        return 'G. Suite';
      case 'yahtzee':
        return 'Yams';
      case 'chance':
        return 'Chance';
      default:
        return category;
    }
  }

  Widget _buildRealDiceHint(ColorScheme colorScheme) {
    return Text(
      'Real dice mode — enter your physical dice results below',
      style: TextStyle(
        fontSize: 12,
        fontStyle: FontStyle.italic,
        color: colorScheme.onSurface.withValues(alpha: 0.5),
      ),
    );
  }

  Widget _buildScoreWidget(ColorScheme colorScheme) {
    if (_currentState.isTwoPlayer) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'J1: ${_currentState.player1Total}',
            style: TextStyle(
              fontWeight:
                  _currentState.currentPlayer == 1
                      ? FontWeight.bold
                      : FontWeight.normal,
              color: _currentState.currentPlayer == 1
                  ? colorScheme.primary
                  : colorScheme.onSurface,
            ),
          ),
          Text(
            'J2: ${_currentState.player2Total}',
            style: TextStyle(
              fontWeight:
                  _currentState.currentPlayer == 2
                      ? FontWeight.bold
                      : FontWeight.normal,
              color: _currentState.currentPlayer == 2
                  ? colorScheme.primary
                  : colorScheme.onSurface,
            ),
          ),
        ],
      );
    }
    return GameScoreDisplay(score: _currentState.totalScore);
  }

  Widget _buildPlayerIndicator(ColorScheme colorScheme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _currentState.currentPlayer == 1
            ? colorScheme.primaryContainer.withValues(alpha: 0.5)
            : colorScheme.secondaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _currentState.currentPlayer == 1
              ? colorScheme.primary
              : colorScheme.secondary,
          width: 2,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person,
            color: _currentState.currentPlayer == 1
                ? colorScheme.primary
                : colorScheme.secondary,
          ),
          const SizedBox(width: 8),
          Text(
            'Joueur ${_currentState.currentPlayer}',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _currentState.currentPlayer == 1
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTwoPlayerScoreArea(ColorScheme colorScheme, ThemeData theme) {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              child: Text(
                'Joueur 1',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _currentState.currentPlayer == 1
                      ? colorScheme.primary
                      : colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ),
            Tab(
              child: Text(
                'Joueur 2',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _currentState.currentPlayer == 2
                      ? colorScheme.secondary
                      : colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ),
          ],
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildPlayerScoreGrid(
                _currentState.player1Scores,
                _currentState.player1Bonus,
                _currentState.player1Total,
                _currentState.currentPlayer == 1 ? _potentialScores : {},
                _currentState.currentPlayer == 1,
                colorScheme,
                theme,
                1,
              ),
              _buildPlayerScoreGrid(
                _currentState.player2Scores,
                _currentState.player2Bonus,
                _currentState.player2Total,
                _currentState.currentPlayer == 2 ? _potentialScores : {},
                _currentState.currentPlayer == 2,
                colorScheme,
                theme,
                2,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlayerScoreGrid(
    Map<String, int?> scores,
    int bonus,
    int total,
    Map<String, int> potentialScores,
    bool isCurrentPlayer,
    ColorScheme colorScheme,
    ThemeData theme,
    int playerNumber,
  ) {
    final diceRolled = !_currentState.diceValues.contains(-1);

    return Container(
      decoration: BoxDecoration(
        border: isCurrentPlayer
            ? Border.all(
                color: playerNumber == 1
                    ? colorScheme.primary.withValues(alpha: 0.3)
                    : colorScheme.secondary.withValues(alpha: 0.3),
                width: 2,
              )
            : null,
      ),
      child: ListView(
        children: [
          _buildSectionHeader('Upper Section', colorScheme, theme),
          ...YamsGame.upperCategories.map(
            (cat) => _buildScoreRow(
              cat,
              _formatCategoryName(cat),
              scores[cat],
              isCurrentPlayer && diceRolled ? potentialScores[cat] : null,
              isCurrentPlayer,
              colorScheme,
              theme,
            ),
          ),
          _buildBonusRow(bonus > 0, colorScheme, theme),
          const SizedBox(height: 8),
          _buildSectionHeader('Lower Section', colorScheme, theme),
          ...YamsGame.lowerCategories.map(
            (cat) => _buildScoreRow(
              cat,
              _formatCategoryName(cat),
              scores[cat],
              isCurrentPlayer && diceRolled ? potentialScores[cat] : null,
              isCurrentPlayer,
              colorScheme,
              theme,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            margin: const EdgeInsets.symmetric(vertical: 2),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Total',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '$total',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiceRow(ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(YamsGame.diceCount, (i) {
          return GestureDetector(
            onTap: _isRealDice
                ? () => _cycleDieValue(i)
                : () => widget.game.toggleLock(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: _currentState.lockedDice[i]
                      ? colorScheme.primary
                      : Colors.transparent,
                  width: 3,
                ),
              ),
              child: DiceFace(
                value: _currentState.diceValues[i],
                locked: _currentState.lockedDice[i],
              ),
            ),
          );
        }),
      ),
    );
  }

  void _cycleDieValue(int index) {
    if (_currentState.status != GameStatus.playing) return;
    if (_currentState.diceValues[index] == -1) return;
    final newVal = _currentState.diceValues[index] >= 6
        ? 1
        : _currentState.diceValues[index] + 1;
    setState(() {
      _currentState.diceValues[index] = newVal;
    });
    _refreshPotentialScores();
  }

  Widget _buildRollButton(ColorScheme colorScheme) {
    final canRoll =
        _currentState.status == GameStatus.playing &&
        _currentState.rollsLeft > 0;

    return ElevatedButton.icon(
      onPressed: canRoll ? () => widget.game.rollDice() : null,
      icon: const Icon(Icons.casino),
      label: Text(
        canRoll
            ? 'Roll (${_currentState.rollsLeft} left)'
            : _currentState.diceValues.contains(-1)
            ? 'Roll'
            : 'No rolls left',
      ),
      style: ElevatedButton.styleFrom(minimumSize: const Size(200, 44)),
    );
  }

  Widget _buildScoreGrid(ColorScheme colorScheme, ThemeData theme) {
    final diceRolled = !_currentState.diceValues.contains(-1);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ListView(
        children: [
          _buildSectionHeader('Upper Section', colorScheme, theme),
          ...YamsGame.upperCategories.map(
            (cat) => _buildScoreRow(
              cat,
              _formatCategoryName(cat),
              _currentState.scores[cat],
              diceRolled ? _potentialScores[cat] : null,
              true,
              colorScheme,
              theme,
            ),
          ),
          _buildBonusRow(_currentState.bonus > 0, colorScheme, theme),
          const SizedBox(height: 8),
          _buildSectionHeader('Lower Section', colorScheme, theme),
          ...YamsGame.lowerCategories.map(
            (cat) => _buildScoreRow(
              cat,
              _formatCategoryName(cat),
              _currentState.scores[cat],
              diceRolled ? _potentialScores[cat] : null,
              true,
              colorScheme,
              theme,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    ColorScheme colorScheme,
    ThemeData theme,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildBonusRow(bool achieved, ColorScheme colorScheme, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: achieved
            ? colorScheme.primaryContainer.withValues(alpha: 0.4)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Bonus (≥63)',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            achieved ? '+35' : '0',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: achieved ? colorScheme.primary : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreRow(
    String category,
    String label,
    int? finalScore,
    int? potentialScore,
    bool isCurrentPlayer,
    ColorScheme colorScheme,
    ThemeData theme,
  ) {
    final isFilled = finalScore != null;
    final showPotential = !isFilled && potentialScore != null;
    final canInteract = isCurrentPlayer && _currentState.status == GameStatus.playing;

    return InkWell(
      onTap: canInteract && !isFilled ? () => widget.game.selectCategory(category) : null,
      onLongPress: canInteract && isFilled
          ? () {
              widget.game.clearCategoryScore(category);
            }
          : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        margin: const EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
          color: isFilled
              ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.4)
              : showPotential
              ? colorScheme.secondaryContainer.withValues(alpha: 0.3)
              : null,
          borderRadius: BorderRadius.circular(8),
          border: canInteract && !isFilled
              ? Border.all(color: colorScheme.secondary.withValues(alpha: 0.4))
              : null,
        ),
        child: Row(
          children: [
            Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
            if (isFilled)
              Row(
                children: [
                  Text(
                    '$finalScore',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (canInteract)
                    Icon(
                      Icons.cancel,
                      size: 14,
                      color: colorScheme.error.withValues(alpha: 0.5),
                    ),
                ],
              )
            else if (showPotential)
              Text(
                '$potentialScore',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.secondary,
                ),
              )
            else
              Text(
                '-',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.3),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showScorePickerDialog(String category, String label, int? currentScore) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final validScores = _getValidScores(category);
    final diceSum = _currentState.diceValues.contains(-1)
        ? 0
        : _currentState.diceValues.fold(0, (a, b) => a + b);

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 4),
              if (_isRealDice)
                Text(
                  'Choose a score or tap a cell to clear',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: validScores.map((score) {
                  final isHighlighted = score == diceSum && diceSum > 0;
                  return SizedBox(
                    width: 60,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.game.setCategoryScore(category, score);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isHighlighted
                            ? colorScheme.secondary
                            : null,
                        foregroundColor: isHighlighted
                            ? colorScheme.onSecondary
                            : null,
                      ),
                      child: Text('$score', style: const TextStyle(fontSize: 16)),
                    ),
                  );
                }).toList(),
              ),
              if (currentScore != null) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.game.clearCategoryScore(category);
                  },
                  icon: const Icon(Icons.undo),
                  label: const Text('Clear score'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          ),
        );
      },
    );
  }

  List<int> _getValidScores(String category) {
    final diceSum = _currentState.diceValues.contains(-1)
        ? 0
        : _currentState.diceValues.fold(0, (a, b) => a + b);

    switch (category) {
      case 'ones':
        return List.generate(7, (i) => i);
      case 'twos':
        return List.generate(7, (i) => i * 2);
      case 'threes':
        return List.generate(7, (i) => i * 3);
      case 'fours':
        return List.generate(7, (i) => i * 4);
      case 'fives':
        return List.generate(7, (i) => i * 5);
      case 'sixes':
        return List.generate(7, (i) => i * 6);
      case 'threeOfAKind':
      case 'fourOfAKind':
        return [0, diceSum];
      case 'fullHouse':
        return [0, 25];
      case 'smallStraight':
        return [0, 30];
      case 'largeStraight':
        return [0, 40];
      case 'yahtzee':
        return [0, 50];
      case 'chance':
        return [diceSum];
      default:
        return [0];
    }
  }

  Widget _buildGameOverOverlay(ColorScheme colorScheme, ThemeData theme) {
    String title;
    IconData icon;
    Color iconColor;

    if (_currentState.isTwoPlayer) {
      final p1 = _currentState.player1Total;
      final p2 = _currentState.player2Total;
      if (p1 > p2) {
        title = 'Joueur 1 gagne !';
        icon = Icons.emoji_events;
        iconColor = colorScheme.primary;
      } else if (p2 > p1) {
        title = 'Joueur 2 gagne !';
        icon = Icons.emoji_events;
        iconColor = colorScheme.secondary;
      } else {
        title = 'Égalité !';
        icon = Icons.handshake;
        iconColor = Colors.amber;
      }
    } else {
      title = 'Victoire !';
      icon = Icons.emoji_events;
      iconColor = Colors.amber;
    }

    return Container(
      color: Colors.black54,
      child: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 64, color: iconColor),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                if (_currentState.isTwoPlayer) ...[
                  Text(
                    'Joueur 1 : ${_currentState.player1Total}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: _currentState.player1Total > _currentState.player2Total
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Joueur 2 : ${_currentState.player2Total}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: _currentState.player2Total > _currentState.player1Total
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ] else
                  Text('Score : ${_currentState.totalScore}', style: theme.textTheme.titleMedium),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => widget.game.start(),
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Rejouer'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    widget.game.dispose();
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.exit_to_app),
                  label: const Text('Quitter'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatCategoryName(String category) {
    switch (category) {
      case 'ones':
        return 'Ones';
      case 'twos':
        return 'Twos';
      case 'threes':
        return 'Threes';
      case 'fours':
        return 'Fours';
      case 'fives':
        return 'Fives';
      case 'sixes':
        return 'Sixes';
      case 'threeOfAKind':
        return 'Three of a Kind';
      case 'fourOfAKind':
        return 'Four of a Kind';
      case 'fullHouse':
        return 'Full House';
      case 'smallStraight':
        return 'Small Straight';
      case 'largeStraight':
        return 'Large Straight';
      case 'yahtzee':
        return 'Yahtzee';
      case 'chance':
        return 'Chance';
      default:
        return category;
    }
  }
}

class _RealDiceScorePicker extends StatefulWidget {
  final String category;
  final String label;
  final int? currentScore;
  final String playerName;
  final ColorScheme colorScheme;
  final ThemeData theme;
  final ValueChanged<int> onScoreSelected;
  final VoidCallback? onClear;

  const _RealDiceScorePicker({
    required this.category,
    required this.label,
    required this.currentScore,
    required this.playerName,
    required this.colorScheme,
    required this.theme,
    required this.onScoreSelected,
    this.onClear,
  });

  @override
  State<_RealDiceScorePicker> createState() => _RealDiceScorePickerState();
}

class _RealDiceScorePickerState extends State<_RealDiceScorePicker> {
  String _input = '';
  int get _enteredValue => int.tryParse(_input) ?? 0;

  bool get _isFixedScoreCategory {
    switch (widget.category) {
      case 'fullHouse':
      case 'smallStraight':
      case 'largeStraight':
      case 'yahtzee':
        return true;
      default:
        return false;
    }
  }

  bool get _isUpperCategory =>
      YamsGame.upperCategories.contains(widget.category);

  bool get _isFreeInputCategory {
    switch (widget.category) {
      case 'threeOfAKind':
      case 'fourOfAKind':
      case 'chance':
        return true;
      default:
        return false;
    }
  }

  List<int> _getFixedScores() {
    switch (widget.category) {
      case 'fullHouse':
        return [0, 25];
      case 'smallStraight':
        return [0, 30];
      case 'largeStraight':
        return [0, 40];
      case 'yahtzee':
        return [0, 50];
      default:
        return [0];
    }
  }

  List<int> _getUpperScores() {
    switch (widget.category) {
      case 'ones':
        return List.generate(7, (i) => i);
      case 'twos':
        return List.generate(7, (i) => i * 2);
      case 'threes':
        return List.generate(7, (i) => i * 3);
      case 'fours':
        return List.generate(7, (i) => i * 4);
      case 'fives':
        return List.generate(7, (i) => i * 5);
      case 'sixes':
        return List.generate(7, (i) => i * 6);
      default:
        return [0];
    }
  }

  void _onDigit(int digit) {
    if (_input.length >= 2) return;
    setState(() {
      _input = '$_input$digit';
    });
  }

  void _onBackspace() {
    if (_input.isEmpty) return;
    setState(() {
      _input = _input.substring(0, _input.length - 1);
    });
  }

  void _onConfirm() {
    Navigator.of(context).pop();
    widget.onScoreSelected(_enteredValue);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${widget.label} — ${widget.playerName}',
            style: widget.theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: widget.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          if (_isFreeInputCategory)
            _buildNumpad()
          else if (_isUpperCategory)
            _buildQuickSelect(_getUpperScores())
          else if (_isFixedScoreCategory)
            _buildQuickSelect(_getFixedScores()),
          if (widget.onClear != null) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: widget.onClear,
              icon: const Icon(Icons.undo, size: 18),
              label: const Text('Clear score'),
              style: OutlinedButton.styleFrom(
                foregroundColor: widget.colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickSelect(List<int> scores) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: scores.map((score) {
        return SizedBox(
          width: 64,
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onScoreSelected(score);
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: Text('$score', style: const TextStyle(fontSize: 16)),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildNumpad() {
    return Column(
      children: [
        Container(
          width: 200,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: widget.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.3,
            ),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: widget.colorScheme.outline.withValues(alpha: 0.3),
            ),
          ),
          child: Text(
            _input.isEmpty ? '0' : _input,
            textAlign: TextAlign.center,
            style: widget.theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final row in const [
          [1, 2, 3],
          [4, 5, 6],
          [7, 8, 9],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: row.map((d) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: SizedBox(
                    width: 56,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => _onDigit(d),
                      child: Text('$d', style: const TextStyle(fontSize: 20)),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: SizedBox(
                  width: 56,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _onBackspace,
                    child: const Icon(Icons.backspace_outlined, size: 20),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: SizedBox(
                  width: 56,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => _onDigit(0),
                    child: const Text('0', style: TextStyle(fontSize: 20)),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: SizedBox(
                  width: 56,
                  height: 48,
                  child: FilledButton(
                    onPressed: _onConfirm,
                    child: const Icon(Icons.check, size: 20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class DiceFace extends StatelessWidget {
  final int value;
  final bool locked;

  const DiceFace({super.key, required this.value, this.locked = false});

  static const _dotPositions = {
    1: [(1, 1)],
    2: [(0, 2), (2, 0)],
    3: [(0, 2), (1, 1), (2, 0)],
    4: [(0, 0), (0, 2), (2, 0), (2, 2)],
    5: [(0, 0), (0, 2), (1, 1), (2, 0), (2, 2)],
    6: [(0, 0), (0, 2), (1, 0), (1, 2), (2, 0), (2, 2)],
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: 56,
      height: 56,
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: value == -1
            ? colorScheme.surfaceContainerHighest
            : colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: colorScheme.onSurface.withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: value != -1
            ? [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.2),
                  blurRadius: 3,
                  offset: const Offset(1, 2),
                ),
              ]
            : null,
      ),
      child: value == -1
          ? Center(
              child: Icon(
                Icons.question_mark,
                size: 20,
                color: colorScheme.onSurface.withValues(alpha: 0.2),
              ),
            )
          : _buildDots(colorScheme),
    );
  }

  Widget _buildDots(ColorScheme colorScheme) {
    final dotColor = colorScheme.onSurface;
    final positions = _dotPositions[value] ?? [];

    return LayoutBuilder(
      builder: (context, constraints) {
        final cellSize = constraints.maxWidth / 3;
        final dotSize = cellSize * 0.35;

        return Stack(
          children: positions.map((pos) {
            return Positioned(
              left: pos.$2 * cellSize + (cellSize - dotSize) / 2,
              top: pos.$1 * cellSize + (cellSize - dotSize) / 2,
              child: Container(
                width: dotSize,
                height: dotSize,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
