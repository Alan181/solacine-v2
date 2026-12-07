import 'package:flutter/material.dart';
import 'package:solacine_mobile/app/i18n.dart';
import '../../../../shared/widgets/app_cached_image.dart'; // Sesuaikan path import AppCachedImage Anda jika perlu
import '../../data/watch_api.dart'; // Untuk mengakses WatchSeriesDto & ActorDto

class WatchTitleInfoSection extends StatelessWidget {
  const WatchTitleInfoSection({
    super.key,
    required this.bottomPad,
    required this.genresLine,
    required this.seriesTitle,
    required this.contentRating,
    required this.synopsis,
    required this.reelsPreview,
    required this.ageRatingAsset,
    required this.onOpenSeriesInfo,
    required this.onWatchNow,
    required this.controlsVisible,
    required this.series, // <-- Parameter series ditambahkan
  });

  final double bottomPad;
  final String genresLine;
  final String seriesTitle;
  final String contentRating;
  final String synopsis;
  final bool reelsPreview;
  final String Function(String rating) ageRatingAsset;
  final VoidCallback onOpenSeriesInfo;
  final VoidCallback onWatchNow;
  final bool controlsVisible;
  final WatchSeriesDto series; // <-- Objek series untuk mengambil data casts/maleLead/femaleLead

  // Helper ikon jenis kelamin dari assets (ukuran 11x11 seukuran teks)
  Widget _buildGenderIcon(ActorDto actor) {
    final g = (actor.gender ?? '').trim().toLowerCase();
    final r = actor.roleType.trim().toLowerCase();

    String? assetPath;
    if (g == 'female' ||
        g == 'f' ||
        g == 'p' ||
        g == 'perempuan' ||
        g == 'wanita' ||
        g == '2' ||
        r.contains('female') ||
        r.contains('wanita') ||
        r.contains('perempuan')) {
      assetPath = 'assets/images/ic_female.png'; // <-- Sesuaikan path asset wanita
    } else if (g == 'male' ||
        g == 'm' ||
        g == 'l' ||
        g == 'laki-laki' ||
        g == 'lakilaki' ||
        g == 'pria' ||
        g == '1' ||
        r.contains('male') ||
        r.contains('pria') ||
        r.contains('laki')) {
      assetPath = 'assets/images/ic_male.png'; // <-- Sesuaikan path asset pria
    }

    if (assetPath == null) return const SizedBox.shrink();

    return Image.asset(
      assetPath,
      width: 11,
      height: 11,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
    );
  }

  // Widget helper untuk merender pill: Foto -> Nama -> Icon Jenis Kelamin
  Widget _buildActorPill(ActorDto actor) {
    final genderWidget = _buildGenderIcon(actor);
    final hasGender = genderWidget is! SizedBox;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. Foto
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              width: 13,
              height: 13,
              child: AppCachedImage(
                imageUrl: actor.photoUrl,
                fit: BoxFit.cover,
                errorWidget: (_) => Container(color: Colors.white.withValues(alpha: 0.2)),
              ),
            ),
          ),
          const SizedBox(width: 5),

          // 2. Nama
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: hasGender ? 78 : 90),
            child: Text(
              actor.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // 3. Icon Jenis Kelamin (11x11 dari assets)
          if (hasGender) ...[
            const SizedBox(width: 3),
            genderWidget,
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppI18n.of(context);
    final male = series.maleLead;
    final female = series.femaleLead;
    final hasActors = (male != null && male.name.isNotEmpty) || (female != null && female.name.isNotEmpty);

    if (reelsPreview) {
      // Reels Mode: Title in white with arrow only, 2-line grey synopsis, wide grey "Watch Now" button.
      // Controls in Reels NEVER disappear!
      return Positioned(
        right: 14,
        bottom: bottomPad + 18,
        child: SizedBox(
          width: 250,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title in White + Arrow only
              GestureDetector(
                onTap: onOpenSeriesInfo,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        seriesTitle,
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 13,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),

              // Pill Aktor/Aktris di bawah judul (Mode Reels - rata kanan)
              if (hasActors) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  alignment: WrapAlignment.end,
                  children: [
                    if (female != null && female.name.isNotEmpty) _buildActorPill(female),
                    if (male != null && male.name.isNotEmpty) _buildActorPill(male),
                  ],
                ),
              ],

              // Synopsis: 2 lines max, in grey
              if (synopsis.trim().isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  synopsis.trim(),
                  textAlign: TextAlign.end,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFB0B0B0),
                    fontWeight: FontWeight.w400,
                    fontSize: 12,
                    height: 1.25,
                  ),
                ),
              ],

              // Wide Grey "Watch Now" Button with Play Icon
              const SizedBox(height: 10),
              GestureDetector(
                onTap: onWatchNow,
                child: Container(
                  width: 250,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2E).withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        t.t('watch_now'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Full Series Watch Mode
    return PositionedDirectional(
      start: 14,
      end: 72,
      bottom: bottomPad + 80,
      child: IgnorePointer(
        ignoring: !controlsVisible,
        child: AnimatedOpacity(
          opacity: controlsVisible ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (genresLine.isNotEmpty)
                Wrap(
                  spacing: 5,
                  runSpacing: 4,
                  alignment: WrapAlignment.start,
                  children: genresLine
                      .split(RegExp(r'[•,]'))
                      .map((g) => g.trim())
                      .where((g) => g.isNotEmpty)
                      .take(3)
                      .map(
                        (g) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
                          ),
                          child: Text(
                            '#$g',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.92),
                              fontWeight: FontWeight.w600,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              const SizedBox(height: 7),
              GestureDetector(
                onTap: onOpenSeriesInfo,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Flexible(
                      child: Text(
                        seriesTitle,
                        textAlign: TextAlign.start,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16.5,
                          letterSpacing: -0.2,
                          shadows: [
                            Shadow(color: Colors.black.withValues(alpha: 0.55), blurRadius: 6, offset: const Offset(0, 1)),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Colors.white),
                    if (contentRating.isNotEmpty) ...[
                      const SizedBox(width: 4),
                      Image.asset(
                        ageRatingAsset(contentRating),
                        height: 18,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),

              if (synopsis.trim().isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  synopsis.trim(),
                  textAlign: TextAlign.start,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFFB0B0B0),
                    fontWeight: FontWeight.w400,
                    fontSize: 11.5,
                    height: 1.25,
                    shadows: [
                      Shadow(color: Colors.black.withValues(alpha: 0.50), blurRadius: 4, offset: const Offset(0, 1)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
