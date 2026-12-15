import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/models/muscle_group.dart';
import '../../../core/utils/fitness_calculator.dart';

enum AnatomyDisplayMode {
  exerciseHighlight,
  interactiveFilter,
  recoveryHeatmap,
}

/// Dual-view (Front & Back) Interactive Skeletal & Muscular Anatomy Map.
///
/// Combines a refined dark-mode human silhouette, subtle translucent skeletal
/// overlay (skull, spine, ribcage, clavicles, pelvis, arm/leg bones), and
/// individually sculpted, hit-testable muscular overlays.
class AnatomyMapWidget extends StatelessWidget {
  const AnatomyMapWidget({
    super.key,
    required this.mode,
    required this.isTr,
    this.primaryMuscles = const [],
    this.secondaryMuscles = const [],
    this.selectedMuscle,
    this.recoveryMap = const {},
    this.onMuscleTap,
    this.height = 310,
    this.showLegend = true,
  });

  final AnatomyDisplayMode mode;
  final bool isTr;
  final List<MuscleGroup> primaryMuscles;
  final List<MuscleGroup> secondaryMuscles;
  final MuscleGroup? selectedMuscle;
  final Map<MuscleGroup, MuscleRecoveryInfo> recoveryMap;
  final ValueChanged<MuscleGroup>? onMuscleTap;
  final double height;
  final bool showLegend;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: height,
          child: Row(
            children: [
              Expanded(
                child: _SingleSideAnatomy(
                  isFront: true,
                  label: isTr ? 'ÖN' : 'FRONT',
                  mode: mode,
                  primaryMuscles: primaryMuscles,
                  secondaryMuscles: secondaryMuscles,
                  selectedMuscle: selectedMuscle,
                  recoveryMap: recoveryMap,
                  onMuscleTap: onMuscleTap,
                ),
              ),
              Container(
                width: 1,
                margin: const EdgeInsets.symmetric(vertical: 20),
                color: AppColors.borderSubtle,
              ),
              Expanded(
                child: _SingleSideAnatomy(
                  isFront: false,
                  label: isTr ? 'ARKA' : 'BACK',
                  mode: mode,
                  primaryMuscles: primaryMuscles,
                  secondaryMuscles: secondaryMuscles,
                  selectedMuscle: selectedMuscle,
                  recoveryMap: recoveryMap,
                  onMuscleTap: onMuscleTap,
                ),
              ),
            ],
          ),
        ),
        if (showLegend) ...[
          const SizedBox(height: 10),
          _buildLegend(),
        ],
      ],
    );
  }

  Widget _buildLegend() {
    switch (mode) {
      case AnatomyDisplayMode.exerciseHighlight:
        return Wrap(
          spacing: 16,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            _LegendDot(
              color: AppColors.crimson,
              label: isTr ? 'Birincil Kaslar' : 'Primary Muscles',
            ),
            _LegendDot(
              color: AppColors.amber,
              label: isTr ? 'İkincil / Stabilizatör' : 'Secondary / Stabilizers',
            ),
          ],
        );
      case AnatomyDisplayMode.recoveryHeatmap:
        return Wrap(
          spacing: 14,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            _LegendDot(
              color: AppColors.crimson,
              label: isTr ? 'Yorgun (0-24s)' : 'Fatigued',
            ),
            _LegendDot(
              color: AppColors.amber,
              label: isTr ? 'Toparlanıyor' : 'Recovering',
            ),
            _LegendDot(
              color: AppColors.emerald,
              label: isTr ? 'Hazır' : 'Ready',
            ),
          ],
        );
      case AnatomyDisplayMode.interactiveFilter:
        return Text(
          selectedMuscle != null
              ? '${isTr ? 'Seçili Kas' : 'Selected'}: ${selectedMuscle!.label(isTr)}'
              : (isTr
                  ? 'Filtrelemek için herhangi bir kas grubuna dokun'
                  : 'Tap any muscle group to filter exercises'),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selectedMuscle != null
                ? AppColors.crimson
                : AppColors.textSecondary,
          ),
        );
    }
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 6),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _SingleSideAnatomy extends StatelessWidget {
  const _SingleSideAnatomy({
    required this.isFront,
    required this.label,
    required this.mode,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.selectedMuscle,
    required this.recoveryMap,
    required this.onMuscleTap,
  });

  final bool isFront;
  final String label;
  final AnatomyDisplayMode mode;
  final List<MuscleGroup> primaryMuscles;
  final List<MuscleGroup> secondaryMuscles;
  final MuscleGroup? selectedMuscle;
  final Map<MuscleGroup, MuscleRecoveryInfo> recoveryMap;
  final ValueChanged<MuscleGroup>? onMuscleTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: onMuscleTap == null
                    ? null
                    : (details) {
                        final hit = _AnatomyGeometry.hitTest(
                          localPosition: details.localPosition,
                          canvasSize: Size(
                            constraints.maxWidth,
                            constraints.maxHeight,
                          ),
                          isFront: isFront,
                        );
                        if (hit != null) {
                          onMuscleTap!(hit);
                        }
                      },
                child: CustomPaint(
                  size: Size(constraints.maxWidth, constraints.maxHeight),
                  painter: _AnatomyPainter(
                    isFront: isFront,
                    mode: mode,
                    primaryMuscles: primaryMuscles,
                    secondaryMuscles: secondaryMuscles,
                    selectedMuscle: selectedMuscle,
                    recoveryMap: recoveryMap,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MuscleRegion {
  const _MuscleRegion(this.muscle, this.paths);
  final MuscleGroup muscle;
  final List<Path> paths;
}

/// Normalized vector anatomy geometry in a 200 x 420 coordinate box.
class _AnatomyGeometry {
  static const double baseW = 200.0;
  static const double baseH = 420.0;

  static Offset _toNormalized(Offset local, Size size) {
    final scale = (size.width / baseW < size.height / baseH)
        ? size.width / baseW
        : size.height / baseH;
    final dx = (size.width - baseW * scale) / 2.0;
    final dy = (size.height - baseH * scale) / 2.0;
    return Offset((local.dx - dx) / scale, (local.dy - dy) / scale);
  }

  static MuscleGroup? hitTest({
    required Offset localPosition,
    required Size canvasSize,
    required bool isFront,
  }) {
    final pt = _toNormalized(localPosition, canvasSize);
    final regions = isFront ? frontMuscleRegions() : backMuscleRegions();
    // Reverse iterate so smaller overlaid muscles win over larger base muscles
    for (final region in regions.reversed) {
      for (final p in region.paths) {
        if (p.contains(pt)) return region.muscle;
      }
    }
    return null;
  }

  static Path _mirrorX(Path src) {
    final m = Matrix4.identity()
      ..translateByDouble(baseW, 0, 0, 1)
      ..scaleByDouble(-1.0, 1.0, 1.0, 1.0);
    return src.transform(m.storage);
  }

  static List<Path> _pair(Path left) => [left, _mirrorX(left)];

  /// Clean athletic human body silhouette path (centered at x=100).
  static Path bodySilhouette() {
    final p = Path();
    // Head oval
    p.addOval(Rect.fromCenter(center: const Offset(100, 34), width: 34, height: 42));

    // Symmetric torso, arms & legs outline
    final body = Path()
      ..moveTo(89, 53)
      ..lineTo(86, 66)
      ..quadraticBezierTo(70, 72, 54, 79) // left trap to shoulder
      ..quadraticBezierTo(40, 85, 36, 102) // outer delt
      ..lineTo(29, 146) // outer upper arm
      ..lineTo(20, 198) // outer forearm
      ..quadraticBezierTo(16, 212, 23, 218) // hand
      ..quadraticBezierTo(30, 216, 33, 202) // inner hand
      ..lineTo(44, 154) // inner forearm
      ..lineTo(54, 118) // armpit
      ..lineTo(62, 160) // ribcage / lat taper
      ..quadraticBezierTo(66, 188, 63, 210) // hip flare
      ..quadraticBezierTo(56, 250, 62, 294) // outer thigh
      ..quadraticBezierTo(65, 306, 63, 318) // outer knee
      ..quadraticBezierTo(57, 348, 66, 386) // outer calf
      ..lineTo(62, 405) // foot
      ..quadraticBezierTo(72, 412, 82, 405) // sole
      ..lineTo(82, 384) // inner ankle
      ..quadraticBezierTo(87, 348, 84, 316) // inner calf
      ..lineTo(86, 296) // inner knee
      ..quadraticBezierTo(92, 254, 96, 224) // inner thigh to groin
      ..lineTo(100, 224);

    // Mirror right side cleanly by combining left half and right half
    final rightHalf = _mirrorX(body);
    final torsoAndLimbs = Path.combine(PathOperation.union, body, rightHalf);
    return Path.combine(PathOperation.union, p, torsoAndLimbs);
  }

  /// Subtle translucent skeletal lines (spine, ribs, clavicles, pelvis, limb bones).
  static void drawSkeleton(Canvas canvas, Paint bonePaint, Paint jointPaint, bool isFront) {
    // Spine column
    canvas.drawLine(const Offset(100, 56), const Offset(100, 196), bonePaint);
    for (double y = 64; y <= 190; y += 11) {
      canvas.drawLine(Offset(96.5, y), Offset(103.5, y), bonePaint);
    }

    // Clavicles / Scapula top bar
    canvas.drawLine(const Offset(100, 74), const Offset(58, 82), bonePaint);
    canvas.drawLine(const Offset(100, 74), const Offset(142, 82), bonePaint);

    // Ribcage arcs
    for (int i = 0; i < 4; i++) {
      final y = 88.0 + i * 13.0;
      final w = 26.0 + (i < 2 ? i * 4.0 : (3 - i) * 3.0);
      final leftRib = Path()
        ..moveTo(100, y)
        ..quadraticBezierTo(100 - w, y + 3, 100 - w * 0.85, y + 10);
      canvas.drawPath(leftRib, bonePaint);
      canvas.drawPath(_mirrorX(leftRib), bonePaint);
    }

    // Pelvis ring
    final pelvis = Path()
      ..moveTo(74, 196)
      ..quadraticBezierTo(100, 186, 126, 196)
      ..quadraticBezierTo(122, 214, 100, 218)
      ..quadraticBezierTo(78, 214, 74, 196);
    canvas.drawPath(pelvis, bonePaint);

    // Arm bones (Humerus + Radius/Ulna)
    for (final sign in [-1.0, 1.0]) {
      final cx = 100.0;
      final shoulder = Offset(cx + sign * 48, 88);
      final elbow = Offset(cx + sign * 62, 148);
      final wrist = Offset(cx + sign * 74, 198);
      canvas.drawLine(shoulder, elbow, bonePaint);
      canvas.drawLine(elbow, wrist, bonePaint);
      canvas.drawCircle(shoulder, 3.2, jointPaint);
      canvas.drawCircle(elbow, 2.8, jointPaint);

      // Leg bones (Femur + Patella + Tibia)
      final hip = Offset(cx + sign * 22, 206);
      final knee = Offset(cx + sign * 24, 304);
      final ankle = Offset(cx + sign * 26, 392);
      canvas.drawLine(hip, knee, bonePaint);
      canvas.drawLine(knee, ankle, bonePaint);
      canvas.drawCircle(hip, 3.4, jointPaint);
      canvas.drawCircle(knee, 3.6, jointPaint);
      canvas.drawCircle(ankle, 2.6, jointPaint);
    }
  }

  /// Front-view muscular overlays (sculpted symmetric left & right regions).
  static List<_MuscleRegion> frontMuscleRegions() {
    // Traps (upper neck-shoulder slopes)
    final trapsL = Path()
      ..moveTo(89, 58)
      ..lineTo(66, 76)
      ..lineTo(84, 79)
      ..lineTo(95, 68)
      ..close();

    // Chest (Pectoralis Major)
    final chestL = Path()
      ..moveTo(98, 82)
      ..quadraticBezierTo(74, 80, 62, 90)
      ..quadraticBezierTo(58, 107, 65, 118)
      ..quadraticBezierTo(82, 124, 98, 116)
      ..close();

    // Side Delts (outer shoulder cap)
    final sideDeltL = Path()
      ..moveTo(57, 79)
      ..quadraticBezierTo(41, 86, 39, 108)
      ..quadraticBezierTo(47, 112, 51, 100)
      ..quadraticBezierTo(53, 88, 57, 79)
      ..close();

    // Front Delts (anterior shoulder cap)
    final frontDeltL = Path()
      ..moveTo(62, 82)
      ..quadraticBezierTo(52, 86, 48, 108)
      ..quadraticBezierTo(57, 114, 62, 100)
      ..close();

    // Biceps (anterior upper arm)
    final bicepsL = Path()
      ..moveTo(49, 113)
      ..quadraticBezierTo(37, 126, 36, 146)
      ..quadraticBezierTo(44, 150, 50, 134)
      ..quadraticBezierTo(54, 122, 49, 113)
      ..close();

    // Forearms
    final forearmsL = Path()
      ..moveTo(35, 152)
      ..quadraticBezierTo(26, 174, 24, 197)
      ..lineTo(33, 198)
      ..quadraticBezierTo(42, 176, 43, 154)
      ..close();

    // Abs (Rectus Abdominis 6-pack columns)
    final absPaths = <Path>[];
    for (int row = 0; row < 3; row++) {
      final top = 124.0 + row * 21.0;
      final w = row == 2 ? 12.5 : 14.0;
      absPaths.add(
        Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(100 - w - 2.2, top, w, 17.5),
              const Radius.circular(4),
            ),
          ),
      );
      absPaths.add(
        Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(102.2, top, w, 17.5),
              const Radius.circular(4),
            ),
          ),
      );
    }
    // Lower abs V-block
    absPaths.add(
      Path()
        ..moveTo(86, 189)
        ..lineTo(114, 189)
        ..lineTo(106, 210)
        ..lineTo(94, 210)
        ..close(),
    );

    // Obliques (side waist strips)
    final obliquesL = Path()
      ..moveTo(64, 126)
      ..lineTo(80, 128)
      ..lineTo(82, 186)
      ..quadraticBezierTo(68, 182, 65, 160)
      ..close();

    // Quads (Vastus Lateralis + Rectus Femoris + VMO)
    final quadsL = Path()
      ..moveTo(66, 212)
      ..quadraticBezierTo(58, 250, 64, 294)
      ..quadraticBezierTo(75, 300, 84, 292)
      ..quadraticBezierTo(88, 252, 84, 218)
      ..close();

    // Adductors (inner thigh wedge)
    final adductorsL = Path()
      ..moveTo(85, 220)
      ..lineTo(96, 224)
      ..quadraticBezierTo(92, 256, 86, 276)
      ..quadraticBezierTo(82, 252, 85, 220)
      ..close();

    // Front-visible Calves
    final calvesL = Path()
      ..moveTo(64, 322)
      ..quadraticBezierTo(58, 346, 67, 378)
      ..lineTo(81, 378)
      ..quadraticBezierTo(86, 348, 82, 322)
      ..close();

    return [
      _MuscleRegion(MuscleGroup.traps, _pair(trapsL)),
      _MuscleRegion(MuscleGroup.chest, _pair(chestL)),
      _MuscleRegion(MuscleGroup.sideDelts, _pair(sideDeltL)),
      _MuscleRegion(MuscleGroup.frontDelts, _pair(frontDeltL)),
      _MuscleRegion(MuscleGroup.biceps, _pair(bicepsL)),
      _MuscleRegion(MuscleGroup.forearms, _pair(forearmsL)),
      _MuscleRegion(MuscleGroup.obliques, _pair(obliquesL)),
      _MuscleRegion(MuscleGroup.abs, absPaths),
      _MuscleRegion(MuscleGroup.quads, _pair(quadsL)),
      _MuscleRegion(MuscleGroup.adductors, _pair(adductorsL)),
      _MuscleRegion(MuscleGroup.calves, _pair(calvesL)),
    ];
  }

  /// Back-view muscular overlays.
  static List<_MuscleRegion> backMuscleRegions() {
    // Kite-shaped Trapezius
    final traps = Path()
      ..moveTo(91, 58)
      ..lineTo(109, 58)
      ..lineTo(132, 80)
      ..lineTo(116, 118)
      ..lineTo(100, 134)
      ..lineTo(84, 118)
      ..lineTo(68, 80)
      ..close();

    // Side Delts outer edge
    final sideDeltL = Path()
      ..moveTo(56, 80)
      ..quadraticBezierTo(40, 88, 39, 108)
      ..lineTo(47, 106)
      ..quadraticBezierTo(49, 90, 56, 80)
      ..close();

    // Rear Delts
    final rearDeltL = Path()
      ..moveTo(66, 82)
      ..quadraticBezierTo(52, 86, 48, 108)
      ..quadraticBezierTo(58, 112, 66, 98)
      ..close();

    // Mid Back (Rhomboids / Infraspinatus area)
    final midBackL = Path()
      ..moveTo(68, 98)
      ..lineTo(84, 104)
      ..lineTo(98, 134)
      ..lineTo(74, 136)
      ..close();

    // Lats (Wide V-taper wings)
    final latsL = Path()
      ..moveTo(60, 116)
      ..lineTo(75, 128)
      ..lineTo(90, 166)
      ..lineTo(70, 174)
      ..quadraticBezierTo(60, 148, 60, 116)
      ..close();

    // Lower Back (Erector Spinae columns)
    final lowerBackL = Path()
      ..moveTo(83, 152)
      ..lineTo(98, 152)
      ..lineTo(98, 194)
      ..lineTo(78, 192)
      ..close();

    // Triceps (posterior upper arm)
    final tricepsL = Path()
      ..moveTo(49, 112)
      ..quadraticBezierTo(36, 126, 36, 148)
      ..quadraticBezierTo(46, 150, 52, 132)
      ..close();

    // Forearms
    final forearmsL = Path()
      ..moveTo(35, 153)
      ..quadraticBezierTo(26, 175, 24, 198)
      ..lineTo(33, 198)
      ..quadraticBezierTo(42, 176, 43, 154)
      ..close();

    // Glutes (sculpted left/right lobes)
    final glutesL = Path()
      ..moveTo(67, 194)
      ..quadraticBezierTo(84, 190, 98, 200)
      ..lineTo(98, 232)
      ..quadraticBezierTo(78, 240, 65, 224)
      ..quadraticBezierTo(62, 208, 67, 194)
      ..close();

    // Hamstrings
    final hamstringsL = Path()
      ..moveTo(65, 236)
      ..quadraticBezierTo(80, 242, 94, 236)
      ..lineTo(86, 294)
      ..quadraticBezierTo(74, 298, 65, 292)
      ..close();

    // Calves (Gastrocnemius twin-head diamond)
    final calvesL = Path()
      ..moveTo(65, 318)
      ..quadraticBezierTo(56, 340, 66, 368)
      ..lineTo(74, 384)
      ..lineTo(82, 368)
      ..quadraticBezierTo(88, 340, 83, 318)
      ..close();

    return [
      _MuscleRegion(MuscleGroup.traps, [traps]),
      _MuscleRegion(MuscleGroup.sideDelts, _pair(sideDeltL)),
      _MuscleRegion(MuscleGroup.rearDelts, _pair(rearDeltL)),
      _MuscleRegion(MuscleGroup.midBack, _pair(midBackL)),
      _MuscleRegion(MuscleGroup.lats, _pair(latsL)),
      _MuscleRegion(MuscleGroup.lowerBack, _pair(lowerBackL)),
      _MuscleRegion(MuscleGroup.triceps, _pair(tricepsL)),
      _MuscleRegion(MuscleGroup.forearms, _pair(forearmsL)),
      _MuscleRegion(MuscleGroup.glutes, _pair(glutesL)),
      _MuscleRegion(MuscleGroup.hamstrings, _pair(hamstringsL)),
      _MuscleRegion(MuscleGroup.calves, _pair(calvesL)),
    ];
  }
}

class _AnatomyPainter extends CustomPainter {
  const _AnatomyPainter({
    required this.isFront,
    required this.mode,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.selectedMuscle,
    required this.recoveryMap,
  });

  final bool isFront;
  final AnatomyDisplayMode mode;
  final List<MuscleGroup> primaryMuscles;
  final List<MuscleGroup> secondaryMuscles;
  final MuscleGroup? selectedMuscle;
  final Map<MuscleGroup, MuscleRecoveryInfo> recoveryMap;

  Color? _colorForMuscle(MuscleGroup muscle) {
    switch (mode) {
      case AnatomyDisplayMode.exerciseHighlight:
        if (primaryMuscles.contains(muscle)) return AppColors.crimson;
        if (secondaryMuscles.contains(muscle)) return AppColors.amber;
        return null;
      case AnatomyDisplayMode.interactiveFilter:
        if (selectedMuscle == muscle) return AppColors.crimson;
        return null;
      case AnatomyDisplayMode.recoveryHeatmap:
        final info = recoveryMap[muscle];
        if (info == null) return AppColors.emerald;
        switch (info.state) {
          case MuscleRecoveryState.fatigued:
            return AppColors.crimson;
          case MuscleRecoveryState.recovering:
            return AppColors.amber;
          case MuscleRecoveryState.ready:
            return AppColors.emerald;
        }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = (size.width / _AnatomyGeometry.baseW <
            size.height / _AnatomyGeometry.baseH)
        ? size.width / _AnatomyGeometry.baseW
        : size.height / _AnatomyGeometry.baseH;
    final dx = (size.width - _AnatomyGeometry.baseW * scale) / 2.0;
    final dy = (size.height - _AnatomyGeometry.baseH * scale) / 2.0;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale, scale);

    // 1. Dark athletic body silhouette
    final silhouette = _AnatomyGeometry.bodySilhouette();
    canvas.drawPath(
      silhouette,
      Paint()
        ..color = AppColors.bodyFill
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      silhouette,
      Paint()
        ..color = AppColors.bodyOutline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round,
    );

    // 2. Subtle translucent skeletal layer
    final bonePaint = Paint()
      ..color = AppColors.skeletonBone
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;
    final jointPaint = Paint()
      ..color = const Color(0x45DCE6F8)
      ..style = PaintingStyle.fill;
    _AnatomyGeometry.drawSkeleton(canvas, bonePaint, jointPaint, isFront);

    // 3. Muscular overlays (inactive subtle fibers + glowing active highlights)
    final regions = isFront
        ? _AnatomyGeometry.frontMuscleRegions()
        : _AnatomyGeometry.backMuscleRegions();

    for (final region in regions) {
      final activeColor = _colorForMuscle(region.muscle);
      final isHeatmapReady = mode == AnatomyDisplayMode.recoveryHeatmap &&
          activeColor == AppColors.emerald;
      final isSelectedInHeatmap =
          mode == AnatomyDisplayMode.recoveryHeatmap &&
              selectedMuscle == region.muscle;

      for (final path in region.paths) {
        if (activeColor != null) {
          // Soft outer neon glow for highlighted or fatigued/recovering muscles
          if (!isHeatmapReady || isSelectedInHeatmap) {
            canvas.drawPath(
              path,
              Paint()
                ..color = activeColor.withValues(alpha: 0.42)
                ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.5),
            );
          }

          canvas.drawPath(
            path,
            Paint()
              ..color = activeColor.withValues(
                alpha: isHeatmapReady ? 0.34 : 0.84,
              )
              ..style = PaintingStyle.fill,
          );
          canvas.drawPath(
            path,
            Paint()
              ..color = isSelectedInHeatmap
                  ? Colors.white
                  : activeColor.withValues(alpha: isHeatmapReady ? 0.65 : 0.98)
              ..style = PaintingStyle.stroke
              ..strokeWidth = isSelectedInHeatmap ? 1.8 : 1.1,
          );
        } else {
          // Resting muscle fiber outline (clean tappable affordance)
          canvas.drawPath(
            path,
            Paint()
              ..color = const Color(0xFF272D3F)
              ..style = PaintingStyle.fill,
          );
          canvas.drawPath(
            path,
            Paint()
              ..color = const Color(0xFF3E4760)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.85,
          );
        }
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AnatomyPainter oldDelegate) {
    return oldDelegate.isFront != isFront ||
        oldDelegate.mode != mode ||
        oldDelegate.selectedMuscle != selectedMuscle ||
        oldDelegate.primaryMuscles != primaryMuscles ||
        oldDelegate.secondaryMuscles != secondaryMuscles ||
        oldDelegate.recoveryMap != recoveryMap;
  }
}
