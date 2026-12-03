import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App text in English, Hindi and Nepali. Every key must exist in all three
/// (checked by test/captain_test.dart).
const Map<String, Map<String, String>> kStrings = {
  'en': {
    'err_NOT_A_DRIVER': 'This number is not registered as an active Wizzride captain.',
    'err_NOT_YET_AVAILABLE': 'The new captain app is not open for this number yet.',
    'err_TOO_SOON': 'Please wait a minute before asking for another OTP.',
    'err_TOO_MANY_OTPS': 'Too many OTPs today. Please try again tomorrow.',
    'err_SMS_FAILED': 'Could not send the OTP right now. Please try again.',
    'err_OTP_EXPIRED': 'This OTP has expired. Please ask for a new one.',
    'err_TOO_MANY_ATTEMPTS': 'Too many wrong tries. Please ask for a new OTP.',
    'err_WRONG_OTP': 'That OTP is not correct.',
    'err_SESSION_ENDED': 'You were logged out because this account signed in on another phone.',
    'app_name': 'Wizzride Captain',
    'login_title': 'Welcome, Captain',
    'login_sub': 'Log in with your registered mobile number.',
    'phone_label': 'Mobile number',
    'send_otp': 'Send OTP',
    'otp_title': 'Enter the OTP',
    'otp_sub': 'We sent a 6-digit code by SMS to +91 {phone}.',
    'verify': 'Verify and continue',
    'resend_in': 'Resend OTP in {s}s',
    'resend': 'Resend OTP',
    'change_number': 'Change number',
    'bad_phone': 'Enter a valid 10-digit mobile number.',
    'no_internet': 'No internet. Check your connection and try again.',
    'tab_home': 'Home',
    'tab_passengers': 'Passengers',
    'tab_wall': 'Wall',
    'tab_ratings': 'Ratings',
    'tab_menu': 'Menu',
    'namaste': 'Namaste, {name}',
    'ready': 'Ready for a great day on the road?',
    'on_duty': 'On duty',
    'off_duty': 'Off duty',
    'coming_soon': 'Coming soon in the next update.',
    'sos': 'SOS',
    'voice': 'Voice',
    'captain': 'WIZZRIDE CAPTAIN',
    'captain_id': 'Captain ID · {id}',
    'my_profile': 'My profile',
    'my_documents': 'My documents',
    'achievements': 'Achievements',
    'training': 'Training',
    'fuel_log': 'Fuel log',
    'calendar': 'Calendar',
    'leave_requests': 'Leave requests',
    'policies': 'Policies',
    'app_language': 'App language',
    'logout': 'Log out',
    'logout_confirm': 'Log out of this phone?',
    'cancel': 'Cancel',
  },
  'hi': {
    'err_NOT_A_DRIVER': 'यह नंबर सक्रिय विज़राइड कैप्टन के रूप में रजिस्टर्ड नहीं है।',
    'err_NOT_YET_AVAILABLE': 'नया कैप्टन ऐप अभी इस नंबर के लिए खुला नहीं है।',
    'err_TOO_SOON': 'नया OTP माँगने से पहले एक मिनट रुकें।',
    'err_TOO_MANY_OTPS': 'आज बहुत ज़्यादा OTP हो गए। कल फिर कोशिश करें।',
    'err_SMS_FAILED': 'अभी OTP नहीं भेज पाए। फिर कोशिश करें।',
    'err_OTP_EXPIRED': 'यह OTP खत्म हो गया है। नया OTP माँगें।',
    'err_TOO_MANY_ATTEMPTS': 'बहुत ज़्यादा गलत कोशिशें। नया OTP माँगें।',
    'err_WRONG_OTP': 'यह OTP सही नहीं है।',
    'err_SESSION_ENDED': 'आपको लॉग आउट किया गया क्योंकि यह खाता दूसरे फ़ोन पर लॉग इन हुआ।',
    'app_name': 'विज़राइड कैप्टन',
    'login_title': 'स्वागत है, कैप्टन',
    'login_sub': 'अपने रजिस्टर्ड मोबाइल नंबर से लॉग इन करें।',
    'phone_label': 'मोबाइल नंबर',
    'send_otp': 'OTP भेजें',
    'otp_title': 'OTP डालें',
    'otp_sub': 'हमने +91 {phone} पर SMS से 6 अंकों का कोड भेजा है।',
    'verify': 'जाँचें और आगे बढ़ें',
    'resend_in': '{s} सेकंड में OTP दोबारा भेजें',
    'resend': 'OTP दोबारा भेजें',
    'change_number': 'नंबर बदलें',
    'bad_phone': 'सही 10 अंकों का मोबाइल नंबर डालें।',
    'no_internet': 'इंटरनेट नहीं है। कनेक्शन जाँचकर फिर कोशिश करें।',
    'tab_home': 'होम',
    'tab_passengers': 'यात्री',
    'tab_wall': 'वॉल',
    'tab_ratings': 'रेटिंग',
    'tab_menu': 'मेन्यू',
    'namaste': 'नमस्ते, {name}',
    'ready': 'सड़क पर एक बढ़िया दिन के लिए तैयार?',
    'on_duty': 'ड्यूटी पर',
    'off_duty': 'ड्यूटी से बाहर',
    'coming_soon': 'अगले अपडेट में आ रहा है।',
    'sos': 'SOS',
    'voice': 'आवाज़',
    'captain': 'विज़राइड कैप्टन',
    'captain_id': 'कैप्टन ID · {id}',
    'my_profile': 'मेरी प्रोफ़ाइल',
    'my_documents': 'मेरे दस्तावेज़',
    'achievements': 'उपलब्धियाँ',
    'training': 'ट्रेनिंग',
    'fuel_log': 'फ़्यूल लॉग',
    'calendar': 'कैलेंडर',
    'leave_requests': 'छुट्टी के अनुरोध',
    'policies': 'नीतियाँ',
    'app_language': 'ऐप की भाषा',
    'logout': 'लॉग आउट',
    'logout_confirm': 'इस फ़ोन से लॉग आउट करें?',
    'cancel': 'रद्द करें',
  },
  'ne': {
    'err_NOT_A_DRIVER': 'यो नम्बर सक्रिय विजराइड क्याप्टेनको रूपमा दर्ता छैन।',
    'err_NOT_YET_AVAILABLE': 'नयाँ क्याप्टेन एप यो नम्बरको लागि अझै खुलेको छैन।',
    'err_TOO_SOON': 'अर्को OTP माग्नुअघि एक मिनेट पर्खनुहोस्।',
    'err_TOO_MANY_OTPS': 'आज धेरै OTP भइसके। भोलि फेरि प्रयास गर्नुहोस्।',
    'err_SMS_FAILED': 'अहिले OTP पठाउन सकिएन। फेरि प्रयास गर्नुहोस्।',
    'err_OTP_EXPIRED': 'यो OTP को म्याद सकियो। नयाँ OTP माग्नुहोस्।',
    'err_TOO_MANY_ATTEMPTS': 'धेरै पटक गलत भयो। नयाँ OTP माग्नुहोस्।',
    'err_WRONG_OTP': 'यो OTP सही छैन।',
    'err_SESSION_ENDED': 'यो खाता अर्को फोनमा लग इन भएकाले तपाईं लग आउट हुनुभयो।',
    'app_name': 'विजराइड क्याप्टेन',
    'login_title': 'स्वागत छ, क्याप्टेन',
    'login_sub': 'आफ्नो दर्ता गरिएको मोबाइल नम्बरबाट लग इन गर्नुहोस्।',
    'phone_label': 'मोबाइल नम्बर',
    'send_otp': 'OTP पठाउनुहोस्',
    'otp_title': 'OTP हाल्नुहोस्',
    'otp_sub': 'हामीले +91 {phone} मा SMS बाट ६ अङ्कको कोड पठाएका छौँ।',
    'verify': 'जाँच गरेर अगाडि बढ्नुहोस्',
    'resend_in': '{s} सेकेन्डमा OTP फेरि पठाउनुहोस्',
    'resend': 'OTP फेरि पठाउनुहोस्',
    'change_number': 'नम्बर बदल्नुहोस्',
    'bad_phone': 'सही १० अङ्कको मोबाइल नम्बर हाल्नुहोस्।',
    'no_internet': 'इन्टरनेट छैन। जडान जाँचेर फेरि प्रयास गर्नुहोस्।',
    'tab_home': 'होम',
    'tab_passengers': 'यात्रु',
    'tab_wall': 'वाल',
    'tab_ratings': 'रेटिङ',
    'tab_menu': 'मेनु',
    'namaste': 'नमस्ते, {name}',
    'ready': 'सडकमा राम्रो दिनको लागि तयार हुनुहुन्छ?',
    'on_duty': 'ड्युटीमा',
    'off_duty': 'ड्युटीबाहिर',
    'coming_soon': 'अर्को अपडेटमा आउँदैछ।',
    'sos': 'SOS',
    'voice': 'आवाज',
    'captain': 'विजराइड क्याप्टेन',
    'captain_id': 'क्याप्टेन ID · {id}',
    'my_profile': 'मेरो प्रोफाइल',
    'my_documents': 'मेरा कागजातहरू',
    'achievements': 'उपलब्धिहरू',
    'training': 'तालिम',
    'fuel_log': 'इन्धन लग',
    'calendar': 'पात्रो',
    'leave_requests': 'बिदाका अनुरोधहरू',
    'policies': 'नीतिहरू',
    'app_language': 'एपको भाषा',
    'logout': 'लग आउट',
    'logout_confirm': 'यो फोनबाट लग आउट गर्ने?',
    'cancel': 'रद्द गर्नुहोस्',
  },
};

const Map<String, String> kLanguageNames = {'en': 'English', 'hi': 'हिन्दी', 'ne': 'नेपाली'};

/// The chosen language, saved on the phone.
class Lang extends ValueNotifier<String> {
  Lang([super.code = 'en']);

  static const _key = 'captain_lang';

  Future<void> load() async {
    final saved = (await SharedPreferences.getInstance()).getString(_key);
    if (saved != null && kStrings.containsKey(saved)) value = saved;
  }

  Future<void> set(String code) async {
    value = code;
    await (await SharedPreferences.getInstance()).setString(_key, code);
  }

  String t(String key, [Map<String, String> args = const {}]) {
    var s = kStrings[value]?[key] ?? kStrings['en']![key] ?? key;
    args.forEach((k, v) => s = s.replaceAll('{$k}', v));
    return s;
  }
}

/// Gives every screen access to [Lang] and rebuilds them when it changes.
class LangScope extends InheritedNotifier<Lang> {
  const LangScope({super.key, required Lang lang, required super.child}) : super(notifier: lang);

  static Lang of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<LangScope>()!.notifier!;
}

extension Tr on BuildContext {
  String t(String key, [Map<String, String> args = const {}]) => LangScope.of(this).t(key, args);
}
