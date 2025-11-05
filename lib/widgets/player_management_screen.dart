import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/player_service.dart';
import '../model.dart';

class PlayerManagementScreen extends ConsumerStatefulWidget {
  const PlayerManagementScreen({super.key});

  @override
  ConsumerState<PlayerManagementScreen> createState() =>
      _PlayerManagementScreenState();
}

class _PlayerManagementScreenState
    extends ConsumerState<PlayerManagementScreen> {
  List<GameUser> _players = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPlayers();
  }

  Future<void> _loadPlayers() async {
    setState(() => _isLoading = true);
    final players = await PlayerService.getAllPlayers();
    setState(() {
      _players = players;
      _isLoading = false;
    });
  }

  Future<void> _createNewPlayer() async {
    final newPlayer = await PlayerService.createNewPlayer();
    await _loadPlayers();

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${newPlayer.username} creado')));
    }
  }

  Future<void> _switchToPlayer(GameUser player) async {
    await ref
        .read(currentPlayerProvider.notifier)
        .switchToPlayer(player.username);
    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Cambiado a ${player.username}')));
    }
  }

  Future<void> _renamePlayer(GameUser player) async {
    final controller = TextEditingController(text: player.username);

    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Renombrar Jugador'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nuevo nombre',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) {
                Navigator.of(context).pop(text);
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (newName != null && newName != player.username) {
      try {
        await PlayerService.renamePlayer(player.username, newName);
        await _loadPlayers();

        // Actualizar el jugador actual si es el renombrado
        final currentPlayer = ref.read(currentPlayerProvider);
        if (currentPlayer?.username == player.username) {
          await ref
              .read(currentPlayerProvider.notifier)
              .switchToPlayer(newName);
        }

        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Renombrado a $newName')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Error: ${e.toString().replaceAll('Exception: ', '')}',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _deletePlayer(GameUser player) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Jugador'),
        content: Text('¿Estás seguro de eliminar a ${player.username}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await PlayerService.deletePlayer(player.username);
      await _loadPlayers();

      // Si se eliminó el jugador actual, cambiar a otro
      final currentPlayer = ref.read(currentPlayerProvider);
      if (currentPlayer?.username == player.username) {
        final newPlayer = await PlayerService.ensureDefaultPlayer();
        await ref
            .read(currentPlayerProvider.notifier)
            .switchToPlayer(newPlayer.username);
      }

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${player.username} eliminado')));
      }
    }
  }

  String _formatTime(int seconds) {
    if (seconds == 0) return 'Sin récord';
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes}m ${secs}s';
  }

  @override
  Widget build(BuildContext context) {
    final currentPlayer = ref.watch(currentPlayerProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'Gestión de Jugadores',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple, Colors.deepPurple.shade300],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _players.isEmpty
          ? Center(
              child: Container(
                margin: const EdgeInsets.all(32),
                padding: const EdgeInsets.all(48),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person_add_alt_1,
                        size: 64,
                        color: Colors.deepPurple.shade400,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'No hay jugadores',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Crea tu primer jugador para empezar',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton.icon(
                      onPressed: _createNewPlayer,
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text(
                        'Crear Primer Jugador',
                        style: TextStyle(fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadPlayers,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _players.length,
                itemBuilder: (context, index) {
                  final player = _players[index];
                  final isCurrentPlayer =
                      currentPlayer?.username == player.username;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      gradient: isCurrentPlayer
                          ? LinearGradient(
                              colors: [
                                Colors.deepPurple.shade400,
                                Colors.purple.shade300,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: isCurrentPlayer ? null : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: isCurrentPlayer
                              ? Colors.deepPurple.withOpacity(0.3)
                              : Colors.grey.withOpacity(0.1),
                          blurRadius: isCurrentPlayer ? 12 : 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      leading: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isCurrentPlayer
                              ? Colors.white
                              : Colors.deepPurple.shade50,
                          border: isCurrentPlayer
                              ? Border.all(color: Colors.white, width: 3)
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            player.username[0].toUpperCase(),
                            style: TextStyle(
                              color: isCurrentPlayer
                                  ? Colors.deepPurple.shade700
                                  : Colors.deepPurple.shade400,
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                          ),
                        ),
                      ),
                      title: Row(
                        children: [
                          Flexible(
                            child: Text(
                              player.username,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: isCurrentPlayer
                                    ? Colors.white
                                    : Colors.black87,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isCurrentPlayer) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.5),
                                ),
                              ),
                              child: const Text(
                                'ACTIVO',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isCurrentPlayer
                                    ? Colors.white.withOpacity(0.2)
                                    : Colors.amber.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isCurrentPlayer
                                      ? Colors.white.withOpacity(0.3)
                                      : Colors.amber.shade200,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.emoji_events,
                                    size: 14,
                                    color: isCurrentPlayer
                                        ? Colors.white
                                        : Colors.amber.shade700,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _formatTime(player.bestScore),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: isCurrentPlayer
                                          ? Colors.white
                                          : Colors.amber.shade900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isCurrentPlayer
                                    ? Colors.white.withOpacity(0.2)
                                    : Colors.deepPurple.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isCurrentPlayer
                                      ? Colors.white.withOpacity(0.3)
                                      : Colors.deepPurple.shade200,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.games_rounded,
                                    size: 14,
                                    color: isCurrentPlayer
                                        ? Colors.white
                                        : Colors.deepPurple.shade400,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${player.gamesCompleted}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: isCurrentPlayer
                                          ? Colors.white
                                          : Colors.deepPurple.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      trailing: PopupMenuButton<String>(
                        icon: Icon(
                          Icons.more_vert,
                          color: isCurrentPlayer ? Colors.white : Colors.grey.shade700,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        onSelected: (value) {
                          switch (value) {
                            case 'switch':
                              _switchToPlayer(player);
                              break;
                            case 'rename':
                              _renamePlayer(player);
                              break;
                            case 'delete':
                              _deletePlayer(player);
                              break;
                          }
                        },
                        itemBuilder: (context) => [
                          if (!isCurrentPlayer)
                            const PopupMenuItem(
                              value: 'switch',
                              child: Row(
                                children: [
                                  Icon(Icons.swap_horiz, color: Colors.deepPurple),
                                  SizedBox(width: 12),
                                  Text('Cambiar a este jugador'),
                                ],
                              ),
                            ),
                          const PopupMenuItem(
                            value: 'rename',
                            child: Row(
                              children: [
                                Icon(Icons.edit, color: Colors.blue),
                                SizedBox(width: 12),
                                Text('Renombrar'),
                              ],
                            ),
                          ),
                          if (_players.length > 1)
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete, color: Colors.red),
                                  SizedBox(width: 12),
                                  Text(
                                    'Eliminar',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      onTap: isCurrentPlayer
                          ? null
                          : () => _switchToPlayer(player),
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createNewPlayer,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Nuevo Jugador'),
        backgroundColor: Colors.deepPurple,
        elevation: 6,
      ),
    );
  }
}
