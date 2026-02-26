import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/settings_providers.dart';
import '../../../services/notification_service.dart';
import '../../../routing/app_router.dart';

/// Onboarding — 3 halaman perkenalan dan minta izin notifikasi.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const _pages = [
    _OnboardingData(
      emoji: '😰',
      title: 'Pernah lupa tugas?',
      description:
          'Deadline mendadak baru ingat H-1?\nTugas lisan dari dosen tidak tercatat?\nKita semua pernah ada di sana.',
      backgroundColor: Color(0xFFE8F0FE),
    ),
    _OnboardingData(
      emoji: '📚',
      title: 'Satu tempat untuk semua tugas',
      description:
          'Catat semua tugasmu — dari e-learning,\ndari dosen secara lisan, atau dari grup kelas.\nSemuanya tersimpan rapi di satu aplikasi.',
      backgroundColor: Color(0xFFE6F4EA),
    ),
    _OnboardingData(
      emoji: '🔔',
      title: 'Kami akan ingatkan kamu',
      description:
          'Notifikasi otomatis H-3, H-1, dan hari H.\nBekerja offline. Tidak perlu internet.\nFokus belajar, deadline urusan kami.',
      backgroundColor: Color(0xFFFFF3E0),
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            if (_currentPage < 2)
              Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: _finishOnboarding,
                  child: const Text('Lewati'),
                ),
              ),

            // Pages
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (page) => setState(() => _currentPage = page),
                itemCount: _pages.length,
                itemBuilder: (context, index) =>
                    _OnboardingPageContent(data: _pages[index]),
              ),
            ),

            // Dot indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == i ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == i
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // CTA button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                child: _currentPage < 2
                    ? FilledButton(
                        onPressed: _nextPage,
                        child: const Text('Lanjut'),
                      )
                    : FilledButton.icon(
                        onPressed: _finishOnboarding,
                        icon: const Icon(Icons.notifications_active),
                        label: const Text('Mulai & Aktifkan Notifikasi'),
                      ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _nextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _finishOnboarding() async {
    try {
      // Minta izin notifikasi (tidak blocking — user bisa tolak)
      await NotificationService.instance.requestPermission();
    } catch (_) {
      // Tidak masalah jika permission gagal
    }

    try {
      // Tandai onboarding selesai di Hive
      await ref.read(appSettingsProvider.notifier).markOnboardingDone();
    } catch (e) {
      debugPrint('⚠️ Gagal simpan onboarding status: $e');
    }

    // SELALU navigasi ke home — jangan biarkan user stuck
    if (mounted) {
      context.go(AppRoutes.home);
    }
  }
}

// =====================================================================
// DATA MODEL untuk tiap halaman onboarding
// =====================================================================

class _OnboardingData {
  final String emoji;
  final String title;
  final String description;
  final Color backgroundColor;

  const _OnboardingData({
    required this.emoji,
    required this.title,
    required this.description,
    required this.backgroundColor,
  });
}

// =====================================================================
// WIDGET konten satu halaman onboarding
// =====================================================================

class _OnboardingPageContent extends StatelessWidget {
  final _OnboardingData data;
  const _OnboardingPageContent({required this.data});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Ilustrasi placeholder menggunakan emoji besar
          Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              color: data.backgroundColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(data.emoji, style: const TextStyle(fontSize: 80)),
            ),
          ),

          const SizedBox(height: 48),

          Text(
            data.title,
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          Text(
            data.description,
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
