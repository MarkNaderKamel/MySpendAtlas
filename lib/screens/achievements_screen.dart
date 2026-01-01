import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import '../services/gamification_service.dart';
import '../models/achievement_item.dart';
import '../utils/app_theme.dart';
import '../l10n/app_localizations.dart';

class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> with TickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _fireAnimController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _fireAnimController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..repeat();
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _fireAnimController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final achievements = ref.watch(achievementsProvider);
    final userStats = ref.watch(userStatsProvider);
    final unlockedCount = ref.watch(unlockedAchievementsProvider);
    final gamificationService = ref.watch(gamificationServiceProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final unlockedAchievements = achievements.where((a) => a.isUnlocked).toList();
    final lockedAchievements = achievements.where((a) => !a.isUnlocked).toList();

    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: true,
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                // Premium Gradient Header with Streak Fire
                SliverAppBar.large(
                  title: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppLocalizations.of(context)?.translate('achievements') ?? 'Achievements',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      if (userStats.currentStreak > 0) ...[
                        const SizedBox(width: 12),
                        _buildStreakBadge(userStats.currentStreak),
                      ],
                    ],
                  ),
                  flexibleSpace: Container(
                    decoration: const BoxDecoration(
                      gradient: AppTheme.premiumGradient,
                    ),
                  ),
                  actions: [
                    // XP Counter with animation
                    Container(
                      margin: const EdgeInsets.only(right: 16),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            '${userStats.totalPoints} XP',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2000.ms, color: Colors.white24),
                  ],
                ),

                // Trophy Cabinet Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: _buildTrophyCabinet(context, userStats, unlockedCount, achievements.length),
                  ).animate().fadeIn().slideY(begin: -0.1),
                ),

                // Level Progress with Gradient
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildEnhancedLevelProgress(context, userStats),
                  ).animate().fadeIn(delay: 100.ms),
                ),

                // Quick Stats Row
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _buildQuickStatsRow(context, userStats),
                  ).animate().fadeIn(delay: 150.ms),
                ),

                // Unlocked Achievements with Trophy Animation
                if (unlockedAchievements.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Row(
                        children: [
                          _buildAnimatedTrophy(),
                          const SizedBox(width: 12),
                          Text(
                            '${AppLocalizations.of(context)?.translate('unlocked') ?? 'Unlocked'} (${unlockedAchievements.length})',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const Spacer(),
                          Text(
                            'Tap to celebrate!',
                            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.95,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => Padding(
                        padding: EdgeInsets.only(
                          left: index.isEven ? 16 : 0,
                          right: index.isOdd ? 16 : 0,
                        ),
                        child: _buildEnhancedAchievementCard(
                          unlockedAchievements[index], 
                          gamificationService, 
                          isUnlocked: true,
                          onTap: () => _confettiController.play(),
                        ).animate(delay: (index * 50).ms).fadeIn().scale(begin: const Offset(0.9, 0.9)),
                      ),
                      childCount: unlockedAchievements.length,
                    ),
                  ),
                ],

                // Locked Achievements
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.lock_outline, color: Colors.grey, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${AppLocalizations.of(context)?.translate('locked') ?? 'Locked'} (${lockedAchievements.length})',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.95,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => Padding(
                      padding: EdgeInsets.only(
                        left: index.isEven ? 16 : 0,
                        right: index.isOdd ? 16 : 0,
                      ),
                      child: _buildEnhancedAchievementCard(
                        lockedAchievements[index], 
                        gamificationService, 
                        isUnlocked: false,
                      ).animate(delay: (index * 50).ms).fadeIn(),
                    ),
                    childCount: lockedAchievements.length,
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),

            // Confetti overlay
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: const [
                  Color(0xFF7C3AED),
                  Color(0xFF06B6D4),
                  Color(0xFF10B981),
                  Color(0xFFF472B6),
                  Color(0xFFF59E0B),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakBadge(int streak) {
    return AnimatedBuilder(
      animation: _fireAnimController,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.orange,
                Colors.red.withOpacity(0.8 + 0.2 * _fireAnimController.value),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.withOpacity(0.4 + 0.3 * _fireAnimController.value),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🔥', style: TextStyle(fontSize: 14)),
              const SizedBox(width: 4),
              Text(
                '$streak',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnimatedTrophy() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF10B981).withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF10B981).withOpacity(0.3 * _pulseController.value),
                blurRadius: 8,
                spreadRadius: 2 * _pulseController.value,
              ),
            ],
          ),
          child: const Icon(Icons.emoji_events, color: Color(0xFF10B981), size: 20),
        );
      },
    );
  }

  Widget _buildTrophyCabinet(BuildContext context, UserStats stats, int unlocked, int total) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF7C3AED).withOpacity(0.15),
            const Color(0xFFF472B6).withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF7C3AED).withOpacity(0.3)),
      ),
      child: Column(
        children: [
          // Top row: Level badge and XP
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildLevelBadge(stats.level),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${stats.totalPoints}',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF7C3AED)),
                  ),
                  const Text('Total XP', style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          // Bottom row: Stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildCabinetStat('🏆', '$unlocked/$total', 'Unlocked'),
              _buildCabinetStat('🔥', '${stats.currentStreak}', 'Streak'),
              _buildCabinetStat('📅', '${stats.longestStreak}', 'Best Streak'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLevelBadge(String level) {
    final colors = {
      'Beginner': Colors.grey,
      'Saver': Colors.green,
      'Pro': Colors.blue,
      'Master': Colors.purple,
      'Legend': Colors.amber,
    };
    final color = colors[level] ?? Colors.grey;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color, color.withOpacity(0.7)]),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.military_tech, color: Colors.white, size: 18),
          const SizedBox(width: 6),
          Text(level, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildCabinetStat(String emoji, String value, String label) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildEnhancedLevelProgress(BuildContext context, UserStats stats) {
    final levels = ['Beginner', 'Saver', 'Pro', 'Master', 'Legend'];
    final thresholds = [0, 500, 2000, 5000, 10000];
    final currentIndex = levels.indexOf(stats.level);
    final nextThreshold = currentIndex < thresholds.length - 1 
        ? thresholds[currentIndex + 1] 
        : thresholds.last;
    final prevThreshold = thresholds[currentIndex];
    final progress = (stats.totalPoints - prevThreshold) / (nextThreshold - prevThreshold);
    final pointsToNext = nextThreshold - stats.totalPoints;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.trending_up, color: Color(0xFF7C3AED), size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Progress to ${currentIndex < levels.length - 1 ? levels[currentIndex + 1] : "Max Level"}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$pointsToNext XP to go',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF7C3AED), fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Stack(
              children: [
                Container(
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: progress.clamp(0.0, 1.0),
                  child: Container(
                    height: 12,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7C3AED), Color(0xFFA78BFA)],
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2000.ms, color: Colors.white24),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${stats.totalPoints}', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
              Text('$nextThreshold', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatsRow(BuildContext context, UserStats stats) {
    return Row(
      children: [
        Expanded(child: _buildQuickStatCard('📝', '${stats.transactionsLogged}', 'Transactions', Colors.blue)),
        const SizedBox(width: 12),
        Expanded(child: _buildQuickStatCard('🎯', '${stats.goalsCompleted}', 'Goals Hit', Colors.green)),
        const SizedBox(width: 12),
        Expanded(child: _buildQuickStatCard('💰', '${stats.budgetsCreated}', 'Budgets', Colors.purple)),
      ],
    );
  }

  Widget _buildQuickStatCard(String emoji, String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 18)),
          Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildEnhancedAchievementCard(
    dynamic achievement, 
    GamificationService service, {
    required bool isUnlocked,
    VoidCallback? onTap,
  }) {
    final color = Color(achievement.colorValue);
    final icon = service.getIconFromName(achievement.iconName);

    return GestureDetector(
      onTap: isUnlocked ? onTap : null,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: isUnlocked
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
                )
              : null,
          color: isUnlocked ? null : Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isUnlocked ? color.withOpacity(0.4) : Colors.grey.withOpacity(0.2),
            width: isUnlocked ? 2 : 1,
          ),
          boxShadow: isUnlocked
              ? [BoxShadow(color: color.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Achievement Icon with glow effect
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isUnlocked ? color.withOpacity(0.2) : Colors.grey.withOpacity(0.2),
                shape: BoxShape.circle,
                boxShadow: isUnlocked
                    ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 12, spreadRadius: 2)]
                    : null,
              ),
              child: Icon(
                icon,
                color: isUnlocked ? color : Colors.grey,
                size: 28,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              achievement.title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: isUnlocked ? null : Colors.grey,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              achievement.description,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            if (!isUnlocked && achievement.targetValue != null)
              Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: achievement.progress,
                      backgroundColor: Colors.grey.withOpacity(0.3),
                      valueColor: AlwaysStoppedAnimation(color.withOpacity(0.6)),
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(achievement.progress * 100).toInt()}%',
                    style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                  ),
                ],
              )
            else if (isUnlocked)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star, color: color, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      '+${achievement.points} XP',
                      style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
