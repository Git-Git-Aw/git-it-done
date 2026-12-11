import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../theme.dart';
import '../utils/format.dart';
import 'dorm_art.dart';

export 'dorm_art.dart';

/// Text to show for any error.
String errorText(Object error) {
  if (error is ApiException) return error.message;
  return 'Something went wrong. Please try again.';
}

void showSnack(BuildContext context, String message) {
  // On a wide screen the message is a compact pill, not a full width bar.
  final wide = MediaQuery.sizeOf(context).width > 640;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      width: wide ? 440 : null,
    ),
  );
}

// ---------------------------------------------------------------------------
// Loading, errors and empty pages
// ---------------------------------------------------------------------------

/// Loads data once, shows the loading screen or an error with Retry, then
/// builds the page. `refresh` reloads the data without hiding the page.
class AsyncView<T> extends StatefulWidget {
  const AsyncView({super.key, required this.load, required this.builder});

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data, Future<void> Function() refresh) builder;

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  T? _data;
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    try {
      final result = await widget.load();
      if (!mounted) return;
      setState(() {
        _data = result;
        _error = null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _retry() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    await _fetch();
  }

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (_loading) {
      content = const DormLoading(key: ValueKey<String>('loading'));
    } else if (_error != null) {
      content = ErrorView(
        key: const ValueKey<String>('error'),
        message: errorText(_error!),
        onRetry: _retry,
      );
    } else {
      content = KeyedSubtree(
        key: const ValueKey<String>('ready'),
        child: widget.builder(context, _data as T, _fetch),
      );
    }
    // The loading screen fades into the page. The stack passes the incoming
    // size straight through, so the page gets the same size it had before.
    return AnimatedSwitcher(
      duration: motionMedium,
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (currentChild, previousChildren) => Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          ...previousChildren,
          if (currentChild != null) currentChild,
        ],
      ),
      child: content,
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: brandPurple.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.cloud_off, size: 40, color: brandDeep),
            ),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: inkDark, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

/// The loading screen: a small dorm building whose windows light up one
/// after another, like people coming home in the evening.
class DormLoading extends StatelessWidget {
  const DormLoading({
    super.key,
    this.message = 'Getting your dorm ready',
    this.compact = false,
  });

  final String message;

  /// A smaller building, for use inside a dialog or a card.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DormBuilding(size: compact ? 72 : 104),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: inkSoft, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// A grey block that gently pulses, shown where content is still loading.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({super.key, this.width, this.height = 16, this.radius = 12});

  final double? width;
  final double height;
  final double radius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!MediaQuery.disableAnimationsOf(context)) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: Color.lerp(lineSoft, const Color(0xFFF1EAE0), _controller.value),
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

/// Shown when a list has nothing in it yet. The icon floats up and down a
/// little, so an empty page still feels friendly.
class EmptyState extends StatefulWidget {
  const EmptyState({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  State<EmptyState> createState() => _EmptyStateState();
}

class _EmptyStateState extends State<EmptyState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!MediaQuery.disableAnimationsOf(context)) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, -6 * Curves.easeInOut.transform(_controller.value)),
              child: child,
            ),
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: brandPurple.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(widget.icon, size: 40, color: brandDeep),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            widget.message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: inkSoft),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pages and headers
// ---------------------------------------------------------------------------

/// The big gradient header at the top of a page: a large title, an optional
/// line under it, and a skyline of dorm buildings with lit windows.
class PageBanner extends StatelessWidget {
  const PageBanner({super.key, required this.title, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: brandGradient,
        borderRadius: BorderRadius.circular(radiusL),
        boxShadow: softShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radiusL),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final showSkyline = constraints.maxWidth >= 640;
            return Stack(
              children: [
                if (showSkyline)
                  const Positioned(
                    right: 70,
                    top: 0,
                    bottom: 0,
                    width: 340,
                    child: DormSkyline(),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 20, 14, 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontFamily: displayFont,
                                fontSize: 34,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.3,
                                height: 1.1,
                              ),
                            ),
                            if (subtitle != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                subtitle!,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (trailing != null) ...[
                        const SizedBox(width: 8),
                        trailing!,
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The round Refresh button on the banner. The icon turns once when pressed.
class _RefreshButton extends StatefulWidget {
  const _RefreshButton({required this.onRefresh});

  final Future<void> Function() onRefresh;

  @override
  State<_RefreshButton> createState() => _RefreshButtonState();
}

class _RefreshButtonState extends State<_RefreshButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Refresh',
      onPressed: () {
        if (!MediaQuery.disableAnimationsOf(context)) {
          _controller.forward(from: 0);
        }
        widget.onRefresh();
      },
      style: IconButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: Colors.white.withValues(alpha: 0.16),
        hoverColor: Colors.white.withValues(alpha: 0.26),
      ),
      icon: RotationTransition(
        turns: CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
        child: const Icon(Icons.refresh),
      ),
    );
  }
}

/// A scrolling page with a gradient header, a refresh button, and
/// pull-to-refresh. [actions] sit in a row under the header.
class PageList extends StatelessWidget {
  const PageList({
    super.key,
    required this.title,
    required this.onRefresh,
    required this.children,
    this.actions = const <Widget>[],
    this.subtitle,
  });

  final String title;
  final Future<void> Function() onRefresh;
  final List<Widget> children;
  final List<Widget> actions;

  /// A short line under the title.
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: pageMaxWidth),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              PageBanner(
                title: title,
                subtitle: subtitle,
                trailing: _RefreshButton(onRefresh: onRefresh),
              ),
              if (actions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: actions,
                  ),
                ),
              const SizedBox(height: 16),
              for (var i = 0; i < children.length; i++)
                FadeSlideIn(index: i, child: children[i]),
            ],
          ),
        ),
      ),
    );
  }
}

/// A page with a title and no refresh button (for static content).
class PlainPage extends StatelessWidget {
  const PlainPage({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: pageMaxWidth),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            PageBanner(title: title),
            const SizedBox(height: 16),
            for (var i = 0; i < children.length; i++)
              FadeSlideIn(index: i, child: children[i]),
          ],
        ),
      ),
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    this.title,
    required this.child,
    this.icon,
    this.trailing,
  });

  final String? title;
  final Widget child;

  /// A small icon in front of the title.
  final IconData? icon;

  /// A widget at the end of the title row.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Row(
              children: [
                if (icon != null)
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: brandGradient,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(icon, size: 19, color: Colors.white),
                  )
                else
                  Container(
                    width: 5,
                    height: 20,
                    decoration: BoxDecoration(
                      gradient: brandGradient,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title!,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: inkDark,
                        ),
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 14),
          ],
          child,
        ],
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key, this.child});

  final String label;
  final String value;

  /// Shown instead of [value] when given (for example a [StatusChip]).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: const TextStyle(color: inkSoft)),
          ),
          Expanded(
            child: child == null
                ? Text(
                    value,
                    style: const TextStyle(
                      color: inkDark,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : Align(alignment: Alignment.centerLeft, child: child),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small motion helpers
// ---------------------------------------------------------------------------

/// Fades a child in while it slides up a little. Give each child of a list
/// its own [index], so the cards appear one after another. It plays once,
/// when the child first appears, and is skipped if the device asks for no
/// motion.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      return;
    }
    final step = widget.index > 8 ? 8 : widget.index;
    Future<void>.delayed(Duration(milliseconds: 60 * step), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.06),
          end: Offset.zero,
        ).animate(_curve),
        child: widget.child,
      ),
    );
  }
}

/// Wraps a card so that it rises a little with a soft glow when the mouse is
/// over it, and sinks slightly while it is pressed. The card keeps its own
/// tap handling. On a touch screen only the press effect shows.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.radius = radiusL,
    this.glow,
  });

  final Widget child;

  /// Corner radius of the glow. Use the same radius as the card.
  final double radius;

  /// Colour of the glow. The brand brown is used when this is null.
  final Color? glow;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _hover = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    final glow = widget.glow ?? brandDeep;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() {
        _hover = false;
        _down = false;
      }),
      child: Listener(
        onPointerDown: (_) => setState(() => _down = true),
        onPointerUp: (_) => setState(() => _down = false),
        onPointerCancel: (_) => setState(() => _down = false),
        child: AnimatedSlide(
          duration: motionFast,
          curve: motionCurve,
          offset: Offset(0, _hover ? -0.03 : 0),
          child: AnimatedScale(
            duration: motionFast,
            curve: motionCurve,
            scale: _down ? 0.97 : 1,
            child: AnimatedContainer(
              duration: motionMedium,
              curve: motionCurve,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.radius),
                boxShadow: _hover
                    ? <BoxShadow>[
                        BoxShadow(
                          color: glow.withValues(alpha: 0.30),
                          blurRadius: 26,
                          offset: const Offset(0, 14),
                        ),
                      ]
                    : const <BoxShadow>[],
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a text that contains a number and counts that number up from zero
/// when it first appears. The text ends exactly as given, so "₱12,500.00"
/// stays "₱12,500.00". Text without a number is shown as it is.
class CountUpText extends StatelessWidget {
  const CountUpText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  static final RegExp _number = RegExp(r'\d[\d,]*(\.\d+)?');

  String _frame(double t) {
    if (t >= 1) return text;
    final match = _number.firstMatch(text);
    if (match == null) return text;
    final raw = match.group(0)!;
    final dot = raw.indexOf('.');
    final decimals = dot < 0 ? 0 : raw.length - dot - 1;
    final target = double.tryParse(raw.replaceAll(',', ''));
    if (target == null) return text;
    var shown = (target * t).toStringAsFixed(decimals);
    if (raw.contains(',')) {
      final parts = shown.split('.');
      final digits = parts[0];
      final grouped = StringBuffer();
      for (var i = 0; i < digits.length; i++) {
        if (i > 0 && (digits.length - i) % 3 == 0) grouped.write(',');
        grouped.write(digits[i]);
      }
      shown = parts.length > 1
          ? '${grouped.toString()}.${parts[1]}'
          : grouped.toString();
    }
    return text.replaceRange(match.start, match.end, shown);
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Text(text, style: style);
    }
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, t, _) => Text(_frame(t), style: style),
      ),
    );
  }
}

/// A round gauge that fills from empty to [value] (0 to 1).
class RingGauge extends StatelessWidget {
  const RingGauge({super.key, required this.value, this.color, this.size = 48});

  final double value;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final target = value.clamp(0.0, 1.0).toDouble();
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: target),
      duration: reducedMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _RingPainter(v, color ?? brandPurple)),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.color);

  final double value;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 6.0;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = lineSoft;
    canvas.drawArc(rect, 0, 2 * math.pi, false, track);
    if (value <= 0) return;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * value, false, arc);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.color != color;
}

/// A dot that sends out a soft ring, for things that need attention.
class _PulseDot extends StatefulWidget {
  const _PulseDot({required this.color, this.size = 7, this.pulsing = true});

  final Color color;
  final double size;
  final bool pulsing;

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.pulsing && !MediaQuery.disableAnimationsOf(context)) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
    );
    if (!_controller.isAnimating) return dot;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = _controller.value;
              final ring = widget.size + widget.size * 1.6 * t;
              return Container(
                width: ring,
                height: ring,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color.withValues(alpha: (1 - t) * 0.35),
                ),
              );
            },
          ),
          dot,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Status and progress
// ---------------------------------------------------------------------------

/// A small coloured label for payment, maintenance, and urgency values.
class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key, this.label});

  final String status;

  /// Text to show instead of the default label for [status].
  final String? label;

  Color _color() {
    switch (status) {
      case 'paid':
      case 'Resolved':
      case 'low':
      case 'contacted':
      case 'vacant':
        return Colors.green.shade700;
      case 'overdue':
      case 'high':
        return Colors.red.shade700;
      case 'unpaid':
      case 'Pending':
      case 'medium':
      case 'full':
        return Colors.orange.shade800;
      case 'pending_confirmation':
      case 'In Progress':
      case 'occupied':
      case 'new':
        return Colors.blue.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  /// Statuses that need someone to act: their dot sends out a soft ring.
  bool _needsAttention() {
    return status == 'overdue' ||
        status == 'high' ||
        status == 'pending_confirmation';
  }

  @override
  Widget build(BuildContext context) {
    final color = _color();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PulseDot(color: color, pulsing: _needsAttention()),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label ?? statusLabel(status),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Steps in a row joined by a line, for things that move forward:
/// a repair (Sent, In progress, Resolved) or a bill (Billed, Proof sent, Paid).
/// Steps before [current] are done, [current] is where it is now.
class ProgressStepper extends StatelessWidget {
  const ProgressStepper({
    super.key,
    required this.steps,
    required this.current,
    this.color,
  });

  final List<String> steps;
  final int current;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final accent = color ?? brandPurple;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++)
          Expanded(child: _step(i, accent)),
      ],
    );
  }

  Widget _line({required bool filled, required bool visible, required Color accent}) {
    return AnimatedContainer(
      duration: motionMedium,
      curve: motionCurve,
      height: 3,
      decoration: BoxDecoration(
        color: !visible
            ? Colors.transparent
            : (filled ? accent : lineSoft),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  Widget _dot(int i, Color accent) {
    if (i < current) {
      return Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
        child: const Icon(Icons.check, size: 14, color: Colors.white),
      );
    }
    if (i == current) {
      return Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: accent, width: 2.5),
        ),
        child: Center(child: _PulseDot(color: accent, size: 8)),
      );
    }
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: lineSoft, width: 2),
      ),
    );
  }

  Widget _step(int i, Color accent) {
    final reached = i <= current;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _line(
                filled: i > 0 && i <= current,
                visible: i > 0,
                accent: accent,
              ),
            ),
            _dot(i, accent),
            Expanded(
              child: _line(
                filled: i < current,
                visible: i < steps.length - 1,
                accent: accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          steps[i],
          textAlign: TextAlign.center,
          maxLines: 2,
          style: TextStyle(
            fontSize: 11,
            fontWeight: reached ? FontWeight.w700 : FontWeight.w500,
            color: reached ? inkDark : inkSoft,
          ),
        ),
      ],
    );
  }
}

/// A bill drawn like a ticket: a dark header with the status, the details,
/// a torn line, and a stub with the amount to pay.
class BillTicket extends StatelessWidget {
  const BillTicket({
    super.key,
    required this.title,
    required this.status,
    required this.fields,
    required this.amountLabel,
    required this.amountValue,
    this.steps = const <String>[],
    this.current = 0,
  });

  final String title;
  final String status;
  final List<MapEntry<String, String>> fields;
  final String amountLabel;
  final String amountValue;
  final List<String> steps;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: cardDecoration(),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(radiusL)),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: const BoxDecoration(gradient: brandGradient),
              child: Row(
                children: [
                  const Icon(Icons.receipt_long_outlined, color: Colors.white70, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusLabel(status),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 32,
                runSpacing: 12,
                children: [
                  for (final field in fields)
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          field.key,
                          style: const TextStyle(color: inkSoft, fontSize: 12),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          field.value,
                          style: const TextStyle(
                            color: inkDark,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const _TornLine(),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        amountLabel,
                        style: const TextStyle(color: inkSoft, fontSize: 12),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: CountUpText(
                          amountValue,
                          style: const TextStyle(
                            color: inkDark,
                            fontFamily: displayFont,
                            fontWeight: FontWeight.w700,
                            fontSize: 34,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (steps.length >= 2) ...[
                  const SizedBox(height: 16),
                  ProgressStepper(steps: steps, current: current),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The dashed "tear here" line of a ticket, with a notch on each side.
class _TornLine extends StatelessWidget {
  const _TornLine();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 22,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: CustomPaint(painter: _DashPainter())),
          Positioned(left: -11, top: 0, child: _notch()),
          Positioned(right: -11, top: 0, child: _notch()),
        ],
      ),
    );
  }

  Widget _notch() {
    return Container(
      width: 22,
      height: 22,
      decoration: const BoxDecoration(
        color: pageBackground,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineSoft
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final y = size.height / 2;
    var x = 18.0;
    while (x < size.width - 18) {
      canvas.drawLine(Offset(x, y), Offset(x + 6, y), paint);
      x += 12;
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter oldDelegate) => false;
}

/// A round badge with a check mark that pops in and draws the check.
/// Use it for good news: paid, saved, sent.
class SuccessBadge extends StatefulWidget {
  const SuccessBadge({super.key, this.size = 64, this.color});

  final double size;

  /// Fill of the circle. Green is used when this is null.
  final Color? color;

  @override
  State<SuccessBadge> createState() => _SuccessBadgeState();
}

class _SuccessBadgeState extends State<SuccessBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fill = widget.color ?? Colors.green.shade600;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _CheckPainter(_controller.value, fill),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.t, this.fill);

  final double t;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;

    // A ring that spreads out and fades while the badge pops in.
    final ringT = Curves.easeOut.transform((t / 0.8).clamp(0.0, 1.0));
    canvas.drawCircle(
      center,
      radius * (0.9 + 0.35 * ringT) * 0.85,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = fill.withValues(alpha: (1 - ringT) * 0.45),
    );

    final pop = Curves.elasticOut.transform((t / 0.6).clamp(0.0, 1.0));
    canvas.drawCircle(center, radius * 0.85 * pop, Paint()..color = fill);

    final drawT = Curves.easeOut.transform(((t - 0.4) / 0.6).clamp(0.0, 1.0));
    if (drawT <= 0) return;
    final w = size.width;
    final path = Path()
      ..moveTo(w * 0.30, w * 0.52)
      ..lineTo(w * 0.44, w * 0.66)
      ..lineTo(w * 0.70, w * 0.37);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * drawT),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.085
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _CheckPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.fill != fill;
}

/// A pop-up for good news, with the animated check badge and one button.
Future<void> showSuccessSheet(
  BuildContext context, {
  required String title,
  required String message,
  String buttonLabel = 'Done',
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      shape: dialogShape,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SuccessBadge(size: 76),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: dialogTitleStyle.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: inkSoft),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(buttonLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Numbers and cards for the dashboards
// ---------------------------------------------------------------------------

/// A number with a label, used on the dashboards.
class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    this.color,
    this.footnote,
    this.icon,
  });

  final String label;
  final String value;
  final Color? color;
  final String? footnote;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final accent = color ?? brandDeep;
    final theme = Theme.of(context);
    return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: cardDecoration().copyWith(
            boxShadow: const [
              BoxShadow(color: Color(0x383B2217), blurRadius: 18, offset: Offset(0, 8)),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (icon != null) ...[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: accent, size: 22),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: const TextStyle(color: inkSoft)),
                    const SizedBox(height: 6),
                    CountUpText(
                      value,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontFamily: displayFont,
                        color: color ?? inkDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (footnote != null) ...[
                      const SizedBox(height: 4),
                      Text(footnote!, style: theme.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
            ],
          ),
    );
  }
}


/// Equal cards that share the full width. On a phone they stack.
class MetricRow extends StatelessWidget {
  const MetricRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 532) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                children[i],
              ],
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: children[i]),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// A big card with the brand gradient for the one number that matters most.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.label,
    required this.value,
    this.footnote,
    this.icon = Icons.account_balance_wallet_outlined,
    this.celebrate = false,
  });

  final String label;
  final String value;
  final String? footnote;
  final IconData icon;

  /// Shows the animated check badge instead of the icon (for good news).
  final bool celebrate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: brandGradient,
        borderRadius: BorderRadius.circular(radiusL),
        boxShadow: softShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radiusL),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -40,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.10),
                ),
              ),
            ),
            Positioned(
              right: 40,
              bottom: -50,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: _heroRow(theme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroRow(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: CountUpText(
                  value,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontFamily: displayFont,
                    fontSize: 40,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (footnote != null) ...[
                const SizedBox(height: 6),
                Text(footnote!, style: const TextStyle(color: Colors.white70)),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        if (celebrate)
          SuccessBadge(size: 60, color: Colors.white.withValues(alpha: 0.22))
        else
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
            ),
            child: Icon(icon, size: 28, color: Colors.white),
          ),
      ],
    );
  }
}

/// "< November 2026 >" with arrows, for pages that show one month at a time.
class MonthBar extends StatelessWidget {
  const MonthBar({super.key, required this.period, required this.onChanged});

  /// "YYYY-MM"
  final String period;
  final ValueChanged<String> onChanged;

  void _shift(int months) {
    final year = int.parse(period.substring(0, 4));
    final month = int.parse(period.substring(5, 7));
    onChanged(periodOf(DateTime(year, month + months)));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: cardDecoration(),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Previous month',
            color: brandDeep,
            onPressed: () => _shift(-1),
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Text(
              monthLabel(period),
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800, color: inkDark),
            ),
          ),
          IconButton(
            tooltip: 'Next month',
            color: brandDeep,
            onPressed: () => _shift(1),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

/// A row of choice chips used to filter a list.
class FilterChips extends StatelessWidget {
  const FilterChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  /// value -> label
  final Map<String, String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final entry in options.entries)
          ChoiceChip(
            label: Text(entry.value),
            selected: selected == entry.key,
            onSelected: (_) => onSelected(entry.key),
            backgroundColor: Colors.white,
            selectedColor: brandPurple.withValues(alpha: 0.18),
            checkmarkColor: brandDeep,
            shadowColor: brandPurple,
            elevation: selected == entry.key ? 2 : 0,
            pressElevation: 0,
            shape: const StadiumBorder(),
            side: BorderSide(
              color: selected == entry.key ? brandPurple : lineSoft,
            ),
            labelStyle: TextStyle(
              color: selected == entry.key ? brandDeep : inkDark,
              fontWeight:
                  selected == entry.key ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
      ],
    );
  }
}
