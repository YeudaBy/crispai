// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppLocalizationsHe extends AppLocalizations {
  AppLocalizationsHe([String locale = 'he']) : super(locale);

  @override
  String get appName => 'Crispi';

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
  String get homeFollowing => 'ממי שאתם עוקבים';

  @override
  String get homeFollowingEmpty => 'עקבו אחרי בשלנים ואופים, והמתכונים החדשים שלהם יופיעו כאן.';

  @override
  String get greetingMorning => 'בוקר טוב';

  @override
  String get greetingNoon => 'צהריים טובים';

  @override
  String get greetingEvening => 'ערב טוב';

  @override
  String get greetingNight => 'לילה טוב';

  @override
  String greetingNamed(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get homeTitle => 'מה מבשלים או אופים היום?';

  @override
  String get homeSearch => 'מתכון, מצרך או שף';

  @override
  String get homeSeeAll => 'הכל';

  @override
  String homeSeeAllLabel(String section) {
    return 'כל המתכונים: $section';
  }

  @override
  String get homeQuick => 'מהיר לאמצע השבוע';

  @override
  String get homeWeek => 'המתכון של השבוע';

  @override
  String get homeEmptyTitle => 'עוד אין כאן מתכונים';

  @override
  String get homeEmptyBody => 'המתכון הראשון יכול להיות שלכם.';

  @override
  String get moodQuick => 'חצי שעה וזהו';

  @override
  String get moodEasy => 'קל להכנה';

  @override
  String get moodVegetarian => 'צמחוני';

  @override
  String get moodGlutenFree => 'בלי גלוטן';

  @override
  String get emptyRecipes => 'אין כאן מתכונים עדיין';

  @override
  String get emptyRecipesOwnBody => 'גם מתכון פשוט לארוחת ערב הוא התחלה טובה.';

  @override
  String get loadMore => 'טעינת עוד';

  @override
  String get retry => 'נסו שוב';

  @override
  String get errorGeneric => 'משהו השתבש. בדקו את החיבור ונסו שוב.';

  @override
  String get searchHint => 'מתכון, מצרך או תגית';

  @override
  String get searchEmpty => 'לא מצאנו מתכון כזה';

  @override
  String get searchEmptyBody => 'נסו מילים אחרות או פחות סינונים.';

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
  String stepPhoto(String step) {
    return 'תמונה ל$step';
  }

  @override
  String playStepVideo(String step) {
    return 'הפעלת הסרטון של $step';
  }

  @override
  String videoLength(String time) {
    return 'סרטון · $time';
  }

  @override
  String get closeVideo => 'סגירת הסרטון';

  @override
  String get pauseVideo => 'השהיה';

  @override
  String get resumeVideo => 'המשך';

  @override
  String get videoFailed => 'לא הצלחנו לנגן את הסרטון. כדאי לבדוק את החיבור ולנסות שוב.';

  @override
  String get startCooking => 'מתחילים להכין';

  @override
  String get recipePrep => 'הכנה';

  @override
  String get recipeCook => 'בישול/אפייה';

  @override
  String get recipeTotal => 'סה״כ';

  @override
  String get recipeDifficulty => 'קושי';

  @override
  String get recipeServings => 'מנות';

  @override
  String get recipeTotalTime => 'זמן כולל';

  @override
  String get recipeWait => 'המתנה';

  @override
  String recipeTimeSplit(String parts) {
    return 'חלוקת הזמן: $parts';
  }

  @override
  String get recipeOriginal => 'מתכון מקורי';

  @override
  String get rateTitle => 'הכנתם? איך יצא?';

  @override
  String get recipeView => 'מה להציג';

  @override
  String stepsTab(int count) {
    return 'שלבים · $count';
  }

  @override
  String checkedCount(int checked, int total) {
    return '$checked מתוך $total מוכנים';
  }

  @override
  String get clearChecks => 'ניקוי סימונים';

  @override
  String get copyLink => 'העתקת קישור';

  @override
  String get recipeFork => 'גרסה משלי';

  @override
  String get recipeForkHint => 'יוצר טיוטה פרטית שלך מהמתכון הזה';

  @override
  String get recipeForking => 'יוצר עותק…';

  @override
  String recipeForkOf(String title, String name) {
    return 'גרסה של $title מאת $name';
  }

  @override
  String get recipeForkOfGone => 'גרסה של מתכון שכבר לא זמין';

  @override
  String recipeForksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count גרסאות',
      one: 'גרסה אחת',
    );
    return '$_temp0';
  }

  @override
  String get linkCopied => 'הקישור הועתק';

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
  String get emailOrUsername => 'אימייל או שם משתמש';

  @override
  String get username => 'שם משתמש';

  @override
  String get usernameHint =>
      '3 עד 30 תווים: אותיות באנגלית, ספרות וקו תחתון. אפשר להתחבר איתו, והוא גם הכתובת של הפרופיל שלכם.';

  @override
  String get handleTaken => 'שם המשתמש הזה תפוס. נסו שם אחר.';

  @override
  String get invalidHandle => 'אפשר להשתמש רק באותיות באנגלית, ספרות וקו תחתון, 3 עד 30 תווים.';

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
  String get forgotLink => 'שכחתם סיסמה?';

  @override
  String get forgotTitle => 'איפוס סיסמה';

  @override
  String get forgotSubtitle => 'נשלח אליכם קישור לבחירת סיסמה חדשה.';

  @override
  String get forgotSubmit => 'שליחת קישור';

  @override
  String get forgotSent => 'אם קיים חשבון עם הכתובת הזו, שלחנו אליו קישור. הקישור תקף לשעה.';

  @override
  String get backToSignIn => 'חזרה להתחברות';

  @override
  String get verifyBanner => 'אמתו את כתובת המייל כדי לפרסם מתכונים ולהגיב.';

  @override
  String get verifyResend => 'שליחה מחדש';

  @override
  String get verifyResent => 'שלחנו קישור חדש.';

  @override
  String get invalidCredentials => 'האימייל, שם המשתמש או הסיסמה לא נכונים.';

  @override
  String get emailTaken => 'כבר יש חשבון עם האימייל הזה.';

  @override
  String get invalidEmail => 'כתובת האימייל לא נראית תקינה.';

  @override
  String get invalidDisplayName => 'השם לתצוגה יכול להכיל עד 60 תווים.';

  @override
  String get tooManyAttempts => 'יותר מדי ניסיונות. נסו שוב בעוד כמה דקות.';

  @override
  String get signInTitle => 'ברוכים השבים';

  @override
  String get signUpTitle => 'מצטרפים לקריספי';

  @override
  String get continueWithGoogle => 'המשך עם Google';

  @override
  String get orEmail => 'או עם אימייל';

  @override
  String get legalNote =>
      'כשאתם יוצרים חשבון, אתם מסכימים לתנאי השימוש ומאשרים שקראתם את מדיניות הפרטיות.';

  @override
  String get termsOfUse => 'תנאי השימוש';

  @override
  String get privacyPolicy => 'מדיניות הפרטיות';

  @override
  String get linkOpenFailed => 'לא הצלחנו לפתוח את הדף. אפשר לקרוא אותו באתר של קריספי.';

  @override
  String get googleSignInFailed => 'ההתחברות עם Google לא הצליחה. נסו שוב.';

  @override
  String get googleSignInIncomplete =>
      'ההתחברות עם Google לא הושלמה. אפשר לנסות שוב או להיכנס עם אימייל.';

  @override
  String get googleEmailRequired =>
      'חשבון ה-Google לא שיתף כתובת מייל מאומתת, ולכן אי אפשר להתחבר איתו.';

  @override
  String get googleUnavailable => 'ההתחברות עם Google לא זמינה כרגע. אפשר להתחבר עם אימייל.';

  @override
  String get profileSignedOut => 'התחברו כדי לשמור מתכונים ולעקוב אחרי מבשלים ואופים.';

  @override
  String get savedEmpty => 'הספר עוד ריק';

  @override
  String get savedEmptyBody => 'לחצו על „שמירה” במתכון שאהבתם, והוא יחכה לכם כאן.';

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
  String get cookExit => 'יציאה ממצב שף';

  @override
  String get cookTextBigger => 'הגדלת הטקסט';

  @override
  String get cookTextSmaller => 'הקטנת הטקסט';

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
  String get filters => 'סינון';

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
  String get filterTime => 'זמן הכנה';

  @override
  String get sortBy => 'מיון';

  @override
  String sortPill(String order) {
    return 'מיון: $order';
  }

  @override
  String get sortPopular => 'הכי פופולרי';

  @override
  String get sortRating => 'הדירוג הגבוה';

  @override
  String get sortQuick => 'הכי מהיר';

  @override
  String get sortNewest => 'הכי חדש';

  @override
  String get sortTrending => 'חם עכשיו';

  @override
  String get loading => 'טוען…';

  @override
  String get anyOption => 'הכול';

  @override
  String get anyCategory => 'כל הקטגוריות';

  @override
  String get difficultyEasy => 'קל';

  @override
  String get difficultyMedium => 'בינוני';

  @override
  String get difficultyHard => 'מאתגר';

  @override
  String upTo(String duration) {
    return 'עד $duration';
  }

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count שעות',
      two: 'שעתיים',
      one: 'שעה',
    );
    return '$_temp0';
  }

  @override
  String hoursAndMinutes(String hours, int minutes) {
    return '$hours ו־$minutes דק׳';
  }

  @override
  String get filterTimeHint => 'רק זמן העבודה עצמה, בלי ההמתנה באמצע.';

  @override
  String get clearFilters => 'ניקוי';

  @override
  String get showResults => 'הצגת תוצאות';

  @override
  String removeFilter(String name) {
    return 'הסרת $name';
  }

  @override
  String get pantryHint => 'עגבניות, קמח, ביצים';

  @override
  String get pantryIntro => 'כתבו מה יש לכם במטבח, מופרד בפסיקים, ונמצא מה אפשר לבשל או לאפות.';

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

  @override
  String get drafts => 'טיוטות';

  @override
  String get draftsEmptyTitle => 'עוד אין טיוטות';

  @override
  String get draftsEmpty => 'מתכון חדש נשמר כאן גם בלי חיבור לרשת.';

  @override
  String get draftUntitled => 'מתכון בלי שם';

  @override
  String get newRecipe => 'מתכון חדש';

  @override
  String get editRecipe => 'עריכה';

  @override
  String get editorTitle => 'שם המתכון';

  @override
  String get editorDescription => 'תיאור קצר';

  @override
  String get editorLanguage => 'שפת המתכון';

  @override
  String get coverPhoto => 'תמונת המתכון';

  @override
  String get coverEmpty => 'תמונה אחת טובה של המנה עוזרת לאחרים לבחור במתכון';

  @override
  String get coverAlt => 'תמונת המתכון';

  @override
  String get coverAdd => 'הוספת תמונה';

  @override
  String get coverChange => 'החלפת התמונה';

  @override
  String get coverRemove => 'הסרת התמונה';

  @override
  String get cropCover => 'מיקום התמונה';

  @override
  String get languageHe => 'עברית';

  @override
  String get languageEn => 'English';

  @override
  String get editorServings => 'כמות';

  @override
  String get editorServingsUnit => 'יחידה (מנות, עוגיות…)';

  @override
  String get editorPrep => 'הכנה (דק׳)';

  @override
  String get editorCook => 'בישול או אפייה (דק׳)';

  @override
  String get editorRest => 'המתנה (דק׳)';

  @override
  String get editorIngredientsHint =>
      'מצרך בכל שורה. שורה שמסתיימת בנקודתיים פותחת חלק, למשל ״לרוטב:״';

  @override
  String get editorStepsHint => 'שלב בכל שורה. שורה שמסתיימת בנקודתיים פותחת חלק.';

  @override
  String get syncSynced => 'נשמר';

  @override
  String get syncPending => 'נשמר במכשיר, ממתין לשליחה';

  @override
  String get syncConflict => 'המתכון השתנה במכשיר אחר. איזו גרסה לשמור?';

  @override
  String get syncFailed => 'השרת לא קיבל את השינויים. עריכה נוספת תנסה שוב.';

  @override
  String get syncNotReady => 'חסרים פרטים לפרסום: שם, מצרכים ושלבים.';

  @override
  String get syncEmailNotVerified => 'צריך לאמת את כתובת המייל לפני פרסום.';

  @override
  String get keepMine => 'להשאיר את שלי';

  @override
  String get loadTheirs => 'לטעון מהשרת';

  @override
  String get publish => 'פרסום';

  @override
  String get publishQueued => 'הפרסום יישלח כשהרשת תחזור.';

  @override
  String get published => 'פורסם';

  @override
  String get deleteDraft => 'מחיקת הטיוטה';

  @override
  String get deleteDraftConfirm => 'למחוק את הטיוטה? אי אפשר לבטל את זה.';

  @override
  String get cancel => 'ביטול';

  @override
  String get delete => 'מחיקה';

  @override
  String get editorOffline => 'אין חיבור לרשת, ואין עותק של המתכון במכשיר.';

  @override
  String get offlineCopy => 'אין חיבור לרשת. מוצג העותק השמור במכשיר.';

  @override
  String get comments => 'תגובות';

  @override
  String commentsWithCount(int count) {
    return 'תגובות ($count)';
  }

  @override
  String get cookedThis => 'הכינו את זה';

  @override
  String cookedWithCount(int count) {
    return 'הכינו את זה ($count)';
  }

  @override
  String get addToCollection => 'הוספה לאוסף';

  @override
  String get newCollection => 'אוסף חדש';

  @override
  String get newCollectionHint => 'שם האוסף';

  @override
  String get collectionsTab => 'אוספים';

  @override
  String get collectionsEmpty => 'אין לך אוספים עדיין';

  @override
  String get collectionsEmptyBody =>
      'אוסף שומר מתכונים לפי נושא, כמו ארוחות שישי או אפייה. אפשר לפתוח אחד כאן או מכל מתכון.';

  @override
  String collectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count מתכונים',
      one: 'מתכון אחד',
      zero: 'ריק',
    );
    return '$_temp0';
  }

  @override
  String get collectionPublic => 'ציבורי';

  @override
  String get collectionPrivate => 'פרטי';

  @override
  String get collectionMakePublic => 'הפיכה לציבורי';

  @override
  String get collectionMakePrivate => 'הפיכה לפרטי';

  @override
  String get collectionRename => 'שינוי שם';

  @override
  String get collectionSave => 'שמירה';

  @override
  String get collectionDelete => 'מחיקת האוסף';

  @override
  String get collectionDeleteConfirm => 'למחוק את האוסף? המתכונים עצמם לא יימחקו.';

  @override
  String get collectionDeleted => 'האוסף נמחק.';

  @override
  String get collectionEmpty => 'האוסף ריק';

  @override
  String get collectionEmptyBody => 'אפשר להוסיף מתכונים לאוסף מהכפתור \"הוספה לאוסף\" בכל מתכון.';

  @override
  String get collectionMenu => 'פעולות על האוסף';

  @override
  String get collectionMissing => 'האוסף הזה לא קיים או שהוא פרטי.';

  @override
  String get create => 'יצירה';

  @override
  String get commentHint => 'כתבו תגובה…';

  @override
  String replyingTo(String name) {
    return 'תשובה ל$name';
  }

  @override
  String get reply => 'תשובה';

  @override
  String get send => 'שליחה';

  @override
  String get deleteComment => 'מחיקת התגובה';

  @override
  String get deleteCommentConfirm => 'למחוק את התגובה?';

  @override
  String get recipeAuthorBadge => 'כותב/ת המתכון';

  @override
  String get pinned => 'נעוץ';

  @override
  String get edited => 'נערך';

  @override
  String get editComment => 'עריכה';

  @override
  String get editCommentLabel => 'עריכת התגובה';

  @override
  String get pinComment => 'הצמדה';

  @override
  String get unpinComment => 'ביטול הצמדה';

  @override
  String get deleteCooked => 'מחיקת הפוסט';

  @override
  String get deleteCookedConfirm => 'למחוק את הפוסט \"בישלתי\"?';

  @override
  String get noComments => 'עוד אין תגובות';

  @override
  String get noCommentsBody => 'אפשר לשאול כאן שאלה או לספר איך יצא לכם.';

  @override
  String get cookedNotePlaceholder => 'ספרו מה יצא, מה שיניתם, טיפ למי שיכין אחריכם…';

  @override
  String get cookedAddPhoto => 'הוספת תמונה';

  @override
  String get cookedMorePhoto => 'עוד תמונה';

  @override
  String cookedPhotoN(int n) {
    return 'תמונה $n';
  }

  @override
  String cookedRemovePhoto(int n) {
    return 'הסרת תמונה $n';
  }

  @override
  String cookedUploading(int n, int total) {
    return 'מעלה תמונה $n מתוך $total…';
  }

  @override
  String get cookedSharing => 'משתף…';

  @override
  String get cookedTags => 'תגיות מהירות';

  @override
  String get cookedTagChanged => 'שיניתי משהו';

  @override
  String get cookedTagEasy => 'יצא קל';

  @override
  String get cookedTagAgain => 'אכין שוב';

  @override
  String get cookedShare => 'שיתוף ההכנה';

  @override
  String get cookedThanks => 'איזה כיף! תודה ששיתפתם.';

  @override
  String cookedStars(int count) {
    return '$count מתוך 5 כוכבים';
  }

  @override
  String get cookedOpenComposer => 'בישלתי את זה!';

  @override
  String get noCooked => 'עוד אף אחד לא סיפר שהכין את המתכון.';

  @override
  String get rating => 'דירוג';

  @override
  String rateStars(int stars) {
    return '$stars כוכבים';
  }

  @override
  String ratingSummary(String average, int count) {
    return '$average מתוך 5 ($count דירוגים)';
  }

  @override
  String get noRatings => 'עוד אין דירוגים';

  @override
  String get clearRating => 'הסרת הדירוג שלי';

  @override
  String get follow => 'מעקב';

  @override
  String get followingState => 'במעקב';

  @override
  String followingCount(int count) {
    return '$count במעקב';
  }

  @override
  String get statRecipes => 'מתכונים';

  @override
  String get statFollowers => 'עוקבים';

  @override
  String get statFollowing => 'נעקבים';

  @override
  String get followsYou => 'עוקב/ת אחריך';

  @override
  String joinedSince(String date) {
    return 'בקריספי מאז $date';
  }

  @override
  String get shareProfile => 'שיתוף הפרופיל';

  @override
  String get linkWebsite => 'אתר';

  @override
  String get openLinkFailed => 'לא הצלחנו לפתוח את הקישור, אז העתקנו אותו.';

  @override
  String profileShareText(String name, String url) {
    return '$name בקריספי: $url';
  }

  @override
  String get verifiedCreator => 'יוצר/ת מאומת/ת';

  @override
  String get cookResumed => 'ממשיכים מהמקום שבו עצרתם.';

  @override
  String get cookStartOver => 'מההתחלה';

  @override
  String get deleteAccount => 'מחיקת החשבון';

  @override
  String get deleteAccountConfirm =>
      'למחוק את החשבון? הפרופיל והמתכונים שלכם ייעלמו מיד, והפרטים האישיים יימחקו תוך 30 יום. אי אפשר לבטל את זה.';

  @override
  String get accountDeleted => 'החשבון נמחק.';

  @override
  String get updateReady => 'גרסה חדשה של קריספי מחכה להתקנה. האפליקציה תיסגר ותיפתח מחדש.';

  @override
  String get updateInstall => 'להתקין';

  @override
  String get moreActions => 'עוד פעולות';

  @override
  String get report => 'דיווח';

  @override
  String get reportRecipe => 'דיווח על המתכון';

  @override
  String get reportUser => 'דיווח על המשתמש';

  @override
  String get reportTitle => 'דיווח על תוכן';

  @override
  String get reportReason => 'סיבה';

  @override
  String get reportSpam => 'ספאם';

  @override
  String get reportAbuse => 'פוגעני';

  @override
  String get reportCopyright => 'זכויות יוצרים';

  @override
  String get reportDangerous => 'מסוכן';

  @override
  String get reportNsfw => 'לא הולם';

  @override
  String get reportOther => 'אחר';

  @override
  String get reportDetails => 'פרטים (לא חובה)';

  @override
  String get reportSubmit => 'שליחת דיווח';

  @override
  String get reportThanks => 'תודה, הדיווח התקבל ויטופל.';

  @override
  String get block => 'חסימה';

  @override
  String get unblock => 'ביטול חסימה';

  @override
  String get blockConfirm => 'לחסום את המשתמש? לא תראו את התוכן שלו והוא לא יראה את שלכם.';

  @override
  String get blockedNotice => 'המשתמש חסום. אפשר לבטל את החסימה מהתפריט.';

  @override
  String get settings => 'הגדרות חשבון';

  @override
  String get notificationsTitle => 'התראות';

  @override
  String get pushThisPhone => 'התראות בטלפון הזה';

  @override
  String get pushThisPhoneHint =>
      'נעדכן כשמישהו מגיב, עוקב או מבשל מתכון שלכם, גם כשהאפליקציה סגורה.';

  @override
  String get pushBlocked =>
      'הטלפון חוסם התראות מהאפליקציה. אפשר לאשר אותן בהגדרות של אנדרואיד ולסמן כאן שוב.';

  @override
  String get pushTypes => 'על מה לקבל התראות';

  @override
  String get pushTypesHint => 'הבחירה חלה על כל הטלפונים והדפדפנים שבהם הפעלתם התראות.';

  @override
  String get pushTypesFailed => 'לא הצלחנו לטעון את ההגדרות. בדקו את החיבור ונסו שוב.';

  @override
  String get notifyFollow => 'מישהו התחיל לעקוב אחריי';

  @override
  String get notifyLike => 'לייק למתכון שלי';

  @override
  String get notifyComment => 'תגובה על מתכון שלי';

  @override
  String get notifyReply => 'תשובה לתגובה שלי';

  @override
  String get notifyMention => 'אזכור שלי';

  @override
  String get notifyFork => 'גרסה חדשה של מתכון שלי';

  @override
  String get notifyCooked => 'מישהו בישל מתכון שלי';

  @override
  String get pushChannelName => 'התראות';

  @override
  String get pushChannelDescription => 'תגובות, עוקבים חדשים ומי שבישל מתכון שלכם';

  @override
  String get pushOpen => 'פתיחה';

  @override
  String get appearance => 'מראה';

  @override
  String get themeLight => 'בהיר';

  @override
  String get themeDark => 'כהה';

  @override
  String get themeSystem => 'אוטומטי';

  @override
  String get units => 'יחידות מידה';

  @override
  String get unitsMetric => 'מטרי';

  @override
  String get unitsImperial => 'אמריקאי';

  @override
  String get unitsMetricExamples => 'כמויות במתכונים יוצגו בגרמים, במיליליטרים ובמעלות צלזיוס.';

  @override
  String get unitsImperialExamples => 'כמויות במתכונים יוצגו בכוסות, באונקיות ובמעלות פרנהייט.';

  @override
  String get welcomeTitle => 'ברוכים הבאים לקריספי';

  @override
  String get welcomeIntro =>
      'כמה החלטות קטנות, ואפשר להתחיל לבשל. הכול ניתן לשינוי אחר כך בהגדרות.';

  @override
  String get welcomePushOn => 'לקבל התראות בטלפון הזה';

  @override
  String get welcomeEmailTitle => 'מיילים';

  @override
  String get welcomeEmailReplies => 'מייל כשמגיבים על מתכון שלי או עונים לי';

  @override
  String get welcomeTeamTitle => 'עדכונים מאיתנו';

  @override
  String get welcomeTeamHint => 'מדי פעם נספר על דברים חדשים באתר ובאפליקציה.';

  @override
  String get welcomeTeamPush => 'בהתראה לטלפון';

  @override
  String get welcomeTeamEmail => 'במייל';

  @override
  String get welcomeActivityHint => 'כשאתם מבשלים, מפרסמים או מגיבים, זה יכול להופיע ב„מה מבשלים”.';

  @override
  String get welcomeSave => 'שמירה והמשך';

  @override
  String get welcomeSkip => 'דילוג, אחליט אחר כך';

  @override
  String get welcomeSaveFailed => 'לא הצלחנו לשמור. אפשר לנסות שוב או לדלג.';

  @override
  String get browseSimilar => 'קטגוריות של המתכון';

  @override
  String get themeSystemHint => 'במצב אוטומטי הצבעים מתחלפים לבד לפי הגדרות הטלפון.';

  @override
  String get account => 'חשבון';

  @override
  String get close => 'סגירה';

  @override
  String get signInWith => 'מתחברים עם';

  @override
  String get methodPassword => 'אימייל וסיסמה';

  @override
  String get methodGoogle => 'Google';

  @override
  String get methodApple => 'Apple';

  @override
  String get changePassword => 'שינוי סיסמה';

  @override
  String get currentPassword => 'הסיסמה הנוכחית';

  @override
  String get newPassword => 'סיסמה חדשה';

  @override
  String get passwordChanged => 'הסיסמה עודכנה.';

  @override
  String get invalidPassword => 'הסיסמה הנוכחית שגויה.';

  @override
  String get passwordBreached => 'הסיסמה הזו נחשפה בדליפת מידע. בחרו סיסמה אחרת.';

  @override
  String get passwordTooShort => 'צריך לפחות 10 תווים.';

  @override
  String get noPassword =>
      'לחשבון הזה אין סיסמה. אפשר להגדיר אחת באתר, דרך ״שכחתי סיסמה״ במסך ההתחברות.';

  @override
  String get showPassword => 'הצגת הסיסמה';

  @override
  String get hidePassword => 'הסתרת הסיסמה';

  @override
  String get editProfile => 'עריכת פרופיל';

  @override
  String get profileIntro => 'מה שאחרים רואים בעמוד שלכם ולצד המתכונים שאתם משתפים.';

  @override
  String get viewProfile => 'לעמוד הפרופיל';

  @override
  String get avatarHint => 'כך תופיעו ליד המתכונים והתגובות שלכם.';

  @override
  String get profilePhotos => 'תמונות';

  @override
  String get avatarPhotoAdd => 'העלאת תמונת פרופיל';

  @override
  String get avatarPhotoChange => 'החלפת התמונה';

  @override
  String get avatarPhotoRemove => 'הסרת התמונה';

  @override
  String get avatarPhotoSaved => 'תמונת הפרופיל נשמרה.';

  @override
  String get avatarPhotoRemoved => 'תמונת הפרופיל הוסרה.';

  @override
  String get bannerEmpty => 'כאן תופיע תמונה רחבה בראש העמוד שלכם';

  @override
  String get bannerAlt => 'הבאנר בראש עמוד הפרופיל';

  @override
  String get bannerAdd => 'הוספת באנר';

  @override
  String get bannerChange => 'החלפת הבאנר';

  @override
  String get bannerRemove => 'הסרת הבאנר';

  @override
  String get bannerSaved => 'הבאנר נשמר.';

  @override
  String get bannerRemoved => 'הבאנר הוסר.';

  @override
  String get photoUploading => 'מעלים את התמונה…';

  @override
  String get photoFailed => 'לא הצלחנו לשמור את התמונה. אפשר לנסות שוב.';

  @override
  String get cropAvatar => 'מיקום תמונת הפרופיל';

  @override
  String get cropBanner => 'מיקום הבאנר';

  @override
  String get cropHint => 'גררו כדי למקם, וצבטו או השתמשו בפס כדי להגדיל.';

  @override
  String get cropFrame => 'אזור חיתוך. גררו כדי להזיז וצבטו כדי להגדיל';

  @override
  String get cropZoom => 'הגדלה';

  @override
  String get cropSave => 'שמירה';

  @override
  String get cropFailed => 'לא הצלחנו לפתוח את התמונה. אפשר לבחור תמונה אחרת.';

  @override
  String get avatarDrawing => 'הציור שלכם';

  @override
  String get avatarDrawingHint => 'הציור מופיע ליד השם שלכם כשאין תמונת פרופיל.';

  @override
  String get avatarPot => 'סיר';

  @override
  String get avatarWhisk => 'מטרפה';

  @override
  String get avatarRollingPin => 'מערוך';

  @override
  String get avatarBread => 'לחם';

  @override
  String get avatarCookie => 'עוגייה';

  @override
  String get avatarEgg => 'ביצה';

  @override
  String get avatarMug => 'ספל';

  @override
  String get avatarSpoon => 'כף';

  @override
  String get avatarCupcake => 'קאפקייק';

  @override
  String get avatarPan => 'מחבת';

  @override
  String get bio => 'כמה מילים עליכם';

  @override
  String get bioHint => 'מופיע בעמוד הפרופיל. עד 500 תווים.';

  @override
  String get profileSaved => 'הפרופיל עודכן.';

  @override
  String get displayNameRequired => 'צריך שם לתצוגה.';

  @override
  String get signedInAs => 'מחובר/ת בתור';

  @override
  String stepTime(String kind, String time) {
    return '$kind: $time';
  }

  @override
  String get stepTimePrep => 'עבודה';

  @override
  String get stepTimeCook => 'בישול או אפייה';

  @override
  String get stepTimeRest => 'המתנה';

  @override
  String get stepMediaTitle => 'תמונות וסרטונים לשלבים';

  @override
  String get stepMediaHint => 'שלב שקשה להסביר במילים? אפשר להוסיף לו תמונה, או סרטון של עד דקה.';

  @override
  String get stepMediaEmpty => 'כשהשלבים כתובים, אפשר להוסיף כאן תמונה או סרטון לכל אחד מהם.';

  @override
  String stepMediaAddPhoto(String step) {
    return 'הוספת תמונה ל$step';
  }

  @override
  String stepMediaAddVideo(String step) {
    return 'הוספת סרטון ל$step';
  }

  @override
  String stepMediaRemove(String step) {
    return 'הסרת התמונה או הסרטון מ$step';
  }

  @override
  String get stepMediaUploading => 'מעלים את התמונה…';

  @override
  String get stepVideoPreparing => 'מעלים ומכינים את הסרטון…';

  @override
  String get stepVideoTooBig => 'הסרטון גדול מדי. אפשר לבחור סרטון של עד 100MB ועד דקה.';

  @override
  String get stepVideoUnsupported =>
      'את הסוג הזה של סרטון אי אפשר להעלות. אפשר לבחור קובץ MP4, MOV או WebM.';

  @override
  String get stepVideoFailed =>
      'לא הצלחנו להעלות את הסרטון. אם הוא ארוך מדקה, כדאי לקצר אותו ולנסות שוב.';

  @override
  String get cropStepPhoto => 'מיקום התמונה בשלב';

  @override
  String get bookDevice => 'בטלפון';

  @override
  String get bookCloudSaved => 'שמורים';

  @override
  String get bookEmptyTitle => 'עוד אין כאן מתכונים';

  @override
  String get bookEmptyBody =>
      'כתבו מתכון משלכם, או שמרו לכאן מתכון שאהבתם בקריספי. הכול נשמר בטלפון ונפתח גם בלי אינטרנט.';

  @override
  String get bookSearchHint => 'חיפוש בספר';

  @override
  String get bookNoMatches => 'לא מצאנו בספר מתכון כזה';

  @override
  String get bookOnDevice => 'שמור בטלפון, נפתח גם בלי אינטרנט';

  @override
  String bookCopyOf(String name) {
    return 'העותק שלך מהמתכון של $name';
  }

  @override
  String get bookYourRecipe => 'המתכון שלך';

  @override
  String get bookSave => 'שמירה לספר בטלפון';

  @override
  String get bookOpen => 'פתיחה מהספר בטלפון';

  @override
  String get bookSavedToast => 'המתכון נשמר בספר שלך בטלפון';

  @override
  String get bookSavedOpen => 'לפתוח';

  @override
  String get bookEditorSaved => 'נשמר בטלפון';

  @override
  String get bookDelete => 'מחיקה מהספר';

  @override
  String get bookDeleteConfirm => 'למחוק את המתכון מהספר שבטלפון? אי אפשר לשחזר אותו אחר כך.';

  @override
  String get bookPublish => 'פרסום בקריספי';

  @override
  String get bookPublishNote => 'פתחנו טיוטה לפרסום. המתכון נשאר גם בספר שלך.';

  @override
  String get bookStepsHint =>
      'שלב בכל שורה. שורה שמסתיימת בנקודתיים פותחת חלק. זמן כמו ״20 דקות״ יהפוך לטיימר במצב שף.';

  @override
  String get bookPhotoAdd => 'הוספת תמונה';

  @override
  String get bookPhotoChange => 'החלפת תמונה';

  @override
  String get bookPhotoRemove => 'הסרת התמונה';

  @override
  String get bookPhotoTitle => 'תמונת המתכון';

  @override
  String get bookOffline => 'אין חיבור לרשת. הספר שלך בטלפון פתוח גם עכשיו.';

  @override
  String get bookOfflineAction => 'לספר שלי';

  @override
  String get bookMissing => 'המתכון כבר לא נמצא בספר.';

  @override
  String get bookDone => 'סיום';

  @override
  String get activityTitle => 'מה מבשלים';

  @override
  String get activityIntro => 'מה אנשים הכינו, פרסמו וכתבו לאחרונה.';

  @override
  String get activityFollowing => 'במעקב';

  @override
  String get activityEveryone => 'כולם';

  @override
  String get activitySomeone => 'מישהו';

  @override
  String get activityMadeItNow => 'הכנתי את זה עכשיו';

  @override
  String get activityPublished => 'פרסמתי מתכון חדש:';

  @override
  String get activityPublishedNew => 'פרסמתי מתכון חדש';

  @override
  String activityFrom(String name) {
    return 'מהמתכון של $name';
  }

  @override
  String activityPhotoAlt(String title, String name) {
    return '$title, כמו שיצא אצל $name';
  }

  @override
  String activityPhotoAltSomeone(String title) {
    return '$title, כמו שיצא במטבח של מישהו';
  }

  @override
  String get activityEmptyFollowing => 'עוד שקט אצל מי שאתם עוקבים אחריו';

  @override
  String get activityEmptyFollowingBody =>
      'עקבו אחרי אנשים שאוהבים לבשל כמוכם, ומה שהם מכינים יופיע כאן.';

  @override
  String get activityEmptyEveryone => 'המטבח עוד שקט';

  @override
  String get activityEmptyEveryoneBody => 'כשמישהו יכין מתכון, יפרסם או יגיב, זה יופיע כאן.';

  @override
  String get activitySignInForFollowing =>
      'התחברו כדי לראות גם מה מכינים האנשים שאתם עוקבים אחריהם.';

  @override
  String get activityVisibility => 'מי רואה מה בישלתי';

  @override
  String get activityVisibilityHint =>
      'ב„מה מבשלים” מופיע מה הכנתם, פרסמתם או הגבתם. הבחירה חלה גם על מה שכבר עשיתם. בדף המתכון עצמו השם שלכם מופיע תמיד ליד מה שכתבתם.';

  @override
  String get visibilityFollowers => 'רק מי שעוקב אחריי';

  @override
  String get visibilityFollowersHint => 'עם השם שלי. כך זה מוגדר אם לא בוחרים אחרת.';

  @override
  String get visibilityPublic => 'כולם';

  @override
  String get visibilityPublicHint => 'עם השם שלי, גם אצל מי שלא עוקב אחריי.';

  @override
  String get visibilityAnonymous => 'כולם, בלי שם';

  @override
  String get visibilityAnonymousHint =>
      'יופיע „מישהו הכין…”. אצל מי שעוקב אחריי זה לא יופיע בכלל, כדי שלא יזהו אותי.';

  @override
  String get activityToday => 'היום';

  @override
  String get activityYesterday => 'אתמול';

  @override
  String get activityChatStart => 'זו תחילת השיחה';

  @override
  String get activityHowToPost => 'בישלתם משהו? לחצו על „הכנתי!” בעמוד המתכון, וזה יופיע כאן.';

  @override
  String get activityOpenChat => 'לכל השיחה';

  @override
  String get activityGroupName => 'What\'s cooking?';

  @override
  String get activityGroupFollowing => 'מהאנשים שבמעקב · לחצו לפרטים';

  @override
  String get activityGroupEveryone => 'מכל קריספי · לחצו לפרטים';

  @override
  String get activityGroupInfo => 'פרטי השיחה';

  @override
  String get activityGroupKind => 'שיחה קבוצתית של כל מי שמבשל בקריספי';

  @override
  String get activityActionNew => 'מתכון חדש';

  @override
  String get activityActionSearch => 'חיפוש';

  @override
  String get activityActionVisibility => 'הנראות שלי';

  @override
  String get activityActionSignIn => 'התחברות';

  @override
  String get activityAboutTitle => 'מה רואים כאן';

  @override
  String get activityAboutBody =>
      'מה אנשים מכינים, מפרסמים וכותבים בקריספי, כהודעות בשיחה אחת. ההודעה החדשה ביותר למטה, ולחיצה על מתכון בהודעה פותחת אותו.';

  @override
  String get activityJoinTitle => 'איך מופיעים בשיחה';

  @override
  String get activityJoinCooked =>
      'פותחים „הכינו את זה” בעמוד של מתכון שהכנתם ושולחים „הכנתי!”. אפשר להוסיף תמונה ומילה.';

  @override
  String get activityJoinPublish => 'מפרסמים מתכון חדש.';

  @override
  String get activityJoinComment => 'כותבים תגובה על מתכון.';

  @override
  String get activityShowTitle => 'מה להציג בשיחה';

  @override
  String get activityShowFollowing => 'האנשים שבמעקב';

  @override
  String get activityShowFollowingHint => 'מה שמכינים האנשים שאתם עוקבים אחריהם.';

  @override
  String get activityShowEveryone => 'כל קריספי';

  @override
  String get activityShowEveryoneHint => 'כל מי שבחר להופיע לכולם.';

  @override
  String get activityVisibilityTitle => 'מי רואה אותי בשיחה';

  @override
  String activityVisibilityNow(String value) {
    return 'כרגע: $value';
  }

  @override
  String get activityVisibilityChange => 'שינוי בהגדרות';

  @override
  String get activityJustNow => 'עכשיו';

  @override
  String activityMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'לפני $count דקות',
      one: 'לפני דקה',
    );
    return '$_temp0';
  }

  @override
  String activityHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'לפני $count שעות',
      two: 'לפני שעתיים',
      one: 'לפני שעה',
    );
    return '$_temp0';
  }

  @override
  String activityDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'לפני $count ימים',
      two: 'לפני יומיים',
      one: 'אתמול',
    );
    return '$_temp0';
  }

  @override
  String get timerNotificationChannel => 'טיימרים לבישול';

  @override
  String get inboxTitle => 'התראות';

  @override
  String get inboxOpen => 'התראות';

  @override
  String inboxOpenUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'התראות, $count חדשות',
      one: 'התראות, אחת חדשה',
    );
    return '$_temp0';
  }

  @override
  String get inboxMarkAll => 'סימון הכול כנקרא';

  @override
  String inboxFollow(String name) {
    return '$name התחיל/ה לעקוב אחריך';
  }

  @override
  String inboxLike(String name, String title) {
    return '$name אהב/ה את „$title”';
  }

  @override
  String inboxComment(String name, String title) {
    return '$name הגיב/ה על „$title”';
  }

  @override
  String inboxReply(String name, String title) {
    return '$name ענה/תה לתגובה שלך ב„$title”';
  }

  @override
  String inboxFork(String name, String title) {
    return '$name יצר/ה גרסה של „$title”';
  }

  @override
  String inboxCooked(String name, String title) {
    return '$name בישל/ה את „$title”';
  }

  @override
  String get inboxSystem => 'הודעת מערכת';

  @override
  String get inboxSomeone => 'מישהו';

  @override
  String get inboxAnnouncement => 'עדכון מצוות קריספי';

  @override
  String get inboxUnread => 'לא נקרא';

  @override
  String get inboxEmptyTitle => 'שקט במטבח';

  @override
  String get inboxEmptyBody => 'כשיגיבו, ישמרו או יבשלו מתכון שלכם, תראו את זה כאן.';

  @override
  String get inboxSignedOut => 'התחברו כדי לראות מי הגיב, עקב או בישל מתכון שלכם.';

  @override
  String get shoppingTitle => 'רשימת קניות';

  @override
  String get shoppingOpen => 'רשימת קניות';

  @override
  String get shoppingAdd => 'הוספה לרשימת הקניות';

  @override
  String shoppingAddOne(String item) {
    return 'הוספת $item לרשימת הקניות';
  }

  @override
  String get shoppingAddMissing => 'הוספת מה שחסר לרשימה';

  @override
  String get shoppingAdded => 'נוסף לרשימת הקניות';

  @override
  String shoppingAddedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count פריטים נוספו לרשימת הקניות',
      one: 'פריט אחד נוסף לרשימת הקניות',
    );
    return '$_temp0';
  }

  @override
  String get shoppingAlreadyThere => 'כבר ברשימה';

  @override
  String get shoppingNewItem => 'מה עוד צריך לקנות?';

  @override
  String get shoppingAddItem => 'הוספה';

  @override
  String get shoppingClearChecked => 'הסרת מה שנקנה';

  @override
  String get shoppingClearAll => 'ניקוי הרשימה';

  @override
  String get shoppingClearAllConfirm => 'לנקות את כל רשימת הקניות?';

  @override
  String shoppingRemoveItem(String item) {
    return 'הסרה: $item';
  }

  @override
  String get shoppingView => 'לרשימת הקניות';

  @override
  String get shoppingAddFailed => 'לא הצלחנו להוסיף לרשימה. נסו שוב.';

  @override
  String get shoppingNothingMissing => 'כל המצרכים כבר מסומנים אצלכם, אין מה להוסיף.';

  @override
  String get shoppingAddedState => 'נוסף';

  @override
  String get shoppingFromRecipe => 'מהמתכון';

  @override
  String shoppingAddedOn(String date) {
    return 'נוסף לרשימה $date';
  }

  @override
  String get shoppingOpenRecipe => 'למתכון';

  @override
  String shoppingAboutItem(String item) {
    return 'מאיזה מתכון הגיע $item';
  }

  @override
  String get shoppingSignIn => 'צריך להתחבר כדי לשמור רשימת קניות';

  @override
  String get shoppingEmptyTitle => 'הסל עוד ריק';

  @override
  String get shoppingEmptyBody => 'כתבו למעלה מה צריך לקנות, או הוסיפו מצרכים מתוך מתכון.';

  @override
  String get myRecipes => 'המתכונים שלי';

  @override
  String get myRecipesAll => 'הכול';

  @override
  String get myRecipesPublished => 'פורסמו';

  @override
  String get myRecipesArchived => 'בארכיון';

  @override
  String myRecipesUpdated(String date) {
    return 'עודכן $date';
  }

  @override
  String get statusDraft => 'טיוטה';

  @override
  String get statusPrivate => 'פרטי';

  @override
  String get statusUnlisted => 'לא רשום';

  @override
  String get myRecipesEmptyTitle => 'אין כאן מתכונים עדיין';

  @override
  String get myRecipesEmptyBody => 'גם מתכון פשוט לארוחת ערב הוא התחלה טובה.';

  @override
  String get myRecipesOffline => 'אין חיבור לרשת. אלה הטיוטות שבטלפון.';

  @override
  String get ingredientLinksTitle => 'רכיבים מהרשימה';

  @override
  String get ingredientLinksHint =>
      'לכל מצרך מוצג הרכיב שלו מהרשימה, עם ציור. אם הרכיב לא נכון, אפשר לבחור אחר.';

  @override
  String get ingredientLinksEmpty => 'כשהמצרכים כתובים, יופיע כאן הרכיב של כל אחד מהם.';

  @override
  String get ingredientLinkPending => 'הרכיב ייבחר בשמירה';

  @override
  String get ingredientNotLinked => 'בלי רכיב מהרשימה';

  @override
  String get ingredientLinkChange => 'שינוי';

  @override
  String ingredientLinkLabel(String line, String status) {
    return '$line: $status. לבחור רכיב אחר';
  }

  @override
  String get ingredientPickerTitle => 'איזה רכיב זה?';

  @override
  String get ingredientSearch => 'חיפוש רכיב';

  @override
  String get ingredientNoResults => 'לא מצאנו רכיב כזה ברשימה';

  @override
  String get ingredientSearchFailed => 'החיפוש לא הצליח. כדאי לבדוק את החיבור לרשת ולנסות שוב.';

  @override
  String get ingredientPickNone => 'בלי רכיב מהרשימה';

  @override
  String get ingredientPickNoneHint => 'למשל „ירקות שנשארו במקרר”';

  @override
  String get ingredientPending => 'ממתין לאישור';

  @override
  String ingredientPendingName(String name) {
    return '$name · ממתין לאישור';
  }

  @override
  String ingredientAdd(String name) {
    return 'להוסיף את „$name” כרכיב חדש';
  }

  @override
  String get ingredientAddHint => 'תראו אותו מיד. אחרים יראו אותו אחרי שנאשר.';

  @override
  String get ingredientAddFailed => 'לא הצלחנו להוסיף את הרכיב. נסו שוב.';

  @override
  String get reactionsLabel => 'תגובות באימוג׳י';

  @override
  String get reactionsAdd => 'להגיב באימוג׳י';

  @override
  String reactionsSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count תגובות באימוג׳י',
      one: 'תגובה אחת באימוג׳י',
    );
    return '$_temp0, להגיב';
  }

  @override
  String reactionChip(String name, int count) {
    return '$name: $count';
  }

  @override
  String get reactionHeart => 'לב';

  @override
  String get reactionYum => 'טעים';

  @override
  String get reactionFire => 'אש';

  @override
  String get reactionClap => 'מחיאות כפיים';

  @override
  String get reactionLaugh => 'צחוק';

  @override
  String get reactionWow => 'וואו';

  @override
  String get reportUrgent => 'דחוף: מישהו עלול להיפגע';

  @override
  String get reportUrgentHint => 'הצוות יקבל מייל מיד. כדאי לסמן רק כשבאמת אי אפשר לחכות.';

  @override
  String profileRecipesTab(int count) {
    return 'מתכונים · $count';
  }

  @override
  String profileCollectionsTab(int count) {
    return 'אוספים · $count';
  }

  @override
  String get profileActivityTab => 'פעילות';

  @override
  String get profileMostLoved => 'הכי אהוב';

  @override
  String profileCookedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'הכינו $count פעמים',
      one: 'הכינו פעם אחת',
    );
    return '$_temp0';
  }

  @override
  String profileActivityWho(String visibility) {
    String _temp0 = intl.Intl.selectLogic(visibility, {
      'public': 'כולם רואים את זה',
      'followers': 'רק מי שעוקב אחריך רואה את זה',
      'other': 'כאן רק לך זה מופיע, ובצ׳אט זה מופיע בלי שם',
    });
    return '$_temp0';
  }

  @override
  String get profileActivityChange => 'שינוי';

  @override
  String get profileNoActivity => 'עוד אין כאן פעילות.';

  @override
  String get profileNoActivityMine => 'מה שמבשלים, מפרסמים ומגיבים יופיע כאן.';

  @override
  String profileActivityLockedTitle(String name) {
    return 'הפעילות של $name';
  }

  @override
  String profileActivityLockedBody(String name) {
    return 'רק מי שעוקב אחרי $name רואה מה מתבשל כאן.';
  }
}
