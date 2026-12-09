// Clean and simple translation dictionary for English (en), Gujarati (gu), and Hindi (hi)
class AppTranslations {
  static const Map<String, Map<String, String>> _values = {
    'en': {
      'app_title': 'Student Utility Portal',
      'language_select': 'Select Language',
      'student_info': 'Student Information',
      'name_label': 'Name: Manav Chotai',
      'roll_label': 'Roll Number: 081',
      'branch_label': 'Branch: Information & Communication Technology',
      'semester_label': 'Semester: 5th',
      'cpi_label': 'Current CPI: 9.25',
      'fees_label': 'Tuition Fees: Rs. 65,000',
      'admission_date_label': 'Admission Date: 2024-08-15',
      'today_date_label': 'Today\'s Date: 2026-11-20',
      'notice_title': 'Campus Notice',
      'notice_desc': 'Final term examination schedule will be published next week.',
      'btn_view_details': 'View Student Details',
      'status_active': 'Status: Active Student',
      'msg_lang_changed': 'Language changed to English successfully!',
    },
    'gu': {
      'app_title': 'વિદ્યાર્થી માહિતી પોર્ટલ',
      'language_select': 'ભાષા પસંદ કરો',
      'student_info': 'વિદ્યાર્થી માહિતી',
      'name_label': 'નામ: માનવ ચોટાઈ',
      'roll_label': 'રોલ નંબર: ૦૮૧',
      'branch_label': 'શાખા: ઇન્ફર્મેશન એન્ડ કોમ્યુનિકેશન ટેકનોલોજી',
      'semester_label': 'સેમેસ્ટર: ૫મું',
      'cpi_label': 'વર્તમાન સી.પી.આઈ.: ૯.૨૫',
      'fees_label': 'શૈક્ષણિક ફી: રૂ. ૬૫,૦૦૦',
      'admission_date_label': 'પ્રવેશ તારીખ: ૧૫-૦૮-૨૦૨૪',
      'today_date_label': 'આજની તારીખ: ૨૦-૧૧-૨૦૨૬',
      'notice_title': 'કેમ્પસ સૂચના',
      'notice_desc': 'સેમેસ્ટર પરીક્ષાનું સમયપત્રક આવતા અઠવાડિયે જાહેર કરવામાં આવશે.',
      'btn_view_details': 'વિગતો જુઓ',
      'status_active': 'સ્થિતિ: સક્રિય વિદ્યાર્થી',
      'msg_lang_changed': 'ભાષા ગુજરાતીમાં સફળતાપૂર્વક બદલાઈ ગઈ!',
    },
    'hi': {
      'app_title': 'छात्र सूचना पोर्टल',
      'language_select': 'भाषा चुनें',
      'student_info': 'छात्र विवरण',
      'name_label': 'नाम: मानव चोटाई',
      'roll_label': 'रोल नंबर: ०८१',
      'branch_label': 'शाखा: सूचना एवं संचार प्रौद्योगिकी',
      'semester_label': 'सेमेस्टर: ५वां',
      'cpi_label': 'वर्तमान सीपीआई: ९.२५',
      'fees_label': 'शिक्षण शुल्क: रु. ६५,०००',
      'admission_date_label': 'प्रवेश तिथि: १५-०८-२०२४',
      'today_date_label': 'आज की तिथि: २०-११-२०२६',
      'notice_title': 'परिसर सूचना',
      'notice_desc': 'सत्र परीक्षा की समय सारिणी अगले सप्ताह प्रकाशित की जाएगी।',
      'btn_view_details': 'विवरण देखें',
      'status_active': 'स्थिति: सक्रिय छात्र',
      'msg_lang_changed': 'भाषा हिंदी में सफलतापूर्वक बदल दी गई!',
    },
  };

  // Simple number localization function (formats ASCII digits 0-9 into Gujarati or Hindi if needed)
  static String formatNumber(String numberStr, String langCode) {
    if (langCode == 'gu') {
      const gujaratiDigits = ['૦', '૧', '૨', '૩', '૪', '૫', '૬', '૭', '૮', '૯'];
      String result = '';
      for (int i = 0; i < numberStr.length; i++) {
        int? digit = int.tryParse(numberStr[i]);
        if (digit != null) {
          result += gujaratiDigits[digit];
        } else {
          result += numberStr[i];
        }
      }
      return result;
    } else if (langCode == 'hi') {
      const hindiDigits = ['०', '१', '२', '३', '४', '५', '६', '७', '८', '९'];
      String result = '';
      for (int i = 0; i < numberStr.length; i++) {
        int? digit = int.tryParse(numberStr[i]);
        if (digit != null) {
          result += hindiDigits[digit];
        } else {
          result += numberStr[i];
        }
      }
      return result;
    }
    return numberStr; // Default English digits
  }

  // Simple date localization helper (e.g. YYYY-MM-DD vs DD-MM-YYYY)
  static String formatDate(DateTime dt, String langCode) {
    String d = dt.day.toString().padLeft(2, '0');
    String m = dt.month.toString().padLeft(2, '0');
    String y = dt.year.toString();

    String formattedStr;
    if (langCode == 'en') {
      formattedStr = '$y-$m-$d';
    } else {
      formattedStr = '$d-$m-$y';
    }
    return formatNumber(formattedStr, langCode);
  }

  static String getText(String key, String langCode) {
    return _values[langCode]?[key] ?? _values['en']?[key] ?? key;
  }
}

