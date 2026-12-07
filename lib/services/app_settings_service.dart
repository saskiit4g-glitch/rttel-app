import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/cities_data.dart';
import '../models/surah_info.dart';

class AppSettingsService {
  static final ValueNotifier<bool> darkModeNotifier = ValueNotifier<bool>(false);
  static final ValueNotifier<double> fontSizeNotifier = ValueNotifier<double>(22.0);
  static final ValueNotifier<CityInfo> cityNotifier = ValueNotifier<CityInfo>(kSaudiCities.first);
  static final ValueNotifier<Map<String, dynamic>?> lastReadNotifier =
      ValueNotifier<Map<String, dynamic>?>(null);

  static Future<void> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    darkModeNotifier.value = prefs.getBool('dark_mode') ?? false;
    fontSizeNotifier.value = prefs.getDouble('quran_font_size') ?? 22.0;

    final cityName = prefs.getString('city_name');
    final cityLat = prefs.getDouble('city_lat');
    final cityLng = prefs.getDouble('city_lng');
    final cityTz = prefs.getString('city_tz') ?? 'Asia/Riyadh';
    final cityId = prefs.getString('city_id') ?? 'makkah';

    if (cityName != null && cityLat != null && cityLng != null) {
      cityNotifier.value = CityInfo(
        id: cityId,
        name: cityName,
        lat: cityLat,
        lng: cityLng,
        timezone: cityTz,
      );
    }

    final lastSurah = prefs.getInt('last_surah_number');
    final lastAyah = prefs.getInt('last_ayah_number');
    if (lastSurah != null) {
      lastReadNotifier.value = {
        'surah': lastSurah,
        'ayah': lastAyah ?? 1,
      };
    }
  }

  static Future<void> setDarkMode(bool value) async {
    darkModeNotifier.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
  }

  static Future<void> setFontSize(double size) async {
    fontSizeNotifier.value = size;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('quran_font_size', size);
  }

  static Future<void> saveCity(CityInfo city) async {
    cityNotifier.value = city;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('city_id', city.id);
    await prefs.setString('city_name', city.name);
    await prefs.setDouble('city_lat', city.lat);
    await prefs.setDouble('city_lng', city.lng);
    await prefs.setString('city_tz', city.timezone);
    await prefs.setBool('city_selected_once', true);
  }

  static Future<void> saveLastRead(int surahNumber, int ayahNumber) async {
    lastReadNotifier.value = {'surah': surahNumber, 'ayah': ayahNumber};
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_surah_number', surahNumber);
    await prefs.setInt('last_ayah_number', ayahNumber);
  }
}
