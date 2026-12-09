import 'package:flutter/material.dart';

import '../../app/app_copy.dart';
import '../../app/app_layout.dart';
import '../../app/app_theme.dart';
import 'brand_header.dart';
import 'speech_bubble.dart';

/// The hub of the app.
///
/// Three speech bubbles lead to discovery, the (still informational) mood
/// check-in, and the navigation drawer. The layout follows the client mockup:
/// cream header, curved sky band, and the student figure in the lower-right
/// corner. Sizes are derived from the screen width so the hub holds together
/// on small phones, and the bubble column scrolls when the height or text
/// scale needs it.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.copy,
    required this.onFindTambayan,
    required this.onMood,
    required this.onMenu,
    super.key,
  });

  final AppCopy copy;
  final VoidCallback onFindTambayan;
  final VoidCallback onMood;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AppResponsiveBuilder(
        builder: (context, layout) {
          if (layout.isExpanded) {
            return _DesktopHomeScreen(
              copy: copy,
              onFindTambayan: onFindTambayan,
              onMood: onMood,
              onMenu: onMenu,
            );
          }
          return _MobileHomeScreen(
            copy: copy,
            onFindTambayan: onFindTambayan,
            onMood: onMood,
            onMenu: onMenu,
          );
        },
      ),
    );
  }
}

/// Desktop and wide-tablet home.
///
/// Same visual language as the phone hub: cream header, curved sky band, the
/// three speech bubbles and the student figure. On a wide window the bubble
/// chain sits on the left (lined up under the wordmark) and the student stands
/// on the right, level with the last bubble.
///
/// The bubbles are sized from the window height, so the whole chain fits on a
/// laptop screen without scrolling; it scrolls only when the window is
/// genuinely short.
class _DesktopHomeScreen extends StatelessWidget {
  const _DesktopHomeScreen({
    required this.copy,
    required this.onFindTambayan,
    required this.onMood,
    required this.onMenu,
  });

  final AppCopy copy;
  final VoidCallback onFindTambayan;
  final VoidCallback onMood;
  final VoidCallback onMenu;

  static const double _maxContentWidth = 1120;
  static const double _wideBreakpoint = 860;

  /// BrandHeader height: 14 top padding + 102 wordmark + 8 bottom padding.
  static const double _headerHeight = 124;

  static const double _gap = 12;

  // Base bubble widths. Each bubble's height follows its width through the
  // aspect ratio of its own outline (344x166, 340x166 and 275x140).
  static const double _findWidth = 420;
  static const double _moodWidth = 410;
  static const double _moreWidth = 320;

  /// Mood check-in is pushed right by this fraction of the first bubble's
  /// width, which gives the zigzag of the mockup at any window size.
  static const double _moodOffset = 0.52;

  /// Height of the whole bubble chain at the base widths, including the pin
  /// that sticks out above the first bubble.
  static const double _naturalStack =
      (_findWidth * 32 / 344 + 6) +
      _findWidth * 166 / 344 +
      _gap +
      _moodWidth * 166 / 340 +
      _gap +
      _moreWidth * 140 / 275;

  @override
  Widget build(BuildContext context) {
    return AppResponsiveBuilder(
      builder: (context, layout) {
        final height = layout.height;
        final wide = layout.width >= _wideBreakpoint;

        final contentWidth =
            (layout.width > _maxContentWidth ? _maxContentWidth : layout.width) -
            layout.pageMargin * 2;

        // Keep the content below the deepest point of the band's top curve.
        final bandTop = _headerHeight + 24;
        final topPad = 24 + height * 0.052 + 24;
        const bottomPad = 48.0;

        // Size the bubble chain from the available height (wide layout only).
        final available = height - _headerHeight - topPad - bottomPad;
        final scale = wide
            ? (available / _naturalStack).clamp(0.8, 1.12)
            : 1.0;

        // In the narrow layout the bubbles may use the full content width.
        final limit = wide ? contentWidth * 0.62 : contentWidth;
        double fit(double w) => w > limit ? limit : w;
        final findW = fit(_findWidth * scale);
        final moodW = fit(_moodWidth * scale);
        final moreW = fit(_moreWidth * scale);
        double fontFor(double w) => (w * 0.07).clamp(20.0, 30.0);

        final moodLeft = wide ? findW * _moodOffset : 0.0;
        final chainWidth = [
          findW,
          moodLeft + moodW,
          moreW + 16,
        ].reduce((a, b) => a > b ? a : b);

        final pinClear = 32 * findW / 344 + 6;
        final stackHeight =
            pinClear +
            findW * 166 / 344 +
            _gap +
            moodW * 166 / 340 +
            _gap +
            moreW * 140 / 275;

        final bubbles = SizedBox(
          width: chainWidth,
          child: Padding(
            padding: EdgeInsets.only(top: pinClear),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SpeechBubble(
                  key: const Key('home-find-tambayan'),
                  kind: HomeBubbleKind.findTambayan,
                  label: copy.get('home_find'),
                  fill: AppColors.bubble,
                  under: AppColors.bubbleUnder,
                  labelColor: AppColors.ink,
                  width: findW,
                  fontSize: fontFor(findW),
                  onTap: onFindTambayan,
                ),
                const SizedBox(height: _gap),
                Padding(
                  padding: EdgeInsets.only(left: moodLeft),
                  child: SpeechBubble(
                    key: const Key('home-mood'),
                    kind: HomeBubbleKind.mood,
                    label: copy.get('home_mood'),
                    fill: AppColors.surface,
                    under: AppColors.surfaceUnder,
                    labelColor: AppColors.ink,
                    width: moodW,
                    fontSize: fontFor(moodW) * 0.92,
                    onTap: onMood,
                  ),
                ),
                const SizedBox(height: _gap),
                Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: SpeechBubble(
                    key: const Key('home-more'),
                    kind: HomeBubbleKind.more,
                    label: copy.get('home_more'),
                    fill: AppColors.brand,
                    under: AppColors.primary,
                    labelColor: AppColors.onPrimary,
                    width: moreW,
                    fontSize: fontFor(moreW),
                    onTap: onMenu,
                  ),
                ),
              ],
            ),
          ),
        );

        final figureHeight = (height * 0.3).clamp(190.0, 290.0);
        final figure = SizedBox(
          height: figureHeight,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: Image.asset(
                'assets/brand/student_male.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
        );

        final Widget hero;
        if (wide) {
          // Bubble chain on the left; the student fills the space on the right
          // and stands level with the bottom of the last bubble.
          hero = SizedBox(
            height: stackHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bubbles,
                Expanded(
                  child: Align(
                    alignment: const Alignment(0.3, 1),
                    child: figure,
                  ),
                ),
              ],
            ),
          );
        } else {
          // Wide tablet portrait: bubbles first, student under them on the right.
          hero = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              bubbles,
              const SizedBox(height: 16),
              Align(alignment: Alignment.centerRight, child: figure),
            ],
          );
        }

        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _HomeBandPainter(top: bandTop, bottom: height - 36),
              ),
            ),
            Column(
              children: [
                ColoredBox(
                  color: AppColors.background,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: _maxContentWidth,
                      ),
                      child: BrandHeader(copy: copy, onMenu: onMenu),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: _maxContentWidth,
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            layout.pageMargin,
                            topPad,
                            layout.pageMargin,
                            bottomPad,
                          ),
                          child: hero,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _MobileHomeScreen extends StatelessWidget {
  const _MobileHomeScreen({
    required this.copy,
    required this.onFindTambayan,
    required this.onMood,
    required this.onMenu,
  });

  final AppCopy copy;
  final VoidCallback onFindTambayan;
  final VoidCallback onMood;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    return AppResponsiveBuilder(
      builder: (context, layout) {
        final width = layout.width;
        final height = layout.height;
        final bandTop = (height * 0.175 + 16).clamp(134.0, 180.0);
        final footerHeight = (height * 0.085).clamp(30.0, 72.0);
        final bubbleFont = (width * 0.0667).clamp(20.0, 30.0);
        final sideInset = width * 0.056;
        final gap = width * 0.03;

        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _HomeBandPainter(
                  top: bandTop,
                  bottom: height - footerHeight,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ColoredBox(
                  color: AppColors.background,
                  child: BrandHeader(copy: copy, onMenu: onMenu),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: EdgeInsets.only(
                      top: width * 0.09 + 16,
                      bottom: gap,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(left: sideInset),
                          child: SpeechBubble(
                            key: const Key('home-find-tambayan'),
                            kind: HomeBubbleKind.findTambayan,
                            label: copy.get('home_find'),
                            fill: AppColors.bubble,
                            under: AppColors.bubbleUnder,
                            labelColor: AppColors.ink,
                            width: width * 0.882,
                            fontSize: bubbleFont,
                            onTap: onFindTambayan,
                          ),
                        ),
                        SizedBox(height: gap),
                        Padding(
                          padding: EdgeInsets.only(left: width * 0.067),
                          child: SpeechBubble(
                            key: const Key('home-mood'),
                            kind: HomeBubbleKind.mood,
                            label: copy.get('home_mood'),
                            fill: AppColors.surface,
                            under: AppColors.surfaceUnder,
                            labelColor: AppColors.ink,
                            width: width * 0.872,
                            fontSize: bubbleFont * 0.92,
                            onTap: onMood,
                          ),
                        ),
                        SizedBox(height: gap),
                        Padding(
                          padding: EdgeInsets.only(left: width * 0.054),
                          child: SpeechBubble(
                            key: const Key('home-more'),
                            kind: HomeBubbleKind.more,
                            label: copy.get('home_more'),
                            fill: AppColors.brand,
                            under: AppColors.primary,
                            labelColor: AppColors.onPrimary,
                            width: width * 0.705,
                            fontSize: bubbleFont,
                            onTap: onMenu,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  height: footerHeight,
                  child: Center(
                    child: Container(
                      width: 72,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.footerPill,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (height >= 700)
              Positioned(
                right: width * 0.05,
                bottom: footerHeight * 0.95,
                width: width * 0.131,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: Image.asset(
                      'assets/brand/student_male.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _HomeBandPainter extends CustomPainter {
  _HomeBandPainter({required this.top, required this.bottom});

  final double top;
  final double bottom;

  @override
  void paint(Canvas canvas, Size size) {
    // Two downward bows: the wide one under the header and the shallower one
    // above the footer, matching the mockup's 148/192/150 and 706/724/742.
    final path = Path()
      ..moveTo(0, top)
      ..quadraticBezierTo(
        size.width * 0.5,
        top + size.height * 0.103,
        size.width,
        top + size.height * 0.002,
      )
      ..lineTo(size.width, bottom)
      ..quadraticBezierTo(
        size.width * 0.5,
        bottom + size.height * 0.021,
        0,
        bottom + size.height * 0.043,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = AppColors.sky);
  }

  @override
  bool shouldRepaint(_HomeBandPainter oldDelegate) {
    return oldDelegate.top != top || oldDelegate.bottom != bottom;
  }
}
