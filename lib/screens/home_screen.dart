import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/wish.dart';
import '../providers/wish_provider.dart';
import '../providers/settings_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  List<Wish> _topWishes = [];
  List<Wish> _hiddenWishes = [];
  bool _isLoading = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadWishes();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadWishes() async {
    setState(() => _isLoading = true);

    final wishProvider = Provider.of<WishProvider>(context, listen: false);
    final settingsProvider = Provider.of<SettingsProvider>(
      context,
      listen: false,
    );

    // Ensure settings are loaded
    if (settingsProvider.settings.maxWishesOnHome == 3 &&
        !settingsProvider.isLoading) {
      await settingsProvider.loadSettings();
    }

    final allWishes = await wishProvider.getAllWishes();
    // Sort by intensity descending
    allWishes.sort((a, b) => b.intensity.compareTo(a.intensity));

    final maxOnHome = settingsProvider.settings.maxWishesOnHome;

    setState(() {
      _topWishes = allWishes.take(maxOnHome).toList();
      _hiddenWishes = allWishes.skip(maxOnHome).toList();
      _isLoading = false;
    });
  }

  Color _getIntensityColor(int intensity, BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Gradient from gray (1) to green (10)
    switch (intensity) {
      case 1:
        return isDark ? Colors.grey[700]! : Colors.grey[400]!;
      case 2:
        return isDark ? Colors.grey[600]! : Colors.grey[500]!;
      case 3:
        return isDark ? Colors.blueGrey[600]! : Colors.blueGrey[400]!;
      case 4:
        return isDark ? Colors.teal[700]! : Colors.teal[300]!;
      case 5:
        return isDark ? Colors.teal[600]! : Colors.teal[400]!;
      case 6:
        return isDark ? Colors.green[700]! : Colors.green[400]!;
      case 7:
        return isDark ? Colors.green[600]! : Colors.green[500]!;
      case 8:
        return isDark ? Colors.lightGreen[700]! : Colors.lightGreen[600]!;
      case 9:
        return isDark ? Colors.lightGreen[600]! : Colors.lightGreen[700]!;
      case 10:
        return isDark ? Colors.greenAccent[400]! : Colors.green[800]!;
      default:
        return isDark ? Colors.grey[700]! : Colors.grey[400]!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  const Color(0xFF1a1a1a),
                  const Color(0xFF2d2d2d),
                  const Color(0xFF1a1a1a),
                ]
              : [Colors.grey[100]!, Colors.grey[200]!, Colors.grey[100]!],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(
            kToolbarHeight + kTextTabBarHeight,
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [const Color(0xFF5e4b7a), const Color(0xFF4a3a5f)]
                    : [const Color(0xFFb8a7d1), const Color(0xFFa394bf)],
              ),
            ),
            child: AppBar(
              title: const Text('Wisher'),
              backgroundColor: Colors.transparent,
              elevation: 0,
              actions: [
                IconButton(
                  icon: const Icon(Icons.settings),
                  onPressed: () async {
                    await Navigator.pushNamed(context, '/settings');
                    _loadWishes(); // Reload after settings change
                  },
                ),
              ],
              bottom: TabBar(
                controller: _tabController,
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.star),
                        const SizedBox(width: 8),
                        Text('Principal (${_topWishes.length})'),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.visibility_off),
                        const SizedBox(width: 8),
                        Text('Ocultos (${_hiddenWishes.length})'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                controller: _tabController,
                children: [
                  _buildWishList(_topWishes, 'principal'),
                  _buildWishList(_hiddenWishes, 'ocultos'),
                ],
              ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            await Navigator.pushNamed(context, '/add-edit-wish');
            _loadWishes(); // Reload after adding
          },
          shape: const CircleBorder(),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildWishList(List<Wish> wishes, String type) {
    if (wishes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              type == 'principal'
                  ? Icons.lightbulb_outline
                  : Icons.visibility_off_outlined,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              type == 'principal'
                  ? 'Nenhum desejo cadastrado'
                  : 'Nenhum desejo oculto',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              type == 'principal'
                  ? 'Toque no + para adicionar seu primeiro desejo'
                  : 'Desejos excedentes aparecerão aqui',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadWishes,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
        itemCount: wishes.length,
        itemBuilder: (context, index) {
          final wish = wishes[index];
          return _WishCard(
            wish: wish,
            intensityColor: _getIntensityColor(wish.intensity, context),
            ranking: type == 'principal' ? index + 1 : null,
            onTap: () async {
              await Navigator.pushNamed(
                context,
                '/add-edit-wish',
                arguments: wish,
              );
              _loadWishes(); // Reload after edit
            },
            onDelete: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  title: const Text('Excluir desejo'),
                  content: Text('Deseja realmente excluir "${wish.title}"?'),
                  actions: [
                    TextButton(
                      style: TextButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancelar'),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Excluir'),
                    ),
                  ],
                ),
              );

              if (confirmed == true && context.mounted) {
                await Provider.of<WishProvider>(
                  context,
                  listen: false,
                ).deleteWish(wish.id);
                _loadWishes();
              }
            },
          );
        },
      ),
    );
  }
}

class _WishCard extends StatelessWidget {
  final Wish wish;
  final Color intensityColor;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final int? ranking;

  const _WishCard({
    Key? key,
    required this.wish,
    required this.intensityColor,
    required this.onTap,
    required this.onDelete,
    this.ranking,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
          width: 1,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: isDark
              ? Colors.grey[850]!.withOpacity(0.5)
              : Colors.white.withOpacity(0.7),
          borderRadius: BorderRadius.circular(24),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (ranking != null) ...[
                      if (ranking == 1)
                        const Icon(
                          Icons.emoji_events,
                          color: Color(0xFFFFD700),
                          size: 28,
                        )
                      else if (ranking == 2)
                        const Icon(
                          Icons.emoji_events,
                          color: Color(0xFFC0C0C0),
                          size: 28,
                        )
                      else if (ranking == 3)
                        const Icon(
                          Icons.emoji_events,
                          color: Color(0xFFCD7F32),
                          size: 28,
                        )
                      else
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: isDark ? Colors.grey[700] : Colors.grey[300],
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '$ranking',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Text(
                        wish.title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : null,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: intensityColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${wish.intensity}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: Icon(
                        Icons.more_vert,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      onSelected: (value) {
                        if (value == 'delete') {
                          onDelete();
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Excluir',
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.grey[300]
                                      : Colors.grey[800],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (wish.description != null &&
                    wish.description!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    wish.description!,
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.grey[400] : Colors.grey[700],
                    ),
                  ),
                ],
                if (wish.deadline != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: isDark ? Colors.grey[500] : Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Prazo: ${dateFormat.format(wish.deadline!)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey[500] : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
