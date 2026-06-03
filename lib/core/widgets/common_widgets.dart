import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ── Glass Card ─────────────────────────────────────────────────────────────
class GlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final VoidCallback? onTap;
  final bool hasBorder;

  const GlassCard({
    super.key,
    required this.child,
    this.borderRadius = 20,
    this.padding,
    this.color,
    this.onTap,
    this.hasBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget card = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: (color ?? AppTheme.bgCard).withOpacity(0.92),
            borderRadius: BorderRadius.circular(borderRadius),
            border: hasBorder
                ? Border.all(color: AppTheme.border, width: 1)
                : null,
          ),
          child: child,
        ),
      ),
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: card);
    }
    return card;
  }
}

// ── Gradient Button ────────────────────────────────────────────────────────
class GradientButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isLoading;
  final IconData? icon;
  final List<Color>? colors;
  final Color? textColor;
  final double height;
  final bool outlined;

  const GradientButton({
    super.key,
    required this.label,
    this.onTap,
    this.isLoading = false,
    this.icon,
    this.colors,
    this.textColor,
    this.height = 58,
    this.outlined = false,
  });

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 120));
    _scale = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors ?? [AppTheme.primary, AppTheme.secondary];
    final tColor = widget.textColor ?? Colors.black;

    return ScaleTransition(
      scale: _scale,
      child: GestureDetector(
        onTapDown: (_) => _ctrl.forward(),
        onTapUp: (_) { _ctrl.reverse(); widget.onTap?.call(); },
        onTapCancel: () => _ctrl.reverse(),
        child: Container(
          width: double.infinity,
          height: widget.height,
          decoration: widget.outlined
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: colors.first,
                    width: 1.5,
                  ),
                )
              : BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: widget.onTap == null
                        ? [AppTheme.bgElevated, AppTheme.bgElevated]
                        : colors,
                  ),
                  boxShadow: widget.onTap != null
                      ? [
                          BoxShadow(
                            color: colors.first.withOpacity(0.25),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ]
                      : null,
                ),
          child: Center(
            child: widget.isLoading
                ? SizedBox(
                    width: 22, height: 22,
                    child: CircularProgressIndicator(
                      color: widget.outlined ? colors.first : tColor,
                      strokeWidth: 2.5,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, size: 18,
                          color: widget.outlined ? colors.first : tColor),
                        const SizedBox(width: 8),
                      ],
                      Text(widget.label,
                        style: AppTheme.labelLarge.copyWith(
                          color: widget.outlined ? colors.first : tColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

// ── Neon Badge ─────────────────────────────────────────────────────────────
class NeonBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  final bool small;

  const NeonBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 10 : 14,
        vertical: small ? 4 : 7,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withOpacity(0.35), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: small ? 12 : 14, color: color),
            SizedBox(width: small ? 4 : 6),
          ],
          Text(label,
            style: AppTheme.label.copyWith(
              color: color,
              fontSize: small ? 11 : 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section Header ─────────────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Color? accentColor;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (accentColor != null) ...[
          Container(
            width: 3, height: 22,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accentColor!, accentColor!.withOpacity(0.3)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTheme.headingSmall),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: AppTheme.bodySmall),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

// ── App Text Field ─────────────────────────────────────────────────────────
class AppTextField extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final IconData? prefixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final int? maxLines;
  final Widget? suffix;
  final VoidCallback? onTap;
  final bool readOnly;
  final ValueChanged<String>? onChanged;

  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.prefixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.maxLines = 1,
    this.suffix,
    this.onTap,
    this.readOnly = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTheme.label),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          validator: validator,
          maxLines: maxLines,
          readOnly: readOnly,
          onTap: onTap,
          onChanged: onChanged,
          style: AppTheme.body.copyWith(color: AppTheme.textPrimary),
          cursorColor: AppTheme.primary,
          decoration: InputDecoration(
            hintText: hint ?? label,
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, size: 20, color: AppTheme.textMuted)
                : null,
            suffix: suffix,
          ),
        ),
      ],
    );
  }
}

// ── Glowing Scan Frame ─────────────────────────────────────────────────────
class ScanFrame extends StatefulWidget {
  final Widget child;
  final Color color;
  final bool active;

  const ScanFrame({
    super.key,
    required this.child,
    this.color = AppTheme.primary,
    this.active = true,
  });

  @override
  State<ScanFrame> createState() => _ScanFrameState();
}

class _ScanFrameState extends State<ScanFrame>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _line;
  late Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _line = Tween<double>(begin: 0.05, end: 0.95).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    _glow = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: widget.active
                ? [
                    BoxShadow(
                      color: widget.color.withOpacity(0.25 * _glow.value),
                      blurRadius: 40,
                      spreadRadius: 5,
                    ),
                  ]
                : null,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    widget.child,
                    // Corner brackets overlay
                    Positioned.fill(child: _CornerBrackets(color: widget.color)),
                    // Scan line
                    if (widget.active)
                      Positioned(
                        left: 16,
                        right: 16,
                        top: _line.value * constraints.maxHeight,
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                widget.color.withOpacity(0),
                                widget.color,
                                widget.color.withOpacity(0),
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: widget.color.withOpacity(0.8),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _CornerBrackets extends StatelessWidget {
  final Color color;
  const _CornerBrackets({required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _BracketPainter(color: color));
  }
}

class _BracketPainter extends CustomPainter {
  final Color color;
  _BracketPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const len = 28.0;
    const r = 12.0;

    // Top-left
    canvas.drawLine(Offset(r, 0), const Offset(len, 0), paint);
    canvas.drawLine(const Offset(0, r), Offset(0, len), paint);
    canvas.drawArc(const Rect.fromLTWH(0, 0, r * 2, r * 2),
        math.pi, math.pi / 2, false, paint);

    // Top-right
    canvas.drawLine(Offset(size.width - len, 0),
        Offset(size.width - r, 0), paint);
    canvas.drawLine(Offset(size.width, r),
        Offset(size.width, len), paint);
    canvas.drawArc(
        Rect.fromLTWH(size.width - r * 2, 0, r * 2, r * 2),
        -math.pi / 2, math.pi / 2, false, paint);

    // Bottom-left
    canvas.drawLine(Offset(0, size.height - len),
        Offset(0, size.height - r), paint);
    canvas.drawLine(Offset(r, size.height),
        Offset(len, size.height), paint);
    canvas.drawArc(
        Rect.fromLTWH(0, size.height - r * 2, r * 2, r * 2),
        math.pi / 2, math.pi / 2, false, paint);

    // Bottom-right
    canvas.drawLine(Offset(size.width - len, size.height),
        Offset(size.width - r, size.height), paint);
    canvas.drawLine(Offset(size.width, size.height - len),
        Offset(size.width, size.height - r), paint);
    canvas.drawArc(
        Rect.fromLTWH(size.width - r * 2, size.height - r * 2, r * 2, r * 2),
        0, math.pi / 2, false, paint);
  }

  @override
  bool shouldRepaint(_BracketPainter old) => old.color != color;
}

// ── Info Chip ──────────────────────────────────────────────────────────────
class InfoChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const InfoChip({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) => NeonBadge(
    label: label, color: color, icon: icon, small: true);
}

// ── Loading Overlay ────────────────────────────────────────────────────────
class LoadingOverlay extends StatelessWidget {
  final Widget child;
  final bool isLoading;
  final String? message;

  const LoadingOverlay({
    super.key,
    required this.child,
    required this.isLoading,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Positioned.fill(
            child: Container(
              color: AppTheme.bg.withOpacity(0.85),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: CircularProgressIndicator(
                        color: AppTheme.primary,
                        strokeWidth: 3,
                        backgroundColor: AppTheme.bgElevated,
                      ),
                    ),
                    if (message != null) ...[
                      const SizedBox(height: 16),
                      Text(message!, style: AppTheme.bodySmall),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ── Gradient Header Card ───────────────────────────────────────────────────
class GradientHeaderCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Color>? colors;
  final LinearGradient? gradient;
  final IconData icon;
  final Widget? trailing;

  const GradientHeaderCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.colors,
    this.gradient,
    required this.icon,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final grad = gradient ??
        LinearGradient(
          colors: colors ?? [AppTheme.primary, AppTheme.secondary],
        );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: grad,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: (colors?.first ?? AppTheme.primary).withOpacity(0.3),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 24),
                ),
                const SizedBox(height: 16),
                Text(title,
                  style: AppTheme.headingMedium.copyWith(color: Colors.white)),
                const SizedBox(height: 4),
                Text(subtitle,
                  style: AppTheme.bodySmall.copyWith(
                    color: Colors.white.withOpacity(0.8))),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 16),
            trailing!,
          ],
        ],
      ),
    );
  }
}

// ── AI Response Card ───────────────────────────────────────────────────────
class AiResponseCard extends StatelessWidget {
  final String response;
  final bool hasAllergyWarning;

  const AiResponseCard({
    super.key,
    required this.response,
    this.hasAllergyWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.bgElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: hasAllergyWarning
              ? AppTheme.danger.withOpacity(0.4)
              : AppTheme.primary.withOpacity(0.25),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (hasAllergyWarning ? AppTheme.danger : AppTheme.primary)
                .withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: hasAllergyWarning
                        ? [AppTheme.danger, AppTheme.warning]
                        : [AppTheme.primary, AppTheme.secondary],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  hasAllergyWarning
                      ? Icons.warning_rounded
                      : Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Text('AI Analysis',
                style: AppTheme.headingSmall.copyWith(
                  color: hasAllergyWarning ? AppTheme.danger : AppTheme.primary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 14),
          Text(response, style: AppTheme.body.copyWith(height: 1.7)),
        ],
      ),
    );
  }
}

// ── Medicine Card ──────────────────────────────────────────────────────────
class MedicineCard extends StatelessWidget {
  final String name;
  final String? genericName;
  final String? manufacturer;
  final double? price;
  final String? storeName;
  final String? address;
  final String? phone;
  final bool? requiresPrescription;
  final bool hasAllergyAlert;
  final VoidCallback? onTap;

  const MedicineCard({
    super.key,
    required this.name,
    this.genericName,
    this.manufacturer,
    this.price,
    this.storeName,
    this.address,
    this.phone,
    this.requiresPrescription,
    this.hasAllergyAlert = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: hasAllergyAlert
                ? AppTheme.danger.withOpacity(0.4)
                : AppTheme.border,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon block
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: hasAllergyAlert
                      ? [AppTheme.danger.withOpacity(0.3), AppTheme.warning.withOpacity(0.3)]
                      : [AppTheme.primary.withOpacity(0.2), AppTheme.secondary.withOpacity(0.2)],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                hasAllergyAlert
                    ? Icons.warning_amber_rounded
                    : Icons.medication_rounded,
                color: hasAllergyAlert ? AppTheme.danger : AppTheme.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                    style: AppTheme.labelLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (genericName != null) ...[
                    const SizedBox(height: 2),
                    Text(genericName!,
                      style: AppTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (storeName != null || price != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (storeName != null)
                          NeonBadge(
                            label: storeName!,
                            color: AppTheme.secondary,
                            icon: Icons.store_rounded,
                            small: true,
                          ),
                        if (storeName != null && price != null)
                          const SizedBox(width: 6),
                        if (price != null)
                          NeonBadge(
                            label: 'PKR ${price!.toStringAsFixed(0)}',
                            color: AppTheme.primary,
                            small: true,
                          ),
                      ],
                    ),
                  ],
                  if (address != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.location_on_rounded, size: 12, color: AppTheme.textMuted),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(address!,
                            style: AppTheme.bodySmall.copyWith(fontSize: 11),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (phone != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.phone_rounded, size: 12, color: AppTheme.textMuted),
                        const SizedBox(width: 4),
                        Text(phone!,
                          style: AppTheme.bodySmall.copyWith(fontSize: 11, color: AppTheme.secondary),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            // Right arrow
            const SizedBox(width: 8),
            const Padding(
              padding: EdgeInsets.only(top: 14),
              child: Icon(Icons.chevron_right_rounded,
                color: AppTheme.textMuted, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}
