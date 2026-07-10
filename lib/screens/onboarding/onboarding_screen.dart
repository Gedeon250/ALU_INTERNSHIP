import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../auth/login_screen.dart';
import '../auth/role_selection_screen.dart';

class _OnboardSlide {
  final IconData icon;
  final String badge;
  final String stat;
  final String statLabel;
  final String title;
  final String description;
  const _OnboardSlide({
    required this.icon,
    required this.badge,
    required this.stat,
    required this.statLabel,
    required this.title,
    required this.description,
  });
}

const _slides = [
  _OnboardSlide(
    icon: Icons.groups_2,
    badge: 'Top Ranked',
    stat: '500+',
    statLabel: 'ACTIVE ROLES',
    title: 'Bridge the gap between\nlearning and doing.',
    description: 'Access exclusive internships at Africa\'s leading startups. Build your professional future while you study.',
  ),
  _OnboardSlide(
    icon: Icons.verified_user,
    badge: 'ALU Verified',
    stat: '120+',
    statLabel: 'VERIFIED STARTUPS',
    title: 'Only real, ALU-recognized\nstartups apply here.',
    description: 'Every startup on the platform is verified, so you know the opportunity you\'re applying to is genuine.',
  ),
  _OnboardSlide(
    icon: Icons.description,
    badge: 'Your Story',
    stat: '1',
    statLabel: 'PROFILE, ANY STARTUP',
    title: 'One profile. One CV.\nEndless opportunities.',
    description: 'Build your profile once with your CV and portfolio, then apply to roles in seconds.',
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenOnboarding', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const RoleSelectionScreen()));
  }

  Future<void> _skipToLogin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenOnboarding', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _slides.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('ALU', style: AppTextStyles.heading2(color: AppColors.navy)),
                  TextButton(onPressed: _skipToLogin, child: const Text('Skip')),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => _SlideView(slide: _slides[i]),
              ),
            ),
            SmoothPageIndicator(
              controller: _controller,
              count: _slides.length,
              effect: const ExpandingDotsEffect(activeDotColor: AppColors.red, dotColor: AppColors.border, dotHeight: 8, dotWidth: 8),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (isLast) {
                      _finish();
                    } else {
                      _controller.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.navy),
                  child: Text(isLast ? 'Get Started' : 'Next'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  final _OnboardSlide slide;
  const _SlideView({required this.slide});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 260,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.navy, AppColors.navyDark], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Center(child: Icon(slide.icon, color: Colors.white.withValues(alpha: 0.85), size: 84)),
              ),
              Positioned(
                top: 16,
                left: 16,
                child: _Badge(icon: Icons.star, label: slide.badge),
              ),
              Positioned(
                bottom: -18,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 12, offset: const Offset(0, 4))],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: AppColors.red, borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.work, color: Colors.white, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(slide.stat, style: AppTextStyles.heading3()),
                          Text(slide.statLabel, style: AppTextStyles.caption()),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          Text(slide.title, textAlign: TextAlign.center, style: AppTextStyles.heading1()),
          const SizedBox(height: 14),
          Text(slide.description, textAlign: TextAlign.center, style: AppTextStyles.body(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Badge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.95), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.red),
          const SizedBox(width: 6),
          Text(label, style: AppTextStyles.bodySmall(color: AppColors.navy, weight: FontWeight.w700)),
        ],
      ),
    );
  }
}
