import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../application/location_providers.dart';
import '../domain/user_location.dart';
import 'location_picker_sheet.dart';

/// Pigułka „📍 Bytom ⌄” — otwiera wybór lokalizacji.
class LocationBar extends ConsumerWidget {
  const LocationBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = ref.watch(locationControllerProvider);
    final value = loc.value;
    final label = switch (loc) {
      AsyncLoading() when value == null => 'Ustalam lokalizację…',
      _ => value?.label ?? 'Wybierz lokalizację',
    };

    return Semantics(
      button: true,
      hint: 'Zmień lokalizację',
      child: DecoratedBox(
        decoration: AppDecor.glass(),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(999),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => showLocationPicker(context),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      value?.source == LocationSource.gps
                          ? Icons.near_me_outlined
                          : Icons.place_outlined,
                      size: 19,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      size: 20,
                      color: AppColors.text2,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
