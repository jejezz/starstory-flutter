// 하늘을 볼 곳을 나라 → 도시 순서로 고르는 드롭다운 두 개. 메인 화면에 둔다.
// 나라를 바꾸면 그 나라의 첫 도시로 바뀐다. 위치 권한은 쓰지 않는다.

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../settings/app_settings.dart';
import 'place.dart';

class PlacePicker extends StatelessWidget {
  const PlacePicker({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = AppSettingsScope.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final place = settings.place;
    final cities = Place.inCountry(place.country);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    key: const ValueKey('country-dropdown'),
                    initialValue: place.country,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.homeCountry, isDense: true),
                    items: [for (final c in Country.all) DropdownMenuItem(value: c.code, child: Text(c.name(lang)))],
                    onChanged: (code) {
                      if (code == null || code == place.country) return;
                      settings.setPlace(Place.inCountry(code).first);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    // 나라가 바뀌면 새 도시 목록으로 다시 만든다.
                    key: ValueKey('city-dropdown-${place.country}'),
                    initialValue: place.id,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.homeCity, isDense: true),
                    items: [for (final p in cities) DropdownMenuItem(value: p.id, child: Text(p.name(lang)))],
                    onChanged: (id) {
                      if (id != null) settings.setPlace(Place.byId(id));
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(l10n.homePlaceNote, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
