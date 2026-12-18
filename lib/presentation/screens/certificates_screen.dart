import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/certificate_model.dart';
import '../../services/certificate_service.dart';
import '../../services/progress_service.dart';
import '../widgets/app_icons.dart';
import '../widgets/pypath_logo.dart';
import 'progress_card_screen.dart' show captureBoundaryPng;

/// "12 December 2026"
String formatCertificateDate(DateTime d) {
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}

/// All phase certificates: earned ones open full-size, the rest are locked.
class CertificatesScreen extends StatelessWidget {
  static const String routeName = '/certificates';
  const CertificatesScreen({super.key});

  static void openCertificate(BuildContext context, int phaseId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: CertificateViewScreen.routeName),
        builder: (_) => CertificateViewScreen(phaseId: phaseId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final certs = context.watch<CertificateService>();
    final phases = context.watch<ProgressService>().phases;
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Certificates (${certs.count}/${phases.length})'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        itemCount: phases.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final phase = phases[i];
          final cert = certs.forPhase(phase.id);
          final earned = cert != null;
          return Opacity(
            opacity: earned ? 1 : 0.55,
            child: Material(
              color: AppTheme.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: earned ? AppColors.gold : AppTheme.cardBorder,
                ),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                leading: earned
                    ? GlyphBadge.of(AppGlyph.certificate, size: 40)
                    : GlyphBadge(
                        icon: Icons.lock_rounded,
                        color: AppTheme.cardBorder,
                        size: 40,
                      ),
                title: Text(
                  'Phase ${phase.id}: ${phase.title}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  earned
                      ? 'Earned ${formatCertificateDate(cert.date)} • best quiz ${cert.bestScore}%'
                      : '${phase.completedTopics}/${phase.totalTopics} topics — finish the phase to earn it',
                ),
                trailing: earned
                    ? const Icon(Icons.chevron_right_rounded)
                    : null,
                onTap: earned ? () => openCertificate(context, phase.id) : null,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// One certificate, full size, with a share-as-PNG button.
class CertificateViewScreen extends StatefulWidget {
  static const String routeName = '/certificate';
  final int phaseId;
  const CertificateViewScreen({super.key, required this.phaseId});

  @override
  State<CertificateViewScreen> createState() => _CertificateViewScreenState();
}

class _CertificateViewScreenState extends State<CertificateViewScreen> {
  final _key = GlobalKey();
  bool _sharing = false;

  Future<void> _share(Certificate cert) async {
    setState(() => _sharing = true);
    try {
      final png = await captureBoundaryPng(_key);
      final name = 'pypath_certificate_phase${cert.phaseId}.png';
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(png, mimeType: 'image/png', name: name)],
          fileNameOverrides: [name],
          text:
              'I completed Phase ${cert.phaseId}: ${cert.phaseTitle} on PyPath! 🎓🐍 #PyPath',
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not share the certificate on this device.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<CertificateService>();
    final cert = service.forPhase(widget.phaseId);
    return Scaffold(
      appBar: AppBar(title: const Text('Certificate')),
      body: cert == null
          ? const Center(child: Text('Certificate not earned yet.'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
              children: [
                Center(
                  child: FittedBox(
                    child: RepaintBoundary(
                      key: _key,
                      child: CertificateCard(
                        certificate: cert,
                        name: service.nameFor(cert),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _sharing ? null : () => _share(cert),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                  ),
                  icon: _sharing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.share_rounded),
                  label: const Text('Share certificate'),
                ),
              ],
            ),
    );
  }
}

/// The certificate artwork (fixed 360 × 500 dp so the PNG is consistent).
class CertificateCard extends StatelessWidget {
  final Certificate certificate;
  final String name;
  const CertificateCard({
    super.key,
    required this.certificate,
    required this.name,
  });

  static const gold = AppColors.gold;
  static const double width = 360;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = certificate;
    const white = Colors.white;
    final dim = Colors.white.withValues(alpha: 0.72);

    Widget stat(String value, String label, {IconData? icon}) => Expanded(
      child: Column(
        children: [
          if (icon != null)
            Icon(icon, color: gold, size: 28)
          else
            Text(
              value,
              style: t.titleLarge?.copyWith(
                color: gold,
                fontWeight: FontWeight.w800,
              ),
            ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: t.labelSmall?.copyWith(color: dim),
          ),
        ],
      ),
    );

    return Container(
      width: width,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.certificateStart,
            AppColors.certificateMid,
            AppColors.certificateEnd,
          ],
        ),
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: gold.withValues(alpha: 0.8), width: 1.5),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const PyPathLogo(size: 36),
                const SizedBox(width: 8),
                Text(
                  'PyPath',
                  style: t.titleMedium?.copyWith(
                    color: white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'CERTIFICATE OF ACHIEVEMENT',
              textAlign: TextAlign.center,
              style: t.labelLarge?.copyWith(
                color: gold,
                letterSpacing: 2,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Container(width: 80, height: 2, color: gold.withValues(alpha: 0.6)),
            const SizedBox(height: 14),
            Text(
              'This certifies that',
              style: t.bodySmall?.copyWith(color: dim),
            ),
            const SizedBox(height: 6),
            Text(
              name,
              key: const ValueKey('certificate-name'),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: t.headlineSmall?.copyWith(
                color: white,
                fontWeight: FontWeight.w800,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'has successfully completed',
              style: t.bodySmall?.copyWith(color: dim),
            ),
            const SizedBox(height: 6),
            Text(
              'Phase ${c.phaseId}: ${c.phaseTitle}',
              textAlign: TextAlign.center,
              style: t.titleMedium?.copyWith(
                color: AppTheme.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                stat('${c.topicsMastered}', 'Topics\nmastered'),
                stat('${c.bestScore}%', 'Best quiz\nscore'),
                stat(
                  '',
                  'Phase\ncomplete',
                  icon: Icons.workspace_premium_rounded,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatCertificateDate(c.date),
                        style: t.bodySmall?.copyWith(
                          color: white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Date completed',
                        style: t.labelSmall?.copyWith(color: dim),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      c.serial,
                      style: AppTheme.codeStyle(fontSize: 10)
                          .copyWith(color: dim),
                    ),
                    Text(
                      'Zero to AI Engineer',
                      style: t.labelSmall?.copyWith(color: AppTheme.accent),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
