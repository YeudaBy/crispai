// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppLocalizationsHe extends AppLocalizations {
  AppLocalizationsHe([String locale = 'he']) : super(locale);

  @override
  String get appName => 'CrispAI';

  @override
  String get tabHome => 'בית';

  @override
  String get tabSearch => 'חיפוש';

  @override
  String get tabSaved => 'שמורים';

  @override
  String get tabProfile => 'פרופיל';

  @override
  String get homeTrending => 'חם עכשיו';

  @override
  String get homeNewest => 'חדשים';

  @override
  String get homeFollowing => 'ממי שאני עוקב/ת';

  @override
  String get homeFollowingEmpty => 'עוד לא עקבת אחרי אף אחד.';

  @override
  String get emptyRecipes => 'אין כאן מתכונים עדיין.';

  @override
  String get loadMore => 'טעינת עוד';

  @override
  String get retry => 'נסו שוב';

  @override
  String get errorGeneric => 'משהו השתבש. בדקו את החיבור ונסו שוב.';

  @override
  String get searchHint => 'מתכון, מצרך או תגית';

  @override
  String get searchEmpty => 'לא מצאנו מתכונים שמתאימים.';

  @override
  String minutes(int count) {
    return '$count דק׳';
  }

  @override
  String byAuthor(String name) {
    return 'מאת $name';
  }

  @override
  String get ingredients => 'מצרכים';

  @override
  String get steps => 'אופן ההכנה';

  @override
  String get tips => 'טיפים';

  @override
  String get servings => 'מנות';

  @override
  String servingsCount(String count) {
    return '$count מנות';
  }

  @override
  String get decreaseServings => 'פחות מנות';

  @override
  String get increaseServings => 'יותר מנות';

  @override
  String get optional => 'לא חובה';

  @override
  String stepNumber(int number) {
    return 'שלב $number';
  }

  @override
  String stepOf(int current, int total) {
    return 'שלב $current מתוך $total';
  }

  @override
  String get startCooking => 'מתחילים לבשל';

  @override
  String get like => 'לייק';

  @override
  String get liked => 'אהבתי';

  @override
  String get save => 'שמירה';

  @override
  String get saved => 'נשמר';

  @override
  String get signInToAct => 'צריך להתחבר כדי לעשות את זה';

  @override
  String get signIn => 'התחברות';

  @override
  String get signUp => 'הרשמה';

  @override
  String get signOut => 'התנתקות';

  @override
  String get email => 'אימייל';

  @override
  String get password => 'סיסמה';

  @override
  String get displayName => 'שם לתצוגה';

  @override
  String get passwordHint => 'לפחות 10 תווים';

  @override
  String get noAccount => 'אין לך חשבון? להרשמה';

  @override
  String get haveAccount => 'כבר יש לך חשבון? להתחברות';

  @override
  String get invalidCredentials => 'האימייל או הסיסמה לא נכונים.';

  @override
  String get emailTaken => 'כבר יש חשבון עם האימייל הזה.';

  @override
  String get signInTitle => 'ברוכים השבים';

  @override
  String get signUpTitle => 'מצטרפים ל-CrispAI';

  @override
  String get profileSignedOut => 'התחברו כדי לשמור מתכונים ולעקוב אחרי בשלנים.';

  @override
  String get savedEmpty => 'עוד לא שמרתם מתכונים.';

  @override
  String get savedSignedOut => 'התחברו כדי לראות את המתכונים ששמרתם.';

  @override
  String recipesCount(int count) {
    return '$count מתכונים';
  }

  @override
  String followersCount(int count) {
    return '$count עוקבים';
  }

  @override
  String get cookExit => 'יציאה ממצב בישול';

  @override
  String get cookNext => 'הבא';

  @override
  String get cookPrevious => 'הקודם';

  @override
  String get cookDone => 'בתיאבון!';

  @override
  String get cookDoneBody => 'סיימתם את כל השלבים.';

  @override
  String get cookYouNeed => 'צריך לשלב הזה';

  @override
  String get cookIngredients => 'מצרכים';

  @override
  String timerStart(String duration) {
    return 'הפעלת טיימר $duration';
  }

  @override
  String get timerDone => 'הטיימר הסתיים!';

  @override
  String get timerPause => 'השהיה';

  @override
  String get timerResume => 'המשך';

  @override
  String get timerRemove => 'הסרה';

  @override
  String get timers => 'טיימרים';

  @override
  String get backToRecipe => 'חזרה למתכון';

  @override
  String get searchModeRecipes => 'חיפוש מתכונים';

  @override
  String get searchModePantry => 'מה יש לי';

  @override
  String get filters => 'סינון ומיון';

  @override
  String filtersCount(int count) {
    return 'סינון ($count)';
  }

  @override
  String get filterCategory => 'קטגוריה';

  @override
  String get filterDiet => 'תזונה';

  @override
  String get filterDifficulty => 'רמת קושי';

  @override
  String get filterTime => 'זמן מקסימלי';

  @override
  String get filterSort => 'מיון';

  @override
  String get anyOption => 'הכול';

  @override
  String get difficultyEasy => 'קל';

  @override
  String get difficultyMedium => 'בינוני';

  @override
  String get difficultyHard => 'מאתגר';

  @override
  String upToMinutes(int count) {
    return 'עד $count דק׳';
  }

  @override
  String get sortPopular => 'פופולרי';

  @override
  String get sortNewest => 'חדש';

  @override
  String get sortTrending => 'חם עכשיו';

  @override
  String get clearFilters => 'ניקוי';

  @override
  String get showResults => 'הצגת תוצאות';

  @override
  String removeFilter(String name) {
    return 'הסרת $name';
  }

  @override
  String get pantryHint => 'עגבניות, פסטה, אורז';

  @override
  String get pantryIntro => 'כתבו מה יש לכם במטבח, מופרד בפסיקים, ונמצא מה אפשר לבשל.';

  @override
  String pantryUses(String items) {
    return 'משתמש ב: $items';
  }

  @override
  String get pantryMissingNone => 'יש לכם הכול';

  @override
  String pantryMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'חסרים $count מצרכים',
      one: 'חסר מצרך אחד',
    );
    return '$_temp0';
  }

  @override
  String get pantryNone => 'לא מצאנו מתכון עם המצרכים האלה.';

  @override
  String get timerInClock => 'הטיימר נוסף גם לשעון של הטלפון, ויצלצל גם אם האפליקציה סגורה.';
}
