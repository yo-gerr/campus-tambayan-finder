import 'package:flutter/material.dart';

import '../../app/app_copy.dart';
import '../../app/app_layout.dart';
import '../../app/app_theme.dart';

class VisualOnboardingScreen extends StatefulWidget {
  const VisualOnboardingScreen({
    required this.copy,
    required this.onCompleted,
    super.key,
  });

  final AppCopy copy;
  final VoidCallback onCompleted;

  @override
  State<VisualOnboardingScreen> createState() => _VisualOnboardingScreenState();
}

class _VisualOnboardingScreenState extends State<VisualOnboardingScreen> {
  int _page = 0;

  void _complete() {
    widget.onCompleted();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final layout = AppLayout.of(context);
    final pages = [
      _VisualPage(
        icon: Icons.location_on_rounded,
        title: widget.copy.get('visual_find_title'),
        body: widget.copy.get('visual_find_body'),
        illustration: const _MapIllustration(),
      ),
      _VisualPage(
        icon: Icons.tune_rounded,
        title: widget.copy.get('visual_filter_title'),
        body: widget.copy.get('visual_filter_body'),
        illustration: const _FilterIllustration(),
      ),
      _VisualPage(
        icon: Icons.directions_rounded,
        title: widget.copy.get('visual_go_title'),
        body: widget.copy.get('visual_go_body'),
        illustration: const _DetailsIllustration(),
      ),
      _VisualPage(
        icon: Icons.mood_rounded,
        title: widget.copy.get('visual_mood_title'),
        body: widget.copy.get('visual_mood_body'),
        illustration: const _MoodIllustration(),
      ),
    ];

    final isLast = _page == pages.length - 1;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                key: const Key('visual-onboarding-skip'),
                onPressed: _complete,
                child: Text(widget.copy.get('skip')),
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Padding(
                  key: ValueKey(_page),
                  padding: EdgeInsets.fromLTRB(
                    layout.contentInset,
                    8,
                    layout.contentInset,
                    12,
                  ),
                  child: pages[_page],
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var index = 0; index < pages.length; index++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: index == _page ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: index == _page
                          ? AppColors.brand
                          : AppColors.surfaceUnder,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                layout.contentInset,
                20,
                layout.contentInset,
                28,
              ),
              child: Row(
                children: [
                  if (_page > 0)
                    IconButton(
                      key: const Key('visual-onboarding-back'),
                      onPressed: () => setState(() => _page--),
                      icon: const Icon(Icons.arrow_back_rounded),
                    )
                  else
                    const SizedBox(width: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      key: Key(
                        isLast
                            ? 'visual-onboarding-start'
                            : 'visual-onboarding-next',
                      ),
                      onPressed: isLast
                          ? _complete
                          : () => setState(() => _page++),
                      child: Text(
                        widget.copy.get(isLast ? 'get_started' : 'next'),
                      ),
                    ),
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

class _VisualPage extends StatelessWidget {
  const _VisualPage({
    required this.icon,
    required this.title,
    required this.body,
    required this.illustration,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget illustration;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 250,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(36),
              boxShadow: const [
                BoxShadow(color: AppColors.surfaceUnder, offset: Offset(0, 8)),
              ],
            ),
            child: illustration,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(body, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _MapIllustration extends StatelessWidget {
  const _MapIllustration();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.bubble,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'PLV Annex',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: const Text(
                      'CPAG',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.inkStrong,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.bubble,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.coffee_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dons Coffeelicious',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Maysan Road · 120 m from PLV Annex',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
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
}

class _FilterIllustration extends StatelessWidget {
  const _FilterIllustration();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final label in ['Open now', '₱50–₱200', 'Free Wi-Fi', 'Outlets'])
                Chip(
                  label: Text(label, style: const TextStyle(fontSize: 11)),
                  backgroundColor: AppColors.bubble,
                  side: BorderSide.none,
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.open,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Bukas ngayon',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AppColors.onOpen,
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        '₱30–₱150',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.mutedInk,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Uyu Cha',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Coffee & Milk Tea · Maysan Road',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsIllustration extends StatelessWidget {
  const _DetailsIllustration();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ai-Cha',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'C.J. Santos St., Malinta',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final item in [('Spend', '₱45–₱120'), ('Setting', 'Indoor'), ('Capacity', '60–70 Pax')])
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.bubble,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Text(
                              item.$2,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              item.$1,
                              style: const TextStyle(
                                fontSize: 9,
                                color: AppColors.mutedInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 36,
                child: FilledButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.directions_outlined, size: 16),
                  label: const Text('Directions (Google Maps)', style: TextStyle(fontSize: 11)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoodIllustration extends StatelessWidget {
  const _MoodIllustration();

  @override
  Widget build(BuildContext context) {
    final moods = [
      ('Happy', Icons.sentiment_very_satisfied_rounded, AppColors.primary),
      ('Relaxed', Icons.sentiment_satisfied_alt_rounded, AppColors.brand),
      ('Stressed', Icons.sentiment_dissatisfied_rounded, AppColors.mutedInk),
      ('Sad', Icons.sentiment_very_dissatisfied_rounded, AppColors.mutedInk),
    ];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final mood in moods)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.bubble,
                      child: Icon(mood.$2, color: mood.$3, size: 24),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      mood.$1,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.inkStrong,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.bubble,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.privacy_tip_outlined,
                  size: 16,
                  color: AppColors.inkStrong,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '100% Anonymous & Voluntary',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.inkStrong,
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
}
