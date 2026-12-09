import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('en'));
  }

  static const _localizedValues = <String, Map<String, String>>{
    'en': {
      'app_title': 'CampusConnect',
      'tagline': 'Student Event & Notes Hub',
      'events': 'Events',
      'upcoming': 'Upcoming Events',
      'my_events': 'My Events (RSVP)',
      'notes': 'Personal Notes',
      'no_events_found': 'No events match your selection.',
      'no_rsvp_yet': 'You have not RSVP\'d to any event yet.',
      'no_notes_found': 'No notes saved yet. Tap + to write one!',
      'create_event': 'Create Event',
      'new_note': 'New Note',
      'drawer_menu': 'Campus Hub Menu',
      'language': 'Language',
      'dark_mode': 'Dark Mode',
      'storage_info': 'Local Storage Status',
      'about': 'About CampusConnect',
      'event_details': 'Event Details',
      'location': 'Location',
      'date_time': 'Date & Time',
      'category': 'Category',
      'description': 'Description',
      'rsvp_now': 'RSVP Now',
      'attending': 'ATTENDING',
      'cancel_rsvp': 'Cancel RSVP',
      'all': 'All',
      'preferences_synced': 'RSVP saved in SharedPreferences',
      'notes_synced': 'Notes persisted in local JSON file',
    },
    'es': {
      'app_title': 'CampusConnect',
      'tagline': 'Centro de Eventos y Notas para Estudiantes',
      'events': 'Eventos',
      'upcoming': 'Próximos Eventos',
      'my_events': 'Mis Eventos (RSVP)',
      'notes': 'Notas Personales',
      'no_events_found': 'No hay eventos que coincidan con su selección.',
      'no_rsvp_yet': 'Aún no has confirmado asistencia a ningún evento.',
      'no_notes_found': 'No hay notas guardadas. ¡Toca + para escribir una!',
      'create_event': 'Crear Evento',
      'new_note': 'Nueva Nota',
      'drawer_menu': 'Menú Campus Hub',
      'language': 'Idioma',
      'dark_mode': 'Modo Oscuro',
      'storage_info': 'Estado del Almacenamiento Local',
      'about': 'Acerca de CampusConnect',
      'event_details': 'Detalles del Evento',
      'location': 'Ubicación',
      'date_time': 'Fecha y Hora',
      'category': 'Categoría',
      'description': 'Descripción',
      'rsvp_now': 'Confirmar Asistencia',
      'attending': 'ASISTIENDO',
      'cancel_rsvp': 'Cancelar Asistencia',
      'all': 'Todos',
      'preferences_synced': 'RSVP guardado en SharedPreferences',
      'notes_synced': 'Notas guardadas en archivo JSON local',
    },
    'hi': {
      'app_title': 'कैंपस कनेक्ट',
      'tagline': 'छात्र कार्यक्रम और नोट्स केंद्र',
      'events': 'कार्यक्रम',
      'upcoming': 'आगामी कार्यक्रम',
      'my_events': 'मेरे कार्यक्रम (RSVP)',
      'notes': 'व्यक्तिगत नोट्स',
      'no_events_found': 'कोई कार्यक्रम नहीं मिला।',
      'no_rsvp_yet': 'आपने अभी तक किसी कार्यक्रम में RSVP नहीं किया है।',
      'no_notes_found': 'कोई नोट्स सहेजे नहीं गए हैं। लिखने के लिए + दबाएं!',
      'create_event': 'नया कार्यक्रम बनाएं',
      'new_note': 'नया नोट',
      'drawer_menu': 'कैंपस मेन्यू',
      'language': 'भाषा',
      'dark_mode': 'डार्क मोड',
      'storage_info': 'लोकल स्टोरेज स्थिति',
      'about': 'कैंपस कनेक्ट के बारे में',
      'event_details': 'कार्यक्रम विवरण',
      'location': 'स्थान',
      'date_time': 'तारीख और समय',
      'category': 'श्रेणी',
      'description': 'विवरण',
      'rsvp_now': 'आरएसवीपी करें',
      'attending': 'भाग ले रहे हैं',
      'cancel_rsvp': 'आरएसवीपी रद्द करें',
      'all': 'सभी',
      'preferences_synced': 'RSVP SharedPreferences में सुरक्षित है',
      'notes_synced': 'नोट्स स्थानीय JSON फ़ाइल में सुरक्षित हैं',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']?[key] ??
        key;
  }
}

class AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'es', 'hi'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) {
    return Future.value(AppLocalizations(locale));
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}

