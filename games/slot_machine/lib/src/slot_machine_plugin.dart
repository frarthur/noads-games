import 'package:game_engine/game_engine.dart';

import 'slot_machine_game.dart';

class SlotMachinePlugin extends GamePlugin<SlotMachineGame> {
  static const _metadata = GameMetadata(
    id: 'slot_machine',
    nameKey: 'Machine à sous',
    descriptionKey: 'Tentez votre chance à la machine à sous !',
    category: GameCategory.casino,
    difficulties: [GameDifficulty.easy],
    rules:
        'Règle 1 : Choisissez votre mise avant chaque tour.\n\n'
        'Règle 2 : Lancez les 3 rouleaux et espérez obtenir des symboles identiques.\n\n'
        'Règle 3 : Gains - 🍒×2, 🍋×3, 🍊×5, 🍇×10, 💎×20. 2 symboles identiques paient ×1.5.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  SlotMachineGame createGame(GameDifficulty difficulty) => SlotMachineGame();
}
