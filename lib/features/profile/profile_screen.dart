import 'package:flutter/material.dart';
import '../../data/car_catalog.dart';
import '../../services/local_storage_service.dart';
import '../../app/localization.dart';
import '../../app/theme.dart';
import '../../shared/widgets/dot_grid_background.dart';
import '../../shared/widgets/motion.dart';

class ProfileScreen extends StatefulWidget {
  final LocalStorageService storageService;
  final ValueChanged<int>? onNavigateToTab;

  const ProfileScreen({
    super.key,
    required this.storageService,
    this.onNavigateToTab,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;

  final RegExp _emailRegex =
      RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.storageService.profileName);
    _emailController =
        TextEditingController(text: widget.storageService.profileEmail);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() ?? false) {
      widget.storageService.updateProfile(
        name: _nameController.text,
        email: _emailController.text,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.loc.text('profile_saved_success')),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  String _getMonogram(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts[0].isEmpty) return 'CL';
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.storageService,
      builder: (context, _) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        final colorScheme = theme.colorScheme;
        final savedCount = widget.storageService.favoriteIds.length;
        final name = widget.storageService.profileName;
        final monogram = _getMonogram(name);
        final borderColor = isDark ? const Color(0x30C4A46A) : AppTheme.line;

        return Scaffold(
          appBar: AppBar(
            title: Text(context.loc.text('profile_title')),
            centerTitle: true,
          ),
          body: DotGridBackground(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Figma Profile Card (Collector's Journal)
                    Reveal(index: 0, child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 36),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF282120)
                            : AppTheme.paper.withAlpha(220),
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(color: borderColor, width: 1),
                      ),
                      child: Column(
                        children: [
                          // Monogram Circle
                          Container(
                            width: 82,
                            height: 82,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppTheme.gold,
                                width: 1.2,
                              ),
                              color: isDark
                                  ? AppTheme.gold.withAlpha(20)
                                  : AppTheme.gold.withAlpha(15),
                            ),
                            child: Center(
                              child: Text(
                                monogram,
                                style: const TextStyle(
                                  fontFamily: AppTheme.serifFont,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 2.0,
                                  color: AppTheme.gold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Eyebrow
                          Text(
                            context.loc.text('collector_journal').toUpperCase(),
                            style: AppTheme.eyebrow(
                              color: isDark ? AppTheme.gold : AppTheme.burgundy,
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Name (Serif 34px)
                          Text(
                            name,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTheme.serifFont,
                              fontSize: 32,
                              fontWeight: FontWeight.w500,
                              color:
                                  isDark ? AppTheme.cream : AppTheme.obsidian,
                            ),
                          ),
                          const SizedBox(height: 6),

                          // Subtitle
                          Text(
                            context.loc.text('journal_subtitle'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.taupe,
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Stats Row
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(color: borderColor, width: 1),
                                bottom:
                                    BorderSide(color: borderColor, width: 1),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildStatColumn(
                                  savedCount,
                                  context.loc.text('stats_saved'),
                                  isDark,
                                ),
                                Container(
                                    width: 1, height: 30, color: borderColor),
                                _buildStatColumn(
                                  3,
                                  context.loc.text('stats_compared'),
                                  isDark,
                                ),
                                Container(
                                    width: 1, height: 30, color: borderColor),
                                _buildStatColumn(
                                  CarCatalog.totalCars,
                                  context.loc.text('stats_viewed'),
                                  isDark,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Continue Exploring CTA
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDark
                                  ? AppTheme.gold
                                  : AppTheme.burgundy,
                              foregroundColor:
                                  isDark ? AppTheme.obsidian : Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            onPressed: () {
                              if (widget.onNavigateToTab != null) {
                                widget.onNavigateToTab!(1);
                              }
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  context.loc
                                      .text('continue_exploring')
                                      .toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.4,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.arrow_forward, size: 15),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )),

                    const SizedBox(height: 24),

                    // Collector Data Edit Form Card
                    Reveal(index: 1, child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF282120) : AppTheme.paper,
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(color: borderColor, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.loc.text('collector_account_info'),
                            style: TextStyle(
                              fontFamily: AppTheme.serifFont,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color:
                                  isDark ? AppTheme.cream : AppTheme.obsidian,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Name Field
                          Text(
                            context.loc.text('profile_name').toUpperCase(),
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                              color: AppTheme.taupe,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _nameController,
                            decoration: InputDecoration(
                              hintText: context.loc.text('profile_name_hint'),
                              prefixIcon:
                                  const Icon(Icons.person_outline, size: 18),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return context.loc
                                    .text('profile_name_empty_error');
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Email Field
                          Text(
                            context.loc.text('profile_email').toUpperCase(),
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                              color: AppTheme.taupe,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              hintText: context.loc.text('profile_email_hint'),
                              prefixIcon:
                                  const Icon(Icons.mail_outline, size: 18),
                            ),
                            validator: (val) {
                              if (val != null && val.trim().isNotEmpty) {
                                if (!_emailRegex.hasMatch(val.trim())) {
                                  return context.loc
                                      .text('profile_email_invalid_error');
                                }
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // Save Button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _saveProfile,
                              icon: const Icon(Icons.check, size: 16),
                              label: Text(
                                context.loc
                                    .text('profile_save_btn')
                                    .toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),

                    const SizedBox(height: 20),

                    // App Preferences Card (Theme & Language)
                    Reveal(index: 2, child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF282120) : AppTheme.paper,
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(color: borderColor, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.loc.text('preferences_section'),
                            style: TextStyle(
                              fontFamily: AppTheme.serifFont,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color:
                                  isDark ? AppTheme.cream : AppTheme.obsidian,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Language Selection
                          Row(
                            children: [
                              const Icon(Icons.language_rounded,
                                  size: 18, color: AppTheme.gold),
                              const SizedBox(width: 8),
                              Text(
                                context.loc.text('language_setting'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SegmentedButton<String>(
                            segments: [
                              ButtonSegment<String>(
                                value: 'id',
                                label: Text(context.loc.text('lang_indonesian')),
                                icon: const Icon(Icons.flag_rounded, size: 16),
                              ),
                              ButtonSegment<String>(
                                value: 'en',
                                label: Text(context.loc.text('lang_english')),
                                icon: const Icon(Icons.flag_outlined, size: 16),
                              ),
                            ],
                            selected: {widget.storageService.locale.languageCode},
                            onSelectionChanged: (set) {
                              widget.storageService.setLocale(Locale(set.first));
                            },
                          ),

                          const SizedBox(height: 20),

                          // Theme Selection
                          Row(
                            children: [
                              const Icon(Icons.palette_outlined,
                                  size: 18, color: AppTheme.gold),
                              const SizedBox(width: 8),
                              Text(
                                context.loc.text('theme_mode'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SegmentedButton<ThemeMode>(
                            segments: [
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.light,
                                label: Text(context.loc.text('theme_light')),
                                icon: const Icon(Icons.light_mode_rounded,
                                    size: 16),
                              ),
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.dark,
                                label: Text(context.loc.text('theme_dark')),
                                icon: const Icon(Icons.dark_mode_rounded,
                                    size: 16),
                              ),
                            ],
                            selected: {widget.storageService.themeMode},
                            onSelectionChanged: (set) {
                              widget.storageService.setThemeMode(set.first);
                            },
                          ),
                        ],
                      ),
                    )),

                    const SizedBox(height: 20),

                    // Offline Privacy Note
                    Reveal(index: 3, child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.black.withAlpha(50)
                            : AppTheme.ivory.withAlpha(90),
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(color: borderColor, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.shield_outlined,
                                  size: 16, color: colorScheme.primary),
                              const SizedBox(width: 8),
                              Text(
                                context.loc.text('privacy_note_title'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            context.loc.text('privacy_note_desc'),
                            style: const TextStyle(
                              fontSize: 11,
                              height: 1.4,
                              color: AppTheme.taupe,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            context.loc.text('app_version'),
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.taupe,
                            ),
                          ),
                        ],
                      ),
                    )),

                    const SizedBox(height: 28),

                    // Footer notice
                    Reveal(index: 4, child: Text(
                      context.loc.text('curated_in_jakarta').toUpperCase(),
                      style: const TextStyle(
                        fontSize: 8.5,
                        letterSpacing: 2.0,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.taupe,
                      ),
                    )),

                    const SizedBox(height: 36),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatColumn(int count, String label, bool isDark) {
    final style = TextStyle(
      fontFamily: AppTheme.serifFont,
      fontSize: 26,
      fontWeight: FontWeight.w600,
      color: isDark ? AppTheme.gold : AppTheme.obsidian,
    );
    return Column(
      children: [
        // Count-up saat muncul; berikutnya angka bergulir saat berubah.
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeOutQuart,
          builder: (context, t, _) => t < 1 && Motion.enabled(context)
              ? Text('${(count * t).round()}'.padLeft(2, '0'), style: style)
              : RollingNumber(value: count, style: style, pad: 2),
        ),
        const SizedBox(height: 4),
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 8.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.4,
            color: AppTheme.taupe,
          ),
        ),
      ],
    );
  }
}
