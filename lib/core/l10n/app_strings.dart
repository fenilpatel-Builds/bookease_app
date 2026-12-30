class AppStrings {
  final String code; // 'en', 'gu', 'hi'

  const AppStrings(this.code);

  bool get isGu => code == 'gu';
  bool get isHi => code == 'hi';

  String _t(String en, String gu, String hi) {
    if (isGu) return gu;
    if (isHi) return hi;
    return en;
  }

  // Bottom Navigation
  String get navOpd => _t('OPD Today', 'આજની OPD', 'आज की OPD');
  String get navSchedule => _t('Schedule', 'સમયપત્રક', 'शेड्यूल');
  String get navDoctors => _t('Doctors', 'ડૉક્ટરો', 'डॉक्टर');
  String get navPatients => _t('Patients', 'દર્દીઓ', 'मरीज़');
  String get navClinic => _t('Clinic', 'ક્લિનિક', 'क्लिनिक');

  // Dashboard & Actions
  String get newOpd => _t('New OPD', 'નવી OPD', 'नई OPD');
  String get collected => _t('Collected', 'મેળવેલ', 'प्राप्त');
  String get opdToday => _t('OPD Today', 'આજની OPD', 'आज की OPD');
  String get waiting => _t('Waiting', 'પ્રતીક્ષા', 'प्रतीक्षा');
  String get inChair => _t('In Chair', 'તપાસમાં', 'जाँच में');
  String get done => _t('Done', 'પૂર્ણ', 'पूर्ण');
  String get noShow => _t('No-Show', 'ગેરહાજર', 'अनुपस्थित');
  String get liveQueue =>
      _t('Live OPD Queue', 'લાઇવ OPD કતાર', 'लाइव OPD कतार');
  String get searchHint => _t(
    'Search patient, doctor, or token #...',
    'દર્દી, ડૉક્ટર કે ટોકન # શોધો...',
    'मरीज़, डॉक्टर या टोकन # खोजें...',
  );
  String get checkIn => _t('Check In', 'ચેક-ઇન', 'चेक-इन');
  String get startVisit => _t('Start Visit', 'શરૂ કરો', 'शुरू करें');
  String get complete => _t('Complete', 'પૂર્ણ કરો', 'पूर्ण करें');
  String get clinicalRx => _t('Rx & Chart', 'Rx અને ચાર્ટ', 'Rx व चार्ट');
  String get whatsapp => _t('WhatsApp', 'WhatsApp', 'WhatsApp');
  String get call => _t('Call', 'કૉલ', 'कॉल');

  // Filters
  String get filterAll => _t('All', 'બધા', 'सभी');
  String get filterWaiting => _t('Waiting', 'પ્રતીક્ષા', 'प्रतीक्षा');
  String get filterUpcoming => _t('Upcoming', 'આવનારા', 'आगामी');
  String get filterCompleted => _t('Completed', 'પૂર્ણ', 'पूर्ण');
  String get filterNoShow => _t('No-Show', 'ગેરહાજર', 'अनुपस्थित');

  // Clinical / Rx / Dental Chart
  String get vitals => _t('Vitals', 'વાઇટલ્સ', 'वाइटल्स');
  String get dentalChart => _t('Dental Chart', 'ડેન્ટલ ચાર્ટ', 'डेंटल चार्ट');
  String get prescription =>
      _t('Prescription (Rx)', 'પ્રિસ્ક્રિપ્શન (Rx)', 'प्रिस्क्रिप्शन (Rx)');
  String get sharePdf =>
      _t('Share Rx PDF', 'Rx PDF શેર કરો', 'Rx PDF शेयर करें');
  String get saveClinical =>
      _t('Save Clinical Record', 'રેકોર્ડ સેવ કરો', 'रिकॉर्ड सेव करें');
  String get addMedicine => _t('Add Medicine', 'દવા ઉમેરો', 'दवा जोड़ें');

  // Recall & Expenses
  String get recallTracker => _t(
    '6-Month Recall Tracker',
    '6-માસિક રિકોલ ટ્રેકર',
    '6-माह रिकॉल ट्रैकर',
  );
  String get recallSubtitle => _t(
    'Follow-up & dental scaling reminders',
    'ફોલો-અપ અને ડેન્ટલ સ્કેલિંગ રિમાઇન્ડર',
    'फ़ॉलो-अप व डेंटल स्केलिंग रिमाइंडर',
  );
  String get expensesTitle => _t(
    'Petty Cash & Expenses',
    'રોજનો ખર્ચ / પેટી કેશ',
    'दैनिक खर्च / पेटी कैश',
  );
  String get expensesSubtitle => _t(
    'Track lab fees, consumables & net profit',
    'લેબ ફી, સામાન અને ચોખ્ખો નફો',
    'लैब फ़ीस, सामग्री व शुद्ध लाभ',
  );
  String get netProfit => _t('Net Profit', 'ચોખ્ખો નફો', 'शुद्ध लाभ');
  String get totalExpense => _t('Total Expenses', 'કુલ ખર્ચ', 'कुल खर्च');
  String get addExpense => _t('Add Expense', 'ખર્ચ ઉમેરો', 'खर्च जोड़ें');

  // Settings
  String get reports =>
      _t('Revenue & Reports', 'આવક અને રિપોર્ટ', 'आय और रिपोर्ट');
  String get darkMode => _t('Dark Mode', 'ડાર્ક મોડ', 'डार्क मोड');
  String get language => _t('App Language', 'એપ ભાષા', 'ऐप भाषा');
  String get clinicProfile =>
      _t('Clinic Profile', 'ક્લિનિક પ્રોફાઇલ', 'क्लिनिक प्रोफ़ाइल');
  String get opdHours => _t(
    'OPD Hours & Weekly Off',
    'OPD સમય અને રજા',
    'OPD समय व साप्ताहिक अवकाश',
  );
  String get treatments =>
      _t('Treatments & Pricing', 'સારવાર અને ફી', 'उपचार व शुल्क');
  String get backupTitle =>
      _t('Local Data Backup', 'લોકલ ડેટા બેકઅપ', 'लोकल डेटा बैकअप');
}
