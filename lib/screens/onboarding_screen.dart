import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/settings_service.dart';
import '../l10n/app_localizations.dart'; // Added
import 'main_screen.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  List<Map<String, dynamic>> _getPages(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return [
      {
        'title': l10n?.translate('onboarding_title_1') ?? 'Welcome',
        'desc': l10n?.translate('onboarding_desc_1') ?? 'App description',
        'icon': Icons.account_balance_wallet,
        'color': const Color(0xFF00695C), // Premium Teal
      },
      {
        'title': l10n?.translate('onboarding_title_2') ?? 'Track',
        'desc': l10n?.translate('onboarding_desc_2') ?? 'Track description',
        'icon': Icons.pie_chart,
        'color': const Color(0xFFD4AF37), // Gold
      },
      {
        'title': l10n?.translate('onboarding_title_3') ?? 'Goals',
        'desc': l10n?.translate('onboarding_desc_3') ?? 'Goals description',
        'icon': Icons.flag,
        'color': const Color(0xFF2E7D32), // Green
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final pages = _getPages(context);
    final l10n = AppLocalizations.of(context);

    // Dynamic background gradient based on page
    // Using a subtle gradient background
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.surface,
              Theme.of(context).colorScheme.primary.withOpacity(0.05),
            ],
          )
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (idx) => setState(() => _currentPage = idx),
                  itemCount: pages.length,
                  itemBuilder: (context, index) {
                    final page = pages[index];
                    return Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(30),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: (page['color'] as Color).withOpacity(0.1),
                            ),
                            child: Icon(page['icon'], size: 100, color: page['color'])
                                .animate(onPlay: (c) => c.repeat(reverse: true))
                                .scale(begin: const Offset(0.95, 0.95), end: const Offset(1.05, 1.05), duration: 2.seconds)
                                .shimmer(duration: 2.seconds, color: Colors.white.withOpacity(0.5)),
                          ),
                          const SizedBox(height: 48),
                          Text(
                            page['title'],
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                            textAlign: TextAlign.center,
                          ).animate().fadeIn().slideY(begin: 0.3, curve: Curves.easeOutBack),
                          const SizedBox(height: 16),
                          Text(
                            page['desc'],
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                              height: 1.5,
                            ),
                            textAlign: TextAlign.center,
                          ).animate(delay: 200.ms).fadeIn(),
                        ],
                      ),
                    );
                  },
                ),
              ),
              
              // Indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(pages.length, (index) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: _currentPage == index ? 32 : 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index 
                          ? (pages[_currentPage]['color'] as Color) 
                          : Colors.grey.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 48),

              // Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton(
                    onPressed: () {
                      if (_currentPage < pages.length - 1) {
                        _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                      } else {
                        _finishOnboarding();
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: pages[_currentPage]['color'], // Match page color
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 4,
                      shadowColor: (pages[_currentPage]['color'] as Color).withOpacity(0.4),
                    ),
                    child: Text(
                      _currentPage == pages.length - 1 
                          ? (l10n?.translate('start_now') ?? 'Start Now') 
                          : (l10n?.translate('next') ?? 'Next'),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ).animate(target: _currentPage.toDouble()).shimmer(duration: 1.seconds),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _finishOnboarding() async {
    await ref.read(settingsServiceProvider).setHasSeenOnboarding();
    if (mounted) {
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (_) => const MainScreen())
      );
    }
  }
}
