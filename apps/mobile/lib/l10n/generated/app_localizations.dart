import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_he.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('he')];

  /// No description provided for @appName.
  ///
  /// In he, this message translates to:
  /// **'Crispi'**
  String get appName;

  /// No description provided for @tabHome.
  ///
  /// In he, this message translates to:
  /// **'בית'**
  String get tabHome;

  /// No description provided for @tabSearch.
  ///
  /// In he, this message translates to:
  /// **'חיפוש'**
  String get tabSearch;

  /// No description provided for @tabSaved.
  ///
  /// In he, this message translates to:
  /// **'שמורים'**
  String get tabSaved;

  /// No description provided for @tabProfile.
  ///
  /// In he, this message translates to:
  /// **'פרופיל'**
  String get tabProfile;

  /// No description provided for @homeTrending.
  ///
  /// In he, this message translates to:
  /// **'חם עכשיו'**
  String get homeTrending;

  /// No description provided for @homeNewest.
  ///
  /// In he, this message translates to:
  /// **'חדשים'**
  String get homeNewest;

  /// No description provided for @homeFollowing.
  ///
  /// In he, this message translates to:
  /// **'ממי שאתם עוקבים'**
  String get homeFollowing;

  /// No description provided for @homeFollowingEmpty.
  ///
  /// In he, this message translates to:
  /// **'עקבו אחרי בשלנים ואופים, והמתכונים החדשים שלהם יופיעו כאן.'**
  String get homeFollowingEmpty;

  /// No description provided for @greetingMorning.
  ///
  /// In he, this message translates to:
  /// **'בוקר טוב'**
  String get greetingMorning;

  /// No description provided for @greetingNoon.
  ///
  /// In he, this message translates to:
  /// **'צהריים טובים'**
  String get greetingNoon;

  /// No description provided for @greetingEvening.
  ///
  /// In he, this message translates to:
  /// **'ערב טוב'**
  String get greetingEvening;

  /// No description provided for @greetingNight.
  ///
  /// In he, this message translates to:
  /// **'לילה טוב'**
  String get greetingNight;

  /// No description provided for @greetingNamed.
  ///
  /// In he, this message translates to:
  /// **'{greeting}, {name}'**
  String greetingNamed(String greeting, String name);

  /// No description provided for @homeTitle.
  ///
  /// In he, this message translates to:
  /// **'מה מבשלים או אופים היום?'**
  String get homeTitle;

  /// No description provided for @homeSearch.
  ///
  /// In he, this message translates to:
  /// **'מתכון, מצרך או שף'**
  String get homeSearch;

  /// No description provided for @homeSeeAll.
  ///
  /// In he, this message translates to:
  /// **'הכל'**
  String get homeSeeAll;

  /// No description provided for @homeSeeAllLabel.
  ///
  /// In he, this message translates to:
  /// **'כל המתכונים: {section}'**
  String homeSeeAllLabel(String section);

  /// No description provided for @homeQuick.
  ///
  /// In he, this message translates to:
  /// **'מהיר לאמצע השבוע'**
  String get homeQuick;

  /// No description provided for @homeWeek.
  ///
  /// In he, this message translates to:
  /// **'המתכון של השבוע'**
  String get homeWeek;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In he, this message translates to:
  /// **'עוד אין כאן מתכונים'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In he, this message translates to:
  /// **'המתכון הראשון יכול להיות שלכם.'**
  String get homeEmptyBody;

  /// No description provided for @moodQuick.
  ///
  /// In he, this message translates to:
  /// **'חצי שעה וזהו'**
  String get moodQuick;

  /// No description provided for @moodEasy.
  ///
  /// In he, this message translates to:
  /// **'קל להכנה'**
  String get moodEasy;

  /// No description provided for @moodVegetarian.
  ///
  /// In he, this message translates to:
  /// **'צמחוני'**
  String get moodVegetarian;

  /// No description provided for @moodGlutenFree.
  ///
  /// In he, this message translates to:
  /// **'בלי גלוטן'**
  String get moodGlutenFree;

  /// No description provided for @emptyRecipes.
  ///
  /// In he, this message translates to:
  /// **'אין כאן מתכונים עדיין'**
  String get emptyRecipes;

  /// No description provided for @emptyRecipesOwnBody.
  ///
  /// In he, this message translates to:
  /// **'גם מתכון פשוט לארוחת ערב הוא התחלה טובה.'**
  String get emptyRecipesOwnBody;

  /// No description provided for @loadMore.
  ///
  /// In he, this message translates to:
  /// **'טעינת עוד'**
  String get loadMore;

  /// No description provided for @retry.
  ///
  /// In he, this message translates to:
  /// **'נסו שוב'**
  String get retry;

  /// No description provided for @errorGeneric.
  ///
  /// In he, this message translates to:
  /// **'משהו השתבש. בדקו את החיבור ונסו שוב.'**
  String get errorGeneric;

  /// No description provided for @searchHint.
  ///
  /// In he, this message translates to:
  /// **'מתכון, מצרך או תגית'**
  String get searchHint;

  /// No description provided for @searchEmpty.
  ///
  /// In he, this message translates to:
  /// **'לא מצאנו מתכון כזה'**
  String get searchEmpty;

  /// No description provided for @searchEmptyBody.
  ///
  /// In he, this message translates to:
  /// **'נסו מילים אחרות או פחות סינונים.'**
  String get searchEmptyBody;

  /// No description provided for @minutes.
  ///
  /// In he, this message translates to:
  /// **'{count} דק׳'**
  String minutes(int count);

  /// No description provided for @byAuthor.
  ///
  /// In he, this message translates to:
  /// **'מאת {name}'**
  String byAuthor(String name);

  /// No description provided for @ingredients.
  ///
  /// In he, this message translates to:
  /// **'מצרכים'**
  String get ingredients;

  /// No description provided for @steps.
  ///
  /// In he, this message translates to:
  /// **'אופן ההכנה'**
  String get steps;

  /// No description provided for @tips.
  ///
  /// In he, this message translates to:
  /// **'טיפים'**
  String get tips;

  /// No description provided for @servings.
  ///
  /// In he, this message translates to:
  /// **'מנות'**
  String get servings;

  /// No description provided for @servingsCount.
  ///
  /// In he, this message translates to:
  /// **'{count} מנות'**
  String servingsCount(String count);

  /// No description provided for @decreaseServings.
  ///
  /// In he, this message translates to:
  /// **'פחות מנות'**
  String get decreaseServings;

  /// No description provided for @increaseServings.
  ///
  /// In he, this message translates to:
  /// **'יותר מנות'**
  String get increaseServings;

  /// No description provided for @optional.
  ///
  /// In he, this message translates to:
  /// **'לא חובה'**
  String get optional;

  /// No description provided for @stepNumber.
  ///
  /// In he, this message translates to:
  /// **'שלב {number}'**
  String stepNumber(int number);

  /// No description provided for @stepOf.
  ///
  /// In he, this message translates to:
  /// **'שלב {current} מתוך {total}'**
  String stepOf(int current, int total);

  /// No description provided for @stepPhoto.
  ///
  /// In he, this message translates to:
  /// **'תמונה ל{step}'**
  String stepPhoto(String step);

  /// No description provided for @playStepVideo.
  ///
  /// In he, this message translates to:
  /// **'הפעלת הסרטון של {step}'**
  String playStepVideo(String step);

  /// No description provided for @videoLength.
  ///
  /// In he, this message translates to:
  /// **'סרטון · {time}'**
  String videoLength(String time);

  /// No description provided for @closeVideo.
  ///
  /// In he, this message translates to:
  /// **'סגירת הסרטון'**
  String get closeVideo;

  /// No description provided for @pauseVideo.
  ///
  /// In he, this message translates to:
  /// **'השהיה'**
  String get pauseVideo;

  /// No description provided for @resumeVideo.
  ///
  /// In he, this message translates to:
  /// **'המשך'**
  String get resumeVideo;

  /// No description provided for @videoFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לנגן את הסרטון. כדאי לבדוק את החיבור ולנסות שוב.'**
  String get videoFailed;

  /// No description provided for @startCooking.
  ///
  /// In he, this message translates to:
  /// **'מתחילים להכין'**
  String get startCooking;

  /// No description provided for @recipePrep.
  ///
  /// In he, this message translates to:
  /// **'הכנה'**
  String get recipePrep;

  /// No description provided for @recipeCook.
  ///
  /// In he, this message translates to:
  /// **'בישול/אפייה'**
  String get recipeCook;

  /// No description provided for @recipeTotal.
  ///
  /// In he, this message translates to:
  /// **'סה״כ'**
  String get recipeTotal;

  /// No description provided for @recipeDifficulty.
  ///
  /// In he, this message translates to:
  /// **'קושי'**
  String get recipeDifficulty;

  /// No description provided for @recipeServings.
  ///
  /// In he, this message translates to:
  /// **'מנות'**
  String get recipeServings;

  /// Label under the recipe's total time in the facts card
  ///
  /// In he, this message translates to:
  /// **'זמן כולל'**
  String get recipeTotalTime;

  /// Time in a recipe that is neither prep nor cooking, such as rising or chilling
  ///
  /// In he, this message translates to:
  /// **'המתנה'**
  String get recipeWait;

  /// Screen-reader label for the bar that splits the total time
  ///
  /// In he, this message translates to:
  /// **'חלוקת הזמן: {parts}'**
  String recipeTimeSplit(String parts);

  /// Under the author, for a recipe that is not a version of another
  ///
  /// In he, this message translates to:
  /// **'מתכון מקורי'**
  String get recipeOriginal;

  /// Heading above the rating stars at the end of a recipe
  ///
  /// In he, this message translates to:
  /// **'הכנתם? איך יצא?'**
  String get rateTitle;

  /// No description provided for @recipeView.
  ///
  /// In he, this message translates to:
  /// **'מה להציג'**
  String get recipeView;

  /// No description provided for @stepsTab.
  ///
  /// In he, this message translates to:
  /// **'שלבים · {count}'**
  String stepsTab(int count);

  /// No description provided for @checkedCount.
  ///
  /// In he, this message translates to:
  /// **'{checked} מתוך {total} מוכנים'**
  String checkedCount(int checked, int total);

  /// No description provided for @clearChecks.
  ///
  /// In he, this message translates to:
  /// **'ניקוי סימונים'**
  String get clearChecks;

  /// No description provided for @copyLink.
  ///
  /// In he, this message translates to:
  /// **'העתקת קישור'**
  String get copyLink;

  /// No description provided for @recipeFork.
  ///
  /// In he, this message translates to:
  /// **'גרסה משלי'**
  String get recipeFork;

  /// No description provided for @recipeForkHint.
  ///
  /// In he, this message translates to:
  /// **'יוצר טיוטה פרטית שלך מהמתכון הזה'**
  String get recipeForkHint;

  /// No description provided for @recipeForking.
  ///
  /// In he, this message translates to:
  /// **'יוצר עותק…'**
  String get recipeForking;

  /// No description provided for @recipeForkOf.
  ///
  /// In he, this message translates to:
  /// **'גרסה של {title} מאת {name}'**
  String recipeForkOf(String title, String name);

  /// No description provided for @recipeForkOfGone.
  ///
  /// In he, this message translates to:
  /// **'גרסה של מתכון שכבר לא זמין'**
  String get recipeForkOfGone;

  /// No description provided for @recipeForksCount.
  ///
  /// In he, this message translates to:
  /// **'{count, plural, =1{גרסה אחת} other{{count} גרסאות}}'**
  String recipeForksCount(int count);

  /// No description provided for @linkCopied.
  ///
  /// In he, this message translates to:
  /// **'הקישור הועתק'**
  String get linkCopied;

  /// No description provided for @like.
  ///
  /// In he, this message translates to:
  /// **'לייק'**
  String get like;

  /// No description provided for @liked.
  ///
  /// In he, this message translates to:
  /// **'אהבתי'**
  String get liked;

  /// No description provided for @save.
  ///
  /// In he, this message translates to:
  /// **'שמירה'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In he, this message translates to:
  /// **'נשמר'**
  String get saved;

  /// No description provided for @signInToAct.
  ///
  /// In he, this message translates to:
  /// **'צריך להתחבר כדי לעשות את זה'**
  String get signInToAct;

  /// No description provided for @signIn.
  ///
  /// In he, this message translates to:
  /// **'התחברות'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In he, this message translates to:
  /// **'הרשמה'**
  String get signUp;

  /// No description provided for @signOut.
  ///
  /// In he, this message translates to:
  /// **'התנתקות'**
  String get signOut;

  /// No description provided for @email.
  ///
  /// In he, this message translates to:
  /// **'אימייל'**
  String get email;

  /// No description provided for @emailOrUsername.
  ///
  /// In he, this message translates to:
  /// **'אימייל או שם משתמש'**
  String get emailOrUsername;

  /// No description provided for @username.
  ///
  /// In he, this message translates to:
  /// **'שם משתמש'**
  String get username;

  /// No description provided for @usernameHint.
  ///
  /// In he, this message translates to:
  /// **'3 עד 30 תווים: אותיות באנגלית, ספרות וקו תחתון. אפשר להתחבר איתו, והוא גם הכתובת של הפרופיל שלכם.'**
  String get usernameHint;

  /// No description provided for @handleTaken.
  ///
  /// In he, this message translates to:
  /// **'שם המשתמש הזה תפוס. נסו שם אחר.'**
  String get handleTaken;

  /// No description provided for @invalidHandle.
  ///
  /// In he, this message translates to:
  /// **'אפשר להשתמש רק באותיות באנגלית, ספרות וקו תחתון, 3 עד 30 תווים.'**
  String get invalidHandle;

  /// No description provided for @password.
  ///
  /// In he, this message translates to:
  /// **'סיסמה'**
  String get password;

  /// No description provided for @displayName.
  ///
  /// In he, this message translates to:
  /// **'שם לתצוגה'**
  String get displayName;

  /// No description provided for @passwordHint.
  ///
  /// In he, this message translates to:
  /// **'לפחות 10 תווים'**
  String get passwordHint;

  /// No description provided for @noAccount.
  ///
  /// In he, this message translates to:
  /// **'אין לך חשבון? להרשמה'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In he, this message translates to:
  /// **'כבר יש לך חשבון? להתחברות'**
  String get haveAccount;

  /// No description provided for @forgotLink.
  ///
  /// In he, this message translates to:
  /// **'שכחתם סיסמה?'**
  String get forgotLink;

  /// No description provided for @forgotTitle.
  ///
  /// In he, this message translates to:
  /// **'איפוס סיסמה'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In he, this message translates to:
  /// **'נשלח אליכם קישור לבחירת סיסמה חדשה.'**
  String get forgotSubtitle;

  /// No description provided for @forgotSubmit.
  ///
  /// In he, this message translates to:
  /// **'שליחת קישור'**
  String get forgotSubmit;

  /// No description provided for @forgotSent.
  ///
  /// In he, this message translates to:
  /// **'אם קיים חשבון עם הכתובת הזו, שלחנו אליו קישור. הקישור תקף לשעה.'**
  String get forgotSent;

  /// No description provided for @backToSignIn.
  ///
  /// In he, this message translates to:
  /// **'חזרה להתחברות'**
  String get backToSignIn;

  /// No description provided for @verifyBanner.
  ///
  /// In he, this message translates to:
  /// **'אמתו את כתובת המייל כדי לפרסם מתכונים ולהגיב.'**
  String get verifyBanner;

  /// No description provided for @verifyResend.
  ///
  /// In he, this message translates to:
  /// **'שליחה מחדש'**
  String get verifyResend;

  /// No description provided for @verifyResent.
  ///
  /// In he, this message translates to:
  /// **'שלחנו קישור חדש.'**
  String get verifyResent;

  /// No description provided for @invalidCredentials.
  ///
  /// In he, this message translates to:
  /// **'האימייל, שם המשתמש או הסיסמה לא נכונים.'**
  String get invalidCredentials;

  /// No description provided for @emailTaken.
  ///
  /// In he, this message translates to:
  /// **'כבר יש חשבון עם האימייל הזה.'**
  String get emailTaken;

  /// No description provided for @invalidEmail.
  ///
  /// In he, this message translates to:
  /// **'כתובת האימייל לא נראית תקינה.'**
  String get invalidEmail;

  /// No description provided for @invalidDisplayName.
  ///
  /// In he, this message translates to:
  /// **'השם לתצוגה יכול להכיל עד 60 תווים.'**
  String get invalidDisplayName;

  /// No description provided for @tooManyAttempts.
  ///
  /// In he, this message translates to:
  /// **'יותר מדי ניסיונות. נסו שוב בעוד כמה דקות.'**
  String get tooManyAttempts;

  /// No description provided for @signInTitle.
  ///
  /// In he, this message translates to:
  /// **'ברוכים השבים'**
  String get signInTitle;

  /// No description provided for @signUpTitle.
  ///
  /// In he, this message translates to:
  /// **'מצטרפים לקריספי'**
  String get signUpTitle;

  /// No description provided for @continueWithGoogle.
  ///
  /// In he, this message translates to:
  /// **'המשך עם Google'**
  String get continueWithGoogle;

  /// No description provided for @orEmail.
  ///
  /// In he, this message translates to:
  /// **'או עם אימייל'**
  String get orEmail;

  /// No description provided for @legalNote.
  ///
  /// In he, this message translates to:
  /// **'כשאתם יוצרים חשבון, אתם מסכימים לתנאי השימוש ומאשרים שקראתם את מדיניות הפרטיות.'**
  String get legalNote;

  /// No description provided for @termsOfUse.
  ///
  /// In he, this message translates to:
  /// **'תנאי השימוש'**
  String get termsOfUse;

  /// No description provided for @privacyPolicy.
  ///
  /// In he, this message translates to:
  /// **'מדיניות הפרטיות'**
  String get privacyPolicy;

  /// No description provided for @linkOpenFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לפתוח את הדף. אפשר לקרוא אותו באתר של קריספי.'**
  String get linkOpenFailed;

  /// No description provided for @googleSignInFailed.
  ///
  /// In he, this message translates to:
  /// **'ההתחברות עם Google לא הצליחה. נסו שוב.'**
  String get googleSignInFailed;

  /// No description provided for @googleSignInIncomplete.
  ///
  /// In he, this message translates to:
  /// **'ההתחברות עם Google לא הושלמה. אפשר לנסות שוב או להיכנס עם אימייל.'**
  String get googleSignInIncomplete;

  /// No description provided for @googleEmailRequired.
  ///
  /// In he, this message translates to:
  /// **'חשבון ה-Google לא שיתף כתובת מייל מאומתת, ולכן אי אפשר להתחבר איתו.'**
  String get googleEmailRequired;

  /// No description provided for @googleUnavailable.
  ///
  /// In he, this message translates to:
  /// **'ההתחברות עם Google לא זמינה כרגע. אפשר להתחבר עם אימייל.'**
  String get googleUnavailable;

  /// No description provided for @profileSignedOut.
  ///
  /// In he, this message translates to:
  /// **'התחברו כדי לשמור מתכונים ולעקוב אחרי מבשלים ואופים.'**
  String get profileSignedOut;

  /// No description provided for @savedEmpty.
  ///
  /// In he, this message translates to:
  /// **'הספר עוד ריק'**
  String get savedEmpty;

  /// No description provided for @savedEmptyBody.
  ///
  /// In he, this message translates to:
  /// **'לחצו על „שמירה” במתכון שאהבתם, והוא יחכה לכם כאן.'**
  String get savedEmptyBody;

  /// No description provided for @savedSignedOut.
  ///
  /// In he, this message translates to:
  /// **'התחברו כדי לראות את המתכונים ששמרתם.'**
  String get savedSignedOut;

  /// No description provided for @recipesCount.
  ///
  /// In he, this message translates to:
  /// **'{count} מתכונים'**
  String recipesCount(int count);

  /// No description provided for @followersCount.
  ///
  /// In he, this message translates to:
  /// **'{count} עוקבים'**
  String followersCount(int count);

  /// No description provided for @cookExit.
  ///
  /// In he, this message translates to:
  /// **'יציאה ממצב שף'**
  String get cookExit;

  /// No description provided for @cookTextBigger.
  ///
  /// In he, this message translates to:
  /// **'הגדלת הטקסט'**
  String get cookTextBigger;

  /// No description provided for @cookTextSmaller.
  ///
  /// In he, this message translates to:
  /// **'הקטנת הטקסט'**
  String get cookTextSmaller;

  /// No description provided for @cookNext.
  ///
  /// In he, this message translates to:
  /// **'הבא'**
  String get cookNext;

  /// No description provided for @cookPrevious.
  ///
  /// In he, this message translates to:
  /// **'הקודם'**
  String get cookPrevious;

  /// No description provided for @cookDone.
  ///
  /// In he, this message translates to:
  /// **'בתיאבון!'**
  String get cookDone;

  /// No description provided for @cookDoneBody.
  ///
  /// In he, this message translates to:
  /// **'סיימתם את כל השלבים.'**
  String get cookDoneBody;

  /// No description provided for @cookYouNeed.
  ///
  /// In he, this message translates to:
  /// **'צריך לשלב הזה'**
  String get cookYouNeed;

  /// No description provided for @cookIngredients.
  ///
  /// In he, this message translates to:
  /// **'מצרכים'**
  String get cookIngredients;

  /// No description provided for @timerStart.
  ///
  /// In he, this message translates to:
  /// **'הפעלת טיימר {duration}'**
  String timerStart(String duration);

  /// No description provided for @timerDone.
  ///
  /// In he, this message translates to:
  /// **'הטיימר הסתיים!'**
  String get timerDone;

  /// No description provided for @timerPause.
  ///
  /// In he, this message translates to:
  /// **'השהיה'**
  String get timerPause;

  /// No description provided for @timerResume.
  ///
  /// In he, this message translates to:
  /// **'המשך'**
  String get timerResume;

  /// No description provided for @timerRemove.
  ///
  /// In he, this message translates to:
  /// **'הסרה'**
  String get timerRemove;

  /// No description provided for @timers.
  ///
  /// In he, this message translates to:
  /// **'טיימרים'**
  String get timers;

  /// No description provided for @backToRecipe.
  ///
  /// In he, this message translates to:
  /// **'חזרה למתכון'**
  String get backToRecipe;

  /// No description provided for @searchModeRecipes.
  ///
  /// In he, this message translates to:
  /// **'חיפוש מתכונים'**
  String get searchModeRecipes;

  /// No description provided for @searchModePantry.
  ///
  /// In he, this message translates to:
  /// **'מה יש לי'**
  String get searchModePantry;

  /// No description provided for @filters.
  ///
  /// In he, this message translates to:
  /// **'סינון'**
  String get filters;

  /// No description provided for @filtersCount.
  ///
  /// In he, this message translates to:
  /// **'סינון ({count})'**
  String filtersCount(int count);

  /// No description provided for @filterCategory.
  ///
  /// In he, this message translates to:
  /// **'קטגוריה'**
  String get filterCategory;

  /// No description provided for @filterDiet.
  ///
  /// In he, this message translates to:
  /// **'תזונה'**
  String get filterDiet;

  /// No description provided for @filterDifficulty.
  ///
  /// In he, this message translates to:
  /// **'רמת קושי'**
  String get filterDifficulty;

  /// No description provided for @filterTime.
  ///
  /// In he, this message translates to:
  /// **'זמן הכנה'**
  String get filterTime;

  /// No description provided for @sortBy.
  ///
  /// In he, this message translates to:
  /// **'מיון'**
  String get sortBy;

  /// No description provided for @sortPill.
  ///
  /// In he, this message translates to:
  /// **'מיון: {order}'**
  String sortPill(String order);

  /// No description provided for @sortPopular.
  ///
  /// In he, this message translates to:
  /// **'הכי פופולרי'**
  String get sortPopular;

  /// No description provided for @sortRating.
  ///
  /// In he, this message translates to:
  /// **'הדירוג הגבוה'**
  String get sortRating;

  /// No description provided for @sortQuick.
  ///
  /// In he, this message translates to:
  /// **'הכי מהיר'**
  String get sortQuick;

  /// No description provided for @sortNewest.
  ///
  /// In he, this message translates to:
  /// **'הכי חדש'**
  String get sortNewest;

  /// No description provided for @sortTrending.
  ///
  /// In he, this message translates to:
  /// **'חם עכשיו'**
  String get sortTrending;

  /// No description provided for @loading.
  ///
  /// In he, this message translates to:
  /// **'טוען…'**
  String get loading;

  /// No description provided for @anyOption.
  ///
  /// In he, this message translates to:
  /// **'הכול'**
  String get anyOption;

  /// No description provided for @anyCategory.
  ///
  /// In he, this message translates to:
  /// **'כל הקטגוריות'**
  String get anyCategory;

  /// No description provided for @difficultyEasy.
  ///
  /// In he, this message translates to:
  /// **'קל'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In he, this message translates to:
  /// **'בינוני'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In he, this message translates to:
  /// **'מאתגר'**
  String get difficultyHard;

  /// No description provided for @upTo.
  ///
  /// In he, this message translates to:
  /// **'עד {duration}'**
  String upTo(String duration);

  /// No description provided for @hours.
  ///
  /// In he, this message translates to:
  /// **'{count, plural, =1{שעה} =2{שעתיים} other{{count} שעות}}'**
  String hours(int count);

  /// No description provided for @hoursAndMinutes.
  ///
  /// In he, this message translates to:
  /// **'{hours} ו־{minutes} דק׳'**
  String hoursAndMinutes(String hours, int minutes);

  /// No description provided for @filterTimeHint.
  ///
  /// In he, this message translates to:
  /// **'רק זמן העבודה עצמה, בלי ההמתנה באמצע.'**
  String get filterTimeHint;

  /// No description provided for @clearFilters.
  ///
  /// In he, this message translates to:
  /// **'ניקוי'**
  String get clearFilters;

  /// No description provided for @showResults.
  ///
  /// In he, this message translates to:
  /// **'הצגת תוצאות'**
  String get showResults;

  /// No description provided for @removeFilter.
  ///
  /// In he, this message translates to:
  /// **'הסרת {name}'**
  String removeFilter(String name);

  /// No description provided for @pantryHint.
  ///
  /// In he, this message translates to:
  /// **'עגבניות, קמח, ביצים'**
  String get pantryHint;

  /// No description provided for @pantryIntro.
  ///
  /// In he, this message translates to:
  /// **'כתבו מה יש לכם במטבח, מופרד בפסיקים, ונמצא מה אפשר לבשל או לאפות.'**
  String get pantryIntro;

  /// No description provided for @pantryUses.
  ///
  /// In he, this message translates to:
  /// **'משתמש ב: {items}'**
  String pantryUses(String items);

  /// No description provided for @pantryMissingNone.
  ///
  /// In he, this message translates to:
  /// **'יש לכם הכול'**
  String get pantryMissingNone;

  /// No description provided for @pantryMissing.
  ///
  /// In he, this message translates to:
  /// **'{count, plural, =1{חסר מצרך אחד} other{חסרים {count} מצרכים}}'**
  String pantryMissing(int count);

  /// No description provided for @pantryNone.
  ///
  /// In he, this message translates to:
  /// **'לא מצאנו מתכון עם המצרכים האלה.'**
  String get pantryNone;

  /// No description provided for @timerInClock.
  ///
  /// In he, this message translates to:
  /// **'הטיימר נוסף גם לשעון של הטלפון, ויצלצל גם אם האפליקציה סגורה.'**
  String get timerInClock;

  /// No description provided for @drafts.
  ///
  /// In he, this message translates to:
  /// **'טיוטות'**
  String get drafts;

  /// No description provided for @draftsEmptyTitle.
  ///
  /// In he, this message translates to:
  /// **'עוד אין טיוטות'**
  String get draftsEmptyTitle;

  /// No description provided for @draftsEmpty.
  ///
  /// In he, this message translates to:
  /// **'מתכון חדש נשמר כאן גם בלי חיבור לרשת.'**
  String get draftsEmpty;

  /// No description provided for @draftUntitled.
  ///
  /// In he, this message translates to:
  /// **'מתכון בלי שם'**
  String get draftUntitled;

  /// No description provided for @newRecipe.
  ///
  /// In he, this message translates to:
  /// **'מתכון חדש'**
  String get newRecipe;

  /// No description provided for @editRecipe.
  ///
  /// In he, this message translates to:
  /// **'עריכה'**
  String get editRecipe;

  /// No description provided for @editorTitle.
  ///
  /// In he, this message translates to:
  /// **'שם המתכון'**
  String get editorTitle;

  /// No description provided for @editorDescription.
  ///
  /// In he, this message translates to:
  /// **'תיאור קצר'**
  String get editorDescription;

  /// No description provided for @editorLanguage.
  ///
  /// In he, this message translates to:
  /// **'שפת המתכון'**
  String get editorLanguage;

  /// No description provided for @coverPhoto.
  ///
  /// In he, this message translates to:
  /// **'תמונת המתכון'**
  String get coverPhoto;

  /// No description provided for @coverEmpty.
  ///
  /// In he, this message translates to:
  /// **'תמונה אחת טובה של המנה עוזרת לאחרים לבחור במתכון'**
  String get coverEmpty;

  /// No description provided for @coverAlt.
  ///
  /// In he, this message translates to:
  /// **'תמונת המתכון'**
  String get coverAlt;

  /// No description provided for @coverAdd.
  ///
  /// In he, this message translates to:
  /// **'הוספת תמונה'**
  String get coverAdd;

  /// No description provided for @coverChange.
  ///
  /// In he, this message translates to:
  /// **'החלפת התמונה'**
  String get coverChange;

  /// No description provided for @coverRemove.
  ///
  /// In he, this message translates to:
  /// **'הסרת התמונה'**
  String get coverRemove;

  /// No description provided for @cropCover.
  ///
  /// In he, this message translates to:
  /// **'מיקום התמונה'**
  String get cropCover;

  /// No description provided for @languageHe.
  ///
  /// In he, this message translates to:
  /// **'עברית'**
  String get languageHe;

  /// No description provided for @languageEn.
  ///
  /// In he, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @editorServings.
  ///
  /// In he, this message translates to:
  /// **'כמות'**
  String get editorServings;

  /// No description provided for @editorServingsUnit.
  ///
  /// In he, this message translates to:
  /// **'יחידה (מנות, עוגיות…)'**
  String get editorServingsUnit;

  /// No description provided for @editorPrep.
  ///
  /// In he, this message translates to:
  /// **'הכנה (דק׳)'**
  String get editorPrep;

  /// No description provided for @editorCook.
  ///
  /// In he, this message translates to:
  /// **'בישול או אפייה (דק׳)'**
  String get editorCook;

  /// No description provided for @editorRest.
  ///
  /// In he, this message translates to:
  /// **'המתנה (דק׳)'**
  String get editorRest;

  /// No description provided for @editorIngredientsHint.
  ///
  /// In he, this message translates to:
  /// **'מצרך בכל שורה. שורה שמסתיימת בנקודתיים פותחת חלק, למשל ״לרוטב:״'**
  String get editorIngredientsHint;

  /// No description provided for @editorStepsHint.
  ///
  /// In he, this message translates to:
  /// **'שלב בכל שורה. שורה שמסתיימת בנקודתיים פותחת חלק.'**
  String get editorStepsHint;

  /// No description provided for @syncSynced.
  ///
  /// In he, this message translates to:
  /// **'נשמר'**
  String get syncSynced;

  /// No description provided for @syncPending.
  ///
  /// In he, this message translates to:
  /// **'נשמר במכשיר, ממתין לשליחה'**
  String get syncPending;

  /// No description provided for @syncConflict.
  ///
  /// In he, this message translates to:
  /// **'המתכון השתנה במכשיר אחר. איזו גרסה לשמור?'**
  String get syncConflict;

  /// No description provided for @syncFailed.
  ///
  /// In he, this message translates to:
  /// **'השרת לא קיבל את השינויים. עריכה נוספת תנסה שוב.'**
  String get syncFailed;

  /// No description provided for @syncNotReady.
  ///
  /// In he, this message translates to:
  /// **'חסרים פרטים לפרסום: שם, מצרכים ושלבים.'**
  String get syncNotReady;

  /// No description provided for @syncEmailNotVerified.
  ///
  /// In he, this message translates to:
  /// **'צריך לאמת את כתובת המייל לפני פרסום.'**
  String get syncEmailNotVerified;

  /// No description provided for @keepMine.
  ///
  /// In he, this message translates to:
  /// **'להשאיר את שלי'**
  String get keepMine;

  /// No description provided for @loadTheirs.
  ///
  /// In he, this message translates to:
  /// **'לטעון מהשרת'**
  String get loadTheirs;

  /// No description provided for @publish.
  ///
  /// In he, this message translates to:
  /// **'פרסום'**
  String get publish;

  /// No description provided for @publishQueued.
  ///
  /// In he, this message translates to:
  /// **'הפרסום יישלח כשהרשת תחזור.'**
  String get publishQueued;

  /// No description provided for @published.
  ///
  /// In he, this message translates to:
  /// **'פורסם'**
  String get published;

  /// No description provided for @deleteDraft.
  ///
  /// In he, this message translates to:
  /// **'מחיקת הטיוטה'**
  String get deleteDraft;

  /// No description provided for @deleteDraftConfirm.
  ///
  /// In he, this message translates to:
  /// **'למחוק את הטיוטה? אי אפשר לבטל את זה.'**
  String get deleteDraftConfirm;

  /// No description provided for @cancel.
  ///
  /// In he, this message translates to:
  /// **'ביטול'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In he, this message translates to:
  /// **'מחיקה'**
  String get delete;

  /// No description provided for @editorOffline.
  ///
  /// In he, this message translates to:
  /// **'אין חיבור לרשת, ואין עותק של המתכון במכשיר.'**
  String get editorOffline;

  /// No description provided for @offlineCopy.
  ///
  /// In he, this message translates to:
  /// **'אין חיבור לרשת. מוצג העותק השמור במכשיר.'**
  String get offlineCopy;

  /// No description provided for @comments.
  ///
  /// In he, this message translates to:
  /// **'תגובות'**
  String get comments;

  /// No description provided for @commentsWithCount.
  ///
  /// In he, this message translates to:
  /// **'תגובות ({count})'**
  String commentsWithCount(int count);

  /// No description provided for @cookedThis.
  ///
  /// In he, this message translates to:
  /// **'הכינו את זה'**
  String get cookedThis;

  /// No description provided for @cookedWithCount.
  ///
  /// In he, this message translates to:
  /// **'הכינו את זה ({count})'**
  String cookedWithCount(int count);

  /// No description provided for @addToCollection.
  ///
  /// In he, this message translates to:
  /// **'הוספה לאוסף'**
  String get addToCollection;

  /// No description provided for @newCollection.
  ///
  /// In he, this message translates to:
  /// **'אוסף חדש'**
  String get newCollection;

  /// No description provided for @newCollectionHint.
  ///
  /// In he, this message translates to:
  /// **'שם האוסף'**
  String get newCollectionHint;

  /// No description provided for @collectionsTab.
  ///
  /// In he, this message translates to:
  /// **'אוספים'**
  String get collectionsTab;

  /// No description provided for @collectionsEmpty.
  ///
  /// In he, this message translates to:
  /// **'אין לך אוספים עדיין'**
  String get collectionsEmpty;

  /// No description provided for @collectionsEmptyBody.
  ///
  /// In he, this message translates to:
  /// **'אוסף שומר מתכונים לפי נושא, כמו ארוחות שישי או אפייה. אפשר לפתוח אחד כאן או מכל מתכון.'**
  String get collectionsEmptyBody;

  /// No description provided for @collectionCount.
  ///
  /// In he, this message translates to:
  /// **'{count, plural, =0{ריק} =1{מתכון אחד} other{{count} מתכונים}}'**
  String collectionCount(int count);

  /// No description provided for @collectionPublic.
  ///
  /// In he, this message translates to:
  /// **'ציבורי'**
  String get collectionPublic;

  /// No description provided for @collectionPrivate.
  ///
  /// In he, this message translates to:
  /// **'פרטי'**
  String get collectionPrivate;

  /// No description provided for @collectionMakePublic.
  ///
  /// In he, this message translates to:
  /// **'הפיכה לציבורי'**
  String get collectionMakePublic;

  /// No description provided for @collectionMakePrivate.
  ///
  /// In he, this message translates to:
  /// **'הפיכה לפרטי'**
  String get collectionMakePrivate;

  /// No description provided for @collectionRename.
  ///
  /// In he, this message translates to:
  /// **'שינוי שם'**
  String get collectionRename;

  /// No description provided for @collectionSave.
  ///
  /// In he, this message translates to:
  /// **'שמירה'**
  String get collectionSave;

  /// No description provided for @collectionDelete.
  ///
  /// In he, this message translates to:
  /// **'מחיקת האוסף'**
  String get collectionDelete;

  /// No description provided for @collectionDeleteConfirm.
  ///
  /// In he, this message translates to:
  /// **'למחוק את האוסף? המתכונים עצמם לא יימחקו.'**
  String get collectionDeleteConfirm;

  /// No description provided for @collectionDeleted.
  ///
  /// In he, this message translates to:
  /// **'האוסף נמחק.'**
  String get collectionDeleted;

  /// No description provided for @collectionEmpty.
  ///
  /// In he, this message translates to:
  /// **'האוסף ריק'**
  String get collectionEmpty;

  /// No description provided for @collectionEmptyBody.
  ///
  /// In he, this message translates to:
  /// **'אפשר להוסיף מתכונים לאוסף מהכפתור \"הוספה לאוסף\" בכל מתכון.'**
  String get collectionEmptyBody;

  /// No description provided for @collectionMenu.
  ///
  /// In he, this message translates to:
  /// **'פעולות על האוסף'**
  String get collectionMenu;

  /// No description provided for @collectionMissing.
  ///
  /// In he, this message translates to:
  /// **'האוסף הזה לא קיים או שהוא פרטי.'**
  String get collectionMissing;

  /// No description provided for @create.
  ///
  /// In he, this message translates to:
  /// **'יצירה'**
  String get create;

  /// No description provided for @commentHint.
  ///
  /// In he, this message translates to:
  /// **'כתבו תגובה…'**
  String get commentHint;

  /// No description provided for @replyingTo.
  ///
  /// In he, this message translates to:
  /// **'תשובה ל{name}'**
  String replyingTo(String name);

  /// No description provided for @reply.
  ///
  /// In he, this message translates to:
  /// **'תשובה'**
  String get reply;

  /// No description provided for @send.
  ///
  /// In he, this message translates to:
  /// **'שליחה'**
  String get send;

  /// No description provided for @deleteComment.
  ///
  /// In he, this message translates to:
  /// **'מחיקת התגובה'**
  String get deleteComment;

  /// No description provided for @deleteCommentConfirm.
  ///
  /// In he, this message translates to:
  /// **'למחוק את התגובה?'**
  String get deleteCommentConfirm;

  /// No description provided for @recipeAuthorBadge.
  ///
  /// In he, this message translates to:
  /// **'כותב/ת המתכון'**
  String get recipeAuthorBadge;

  /// No description provided for @pinned.
  ///
  /// In he, this message translates to:
  /// **'נעוץ'**
  String get pinned;

  /// No description provided for @edited.
  ///
  /// In he, this message translates to:
  /// **'נערך'**
  String get edited;

  /// No description provided for @editComment.
  ///
  /// In he, this message translates to:
  /// **'עריכה'**
  String get editComment;

  /// No description provided for @editCommentLabel.
  ///
  /// In he, this message translates to:
  /// **'עריכת התגובה'**
  String get editCommentLabel;

  /// No description provided for @pinComment.
  ///
  /// In he, this message translates to:
  /// **'הצמדה'**
  String get pinComment;

  /// No description provided for @unpinComment.
  ///
  /// In he, this message translates to:
  /// **'ביטול הצמדה'**
  String get unpinComment;

  /// No description provided for @deleteCooked.
  ///
  /// In he, this message translates to:
  /// **'מחיקת הפוסט'**
  String get deleteCooked;

  /// No description provided for @deleteCookedConfirm.
  ///
  /// In he, this message translates to:
  /// **'למחוק את הפוסט \"בישלתי\"?'**
  String get deleteCookedConfirm;

  /// No description provided for @noComments.
  ///
  /// In he, this message translates to:
  /// **'עוד אין תגובות'**
  String get noComments;

  /// No description provided for @noCommentsBody.
  ///
  /// In he, this message translates to:
  /// **'אפשר לשאול כאן שאלה או לספר איך יצא לכם.'**
  String get noCommentsBody;

  /// No description provided for @cookedNotePlaceholder.
  ///
  /// In he, this message translates to:
  /// **'ספרו מה יצא, מה שיניתם, טיפ למי שיכין אחריכם…'**
  String get cookedNotePlaceholder;

  /// No description provided for @cookedAddPhoto.
  ///
  /// In he, this message translates to:
  /// **'הוספת תמונה'**
  String get cookedAddPhoto;

  /// No description provided for @cookedMorePhoto.
  ///
  /// In he, this message translates to:
  /// **'עוד תמונה'**
  String get cookedMorePhoto;

  /// No description provided for @cookedPhotoN.
  ///
  /// In he, this message translates to:
  /// **'תמונה {n}'**
  String cookedPhotoN(int n);

  /// No description provided for @cookedRemovePhoto.
  ///
  /// In he, this message translates to:
  /// **'הסרת תמונה {n}'**
  String cookedRemovePhoto(int n);

  /// No description provided for @cookedUploading.
  ///
  /// In he, this message translates to:
  /// **'מעלה תמונה {n} מתוך {total}…'**
  String cookedUploading(int n, int total);

  /// No description provided for @cookedSharing.
  ///
  /// In he, this message translates to:
  /// **'משתף…'**
  String get cookedSharing;

  /// No description provided for @cookedTags.
  ///
  /// In he, this message translates to:
  /// **'תגיות מהירות'**
  String get cookedTags;

  /// No description provided for @cookedTagChanged.
  ///
  /// In he, this message translates to:
  /// **'שיניתי משהו'**
  String get cookedTagChanged;

  /// No description provided for @cookedTagEasy.
  ///
  /// In he, this message translates to:
  /// **'יצא קל'**
  String get cookedTagEasy;

  /// No description provided for @cookedTagAgain.
  ///
  /// In he, this message translates to:
  /// **'אכין שוב'**
  String get cookedTagAgain;

  /// No description provided for @cookedShare.
  ///
  /// In he, this message translates to:
  /// **'שיתוף ההכנה'**
  String get cookedShare;

  /// No description provided for @cookedThanks.
  ///
  /// In he, this message translates to:
  /// **'איזה כיף! תודה ששיתפתם.'**
  String get cookedThanks;

  /// No description provided for @cookedStars.
  ///
  /// In he, this message translates to:
  /// **'{count} מתוך 5 כוכבים'**
  String cookedStars(int count);

  /// No description provided for @cookedOpenComposer.
  ///
  /// In he, this message translates to:
  /// **'בישלתי את זה!'**
  String get cookedOpenComposer;

  /// No description provided for @noCooked.
  ///
  /// In he, this message translates to:
  /// **'עוד אף אחד לא סיפר שהכין את המתכון.'**
  String get noCooked;

  /// No description provided for @rating.
  ///
  /// In he, this message translates to:
  /// **'דירוג'**
  String get rating;

  /// No description provided for @rateStars.
  ///
  /// In he, this message translates to:
  /// **'{stars} כוכבים'**
  String rateStars(int stars);

  /// No description provided for @ratingSummary.
  ///
  /// In he, this message translates to:
  /// **'{average} מתוך 5 ({count} דירוגים)'**
  String ratingSummary(String average, int count);

  /// No description provided for @noRatings.
  ///
  /// In he, this message translates to:
  /// **'עוד אין דירוגים'**
  String get noRatings;

  /// No description provided for @clearRating.
  ///
  /// In he, this message translates to:
  /// **'הסרת הדירוג שלי'**
  String get clearRating;

  /// No description provided for @follow.
  ///
  /// In he, this message translates to:
  /// **'מעקב'**
  String get follow;

  /// No description provided for @followingState.
  ///
  /// In he, this message translates to:
  /// **'במעקב'**
  String get followingState;

  /// No description provided for @followingCount.
  ///
  /// In he, this message translates to:
  /// **'{count} במעקב'**
  String followingCount(int count);

  /// No description provided for @statRecipes.
  ///
  /// In he, this message translates to:
  /// **'מתכונים'**
  String get statRecipes;

  /// No description provided for @statFollowers.
  ///
  /// In he, this message translates to:
  /// **'עוקבים'**
  String get statFollowers;

  /// No description provided for @statFollowing.
  ///
  /// In he, this message translates to:
  /// **'נעקבים'**
  String get statFollowing;

  /// No description provided for @followsYou.
  ///
  /// In he, this message translates to:
  /// **'עוקב/ת אחריך'**
  String get followsYou;

  /// No description provided for @joinedSince.
  ///
  /// In he, this message translates to:
  /// **'בקריספי מאז {date}'**
  String joinedSince(String date);

  /// No description provided for @shareProfile.
  ///
  /// In he, this message translates to:
  /// **'שיתוף הפרופיל'**
  String get shareProfile;

  /// No description provided for @linkWebsite.
  ///
  /// In he, this message translates to:
  /// **'אתר'**
  String get linkWebsite;

  /// No description provided for @openLinkFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לפתוח את הקישור, אז העתקנו אותו.'**
  String get openLinkFailed;

  /// No description provided for @profileShareText.
  ///
  /// In he, this message translates to:
  /// **'{name} בקריספי: {url}'**
  String profileShareText(String name, String url);

  /// No description provided for @verifiedCreator.
  ///
  /// In he, this message translates to:
  /// **'יוצר/ת מאומת/ת'**
  String get verifiedCreator;

  /// No description provided for @cookResumed.
  ///
  /// In he, this message translates to:
  /// **'ממשיכים מהמקום שבו עצרתם.'**
  String get cookResumed;

  /// No description provided for @cookStartOver.
  ///
  /// In he, this message translates to:
  /// **'מההתחלה'**
  String get cookStartOver;

  /// No description provided for @deleteAccount.
  ///
  /// In he, this message translates to:
  /// **'מחיקת החשבון'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In he, this message translates to:
  /// **'למחוק את החשבון? הפרופיל והמתכונים שלכם ייעלמו מיד, והפרטים האישיים יימחקו תוך 30 יום. אי אפשר לבטל את זה.'**
  String get deleteAccountConfirm;

  /// No description provided for @accountDeleted.
  ///
  /// In he, this message translates to:
  /// **'החשבון נמחק.'**
  String get accountDeleted;

  /// No description provided for @updateReady.
  ///
  /// In he, this message translates to:
  /// **'גרסה חדשה של קריספי מחכה להתקנה. האפליקציה תיסגר ותיפתח מחדש.'**
  String get updateReady;

  /// No description provided for @updateInstall.
  ///
  /// In he, this message translates to:
  /// **'להתקין'**
  String get updateInstall;

  /// No description provided for @moreActions.
  ///
  /// In he, this message translates to:
  /// **'עוד פעולות'**
  String get moreActions;

  /// No description provided for @report.
  ///
  /// In he, this message translates to:
  /// **'דיווח'**
  String get report;

  /// No description provided for @reportRecipe.
  ///
  /// In he, this message translates to:
  /// **'דיווח על המתכון'**
  String get reportRecipe;

  /// No description provided for @reportUser.
  ///
  /// In he, this message translates to:
  /// **'דיווח על המשתמש'**
  String get reportUser;

  /// No description provided for @reportTitle.
  ///
  /// In he, this message translates to:
  /// **'דיווח על תוכן'**
  String get reportTitle;

  /// No description provided for @reportReason.
  ///
  /// In he, this message translates to:
  /// **'סיבה'**
  String get reportReason;

  /// No description provided for @reportSpam.
  ///
  /// In he, this message translates to:
  /// **'ספאם'**
  String get reportSpam;

  /// No description provided for @reportAbuse.
  ///
  /// In he, this message translates to:
  /// **'פוגעני'**
  String get reportAbuse;

  /// No description provided for @reportCopyright.
  ///
  /// In he, this message translates to:
  /// **'זכויות יוצרים'**
  String get reportCopyright;

  /// No description provided for @reportDangerous.
  ///
  /// In he, this message translates to:
  /// **'מסוכן'**
  String get reportDangerous;

  /// No description provided for @reportNsfw.
  ///
  /// In he, this message translates to:
  /// **'לא הולם'**
  String get reportNsfw;

  /// No description provided for @reportOther.
  ///
  /// In he, this message translates to:
  /// **'אחר'**
  String get reportOther;

  /// No description provided for @reportDetails.
  ///
  /// In he, this message translates to:
  /// **'פרטים (לא חובה)'**
  String get reportDetails;

  /// No description provided for @reportSubmit.
  ///
  /// In he, this message translates to:
  /// **'שליחת דיווח'**
  String get reportSubmit;

  /// No description provided for @reportThanks.
  ///
  /// In he, this message translates to:
  /// **'תודה, הדיווח התקבל ויטופל.'**
  String get reportThanks;

  /// No description provided for @block.
  ///
  /// In he, this message translates to:
  /// **'חסימה'**
  String get block;

  /// No description provided for @unblock.
  ///
  /// In he, this message translates to:
  /// **'ביטול חסימה'**
  String get unblock;

  /// No description provided for @blockConfirm.
  ///
  /// In he, this message translates to:
  /// **'לחסום את המשתמש? לא תראו את התוכן שלו והוא לא יראה את שלכם.'**
  String get blockConfirm;

  /// No description provided for @blockedNotice.
  ///
  /// In he, this message translates to:
  /// **'המשתמש חסום. אפשר לבטל את החסימה מהתפריט.'**
  String get blockedNotice;

  /// No description provided for @settings.
  ///
  /// In he, this message translates to:
  /// **'הגדרות חשבון'**
  String get settings;

  /// No description provided for @notificationsTitle.
  ///
  /// In he, this message translates to:
  /// **'התראות'**
  String get notificationsTitle;

  /// No description provided for @pushThisPhone.
  ///
  /// In he, this message translates to:
  /// **'התראות בטלפון הזה'**
  String get pushThisPhone;

  /// No description provided for @pushThisPhoneHint.
  ///
  /// In he, this message translates to:
  /// **'נעדכן כשמישהו מגיב, עוקב או מבשל מתכון שלכם, גם כשהאפליקציה סגורה.'**
  String get pushThisPhoneHint;

  /// No description provided for @pushBlocked.
  ///
  /// In he, this message translates to:
  /// **'הטלפון חוסם התראות מהאפליקציה. אפשר לאשר אותן בהגדרות של אנדרואיד ולסמן כאן שוב.'**
  String get pushBlocked;

  /// No description provided for @pushTypes.
  ///
  /// In he, this message translates to:
  /// **'על מה לקבל התראות'**
  String get pushTypes;

  /// No description provided for @pushTypesHint.
  ///
  /// In he, this message translates to:
  /// **'הבחירה חלה על כל הטלפונים והדפדפנים שבהם הפעלתם התראות.'**
  String get pushTypesHint;

  /// No description provided for @pushTypesFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לטעון את ההגדרות. בדקו את החיבור ונסו שוב.'**
  String get pushTypesFailed;

  /// No description provided for @notifyFollow.
  ///
  /// In he, this message translates to:
  /// **'מישהו התחיל לעקוב אחריי'**
  String get notifyFollow;

  /// No description provided for @notifyLike.
  ///
  /// In he, this message translates to:
  /// **'לייק למתכון שלי'**
  String get notifyLike;

  /// No description provided for @notifyComment.
  ///
  /// In he, this message translates to:
  /// **'תגובה על מתכון שלי'**
  String get notifyComment;

  /// No description provided for @notifyReply.
  ///
  /// In he, this message translates to:
  /// **'תשובה לתגובה שלי'**
  String get notifyReply;

  /// No description provided for @notifyMention.
  ///
  /// In he, this message translates to:
  /// **'אזכור שלי'**
  String get notifyMention;

  /// No description provided for @notifyFork.
  ///
  /// In he, this message translates to:
  /// **'גרסה חדשה של מתכון שלי'**
  String get notifyFork;

  /// No description provided for @notifyCooked.
  ///
  /// In he, this message translates to:
  /// **'מישהו בישל מתכון שלי'**
  String get notifyCooked;

  /// No description provided for @pushChannelName.
  ///
  /// In he, this message translates to:
  /// **'התראות'**
  String get pushChannelName;

  /// No description provided for @pushChannelDescription.
  ///
  /// In he, this message translates to:
  /// **'תגובות, עוקבים חדשים ומי שבישל מתכון שלכם'**
  String get pushChannelDescription;

  /// No description provided for @pushOpen.
  ///
  /// In he, this message translates to:
  /// **'פתיחה'**
  String get pushOpen;

  /// No description provided for @appearance.
  ///
  /// In he, this message translates to:
  /// **'מראה'**
  String get appearance;

  /// No description provided for @themeLight.
  ///
  /// In he, this message translates to:
  /// **'בהיר'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In he, this message translates to:
  /// **'כהה'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In he, this message translates to:
  /// **'אוטומטי'**
  String get themeSystem;

  /// No description provided for @units.
  ///
  /// In he, this message translates to:
  /// **'יחידות מידה'**
  String get units;

  /// No description provided for @unitsMetric.
  ///
  /// In he, this message translates to:
  /// **'מטרי'**
  String get unitsMetric;

  /// No description provided for @unitsImperial.
  ///
  /// In he, this message translates to:
  /// **'אמריקאי'**
  String get unitsImperial;

  /// No description provided for @unitsMetricExamples.
  ///
  /// In he, this message translates to:
  /// **'כמויות במתכונים יוצגו בגרמים, במיליליטרים ובמעלות צלזיוס.'**
  String get unitsMetricExamples;

  /// No description provided for @unitsImperialExamples.
  ///
  /// In he, this message translates to:
  /// **'כמויות במתכונים יוצגו בכוסות, באונקיות ובמעלות פרנהייט.'**
  String get unitsImperialExamples;

  /// No description provided for @welcomeTitle.
  ///
  /// In he, this message translates to:
  /// **'ברוכים הבאים לקריספי'**
  String get welcomeTitle;

  /// No description provided for @welcomeIntro.
  ///
  /// In he, this message translates to:
  /// **'כמה החלטות קטנות, ואפשר להתחיל לבשל. הכול ניתן לשינוי אחר כך בהגדרות.'**
  String get welcomeIntro;

  /// No description provided for @welcomePushOn.
  ///
  /// In he, this message translates to:
  /// **'לקבל התראות בטלפון הזה'**
  String get welcomePushOn;

  /// No description provided for @welcomeEmailTitle.
  ///
  /// In he, this message translates to:
  /// **'מיילים'**
  String get welcomeEmailTitle;

  /// No description provided for @welcomeEmailReplies.
  ///
  /// In he, this message translates to:
  /// **'מייל כשמגיבים על מתכון שלי או עונים לי'**
  String get welcomeEmailReplies;

  /// No description provided for @welcomeTeamTitle.
  ///
  /// In he, this message translates to:
  /// **'עדכונים מאיתנו'**
  String get welcomeTeamTitle;

  /// No description provided for @welcomeTeamHint.
  ///
  /// In he, this message translates to:
  /// **'מדי פעם נספר על דברים חדשים באתר ובאפליקציה.'**
  String get welcomeTeamHint;

  /// No description provided for @welcomeTeamPush.
  ///
  /// In he, this message translates to:
  /// **'בהתראה לטלפון'**
  String get welcomeTeamPush;

  /// No description provided for @welcomeTeamEmail.
  ///
  /// In he, this message translates to:
  /// **'במייל'**
  String get welcomeTeamEmail;

  /// No description provided for @welcomeActivityHint.
  ///
  /// In he, this message translates to:
  /// **'כשאתם מבשלים, מפרסמים או מגיבים, זה יכול להופיע ב„מה מבשלים”.'**
  String get welcomeActivityHint;

  /// No description provided for @welcomeSave.
  ///
  /// In he, this message translates to:
  /// **'שמירה והמשך'**
  String get welcomeSave;

  /// No description provided for @welcomeSkip.
  ///
  /// In he, this message translates to:
  /// **'דילוג, אחליט אחר כך'**
  String get welcomeSkip;

  /// No description provided for @welcomeSaveFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לשמור. אפשר לנסות שוב או לדלג.'**
  String get welcomeSaveFailed;

  /// No description provided for @browseSimilar.
  ///
  /// In he, this message translates to:
  /// **'קטגוריות של המתכון'**
  String get browseSimilar;

  /// No description provided for @themeSystemHint.
  ///
  /// In he, this message translates to:
  /// **'במצב אוטומטי הצבעים מתחלפים לבד לפי הגדרות הטלפון.'**
  String get themeSystemHint;

  /// No description provided for @account.
  ///
  /// In he, this message translates to:
  /// **'חשבון'**
  String get account;

  /// No description provided for @close.
  ///
  /// In he, this message translates to:
  /// **'סגירה'**
  String get close;

  /// No description provided for @signInWith.
  ///
  /// In he, this message translates to:
  /// **'מתחברים עם'**
  String get signInWith;

  /// No description provided for @methodPassword.
  ///
  /// In he, this message translates to:
  /// **'אימייל וסיסמה'**
  String get methodPassword;

  /// No description provided for @methodGoogle.
  ///
  /// In he, this message translates to:
  /// **'Google'**
  String get methodGoogle;

  /// No description provided for @methodApple.
  ///
  /// In he, this message translates to:
  /// **'Apple'**
  String get methodApple;

  /// No description provided for @changePassword.
  ///
  /// In he, this message translates to:
  /// **'שינוי סיסמה'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In he, this message translates to:
  /// **'הסיסמה הנוכחית'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In he, this message translates to:
  /// **'סיסמה חדשה'**
  String get newPassword;

  /// No description provided for @passwordChanged.
  ///
  /// In he, this message translates to:
  /// **'הסיסמה עודכנה.'**
  String get passwordChanged;

  /// No description provided for @invalidPassword.
  ///
  /// In he, this message translates to:
  /// **'הסיסמה הנוכחית שגויה.'**
  String get invalidPassword;

  /// No description provided for @passwordBreached.
  ///
  /// In he, this message translates to:
  /// **'הסיסמה הזו נחשפה בדליפת מידע. בחרו סיסמה אחרת.'**
  String get passwordBreached;

  /// No description provided for @passwordTooShort.
  ///
  /// In he, this message translates to:
  /// **'צריך לפחות 10 תווים.'**
  String get passwordTooShort;

  /// No description provided for @noPassword.
  ///
  /// In he, this message translates to:
  /// **'לחשבון הזה אין סיסמה. אפשר להגדיר אחת באתר, דרך ״שכחתי סיסמה״ במסך ההתחברות.'**
  String get noPassword;

  /// No description provided for @showPassword.
  ///
  /// In he, this message translates to:
  /// **'הצגת הסיסמה'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In he, this message translates to:
  /// **'הסתרת הסיסמה'**
  String get hidePassword;

  /// No description provided for @editProfile.
  ///
  /// In he, this message translates to:
  /// **'עריכת פרופיל'**
  String get editProfile;

  /// No description provided for @profileIntro.
  ///
  /// In he, this message translates to:
  /// **'מה שאחרים רואים בעמוד שלכם ולצד המתכונים שאתם משתפים.'**
  String get profileIntro;

  /// No description provided for @viewProfile.
  ///
  /// In he, this message translates to:
  /// **'לעמוד הפרופיל'**
  String get viewProfile;

  /// No description provided for @avatarHint.
  ///
  /// In he, this message translates to:
  /// **'כך תופיעו ליד המתכונים והתגובות שלכם.'**
  String get avatarHint;

  /// No description provided for @profilePhotos.
  ///
  /// In he, this message translates to:
  /// **'תמונות'**
  String get profilePhotos;

  /// No description provided for @avatarPhotoAdd.
  ///
  /// In he, this message translates to:
  /// **'העלאת תמונת פרופיל'**
  String get avatarPhotoAdd;

  /// No description provided for @avatarPhotoChange.
  ///
  /// In he, this message translates to:
  /// **'החלפת התמונה'**
  String get avatarPhotoChange;

  /// No description provided for @avatarPhotoRemove.
  ///
  /// In he, this message translates to:
  /// **'הסרת התמונה'**
  String get avatarPhotoRemove;

  /// No description provided for @avatarPhotoSaved.
  ///
  /// In he, this message translates to:
  /// **'תמונת הפרופיל נשמרה.'**
  String get avatarPhotoSaved;

  /// No description provided for @avatarPhotoRemoved.
  ///
  /// In he, this message translates to:
  /// **'תמונת הפרופיל הוסרה.'**
  String get avatarPhotoRemoved;

  /// No description provided for @bannerEmpty.
  ///
  /// In he, this message translates to:
  /// **'כאן תופיע תמונה רחבה בראש העמוד שלכם'**
  String get bannerEmpty;

  /// No description provided for @bannerAlt.
  ///
  /// In he, this message translates to:
  /// **'הבאנר בראש עמוד הפרופיל'**
  String get bannerAlt;

  /// No description provided for @bannerAdd.
  ///
  /// In he, this message translates to:
  /// **'הוספת באנר'**
  String get bannerAdd;

  /// No description provided for @bannerChange.
  ///
  /// In he, this message translates to:
  /// **'החלפת הבאנר'**
  String get bannerChange;

  /// No description provided for @bannerRemove.
  ///
  /// In he, this message translates to:
  /// **'הסרת הבאנר'**
  String get bannerRemove;

  /// No description provided for @bannerSaved.
  ///
  /// In he, this message translates to:
  /// **'הבאנר נשמר.'**
  String get bannerSaved;

  /// No description provided for @bannerRemoved.
  ///
  /// In he, this message translates to:
  /// **'הבאנר הוסר.'**
  String get bannerRemoved;

  /// No description provided for @photoUploading.
  ///
  /// In he, this message translates to:
  /// **'מעלים את התמונה…'**
  String get photoUploading;

  /// No description provided for @photoFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לשמור את התמונה. אפשר לנסות שוב.'**
  String get photoFailed;

  /// No description provided for @cropAvatar.
  ///
  /// In he, this message translates to:
  /// **'מיקום תמונת הפרופיל'**
  String get cropAvatar;

  /// No description provided for @cropBanner.
  ///
  /// In he, this message translates to:
  /// **'מיקום הבאנר'**
  String get cropBanner;

  /// No description provided for @cropHint.
  ///
  /// In he, this message translates to:
  /// **'גררו כדי למקם, וצבטו או השתמשו בפס כדי להגדיל.'**
  String get cropHint;

  /// No description provided for @cropFrame.
  ///
  /// In he, this message translates to:
  /// **'אזור חיתוך. גררו כדי להזיז וצבטו כדי להגדיל'**
  String get cropFrame;

  /// No description provided for @cropZoom.
  ///
  /// In he, this message translates to:
  /// **'הגדלה'**
  String get cropZoom;

  /// No description provided for @cropSave.
  ///
  /// In he, this message translates to:
  /// **'שמירה'**
  String get cropSave;

  /// No description provided for @cropFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו לפתוח את התמונה. אפשר לבחור תמונה אחרת.'**
  String get cropFailed;

  /// No description provided for @avatarDrawing.
  ///
  /// In he, this message translates to:
  /// **'הציור שלכם'**
  String get avatarDrawing;

  /// No description provided for @avatarDrawingHint.
  ///
  /// In he, this message translates to:
  /// **'הציור מופיע ליד השם שלכם כשאין תמונת פרופיל.'**
  String get avatarDrawingHint;

  /// No description provided for @avatarPot.
  ///
  /// In he, this message translates to:
  /// **'סיר'**
  String get avatarPot;

  /// No description provided for @avatarWhisk.
  ///
  /// In he, this message translates to:
  /// **'מטרפה'**
  String get avatarWhisk;

  /// No description provided for @avatarRollingPin.
  ///
  /// In he, this message translates to:
  /// **'מערוך'**
  String get avatarRollingPin;

  /// No description provided for @avatarBread.
  ///
  /// In he, this message translates to:
  /// **'לחם'**
  String get avatarBread;

  /// No description provided for @avatarCookie.
  ///
  /// In he, this message translates to:
  /// **'עוגייה'**
  String get avatarCookie;

  /// No description provided for @avatarEgg.
  ///
  /// In he, this message translates to:
  /// **'ביצה'**
  String get avatarEgg;

  /// No description provided for @avatarMug.
  ///
  /// In he, this message translates to:
  /// **'ספל'**
  String get avatarMug;

  /// No description provided for @avatarSpoon.
  ///
  /// In he, this message translates to:
  /// **'כף'**
  String get avatarSpoon;

  /// No description provided for @avatarCupcake.
  ///
  /// In he, this message translates to:
  /// **'קאפקייק'**
  String get avatarCupcake;

  /// No description provided for @avatarPan.
  ///
  /// In he, this message translates to:
  /// **'מחבת'**
  String get avatarPan;

  /// No description provided for @bio.
  ///
  /// In he, this message translates to:
  /// **'כמה מילים עליכם'**
  String get bio;

  /// No description provided for @bioHint.
  ///
  /// In he, this message translates to:
  /// **'מופיע בעמוד הפרופיל. עד 500 תווים.'**
  String get bioHint;

  /// No description provided for @profileSaved.
  ///
  /// In he, this message translates to:
  /// **'הפרופיל עודכן.'**
  String get profileSaved;

  /// No description provided for @displayNameRequired.
  ///
  /// In he, this message translates to:
  /// **'צריך שם לתצוגה.'**
  String get displayNameRequired;

  /// No description provided for @signedInAs.
  ///
  /// In he, this message translates to:
  /// **'מחובר/ת בתור'**
  String get signedInAs;

  /// No description provided for @stepTime.
  ///
  /// In he, this message translates to:
  /// **'{kind}: {time}'**
  String stepTime(String kind, String time);

  /// No description provided for @stepTimePrep.
  ///
  /// In he, this message translates to:
  /// **'עבודה'**
  String get stepTimePrep;

  /// No description provided for @stepTimeCook.
  ///
  /// In he, this message translates to:
  /// **'בישול או אפייה'**
  String get stepTimeCook;

  /// No description provided for @stepTimeRest.
  ///
  /// In he, this message translates to:
  /// **'המתנה'**
  String get stepTimeRest;

  /// No description provided for @stepMediaTitle.
  ///
  /// In he, this message translates to:
  /// **'תמונות וסרטונים לשלבים'**
  String get stepMediaTitle;

  /// No description provided for @stepMediaHint.
  ///
  /// In he, this message translates to:
  /// **'שלב שקשה להסביר במילים? אפשר להוסיף לו תמונה, או סרטון של עד דקה.'**
  String get stepMediaHint;

  /// No description provided for @stepMediaEmpty.
  ///
  /// In he, this message translates to:
  /// **'כשהשלבים כתובים, אפשר להוסיף כאן תמונה או סרטון לכל אחד מהם.'**
  String get stepMediaEmpty;

  /// No description provided for @stepMediaAddPhoto.
  ///
  /// In he, this message translates to:
  /// **'הוספת תמונה ל{step}'**
  String stepMediaAddPhoto(String step);

  /// No description provided for @stepMediaAddVideo.
  ///
  /// In he, this message translates to:
  /// **'הוספת סרטון ל{step}'**
  String stepMediaAddVideo(String step);

  /// No description provided for @stepMediaRemove.
  ///
  /// In he, this message translates to:
  /// **'הסרת התמונה או הסרטון מ{step}'**
  String stepMediaRemove(String step);

  /// No description provided for @stepMediaUploading.
  ///
  /// In he, this message translates to:
  /// **'מעלים את התמונה…'**
  String get stepMediaUploading;

  /// No description provided for @stepVideoPreparing.
  ///
  /// In he, this message translates to:
  /// **'מעלים ומכינים את הסרטון…'**
  String get stepVideoPreparing;

  /// No description provided for @stepVideoTooBig.
  ///
  /// In he, this message translates to:
  /// **'הסרטון גדול מדי. אפשר לבחור סרטון של עד 100MB ועד דקה.'**
  String get stepVideoTooBig;

  /// No description provided for @stepVideoUnsupported.
  ///
  /// In he, this message translates to:
  /// **'את הסוג הזה של סרטון אי אפשר להעלות. אפשר לבחור קובץ MP4, MOV או WebM.'**
  String get stepVideoUnsupported;

  /// No description provided for @stepVideoFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו להעלות את הסרטון. אם הוא ארוך מדקה, כדאי לקצר אותו ולנסות שוב.'**
  String get stepVideoFailed;

  /// No description provided for @cropStepPhoto.
  ///
  /// In he, this message translates to:
  /// **'מיקום התמונה בשלב'**
  String get cropStepPhoto;

  /// No description provided for @bookDevice.
  ///
  /// In he, this message translates to:
  /// **'בטלפון'**
  String get bookDevice;

  /// No description provided for @bookCloudSaved.
  ///
  /// In he, this message translates to:
  /// **'שמורים'**
  String get bookCloudSaved;

  /// No description provided for @bookEmptyTitle.
  ///
  /// In he, this message translates to:
  /// **'עוד אין כאן מתכונים'**
  String get bookEmptyTitle;

  /// No description provided for @bookEmptyBody.
  ///
  /// In he, this message translates to:
  /// **'כתבו מתכון משלכם, או שמרו לכאן מתכון שאהבתם בקריספי. הכול נשמר בטלפון ונפתח גם בלי אינטרנט.'**
  String get bookEmptyBody;

  /// No description provided for @bookSearchHint.
  ///
  /// In he, this message translates to:
  /// **'חיפוש בספר'**
  String get bookSearchHint;

  /// No description provided for @bookNoMatches.
  ///
  /// In he, this message translates to:
  /// **'לא מצאנו בספר מתכון כזה'**
  String get bookNoMatches;

  /// No description provided for @bookOnDevice.
  ///
  /// In he, this message translates to:
  /// **'שמור בטלפון, נפתח גם בלי אינטרנט'**
  String get bookOnDevice;

  /// No description provided for @bookCopyOf.
  ///
  /// In he, this message translates to:
  /// **'העותק שלך מהמתכון של {name}'**
  String bookCopyOf(String name);

  /// No description provided for @bookYourRecipe.
  ///
  /// In he, this message translates to:
  /// **'המתכון שלך'**
  String get bookYourRecipe;

  /// No description provided for @bookSave.
  ///
  /// In he, this message translates to:
  /// **'שמירה לספר בטלפון'**
  String get bookSave;

  /// No description provided for @bookOpen.
  ///
  /// In he, this message translates to:
  /// **'פתיחה מהספר בטלפון'**
  String get bookOpen;

  /// No description provided for @bookSavedToast.
  ///
  /// In he, this message translates to:
  /// **'המתכון נשמר בספר שלך בטלפון'**
  String get bookSavedToast;

  /// No description provided for @bookSavedOpen.
  ///
  /// In he, this message translates to:
  /// **'לפתוח'**
  String get bookSavedOpen;

  /// No description provided for @bookEditorSaved.
  ///
  /// In he, this message translates to:
  /// **'נשמר בטלפון'**
  String get bookEditorSaved;

  /// No description provided for @bookDelete.
  ///
  /// In he, this message translates to:
  /// **'מחיקה מהספר'**
  String get bookDelete;

  /// No description provided for @bookDeleteConfirm.
  ///
  /// In he, this message translates to:
  /// **'למחוק את המתכון מהספר שבטלפון? אי אפשר לשחזר אותו אחר כך.'**
  String get bookDeleteConfirm;

  /// No description provided for @bookPublish.
  ///
  /// In he, this message translates to:
  /// **'פרסום בקריספי'**
  String get bookPublish;

  /// No description provided for @bookPublishNote.
  ///
  /// In he, this message translates to:
  /// **'פתחנו טיוטה לפרסום. המתכון נשאר גם בספר שלך.'**
  String get bookPublishNote;

  /// No description provided for @bookStepsHint.
  ///
  /// In he, this message translates to:
  /// **'שלב בכל שורה. שורה שמסתיימת בנקודתיים פותחת חלק. זמן כמו ״20 דקות״ יהפוך לטיימר במצב שף.'**
  String get bookStepsHint;

  /// No description provided for @bookPhotoAdd.
  ///
  /// In he, this message translates to:
  /// **'הוספת תמונה'**
  String get bookPhotoAdd;

  /// No description provided for @bookPhotoChange.
  ///
  /// In he, this message translates to:
  /// **'החלפת תמונה'**
  String get bookPhotoChange;

  /// No description provided for @bookPhotoRemove.
  ///
  /// In he, this message translates to:
  /// **'הסרת התמונה'**
  String get bookPhotoRemove;

  /// No description provided for @bookPhotoTitle.
  ///
  /// In he, this message translates to:
  /// **'תמונת המתכון'**
  String get bookPhotoTitle;

  /// No description provided for @bookOffline.
  ///
  /// In he, this message translates to:
  /// **'אין חיבור לרשת. הספר שלך בטלפון פתוח גם עכשיו.'**
  String get bookOffline;

  /// No description provided for @bookOfflineAction.
  ///
  /// In he, this message translates to:
  /// **'לספר שלי'**
  String get bookOfflineAction;

  /// No description provided for @bookMissing.
  ///
  /// In he, this message translates to:
  /// **'המתכון כבר לא נמצא בספר.'**
  String get bookMissing;

  /// No description provided for @bookDone.
  ///
  /// In he, this message translates to:
  /// **'סיום'**
  String get bookDone;

  /// No description provided for @activityTitle.
  ///
  /// In he, this message translates to:
  /// **'מה מבשלים'**
  String get activityTitle;

  /// No description provided for @activityIntro.
  ///
  /// In he, this message translates to:
  /// **'מה אנשים הכינו, פרסמו וכתבו לאחרונה.'**
  String get activityIntro;

  /// No description provided for @activityFollowing.
  ///
  /// In he, this message translates to:
  /// **'במעקב'**
  String get activityFollowing;

  /// No description provided for @activityEveryone.
  ///
  /// In he, this message translates to:
  /// **'כולם'**
  String get activityEveryone;

  /// No description provided for @activitySomeone.
  ///
  /// In he, this message translates to:
  /// **'מישהו'**
  String get activitySomeone;

  /// No description provided for @activityMadeItNow.
  ///
  /// In he, this message translates to:
  /// **'הכנתי את זה עכשיו'**
  String get activityMadeItNow;

  /// No description provided for @activityPublished.
  ///
  /// In he, this message translates to:
  /// **'פרסמתי מתכון חדש:'**
  String get activityPublished;

  /// No description provided for @activityPublishedNew.
  ///
  /// In he, this message translates to:
  /// **'פרסמתי מתכון חדש'**
  String get activityPublishedNew;

  /// No description provided for @activityFrom.
  ///
  /// In he, this message translates to:
  /// **'מהמתכון של {name}'**
  String activityFrom(String name);

  /// No description provided for @activityPhotoAlt.
  ///
  /// In he, this message translates to:
  /// **'{title}, כמו שיצא אצל {name}'**
  String activityPhotoAlt(String title, String name);

  /// No description provided for @activityPhotoAltSomeone.
  ///
  /// In he, this message translates to:
  /// **'{title}, כמו שיצא במטבח של מישהו'**
  String activityPhotoAltSomeone(String title);

  /// No description provided for @activityEmptyFollowing.
  ///
  /// In he, this message translates to:
  /// **'עוד שקט אצל מי שאתם עוקבים אחריו'**
  String get activityEmptyFollowing;

  /// No description provided for @activityEmptyFollowingBody.
  ///
  /// In he, this message translates to:
  /// **'עקבו אחרי אנשים שאוהבים לבשל כמוכם, ומה שהם מכינים יופיע כאן.'**
  String get activityEmptyFollowingBody;

  /// No description provided for @activityEmptyEveryone.
  ///
  /// In he, this message translates to:
  /// **'המטבח עוד שקט'**
  String get activityEmptyEveryone;

  /// No description provided for @activityEmptyEveryoneBody.
  ///
  /// In he, this message translates to:
  /// **'כשמישהו יכין מתכון, יפרסם או יגיב, זה יופיע כאן.'**
  String get activityEmptyEveryoneBody;

  /// No description provided for @activitySignInForFollowing.
  ///
  /// In he, this message translates to:
  /// **'התחברו כדי לראות גם מה מכינים האנשים שאתם עוקבים אחריהם.'**
  String get activitySignInForFollowing;

  /// No description provided for @activityVisibility.
  ///
  /// In he, this message translates to:
  /// **'מי רואה מה בישלתי'**
  String get activityVisibility;

  /// No description provided for @activityVisibilityHint.
  ///
  /// In he, this message translates to:
  /// **'ב„מה מבשלים” מופיע מה הכנתם, פרסמתם או הגבתם. הבחירה חלה גם על מה שכבר עשיתם. בדף המתכון עצמו השם שלכם מופיע תמיד ליד מה שכתבתם.'**
  String get activityVisibilityHint;

  /// No description provided for @visibilityFollowers.
  ///
  /// In he, this message translates to:
  /// **'רק מי שעוקב אחריי'**
  String get visibilityFollowers;

  /// No description provided for @visibilityFollowersHint.
  ///
  /// In he, this message translates to:
  /// **'עם השם שלי. כך זה מוגדר אם לא בוחרים אחרת.'**
  String get visibilityFollowersHint;

  /// No description provided for @visibilityPublic.
  ///
  /// In he, this message translates to:
  /// **'כולם'**
  String get visibilityPublic;

  /// No description provided for @visibilityPublicHint.
  ///
  /// In he, this message translates to:
  /// **'עם השם שלי, גם אצל מי שלא עוקב אחריי.'**
  String get visibilityPublicHint;

  /// No description provided for @visibilityAnonymous.
  ///
  /// In he, this message translates to:
  /// **'כולם, בלי שם'**
  String get visibilityAnonymous;

  /// No description provided for @visibilityAnonymousHint.
  ///
  /// In he, this message translates to:
  /// **'יופיע „מישהו הכין…”. אצל מי שעוקב אחריי זה לא יופיע בכלל, כדי שלא יזהו אותי.'**
  String get visibilityAnonymousHint;

  /// No description provided for @activityToday.
  ///
  /// In he, this message translates to:
  /// **'היום'**
  String get activityToday;

  /// No description provided for @activityYesterday.
  ///
  /// In he, this message translates to:
  /// **'אתמול'**
  String get activityYesterday;

  /// No description provided for @activityChatStart.
  ///
  /// In he, this message translates to:
  /// **'זו תחילת השיחה'**
  String get activityChatStart;

  /// No description provided for @activityHowToPost.
  ///
  /// In he, this message translates to:
  /// **'בישלתם משהו? לחצו על „הכנתי!” בעמוד המתכון, וזה יופיע כאן.'**
  String get activityHowToPost;

  /// No description provided for @activityOpenChat.
  ///
  /// In he, this message translates to:
  /// **'לכל השיחה'**
  String get activityOpenChat;

  /// No description provided for @activityGroupName.
  ///
  /// In he, this message translates to:
  /// **'What\'s cooking?'**
  String get activityGroupName;

  /// No description provided for @activityGroupFollowing.
  ///
  /// In he, this message translates to:
  /// **'מהאנשים שבמעקב · לחצו לפרטים'**
  String get activityGroupFollowing;

  /// No description provided for @activityGroupEveryone.
  ///
  /// In he, this message translates to:
  /// **'מכל קריספי · לחצו לפרטים'**
  String get activityGroupEveryone;

  /// No description provided for @activityGroupInfo.
  ///
  /// In he, this message translates to:
  /// **'פרטי השיחה'**
  String get activityGroupInfo;

  /// No description provided for @activityGroupKind.
  ///
  /// In he, this message translates to:
  /// **'שיחה קבוצתית של כל מי שמבשל בקריספי'**
  String get activityGroupKind;

  /// No description provided for @activityActionNew.
  ///
  /// In he, this message translates to:
  /// **'מתכון חדש'**
  String get activityActionNew;

  /// No description provided for @activityActionSearch.
  ///
  /// In he, this message translates to:
  /// **'חיפוש'**
  String get activityActionSearch;

  /// No description provided for @activityActionVisibility.
  ///
  /// In he, this message translates to:
  /// **'הנראות שלי'**
  String get activityActionVisibility;

  /// No description provided for @activityActionSignIn.
  ///
  /// In he, this message translates to:
  /// **'התחברות'**
  String get activityActionSignIn;

  /// No description provided for @activityAboutTitle.
  ///
  /// In he, this message translates to:
  /// **'מה רואים כאן'**
  String get activityAboutTitle;

  /// No description provided for @activityAboutBody.
  ///
  /// In he, this message translates to:
  /// **'מה אנשים מכינים, מפרסמים וכותבים בקריספי, כהודעות בשיחה אחת. ההודעה החדשה ביותר למטה, ולחיצה על מתכון בהודעה פותחת אותו.'**
  String get activityAboutBody;

  /// No description provided for @activityJoinTitle.
  ///
  /// In he, this message translates to:
  /// **'איך מופיעים בשיחה'**
  String get activityJoinTitle;

  /// No description provided for @activityJoinCooked.
  ///
  /// In he, this message translates to:
  /// **'פותחים „הכינו את זה” בעמוד של מתכון שהכנתם ושולחים „הכנתי!”. אפשר להוסיף תמונה ומילה.'**
  String get activityJoinCooked;

  /// No description provided for @activityJoinPublish.
  ///
  /// In he, this message translates to:
  /// **'מפרסמים מתכון חדש.'**
  String get activityJoinPublish;

  /// No description provided for @activityJoinComment.
  ///
  /// In he, this message translates to:
  /// **'כותבים תגובה על מתכון.'**
  String get activityJoinComment;

  /// No description provided for @activityShowTitle.
  ///
  /// In he, this message translates to:
  /// **'מה להציג בשיחה'**
  String get activityShowTitle;

  /// No description provided for @activityShowFollowing.
  ///
  /// In he, this message translates to:
  /// **'האנשים שבמעקב'**
  String get activityShowFollowing;

  /// No description provided for @activityShowFollowingHint.
  ///
  /// In he, this message translates to:
  /// **'מה שמכינים האנשים שאתם עוקבים אחריהם.'**
  String get activityShowFollowingHint;

  /// No description provided for @activityShowEveryone.
  ///
  /// In he, this message translates to:
  /// **'כל קריספי'**
  String get activityShowEveryone;

  /// No description provided for @activityShowEveryoneHint.
  ///
  /// In he, this message translates to:
  /// **'כל מי שבחר להופיע לכולם.'**
  String get activityShowEveryoneHint;

  /// No description provided for @activityVisibilityTitle.
  ///
  /// In he, this message translates to:
  /// **'מי רואה אותי בשיחה'**
  String get activityVisibilityTitle;

  /// No description provided for @activityVisibilityNow.
  ///
  /// In he, this message translates to:
  /// **'כרגע: {value}'**
  String activityVisibilityNow(String value);

  /// No description provided for @activityVisibilityChange.
  ///
  /// In he, this message translates to:
  /// **'שינוי בהגדרות'**
  String get activityVisibilityChange;

  /// No description provided for @activityJustNow.
  ///
  /// In he, this message translates to:
  /// **'עכשיו'**
  String get activityJustNow;

  /// No description provided for @activityMinutesAgo.
  ///
  /// In he, this message translates to:
  /// **'{count, plural, =1{לפני דקה} other{לפני {count} דקות}}'**
  String activityMinutesAgo(int count);

  /// No description provided for @activityHoursAgo.
  ///
  /// In he, this message translates to:
  /// **'{count, plural, =1{לפני שעה} =2{לפני שעתיים} other{לפני {count} שעות}}'**
  String activityHoursAgo(int count);

  /// No description provided for @activityDaysAgo.
  ///
  /// In he, this message translates to:
  /// **'{count, plural, =1{אתמול} =2{לפני יומיים} other{לפני {count} ימים}}'**
  String activityDaysAgo(int count);

  /// No description provided for @timerNotificationChannel.
  ///
  /// In he, this message translates to:
  /// **'טיימרים לבישול'**
  String get timerNotificationChannel;

  /// No description provided for @inboxTitle.
  ///
  /// In he, this message translates to:
  /// **'התראות'**
  String get inboxTitle;

  /// No description provided for @inboxOpen.
  ///
  /// In he, this message translates to:
  /// **'התראות'**
  String get inboxOpen;

  /// No description provided for @inboxOpenUnread.
  ///
  /// In he, this message translates to:
  /// **'{count, plural, =1{התראות, אחת חדשה} other{התראות, {count} חדשות}}'**
  String inboxOpenUnread(int count);

  /// No description provided for @inboxMarkAll.
  ///
  /// In he, this message translates to:
  /// **'סימון הכול כנקרא'**
  String get inboxMarkAll;

  /// No description provided for @inboxFollow.
  ///
  /// In he, this message translates to:
  /// **'{name} התחיל/ה לעקוב אחריך'**
  String inboxFollow(String name);

  /// No description provided for @inboxLike.
  ///
  /// In he, this message translates to:
  /// **'{name} אהב/ה את „{title}”'**
  String inboxLike(String name, String title);

  /// No description provided for @inboxComment.
  ///
  /// In he, this message translates to:
  /// **'{name} הגיב/ה על „{title}”'**
  String inboxComment(String name, String title);

  /// No description provided for @inboxReply.
  ///
  /// In he, this message translates to:
  /// **'{name} ענה/תה לתגובה שלך ב„{title}”'**
  String inboxReply(String name, String title);

  /// No description provided for @inboxFork.
  ///
  /// In he, this message translates to:
  /// **'{name} יצר/ה גרסה של „{title}”'**
  String inboxFork(String name, String title);

  /// No description provided for @inboxCooked.
  ///
  /// In he, this message translates to:
  /// **'{name} בישל/ה את „{title}”'**
  String inboxCooked(String name, String title);

  /// No description provided for @inboxSystem.
  ///
  /// In he, this message translates to:
  /// **'הודעת מערכת'**
  String get inboxSystem;

  /// No description provided for @inboxSomeone.
  ///
  /// In he, this message translates to:
  /// **'מישהו'**
  String get inboxSomeone;

  /// No description provided for @inboxAnnouncement.
  ///
  /// In he, this message translates to:
  /// **'עדכון מצוות קריספי'**
  String get inboxAnnouncement;

  /// No description provided for @inboxUnread.
  ///
  /// In he, this message translates to:
  /// **'לא נקרא'**
  String get inboxUnread;

  /// No description provided for @inboxEmptyTitle.
  ///
  /// In he, this message translates to:
  /// **'שקט במטבח'**
  String get inboxEmptyTitle;

  /// No description provided for @inboxEmptyBody.
  ///
  /// In he, this message translates to:
  /// **'כשיגיבו, ישמרו או יבשלו מתכון שלכם, תראו את זה כאן.'**
  String get inboxEmptyBody;

  /// No description provided for @inboxSignedOut.
  ///
  /// In he, this message translates to:
  /// **'התחברו כדי לראות מי הגיב, עקב או בישל מתכון שלכם.'**
  String get inboxSignedOut;

  /// No description provided for @shoppingTitle.
  ///
  /// In he, this message translates to:
  /// **'רשימת קניות'**
  String get shoppingTitle;

  /// No description provided for @shoppingOpen.
  ///
  /// In he, this message translates to:
  /// **'רשימת קניות'**
  String get shoppingOpen;

  /// No description provided for @shoppingAdd.
  ///
  /// In he, this message translates to:
  /// **'הוספה לרשימת הקניות'**
  String get shoppingAdd;

  /// No description provided for @shoppingAddOne.
  ///
  /// In he, this message translates to:
  /// **'הוספת {item} לרשימת הקניות'**
  String shoppingAddOne(String item);

  /// No description provided for @shoppingAddMissing.
  ///
  /// In he, this message translates to:
  /// **'הוספת מה שחסר לרשימה'**
  String get shoppingAddMissing;

  /// No description provided for @shoppingAdded.
  ///
  /// In he, this message translates to:
  /// **'נוסף לרשימת הקניות'**
  String get shoppingAdded;

  /// No description provided for @shoppingAddedMany.
  ///
  /// In he, this message translates to:
  /// **'{count, plural, =1{פריט אחד נוסף לרשימת הקניות} other{{count} פריטים נוספו לרשימת הקניות}}'**
  String shoppingAddedMany(int count);

  /// No description provided for @shoppingAlreadyThere.
  ///
  /// In he, this message translates to:
  /// **'כבר ברשימה'**
  String get shoppingAlreadyThere;

  /// No description provided for @shoppingNewItem.
  ///
  /// In he, this message translates to:
  /// **'מה עוד צריך לקנות?'**
  String get shoppingNewItem;

  /// No description provided for @shoppingAddItem.
  ///
  /// In he, this message translates to:
  /// **'הוספה'**
  String get shoppingAddItem;

  /// No description provided for @shoppingClearChecked.
  ///
  /// In he, this message translates to:
  /// **'הסרת מה שנקנה'**
  String get shoppingClearChecked;

  /// No description provided for @shoppingClearAll.
  ///
  /// In he, this message translates to:
  /// **'ניקוי הרשימה'**
  String get shoppingClearAll;

  /// No description provided for @shoppingClearAllConfirm.
  ///
  /// In he, this message translates to:
  /// **'לנקות את כל רשימת הקניות?'**
  String get shoppingClearAllConfirm;

  /// No description provided for @shoppingRemoveItem.
  ///
  /// In he, this message translates to:
  /// **'הסרה: {item}'**
  String shoppingRemoveItem(String item);

  /// No description provided for @shoppingView.
  ///
  /// In he, this message translates to:
  /// **'לרשימת הקניות'**
  String get shoppingView;

  /// No description provided for @shoppingAddFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו להוסיף לרשימה. נסו שוב.'**
  String get shoppingAddFailed;

  /// No description provided for @shoppingNothingMissing.
  ///
  /// In he, this message translates to:
  /// **'כל המצרכים כבר מסומנים אצלכם, אין מה להוסיף.'**
  String get shoppingNothingMissing;

  /// No description provided for @shoppingAddedState.
  ///
  /// In he, this message translates to:
  /// **'נוסף'**
  String get shoppingAddedState;

  /// No description provided for @shoppingFromRecipe.
  ///
  /// In he, this message translates to:
  /// **'מהמתכון'**
  String get shoppingFromRecipe;

  /// No description provided for @shoppingAddedOn.
  ///
  /// In he, this message translates to:
  /// **'נוסף לרשימה {date}'**
  String shoppingAddedOn(String date);

  /// No description provided for @shoppingOpenRecipe.
  ///
  /// In he, this message translates to:
  /// **'למתכון'**
  String get shoppingOpenRecipe;

  /// No description provided for @shoppingAboutItem.
  ///
  /// In he, this message translates to:
  /// **'מאיזה מתכון הגיע {item}'**
  String shoppingAboutItem(String item);

  /// No description provided for @shoppingSignIn.
  ///
  /// In he, this message translates to:
  /// **'צריך להתחבר כדי לשמור רשימת קניות'**
  String get shoppingSignIn;

  /// No description provided for @shoppingEmptyTitle.
  ///
  /// In he, this message translates to:
  /// **'הסל עוד ריק'**
  String get shoppingEmptyTitle;

  /// No description provided for @shoppingEmptyBody.
  ///
  /// In he, this message translates to:
  /// **'כתבו למעלה מה צריך לקנות, או הוסיפו מצרכים מתוך מתכון.'**
  String get shoppingEmptyBody;

  /// No description provided for @myRecipes.
  ///
  /// In he, this message translates to:
  /// **'המתכונים שלי'**
  String get myRecipes;

  /// No description provided for @myRecipesAll.
  ///
  /// In he, this message translates to:
  /// **'הכול'**
  String get myRecipesAll;

  /// No description provided for @myRecipesPublished.
  ///
  /// In he, this message translates to:
  /// **'פורסמו'**
  String get myRecipesPublished;

  /// No description provided for @myRecipesArchived.
  ///
  /// In he, this message translates to:
  /// **'בארכיון'**
  String get myRecipesArchived;

  /// No description provided for @myRecipesUpdated.
  ///
  /// In he, this message translates to:
  /// **'עודכן {date}'**
  String myRecipesUpdated(String date);

  /// No description provided for @statusDraft.
  ///
  /// In he, this message translates to:
  /// **'טיוטה'**
  String get statusDraft;

  /// No description provided for @statusPrivate.
  ///
  /// In he, this message translates to:
  /// **'פרטי'**
  String get statusPrivate;

  /// No description provided for @statusUnlisted.
  ///
  /// In he, this message translates to:
  /// **'לא רשום'**
  String get statusUnlisted;

  /// No description provided for @myRecipesEmptyTitle.
  ///
  /// In he, this message translates to:
  /// **'אין כאן מתכונים עדיין'**
  String get myRecipesEmptyTitle;

  /// No description provided for @myRecipesEmptyBody.
  ///
  /// In he, this message translates to:
  /// **'גם מתכון פשוט לארוחת ערב הוא התחלה טובה.'**
  String get myRecipesEmptyBody;

  /// No description provided for @myRecipesOffline.
  ///
  /// In he, this message translates to:
  /// **'אין חיבור לרשת. אלה הטיוטות שבטלפון.'**
  String get myRecipesOffline;

  /// No description provided for @ingredientLinksTitle.
  ///
  /// In he, this message translates to:
  /// **'רכיבים מהרשימה'**
  String get ingredientLinksTitle;

  /// No description provided for @ingredientLinksHint.
  ///
  /// In he, this message translates to:
  /// **'לכל מצרך מוצג הרכיב שלו מהרשימה, עם ציור. אם הרכיב לא נכון, אפשר לבחור אחר.'**
  String get ingredientLinksHint;

  /// No description provided for @ingredientLinksEmpty.
  ///
  /// In he, this message translates to:
  /// **'כשהמצרכים כתובים, יופיע כאן הרכיב של כל אחד מהם.'**
  String get ingredientLinksEmpty;

  /// No description provided for @ingredientLinkPending.
  ///
  /// In he, this message translates to:
  /// **'הרכיב ייבחר בשמירה'**
  String get ingredientLinkPending;

  /// No description provided for @ingredientNotLinked.
  ///
  /// In he, this message translates to:
  /// **'בלי רכיב מהרשימה'**
  String get ingredientNotLinked;

  /// No description provided for @ingredientLinkChange.
  ///
  /// In he, this message translates to:
  /// **'שינוי'**
  String get ingredientLinkChange;

  /// No description provided for @ingredientLinkLabel.
  ///
  /// In he, this message translates to:
  /// **'{line}: {status}. לבחור רכיב אחר'**
  String ingredientLinkLabel(String line, String status);

  /// No description provided for @ingredientPickerTitle.
  ///
  /// In he, this message translates to:
  /// **'איזה רכיב זה?'**
  String get ingredientPickerTitle;

  /// No description provided for @ingredientSearch.
  ///
  /// In he, this message translates to:
  /// **'חיפוש רכיב'**
  String get ingredientSearch;

  /// No description provided for @ingredientNoResults.
  ///
  /// In he, this message translates to:
  /// **'לא מצאנו רכיב כזה ברשימה'**
  String get ingredientNoResults;

  /// No description provided for @ingredientSearchFailed.
  ///
  /// In he, this message translates to:
  /// **'החיפוש לא הצליח. כדאי לבדוק את החיבור לרשת ולנסות שוב.'**
  String get ingredientSearchFailed;

  /// No description provided for @ingredientPickNone.
  ///
  /// In he, this message translates to:
  /// **'בלי רכיב מהרשימה'**
  String get ingredientPickNone;

  /// No description provided for @ingredientPickNoneHint.
  ///
  /// In he, this message translates to:
  /// **'למשל „ירקות שנשארו במקרר”'**
  String get ingredientPickNoneHint;

  /// No description provided for @ingredientPending.
  ///
  /// In he, this message translates to:
  /// **'ממתין לאישור'**
  String get ingredientPending;

  /// No description provided for @ingredientPendingName.
  ///
  /// In he, this message translates to:
  /// **'{name} · ממתין לאישור'**
  String ingredientPendingName(String name);

  /// No description provided for @ingredientAdd.
  ///
  /// In he, this message translates to:
  /// **'להוסיף את „{name}” כרכיב חדש'**
  String ingredientAdd(String name);

  /// No description provided for @ingredientAddHint.
  ///
  /// In he, this message translates to:
  /// **'תראו אותו מיד. אחרים יראו אותו אחרי שנאשר.'**
  String get ingredientAddHint;

  /// No description provided for @ingredientAddFailed.
  ///
  /// In he, this message translates to:
  /// **'לא הצלחנו להוסיף את הרכיב. נסו שוב.'**
  String get ingredientAddFailed;

  /// No description provided for @reactionsLabel.
  ///
  /// In he, this message translates to:
  /// **'תגובות באימוג׳י'**
  String get reactionsLabel;

  /// No description provided for @reactionsAdd.
  ///
  /// In he, this message translates to:
  /// **'להגיב באימוג׳י'**
  String get reactionsAdd;

  /// No description provided for @reactionsSummary.
  ///
  /// In he, this message translates to:
  /// **'{count, plural, =1{תגובה אחת באימוג׳י} other{{count} תגובות באימוג׳י}}, להגיב'**
  String reactionsSummary(int count);

  /// No description provided for @reactionChip.
  ///
  /// In he, this message translates to:
  /// **'{name}: {count}'**
  String reactionChip(String name, int count);

  /// No description provided for @reactionHeart.
  ///
  /// In he, this message translates to:
  /// **'לב'**
  String get reactionHeart;

  /// No description provided for @reactionYum.
  ///
  /// In he, this message translates to:
  /// **'טעים'**
  String get reactionYum;

  /// No description provided for @reactionFire.
  ///
  /// In he, this message translates to:
  /// **'אש'**
  String get reactionFire;

  /// No description provided for @reactionClap.
  ///
  /// In he, this message translates to:
  /// **'מחיאות כפיים'**
  String get reactionClap;

  /// No description provided for @reactionLaugh.
  ///
  /// In he, this message translates to:
  /// **'צחוק'**
  String get reactionLaugh;

  /// No description provided for @reactionWow.
  ///
  /// In he, this message translates to:
  /// **'וואו'**
  String get reactionWow;

  /// No description provided for @reportUrgent.
  ///
  /// In he, this message translates to:
  /// **'דחוף: מישהו עלול להיפגע'**
  String get reportUrgent;

  /// No description provided for @reportUrgentHint.
  ///
  /// In he, this message translates to:
  /// **'הצוות יקבל מייל מיד. כדאי לסמן רק כשבאמת אי אפשר לחכות.'**
  String get reportUrgentHint;

  /// No description provided for @profileRecipesTab.
  ///
  /// In he, this message translates to:
  /// **'מתכונים · {count}'**
  String profileRecipesTab(int count);

  /// No description provided for @profileCollectionsTab.
  ///
  /// In he, this message translates to:
  /// **'אוספים · {count}'**
  String profileCollectionsTab(int count);

  /// No description provided for @profileActivityTab.
  ///
  /// In he, this message translates to:
  /// **'פעילות'**
  String get profileActivityTab;

  /// No description provided for @profileMostLoved.
  ///
  /// In he, this message translates to:
  /// **'הכי אהוב'**
  String get profileMostLoved;

  /// No description provided for @profileCookedCount.
  ///
  /// In he, this message translates to:
  /// **'{count, plural, =1{הכינו פעם אחת} other{הכינו {count} פעמים}}'**
  String profileCookedCount(int count);

  /// No description provided for @profileActivityWho.
  ///
  /// In he, this message translates to:
  /// **'{visibility, select, public{כולם רואים את זה} followers{רק מי שעוקב אחריך רואה את זה} other{כאן רק לך זה מופיע, ובצ׳אט זה מופיע בלי שם}}'**
  String profileActivityWho(String visibility);

  /// No description provided for @profileActivityChange.
  ///
  /// In he, this message translates to:
  /// **'שינוי'**
  String get profileActivityChange;

  /// No description provided for @profileNoActivity.
  ///
  /// In he, this message translates to:
  /// **'עוד אין כאן פעילות.'**
  String get profileNoActivity;

  /// No description provided for @profileNoActivityMine.
  ///
  /// In he, this message translates to:
  /// **'מה שמבשלים, מפרסמים ומגיבים יופיע כאן.'**
  String get profileNoActivityMine;

  /// No description provided for @profileActivityLockedTitle.
  ///
  /// In he, this message translates to:
  /// **'הפעילות של {name}'**
  String profileActivityLockedTitle(String name);

  /// No description provided for @profileActivityLockedBody.
  ///
  /// In he, this message translates to:
  /// **'רק מי שעוקב אחרי {name} רואה מה מתבשל כאן.'**
  String profileActivityLockedBody(String name);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['he'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'he':
      return AppLocalizationsHe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
