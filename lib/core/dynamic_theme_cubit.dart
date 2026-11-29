import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palette_generator/palette_generator.dart';

import 'app_theme.dart';

class DynamicThemeState extends Equatable {
  final Color seedColor;
  final Color? secondaryColor;
  final ThemeMode themeMode;
  final bool isArtworkDominant;
  final String accentColorKey;

  const DynamicThemeState({
    required this.seedColor,
    this.secondaryColor,
    this.themeMode = ThemeMode.dark,
    this.isArtworkDominant = false,
    this.accentColorKey = AppAccents.dynamicKey,
  });

  bool get isDynamic => accentColorKey == AppAccents.dynamicKey;

  DynamicThemeState copyWith({
    Color? seedColor,
    Color? secondaryColor,
    ThemeMode? themeMode,
    bool? isArtworkDominant,
    String? accentColorKey,
  }) {
    return DynamicThemeState(
      seedColor: seedColor ?? this.seedColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      themeMode: themeMode ?? this.themeMode,
      isArtworkDominant: isArtworkDominant ?? this.isArtworkDominant,
      accentColorKey: accentColorKey ?? this.accentColorKey,
    );
  }

  @override
  List<Object?> get props => [seedColor, secondaryColor, themeMode, isArtworkDominant, accentColorKey];
}

class DynamicThemeCubit extends Cubit<DynamicThemeState> {
  Color? _wallpaperSeed;
  Uint8List? _lastArtworkBytes;

  DynamicThemeCubit({Color? initialSeed})
      : super(DynamicThemeState(seedColor: initialSeed ?? AppTheme.defaultSeed));

  /// Selects an accent preset or returns to dynamic extraction.
  void setAccentKey(String key) {
    final option = AppAccents.fromKey(key);
    if (option.isDynamic) {
      emit(state.copyWith(
        accentColorKey: AppAccents.dynamicKey,
        isArtworkDominant: false,
      ));
      // Re-evaluate from active artwork if available, otherwise wallpaper
      if (_lastArtworkBytes != null) {
        updateFromArtworkBytes(_lastArtworkBytes);
      } else {
        resetToDefaultOrWallpaper();
      }
    } else {
      emit(state.copyWith(
        seedColor: option.color!,
        accentColorKey: key,
        isArtworkDominant: false,
      ));
    }
  }

  /// Caches the system wallpaper seed without triggering a state emission.
  /// Safe to call during widget build cycles (e.g. inside DynamicColorBuilder).
  void cacheWallpaperSeed(Color? color) {
    _wallpaperSeed = color;
  }

  /// Registers the system wallpaper seed (from dynamic_color) if detected.
  void setWallpaperSeed(Color? color) {
    _wallpaperSeed = color;
    if (state.isDynamic && !state.isArtworkDominant && color != null) {
      emit(state.copyWith(seedColor: color));
    }
  }

  /// Sets the active theme mode (light, dark, system).
  void setThemeMode(ThemeMode mode) {
    emit(state.copyWith(themeMode: mode));
  }

  /// Extracts dominant color from album artwork bytes when in dynamic mode.
  Future<void> updateFromArtworkBytes(Uint8List? bytes) async {
    _lastArtworkBytes = bytes;

    // If user selected a custom accent (e.g. Blue, Emerald), respect their choice!
    if (!state.isDynamic) {
      return;
    }

    if (bytes == null || bytes.isEmpty) {
      resetToDefaultOrWallpaper();
      return;
    }

    try {
      final imageProvider = MemoryImage(bytes);
      final palette = await PaletteGenerator.fromImageProvider(
        imageProvider,
        maximumColorCount: 16,
      );

      final dominantColor = palette.vibrantColor?.color ??
          palette.dominantColor?.color ??
          palette.mutedColor?.color;

      final secondary = palette.darkVibrantColor?.color ??
          palette.mutedColor?.color ??
          palette.lightVibrantColor?.color;

      if (dominantColor != null) {
        emit(state.copyWith(
          seedColor: dominantColor,
          secondaryColor: secondary ?? dominantColor,
          isArtworkDominant: true,
        ));
      } else {
        resetToDefaultOrWallpaper();
      }
    } catch (_) {
      resetToDefaultOrWallpaper();
    }
  }

  /// Resets the theme to the wallpaper seed or default theme seed.
  void resetToDefaultOrWallpaper() {
    if (!state.isDynamic) {
      final option = AppAccents.fromKey(state.accentColorKey);
      if (option.color != null) {
        emit(state.copyWith(seedColor: option.color, isArtworkDominant: false));
        return;
      }
    }

    emit(state.copyWith(
      seedColor: _wallpaperSeed ?? AppTheme.defaultSeed,
      isArtworkDominant: false,
    ));
  }
}
