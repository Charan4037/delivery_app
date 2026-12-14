import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// A form / details section: a white card whose top band holds a green icon tile, the title and (optionally) a short line under it.
/// The [child] sits below the band. Used by the edit pages so every section looks the same.
class FormSectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  const FormSectionCard({
    super.key, required this.icon, required this.title, this.subtitle, this.trailing, required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 18), this.margin = const EdgeInsets.only(bottom: 16),
  });

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: double.infinity, margin: margin,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: t.card, borderRadius: BorderRadius.circular(24),
        border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        /// the band with the title
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: t.dark ? t.brand.withValues(alpha: 0.10) : const Color(0xFFF1F9F4),
            border: Border(bottom: BorderSide(color: t.dark ? t.brand.withValues(alpha: 0.25) : const Color(0xFFDDEEE3))),
          ),
          child: Row(children: [
            Container(
              height: 40, width: 40,
              decoration: BoxDecoration(
                gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF2A9849), Color(0xFF176B3A)]),
                borderRadius: BorderRadius.circular(13),
                boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x331F7A45), blurRadius: 8, offset: Offset(0, 3))],
              ),
              child: Icon(icon, size: 21, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16.5, height: 1.2, color: t.text)),
              if(subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(subtitle!, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 12.5, height: 1.3, color: t.textMuted)),
              ],
            ])),
            if(trailing != null) ...[const SizedBox(width: 8), trailing!],
          ]),
        ),

        Padding(padding: padding, child: child),

      ]),
    );
  }
}

/// A big green header panel for simple pages (like Change Password): a short title, a line under it and a round icon on the right.
class FormHeroPanel extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  const FormHeroPanel({super.key, required this.title, this.subtitle, required this.icon});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF135B33), Color(0xFF2A9849)]),
        borderRadius: BorderRadius.circular(26),
        boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x331F7A45), blurRadius: 16, offset: Offset(0, 8))],
      ),
      child: Stack(children: [
        Positioned(top: -40, right: -30, child: Container(height: 130, width: 130, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.08)))),
        Positioned(bottom: -34, left: -20, child: Container(height: 100, width: 100, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.07)))),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: robotoBold.copyWith(fontSize: 22, height: 1.2, color: Colors.white)),
              if(subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(subtitle!, style: robotoRegular.copyWith(fontSize: 14, height: 1.35, color: Colors.white.withValues(alpha: 0.88))),
              ],
            ])),
            const SizedBox(width: 14),
            Container(
              height: 64, width: 64,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.18), border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1.5)),
              child: Icon(icon, size: 32, color: Colors.white),
            ),
          ]),
        ),
      ]),
    );
  }
}
