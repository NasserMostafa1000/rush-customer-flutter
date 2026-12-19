import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Rush'**
  String get appName;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Rush'**
  String get welcomeMessage;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noInternet;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @cart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cart;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'(Optional)'**
  String get optional;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @currencyAed.
  ///
  /// In en, this message translates to:
  /// **'AED'**
  String get currencyAed;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get navOrders;

  /// No description provided for @navSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get navSupport;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @welcomeTo.
  ///
  /// In en, this message translates to:
  /// **'Welcome to '**
  String get welcomeTo;

  /// No description provided for @welcomeBrand.
  ///
  /// In en, this message translates to:
  /// **'RUSH'**
  String get welcomeBrand;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Your smart delivery partner. Send and receive your packages quickly and safely.'**
  String get welcomeBody;

  /// No description provided for @onbEyebrow1.
  ///
  /// In en, this message translates to:
  /// **'LESS TO DO. MORE DAY FOR YOU.'**
  String get onbEyebrow1;

  /// No description provided for @onbPickUp.
  ///
  /// In en, this message translates to:
  /// **'Pick up.'**
  String get onbPickUp;

  /// No description provided for @onbYourDoor.
  ///
  /// In en, this message translates to:
  /// **'YOUR DOOR'**
  String get onbYourDoor;

  /// No description provided for @onbWeTakeIt.
  ///
  /// In en, this message translates to:
  /// **'We take it from here.'**
  String get onbWeTakeIt;

  /// No description provided for @onbDropOff.
  ///
  /// In en, this message translates to:
  /// **'Drop off.'**
  String get onbDropOff;

  /// No description provided for @onbTheirDoor.
  ///
  /// In en, this message translates to:
  /// **'THEIR DOOR'**
  String get onbTheirDoor;

  /// No description provided for @onb1Body.
  ///
  /// In en, this message translates to:
  /// **'Set your pickup and dropoff. Add your parcel. A RUSH rider handles the distance.'**
  String get onb1Body;

  /// No description provided for @onbEyebrow2.
  ///
  /// In en, this message translates to:
  /// **'A LITTLE CLOSER. EVERY MOMENT.'**
  String get onbEyebrow2;

  /// No description provided for @onb2Title.
  ///
  /// In en, this message translates to:
  /// **'Always in sight.'**
  String get onb2Title;

  /// No description provided for @onbEta.
  ///
  /// In en, this message translates to:
  /// **'12 min'**
  String get onbEta;

  /// No description provided for @onbLiveRider.
  ///
  /// In en, this message translates to:
  /// **'Your rider is on the way.'**
  String get onbLiveRider;

  /// No description provided for @onbCloserDoor.
  ///
  /// In en, this message translates to:
  /// **'CLOSER TO YOUR DOOR'**
  String get onbCloserDoor;

  /// No description provided for @onb2Body.
  ///
  /// In en, this message translates to:
  /// **'Follow your rider live, see the arrival time, and know when your parcel is delivered.'**
  String get onb2Body;

  /// No description provided for @onb3Title.
  ///
  /// In en, this message translates to:
  /// **'Rush in minutes'**
  String get onb3Title;

  /// No description provided for @onb3Body.
  ///
  /// In en, this message translates to:
  /// **'Follow your rider live on the map and get your order in minutes.'**
  String get onb3Body;

  /// No description provided for @startSending.
  ///
  /// In en, this message translates to:
  /// **'Start sending'**
  String get startSending;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Good to see you again'**
  String get welcomeBack;

  /// No description provided for @signInEyebrow.
  ///
  /// In en, this message translates to:
  /// **'YOUR EVERYDAY DELIVERY PARTNER'**
  String get signInEyebrow;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to send, track and manage deliveries.'**
  String get signInSubtitle;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAccount;

  /// No description provided for @createAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create your RUSH account in a few simple steps.'**
  String get createAccountSubtitle;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s get you moving'**
  String get signUpTitle;

  /// No description provided for @newToRush.
  ///
  /// In en, this message translates to:
  /// **'New to RUSH?'**
  String get newToRush;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @storeNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Store Name (option)'**
  String get storeNameOptional;

  /// No description provided for @licenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Licence number'**
  String get licenceNumber;

  /// No description provided for @photoOfLicence.
  ///
  /// In en, this message translates to:
  /// **'Photo of licence'**
  String get photoOfLicence;

  /// No description provided for @uploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload Photo'**
  String get uploadPhoto;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'mobile number'**
  String get mobileNumber;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'+971 ** **** **'**
  String get phoneHint;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Follow using Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Follow using Apple'**
  String get continueWithApple;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as a guest'**
  String get continueAsGuest;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orDivider;

  /// No description provided for @noAccountYet.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccountYet;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccount;

  /// No description provided for @accountType.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get accountType;

  /// No description provided for @accountPersonal.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get accountPersonal;

  /// No description provided for @accountStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get accountStore;

  /// No description provided for @inviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get inviteCode;

  /// No description provided for @iAgreeTo.
  ///
  /// In en, this message translates to:
  /// **'I agree to the'**
  String get iAgreeTo;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsAndConditions;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @andWord.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get andWord;

  /// No description provided for @verifyNumber.
  ///
  /// In en, this message translates to:
  /// **'Verify your number'**
  String get verifyNumber;

  /// No description provided for @otpEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent by SMS.'**
  String get otpEnterCode;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {phone}'**
  String otpSentTo(String phone);

  /// No description provided for @otpChangeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get otpChangeNumber;

  /// No description provided for @otpValidFor.
  ///
  /// In en, this message translates to:
  /// **'The code is valid for 5 minutes.'**
  String get otpValidFor;

  /// No description provided for @otpDidntReceive.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive it? Check your signal and number.'**
  String get otpDidntReceive;

  /// No description provided for @otpNeverShare.
  ///
  /// In en, this message translates to:
  /// **'Never share your verification code with anyone, including a rider.'**
  String get otpNeverShare;

  /// No description provided for @otpDemoHint.
  ///
  /// In en, this message translates to:
  /// **'Demo code: 123456'**
  String get otpDemoHint;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}'**
  String resendIn(String seconds);

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @invalidOtp.
  ///
  /// In en, this message translates to:
  /// **'The code is incorrect'**
  String get invalidOtp;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid UAE mobile number'**
  String get invalidPhone;

  /// No description provided for @accountNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account found for this number. Create an account first.'**
  String get accountNotFound;

  /// No description provided for @accountNotFoundGoogle.
  ///
  /// In en, this message translates to:
  /// **'No account found for this Google account. Create an account first.'**
  String get accountNotFoundGoogle;

  /// No description provided for @accountIsStore.
  ///
  /// In en, this message translates to:
  /// **'This number is registered as a store account. Choose Store to sign in.'**
  String get accountIsStore;

  /// No description provided for @accountIsPersonal.
  ///
  /// In en, this message translates to:
  /// **'This number is registered as a customer account. Choose Customer to sign in.'**
  String get accountIsPersonal;

  /// No description provided for @driverAccountUseDriverApp.
  ///
  /// In en, this message translates to:
  /// **'This is a driver account. Sign in from the Rush Driver app.'**
  String get driverAccountUseDriverApp;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Check the number and try again.'**
  String get loginFailed;

  /// No description provided for @appleSignInUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Apple sign-in is available on iPhone only.'**
  String get appleSignInUnavailable;

  /// No description provided for @mustAcceptTerms.
  ///
  /// In en, this message translates to:
  /// **'Please accept the terms to continue'**
  String get mustAcceptTerms;

  /// No description provided for @signInRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in to place your order'**
  String get signInRequired;

  /// No description provided for @homeFastSafe.
  ///
  /// In en, this message translates to:
  /// **'Fast, Safe.'**
  String get homeFastSafe;

  /// No description provided for @homeAnywhere.
  ///
  /// In en, this message translates to:
  /// **'Anywhere'**
  String get homeAnywhere;

  /// No description provided for @deliverAPackage.
  ///
  /// In en, this message translates to:
  /// **'Deliver a Package'**
  String get deliverAPackage;

  /// No description provided for @deliverAPackageBody.
  ///
  /// In en, this message translates to:
  /// **'Cash On Delivery and Bulk orders are included. Don\'t worry.'**
  String get deliverAPackageBody;

  /// No description provided for @deliverNow.
  ///
  /// In en, this message translates to:
  /// **'Deliver Now'**
  String get deliverNow;

  /// No description provided for @trackPackage.
  ///
  /// In en, this message translates to:
  /// **'Track Package'**
  String get trackPackage;

  /// No description provided for @trackPackageBody.
  ///
  /// In en, this message translates to:
  /// **'Real-Time Tracking'**
  String get trackPackageBody;

  /// No description provided for @deliveryHistory.
  ///
  /// In en, this message translates to:
  /// **'Delivery History'**
  String get deliveryHistory;

  /// No description provided for @deliveryHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'View Your Order'**
  String get deliveryHistoryBody;

  /// No description provided for @chooseServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you need?'**
  String get chooseServiceTitle;

  /// No description provided for @sendPackageTitle.
  ///
  /// In en, this message translates to:
  /// **'Send a Package'**
  String get sendPackageTitle;

  /// No description provided for @sendPackageBody.
  ///
  /// In en, this message translates to:
  /// **'Deliver anything to any location.'**
  String get sendPackageBody;

  /// No description provided for @receivePackageTitle.
  ///
  /// In en, this message translates to:
  /// **'Receive a Package'**
  String get receivePackageTitle;

  /// No description provided for @receivePackageBody.
  ///
  /// In en, this message translates to:
  /// **'Receive anything to any location.'**
  String get receivePackageBody;

  /// No description provided for @personalShoppingTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal Shopping'**
  String get personalShoppingTitle;

  /// No description provided for @personalShoppingBody.
  ///
  /// In en, this message translates to:
  /// **'Shop for items you need and we’ll deliver them to you'**
  String get personalShoppingBody;

  /// No description provided for @createDeliveryRequest.
  ///
  /// In en, this message translates to:
  /// **'Create Delivery Request'**
  String get createDeliveryRequest;

  /// No description provided for @createDeliveryRequestBody.
  ///
  /// In en, this message translates to:
  /// **'Choose the shipment details for your store orders.'**
  String get createDeliveryRequestBody;

  /// No description provided for @deliveryType.
  ///
  /// In en, this message translates to:
  /// **'Delivery Type'**
  String get deliveryType;

  /// No description provided for @deliveryTypeHint.
  ///
  /// In en, this message translates to:
  /// **'When do you need it delivered?'**
  String get deliveryTypeHint;

  /// No description provided for @singleOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Single Order'**
  String get singleOrderTitle;

  /// No description provided for @singleOrderBody.
  ///
  /// In en, this message translates to:
  /// **'Send one order to your customer.'**
  String get singleOrderBody;

  /// No description provided for @multipleOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Multiple Orders'**
  String get multipleOrdersTitle;

  /// No description provided for @multipleOrdersBody.
  ///
  /// In en, this message translates to:
  /// **'Deliver multiple orders in one trip and save time.'**
  String get multipleOrdersBody;

  /// No description provided for @orderCount.
  ///
  /// In en, this message translates to:
  /// **'Order Count'**
  String get orderCount;

  /// No description provided for @orderCountHint.
  ///
  /// In en, this message translates to:
  /// **'How many Orders do you want to deliver?'**
  String get orderCountHint;

  /// No description provided for @upToOrdersPerRequest.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} orders per request.'**
  String upToOrdersPerRequest(int count);

  /// No description provided for @multiOrdersCarOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Note: Multiple orders are available for cars only.'**
  String get multiOrdersCarOnlyNote;

  /// No description provided for @fastDelivery.
  ///
  /// In en, this message translates to:
  /// **'Fast Delivery'**
  String get fastDelivery;

  /// No description provided for @safeAndReliable.
  ///
  /// In en, this message translates to:
  /// **'Safe & Reliable'**
  String get safeAndReliable;

  /// No description provided for @flexibleOption.
  ///
  /// In en, this message translates to:
  /// **'Flexible option'**
  String get flexibleOption;

  /// No description provided for @orderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order #{n}'**
  String orderNumber(int n);

  /// No description provided for @enterDropoffLocation.
  ///
  /// In en, this message translates to:
  /// **'Enter Dropdown Location'**
  String get enterDropoffLocation;

  /// No description provided for @ordersPickedFromStore.
  ///
  /// In en, this message translates to:
  /// **'{count} Orders Will be picked up from your store.'**
  String ordersPickedFromStore(int count);

  /// No description provided for @locationsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Locations'**
  String locationsCount(int count);

  /// No description provided for @orderConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Confirmed'**
  String get orderConfirmedTitle;

  /// No description provided for @orderConfirmedBody.
  ///
  /// In en, this message translates to:
  /// **'We\'re finding the nearest rider for you.'**
  String get orderConfirmedBody;

  /// No description provided for @routeStepOf.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total} · Route'**
  String routeStepOf(int current, int total);

  /// No description provided for @checkBothLocations.
  ///
  /// In en, this message translates to:
  /// **'Check both locations.'**
  String get checkBothLocations;

  /// No description provided for @langEnglishShort.
  ///
  /// In en, this message translates to:
  /// **'En'**
  String get langEnglishShort;

  /// No description provided for @uploadLicense.
  ///
  /// In en, this message translates to:
  /// **'Upload store license photo'**
  String get uploadLicense;

  /// No description provided for @licenseAttached.
  ///
  /// In en, this message translates to:
  /// **'License attached'**
  String get licenseAttached;

  /// No description provided for @socialDemoNote.
  ///
  /// In en, this message translates to:
  /// **'Demo sign-in with a sample account'**
  String get socialDemoNote;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String greeting(String name);

  /// No description provided for @greetingGuest.
  ///
  /// In en, this message translates to:
  /// **'Hello there'**
  String get greetingGuest;

  /// No description provided for @deliverTo.
  ///
  /// In en, this message translates to:
  /// **'Deliver to'**
  String get deliverTo;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get currentLocation;

  /// No description provided for @homeHeadline.
  ///
  /// In en, this message translates to:
  /// **'What do you need delivered today?'**
  String get homeHeadline;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Track an order by ID'**
  String get homeSearchHint;

  /// No description provided for @servicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Our services'**
  String get servicesTitle;

  /// No description provided for @svcSendTitle.
  ///
  /// In en, this message translates to:
  /// **'Send a package'**
  String get svcSendTitle;

  /// No description provided for @svcSendDesc.
  ///
  /// In en, this message translates to:
  /// **'We pick up from you and deliver to anyone'**
  String get svcSendDesc;

  /// No description provided for @svcReceiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Receive a package'**
  String get svcReceiveTitle;

  /// No description provided for @svcReceiveDesc.
  ///
  /// In en, this message translates to:
  /// **'We collect it from the sender for you'**
  String get svcReceiveDesc;

  /// No description provided for @svcShoppingTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal shopping'**
  String get svcShoppingTitle;

  /// No description provided for @svcShoppingDesc.
  ///
  /// In en, this message translates to:
  /// **'Tell us what to buy — we shop and deliver'**
  String get svcShoppingDesc;

  /// No description provided for @svcMultiTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Delivery'**
  String get svcMultiTitle;

  /// No description provided for @svcMultiDesc.
  ///
  /// In en, this message translates to:
  /// **'Deliver multiple orders from many stores'**
  String get svcMultiDesc;

  /// No description provided for @startingFrom.
  ///
  /// In en, this message translates to:
  /// **'From {price}'**
  String startingFrom(String price);

  /// No description provided for @rushBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Rush in minutes'**
  String get rushBannerTitle;

  /// No description provided for @rushBannerBody.
  ///
  /// In en, this message translates to:
  /// **'Priority pickup and delivery with live tracking'**
  String get rushBannerBody;

  /// No description provided for @orderNow.
  ///
  /// In en, this message translates to:
  /// **'Order now'**
  String get orderNow;

  /// No description provided for @activeOrder.
  ///
  /// In en, this message translates to:
  /// **'Active order'**
  String get activeOrder;

  /// No description provided for @trackOrder.
  ///
  /// In en, this message translates to:
  /// **'Track order'**
  String get trackOrder;

  /// No description provided for @changeDropoff.
  ///
  /// In en, this message translates to:
  /// **'Change delivery location'**
  String get changeDropoff;

  /// No description provided for @changeDropoffHint.
  ///
  /// In en, this message translates to:
  /// **'Your rider has arrived at delivery. You can update the dropdown address once. Extra distance may add a fee.'**
  String get changeDropoffHint;

  /// No description provided for @changeDropoffConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm new dropdown'**
  String get changeDropoffConfirmTitle;

  /// No description provided for @confirmChangeDropoff.
  ///
  /// In en, this message translates to:
  /// **'Update dropdown'**
  String get confirmChangeDropoff;

  /// No description provided for @locationChangeFeeEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated location fee: {fee}'**
  String locationChangeFeeEstimate(String fee);

  /// No description provided for @locationChangeExtraKm.
  ///
  /// In en, this message translates to:
  /// **'Extra distance: {km} km'**
  String locationChangeExtraKm(String km);

  /// No description provided for @newOrderTotal.
  ///
  /// In en, this message translates to:
  /// **'New total'**
  String get newOrderTotal;

  /// No description provided for @dropoffUpdated.
  ///
  /// In en, this message translates to:
  /// **'Dropdown location updated'**
  String get dropoffUpdated;

  /// No description provided for @dropoffUpdatedWithFee.
  ///
  /// In en, this message translates to:
  /// **'Dropdown updated · fee {fee} · new total {total}'**
  String dropoffUpdatedWithFee(String fee, String total);

  /// No description provided for @offersRewards.
  ///
  /// In en, this message translates to:
  /// **'Offers & Rewards'**
  String get offersRewards;

  /// No description provided for @offersBody.
  ///
  /// In en, this message translates to:
  /// **'Earn points on every delivery and redeem them at checkout.'**
  String get offersBody;

  /// No description provided for @pointsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} points'**
  String pointsCount(String count);

  /// No description provided for @savedPlaces.
  ///
  /// In en, this message translates to:
  /// **'Saved places'**
  String get savedPlaces;

  /// No description provided for @noActiveOrders.
  ///
  /// In en, this message translates to:
  /// **'No active orders right now'**
  String get noActiveOrders;

  /// No description provided for @newOrder.
  ///
  /// In en, this message translates to:
  /// **'New order'**
  String get newOrder;

  /// No description provided for @stepDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get stepDelivery;

  /// No description provided for @stepRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get stepRoute;

  /// No description provided for @stepDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get stepDetails;

  /// No description provided for @stepReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get stepReview;

  /// No description provided for @deliveryTypeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When do you need it delivered?'**
  String get deliveryTypeSubtitle;

  /// No description provided for @rushInMinutes.
  ///
  /// In en, this message translates to:
  /// **'Rush In Minutes'**
  String get rushInMinutes;

  /// No description provided for @rushInMinutesDesc.
  ///
  /// In en, this message translates to:
  /// **'Priority pickup & delivery in the shortest time.'**
  String get rushInMinutesDesc;

  /// No description provided for @standard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standard;

  /// No description provided for @standardDesc.
  ///
  /// In en, this message translates to:
  /// **'Affordable delivery in the regular time.'**
  String get standardDesc;

  /// No description provided for @vehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get vehicle;

  /// No description provided for @chooseVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Service'**
  String get chooseVehicleTitle;

  /// No description provided for @chooseVehicleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like to do?'**
  String get chooseVehicleSubtitle;

  /// No description provided for @motorcycle.
  ///
  /// In en, this message translates to:
  /// **'Motorcycle'**
  String get motorcycle;

  /// No description provided for @motorcycleDesc.
  ///
  /// In en, this message translates to:
  /// **'Best for small packages Faster in busy areas..'**
  String get motorcycleDesc;

  /// No description provided for @car.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get car;

  /// No description provided for @carDesc.
  ///
  /// In en, this message translates to:
  /// **'Ideal for larger packages. Extra space and protection.'**
  String get carDesc;

  /// No description provided for @confirmYourRoute.
  ///
  /// In en, this message translates to:
  /// **'Confirm your route'**
  String get confirmYourRoute;

  /// No description provided for @confirmRouteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check both locations before continuing.'**
  String get confirmRouteSubtitle;

  /// No description provided for @routeDistance.
  ///
  /// In en, this message translates to:
  /// **'Route distance'**
  String get routeDistance;

  /// No description provided for @estimatedDeliveryWindow.
  ///
  /// In en, this message translates to:
  /// **'Estimated delivery: {minutes} min after pickup.'**
  String estimatedDeliveryWindow(String minutes);

  /// No description provided for @packageStepTitle.
  ///
  /// In en, this message translates to:
  /// **'What are you sending?'**
  String get packageStepTitle;

  /// No description provided for @packageStepSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A few details help us handle it with care.'**
  String get packageStepSubtitle;

  /// No description provided for @whatsInsideRequired.
  ///
  /// In en, this message translates to:
  /// **'What\'s inside? · Required'**
  String get whatsInsideRequired;

  /// No description provided for @deliveryPreferenceOptional.
  ///
  /// In en, this message translates to:
  /// **'Delivery Preference · Optional'**
  String get deliveryPreferenceOptional;

  /// No description provided for @sealPackageHint.
  ///
  /// In en, this message translates to:
  /// **'Please seal your package before pickup.'**
  String get sealPackageHint;

  /// No description provided for @agreePackageTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms of Service and Disclaimer, and confirm that Rush is not responsible for the contents of my package.'**
  String get agreePackageTerms;

  /// No description provided for @pickupNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'notes for pick up (Optional)'**
  String get pickupNotesOptional;

  /// No description provided for @dropoffNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'notes of dropdown (Optional)'**
  String get dropoffNotesOptional;

  /// No description provided for @pickupLocation.
  ///
  /// In en, this message translates to:
  /// **'Pickup Location'**
  String get pickupLocation;

  /// No description provided for @dropoffLocation.
  ///
  /// In en, this message translates to:
  /// **'Dropdown Location'**
  String get dropoffLocation;

  /// No description provided for @enterPickupLocation.
  ///
  /// In en, this message translates to:
  /// **'Enter Pickup Location'**
  String get enterPickupLocation;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name · Required'**
  String get fullNameRequired;

  /// No description provided for @mobileNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Mobile number · Required'**
  String get mobileNumberRequired;

  /// No description provided for @checkAddressesHint.
  ///
  /// In en, this message translates to:
  /// **'Check the addresses before continuing. You can still edit them in your order summary.'**
  String get checkAddressesHint;

  /// No description provided for @paymentSuccessfulBody.
  ///
  /// In en, this message translates to:
  /// **'Your payment has been completed successfully.'**
  String get paymentSuccessfulBody;

  /// No description provided for @paidAmount.
  ///
  /// In en, this message translates to:
  /// **'Paid Amount'**
  String get paidAmount;

  /// No description provided for @receivedBy.
  ///
  /// In en, this message translates to:
  /// **'Received by {name}'**
  String receivedBy(String name);

  /// No description provided for @paymentMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethodLabel;

  /// No description provided for @paymentDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Date'**
  String get paymentDateLabel;

  /// No description provided for @transactionIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Transaction ID'**
  String get transactionIdLabel;

  /// No description provided for @selectLocation.
  ///
  /// In en, this message translates to:
  /// **'Select location'**
  String get selectLocation;

  /// No description provided for @confirmRoute.
  ///
  /// In en, this message translates to:
  /// **'Confirm route'**
  String get confirmRoute;

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String distanceKm(String km);

  /// No description provided for @senderDetails.
  ///
  /// In en, this message translates to:
  /// **'Sender details'**
  String get senderDetails;

  /// No description provided for @receiverDetails.
  ///
  /// In en, this message translates to:
  /// **'Receiver details'**
  String get receiverDetails;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneLabel;

  /// No description provided for @packageDetails.
  ///
  /// In en, this message translates to:
  /// **'Package details'**
  String get packageDetails;

  /// No description provided for @packageSize.
  ///
  /// In en, this message translates to:
  /// **'Package size'**
  String get packageSize;

  /// No description provided for @sizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get sizeSmall;

  /// No description provided for @sizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get sizeMedium;

  /// No description provided for @sizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get sizeLarge;

  /// No description provided for @whatsInside.
  ///
  /// In en, this message translates to:
  /// **'What\'s inside?'**
  String get whatsInside;

  /// No description provided for @deliveryNotes.
  ///
  /// In en, this message translates to:
  /// **'Delivery notes · Optional'**
  String get deliveryNotes;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'Call on arrival. Hand over at reception.'**
  String get notesHint;

  /// No description provided for @charCounter.
  ///
  /// In en, this message translates to:
  /// **'{count}/{max}'**
  String charCounter(String count, String max);

  /// No description provided for @deliveryPreference.
  ///
  /// In en, this message translates to:
  /// **'Delivery preference'**
  String get deliveryPreference;

  /// No description provided for @prefCallArrival.
  ///
  /// In en, this message translates to:
  /// **'Call on arrival'**
  String get prefCallArrival;

  /// No description provided for @prefDontKnock.
  ///
  /// In en, this message translates to:
  /// **'Don\'t knock on the door'**
  String get prefDontKnock;

  /// No description provided for @prefReception.
  ///
  /// In en, this message translates to:
  /// **'Leave it at the reception'**
  String get prefReception;

  /// No description provided for @prefRingBell.
  ///
  /// In en, this message translates to:
  /// **'Ring the bell'**
  String get prefRingBell;

  /// No description provided for @pickupTime.
  ///
  /// In en, this message translates to:
  /// **'Pickup time'**
  String get pickupTime;

  /// No description provided for @asap.
  ///
  /// In en, this message translates to:
  /// **'As soon as possible'**
  String get asap;

  /// No description provided for @readyToSend.
  ///
  /// In en, this message translates to:
  /// **'Ready to send?'**
  String get readyToSend;

  /// No description provided for @reviewDeliveryHint.
  ///
  /// In en, this message translates to:
  /// **'Review your delivery. Edit anything below.'**
  String get reviewDeliveryHint;

  /// No description provided for @goToPay.
  ///
  /// In en, this message translates to:
  /// **'Go to pay'**
  String get goToPay;

  /// No description provided for @tipYourDriverOption.
  ///
  /// In en, this message translates to:
  /// **'Tip Your driver (option)'**
  String get tipYourDriverOption;

  /// No description provided for @applyPromoCode.
  ///
  /// In en, this message translates to:
  /// **'Apply Promo Code'**
  String get applyPromoCode;

  /// No description provided for @haveDiscountCode.
  ///
  /// In en, this message translates to:
  /// **'Have a discount code?'**
  String get haveDiscountCode;

  /// No description provided for @redeemLoyaltyPoints.
  ///
  /// In en, this message translates to:
  /// **'Redeem Loyalty Points'**
  String get redeemLoyaltyPoints;

  /// No description provided for @loyaltyRedeemHint.
  ///
  /// In en, this message translates to:
  /// **'Use your available points for a discount.'**
  String get loyaltyRedeemHint;

  /// No description provided for @totalDiscount.
  ///
  /// In en, this message translates to:
  /// **'Total Discount'**
  String get totalDiscount;

  /// No description provided for @cardPaymentReview.
  ///
  /// In en, this message translates to:
  /// **'Card payment'**
  String get cardPaymentReview;

  /// No description provided for @pickupInMinutes.
  ///
  /// In en, this message translates to:
  /// **'Pickup in 10–15 min'**
  String get pickupInMinutes;

  /// No description provided for @deliveryAfterPickup.
  ///
  /// In en, this message translates to:
  /// **'Delivery {minutes} min after pickup'**
  String deliveryAfterPickup(String minutes);

  /// No description provided for @scheduled.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduled;

  /// No description provided for @pickDateTime.
  ///
  /// In en, this message translates to:
  /// **'Pick date & time'**
  String get pickDateTime;

  /// No description provided for @shoppingRequest.
  ///
  /// In en, this message translates to:
  /// **'Describe your shopping request'**
  String get shoppingRequest;

  /// No description provided for @shoppingHint.
  ///
  /// In en, this message translates to:
  /// **'Write the items you want us to buy, including quantities, sizes, colors, or any specific details.'**
  String get shoppingHint;

  /// No description provided for @storeName.
  ///
  /// In en, this message translates to:
  /// **'Store / Place name'**
  String get storeName;

  /// No description provided for @storeNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the store or place you want to shop from.'**
  String get storeNameHint;

  /// No description provided for @alreadyPaid.
  ///
  /// In en, this message translates to:
  /// **'Already paid'**
  String get alreadyPaid;

  /// No description provided for @notPaid.
  ///
  /// In en, this message translates to:
  /// **'Not paid'**
  String get notPaid;

  /// No description provided for @orderAlreadyPaidQuestion.
  ///
  /// In en, this message translates to:
  /// **'Is the order already paid?'**
  String get orderAlreadyPaidQuestion;

  /// No description provided for @expectedValue.
  ///
  /// In en, this message translates to:
  /// **'Expected Order Value'**
  String get expectedValue;

  /// No description provided for @expectedValueHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the estimated total value of your shopping order.'**
  String get expectedValueHint;

  /// No description provided for @invoicePhoto.
  ///
  /// In en, this message translates to:
  /// **'Attach Order Invoice or Document'**
  String get invoicePhoto;

  /// No description provided for @invoiceOptional.
  ///
  /// In en, this message translates to:
  /// **'( option )'**
  String get invoiceOptional;

  /// No description provided for @uploadFileFormats.
  ///
  /// In en, this message translates to:
  /// **'JPG, PNG'**
  String get uploadFileFormats;

  /// No description provided for @orderValueEstimated.
  ///
  /// In en, this message translates to:
  /// **'Order value (estimated)'**
  String get orderValueEstimated;

  /// No description provided for @personalShoppingServices.
  ///
  /// In en, this message translates to:
  /// **'Personal shopping services'**
  String get personalShoppingServices;

  /// No description provided for @tipCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get tipCustom;

  /// No description provided for @locationsAndContacts.
  ///
  /// In en, this message translates to:
  /// **'Locations & contacts'**
  String get locationsAndContacts;

  /// No description provided for @timeAndPayment.
  ///
  /// In en, this message translates to:
  /// **'Time & payment'**
  String get timeAndPayment;

  /// No description provided for @addStop.
  ///
  /// In en, this message translates to:
  /// **'Add another store'**
  String get addStop;

  /// No description provided for @stopN.
  ///
  /// In en, this message translates to:
  /// **'Stop {n}'**
  String stopN(String n);

  /// No description provided for @removeStop.
  ///
  /// In en, this message translates to:
  /// **'Remove stop'**
  String get removeStop;

  /// No description provided for @paymentLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentLabel;

  /// No description provided for @payWithCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get payWithCard;

  /// No description provided for @payWithCash.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get payWithCash;

  /// No description provided for @collectFromReceiver.
  ///
  /// In en, this message translates to:
  /// **'Collect payment from the receiver'**
  String get collectFromReceiver;

  /// No description provided for @collectFromReceiverHint.
  ///
  /// In en, this message translates to:
  /// **'The driver collects the cash from the receiver on delivery'**
  String get collectFromReceiverHint;

  /// No description provided for @willYouPay.
  ///
  /// In en, this message translates to:
  /// **'Will you pay?'**
  String get willYouPay;

  /// No description provided for @bankContacting.
  ///
  /// In en, this message translates to:
  /// **'Contacting your bank…'**
  String get bankContacting;

  /// No description provided for @bankVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying the payment securely…'**
  String get bankVerifying;

  /// No description provided for @bankAlmostDone.
  ///
  /// In en, this message translates to:
  /// **'Almost done…'**
  String get bankAlmostDone;

  /// No description provided for @bankPaymentConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed'**
  String get bankPaymentConfirmed;

  /// No description provided for @bankRedirecting.
  ///
  /// In en, this message translates to:
  /// **'Taking you to your order'**
  String get bankRedirecting;

  /// No description provided for @bankDontClose.
  ///
  /// In en, this message translates to:
  /// **'Please don’t close the app'**
  String get bankDontClose;

  /// No description provided for @bankSecuredByStripe.
  ///
  /// In en, this message translates to:
  /// **'Secured by Stripe'**
  String get bankSecuredByStripe;

  /// No description provided for @bankStillConfirming.
  ///
  /// In en, this message translates to:
  /// **'Your bank is still confirming. We’ll notify you once it’s done.'**
  String get bankStillConfirming;

  /// No description provided for @paymentNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'Payment was not completed. Your order is waiting for payment.'**
  String get paymentNotCompleted;

  /// No description provided for @payCashToDriver.
  ///
  /// In en, this message translates to:
  /// **'Pay cash to the driver'**
  String get payCashToDriver;

  /// No description provided for @youPayOnlineHint.
  ///
  /// In en, this message translates to:
  /// **'You pay the delivery online or in cash to the driver'**
  String get youPayOnlineHint;

  /// No description provided for @chooseWhoPaysHint.
  ///
  /// In en, this message translates to:
  /// **'Choose online payment or let the receiver pay'**
  String get chooseWhoPaysHint;

  /// No description provided for @goodsAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Goods amount to collect (optional)'**
  String get goodsAmountLabel;

  /// No description provided for @goodsAmountHint.
  ///
  /// In en, this message translates to:
  /// **'The driver collects it from the receiver and it is added to your balance'**
  String get goodsAmountHint;

  /// No description provided for @whichReceiverPays.
  ///
  /// In en, this message translates to:
  /// **'Which receiver pays?'**
  String get whichReceiverPays;

  /// No description provided for @whoPays.
  ///
  /// In en, this message translates to:
  /// **'Who pays?'**
  String get whoPays;

  /// No description provided for @paySender.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get paySender;

  /// No description provided for @payReceiver.
  ///
  /// In en, this message translates to:
  /// **'Receiver'**
  String get payReceiver;

  /// No description provided for @promoCode.
  ///
  /// In en, this message translates to:
  /// **'Promo code'**
  String get promoCode;

  /// No description provided for @enterPromo.
  ///
  /// In en, this message translates to:
  /// **'Enter promo code'**
  String get enterPromo;

  /// No description provided for @promoApplied.
  ///
  /// In en, this message translates to:
  /// **'Promo applied'**
  String get promoApplied;

  /// No description provided for @promoInvalid.
  ///
  /// In en, this message translates to:
  /// **'This promo code is not valid'**
  String get promoInvalid;

  /// No description provided for @useLoyalty.
  ///
  /// In en, this message translates to:
  /// **'Use {points} points ({amount})'**
  String useLoyalty(String points, String amount);

  /// No description provided for @tipRider.
  ///
  /// In en, this message translates to:
  /// **'Tip your rider'**
  String get tipRider;

  /// No description provided for @noTip.
  ///
  /// In en, this message translates to:
  /// **'No tip'**
  String get noTip;

  /// No description provided for @costSummary.
  ///
  /// In en, this message translates to:
  /// **'Order cost summary'**
  String get costSummary;

  /// No description provided for @distanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distanceLabel;

  /// No description provided for @deliveryFee.
  ///
  /// In en, this message translates to:
  /// **'Delivery fee'**
  String get deliveryFee;

  /// No description provided for @serviceFee.
  ///
  /// In en, this message translates to:
  /// **'Service fee'**
  String get serviceFee;

  /// No description provided for @vehicleSurcharge.
  ///
  /// In en, this message translates to:
  /// **'Vehicle surcharge'**
  String get vehicleSurcharge;

  /// No description provided for @appCommission.
  ///
  /// In en, this message translates to:
  /// **'App commission'**
  String get appCommission;

  /// No description provided for @extraDistanceFee.
  ///
  /// In en, this message translates to:
  /// **'Extra distance'**
  String get extraDistanceFee;

  /// No description provided for @pricePerKmRate.
  ///
  /// In en, this message translates to:
  /// **'{rate} / km'**
  String pricePerKmRate(String rate);

  /// No description provided for @distanceCharge.
  ///
  /// In en, this message translates to:
  /// **'Distance ({rate} × {km})'**
  String distanceCharge(String rate, String km);

  /// No description provided for @routePricingHint.
  ///
  /// In en, this message translates to:
  /// **'Service price from the dashboard is per km ({rate}). App commission is a flat {commission}.'**
  String routePricingHint(String rate, String commission);

  /// No description provided for @appCommissionFixed.
  ///
  /// In en, this message translates to:
  /// **'App commission ({amount})'**
  String appCommissionFixed(String amount);

  /// No description provided for @startingFromPerKm.
  ///
  /// In en, this message translates to:
  /// **'From {price}/km'**
  String startingFromPerKm(String price);

  /// No description provided for @orderValue.
  ///
  /// In en, this message translates to:
  /// **'Order value'**
  String get orderValue;

  /// No description provided for @shoppingServiceFee.
  ///
  /// In en, this message translates to:
  /// **'Personal shopping service'**
  String get shoppingServiceFee;

  /// No description provided for @discountLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discountLabel;

  /// No description provided for @tipLabel.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get tipLabel;

  /// No description provided for @totalToPay.
  ///
  /// In en, this message translates to:
  /// **'Total to pay'**
  String get totalToPay;

  /// No description provided for @placeOrder.
  ///
  /// In en, this message translates to:
  /// **'Place order'**
  String get placeOrder;

  /// No description provided for @orderConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Order confirmed'**
  String get orderConfirmed;

  /// No description provided for @orderIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Order ID'**
  String get orderIdLabel;

  /// No description provided for @trackNow.
  ///
  /// In en, this message translates to:
  /// **'Track now'**
  String get trackNow;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backToHome;

  /// No description provided for @estimatedTime.
  ///
  /// In en, this message translates to:
  /// **'Estimated time'**
  String get estimatedTime;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String minutesShort(String n);

  /// No description provided for @routeRequired.
  ///
  /// In en, this message translates to:
  /// **'Select pickup and dropdown locations'**
  String get routeRequired;

  /// No description provided for @myOrders.
  ///
  /// In en, this message translates to:
  /// **'My orders'**
  String get myOrders;

  /// No description provided for @ordersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every delivery, all in one place.'**
  String get ordersSubtitle;

  /// No description provided for @activeTab.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeTab;

  /// No description provided for @historyTab.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get historyTab;

  /// No description provided for @searchOrders.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchOrders;

  /// No description provided for @noOrders.
  ///
  /// In en, this message translates to:
  /// **'Your first delivery awaits'**
  String get noOrders;

  /// No description provided for @noOrdersBody.
  ///
  /// In en, this message translates to:
  /// **'Send a package and follow its journey, from pickup to doorstep.'**
  String get noOrdersBody;

  /// No description provided for @sendFirstPackage.
  ///
  /// In en, this message translates to:
  /// **'Send your first package'**
  String get sendFirstPackage;

  /// No description provided for @ordersEmptyTip.
  ///
  /// In en, this message translates to:
  /// **'Simple booking. Live updates. Cash at dropdown.'**
  String get ordersEmptyTip;

  /// No description provided for @ordersPastTip.
  ///
  /// In en, this message translates to:
  /// **'Completed and cancelled deliveries appear in Past.'**
  String get ordersPastTip;

  /// No description provided for @trackDelivery.
  ///
  /// In en, this message translates to:
  /// **'Track delivery'**
  String get trackDelivery;

  /// No description provided for @viewOrderDetails.
  ///
  /// In en, this message translates to:
  /// **'View order details'**
  String get viewOrderDetails;

  /// No description provided for @pickupCaps.
  ///
  /// In en, this message translates to:
  /// **'PICKUP'**
  String get pickupCaps;

  /// No description provided for @dropoffCaps.
  ///
  /// In en, this message translates to:
  /// **'DROPDOWN'**
  String get dropoffCaps;

  /// No description provided for @orderDetails.
  ///
  /// In en, this message translates to:
  /// **'Order details'**
  String get orderDetails;

  /// No description provided for @orderTimeline.
  ///
  /// In en, this message translates to:
  /// **'Delivery timeline'**
  String get orderTimeline;

  /// No description provided for @statusPendingPayment.
  ///
  /// In en, this message translates to:
  /// **'Awaiting payment'**
  String get statusPendingPayment;

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusConfirmed;

  /// No description provided for @statusAwaitingDriver.
  ///
  /// In en, this message translates to:
  /// **'Waiting for driver'**
  String get statusAwaitingDriver;

  /// No description provided for @statusDriverAssigned.
  ///
  /// In en, this message translates to:
  /// **'Rider assigned'**
  String get statusDriverAssigned;

  /// No description provided for @statusPickedUp.
  ///
  /// In en, this message translates to:
  /// **'On the way to dropdown'**
  String get statusPickedUp;

  /// No description provided for @statusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get statusDelivered;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get statusScheduled;

  /// No description provided for @yourRider.
  ///
  /// In en, this message translates to:
  /// **'Your rider'**
  String get yourRider;

  /// No description provided for @callRider.
  ///
  /// In en, this message translates to:
  /// **'Call rider'**
  String get callRider;

  /// No description provided for @cancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get cancelOrder;

  /// No description provided for @cancelReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us why you\'re cancelling'**
  String get cancelReasonTitle;

  /// No description provided for @cancelReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Reason for cancellation'**
  String get cancelReasonHint;

  /// No description provided for @cancelFreeWhileFinding.
  ///
  /// In en, this message translates to:
  /// **'Free to cancel while we\'re finding a rider. No pickup has taken place and no payment was collected.'**
  String get cancelFreeWhileFinding;

  /// No description provided for @cancelFreeBeforeAssigned.
  ///
  /// In en, this message translates to:
  /// **'Free before a rider is assigned'**
  String get cancelFreeBeforeAssigned;

  /// No description provided for @cancelReasonPlansChanged.
  ///
  /// In en, this message translates to:
  /// **'Plans changed'**
  String get cancelReasonPlansChanged;

  /// No description provided for @cancelReasonPickupTooLong.
  ///
  /// In en, this message translates to:
  /// **'Pickup is taking too long'**
  String get cancelReasonPickupTooLong;

  /// No description provided for @cancelReasonIncorrectDetails.
  ///
  /// In en, this message translates to:
  /// **'Incorrect delivery details'**
  String get cancelReasonIncorrectDetails;

  /// No description provided for @cancelReasonBookedByMistake.
  ///
  /// In en, this message translates to:
  /// **'Booked by mistake'**
  String get cancelReasonBookedByMistake;

  /// No description provided for @cancelReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other reason'**
  String get cancelReasonOther;

  /// No description provided for @keepOrder.
  ///
  /// In en, this message translates to:
  /// **'Keep my delivery'**
  String get keepOrder;

  /// No description provided for @orderCancelled.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled'**
  String get orderCancelled;

  /// No description provided for @rateDelivery.
  ///
  /// In en, this message translates to:
  /// **'Rate your delivery'**
  String get rateDelivery;

  /// No description provided for @rateBody.
  ///
  /// In en, this message translates to:
  /// **'Your rating helps us keep a great services'**
  String get rateBody;

  /// No description provided for @commentHint.
  ///
  /// In en, this message translates to:
  /// **'Add a comment (optional)'**
  String get commentHint;

  /// No description provided for @thanksForRating.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your feedback!'**
  String get thanksForRating;

  /// No description provided for @alreadyRated.
  ///
  /// In en, this message translates to:
  /// **'You rated this order'**
  String get alreadyRated;

  /// No description provided for @reorder.
  ///
  /// In en, this message translates to:
  /// **'Order again'**
  String get reorder;

  /// No description provided for @fromLabel.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromLabel;

  /// No description provided for @toLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toLabel;

  /// No description provided for @deliveryFeeCashReceiver.
  ///
  /// In en, this message translates to:
  /// **'Delivery fee · Cash from receiver at dropdown'**
  String get deliveryFeeCashReceiver;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// No description provided for @trackingTitle.
  ///
  /// In en, this message translates to:
  /// **'Live tracking'**
  String get trackingTitle;

  /// No description provided for @riderOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'Your rider is on the way'**
  String get riderOnTheWay;

  /// No description provided for @arrivalEstimate.
  ///
  /// In en, this message translates to:
  /// **'Arrival estimate'**
  String get arrivalEstimate;

  /// No description provided for @timeRemaining.
  ///
  /// In en, this message translates to:
  /// **'Time remaining'**
  String get timeRemaining;

  /// No description provided for @searchingRider.
  ///
  /// In en, this message translates to:
  /// **'Looking for a rider near you…'**
  String get searchingRider;

  /// No description provided for @vehicleLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get vehicleLabel;

  /// No description provided for @yourDriver.
  ///
  /// In en, this message translates to:
  /// **'Your driver'**
  String get yourDriver;

  /// No description provided for @noRatingsYet.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet'**
  String get noRatingsYet;

  /// No description provided for @ratingsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} ratings'**
  String ratingsCountLabel(int count);

  /// No description provided for @plateLabel.
  ///
  /// In en, this message translates to:
  /// **'Plate'**
  String get plateLabel;

  /// No description provided for @callingNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Calling is not available in the demo'**
  String get callingNotAvailable;

  /// No description provided for @viewReceipt.
  ///
  /// In en, this message translates to:
  /// **'View receipt'**
  String get viewReceipt;

  /// No description provided for @needHelp.
  ///
  /// In en, this message translates to:
  /// **'Need help with this order?'**
  String get needHelp;

  /// No description provided for @packageOf.
  ///
  /// In en, this message translates to:
  /// **'Package'**
  String get packageOf;

  /// No description provided for @stopsCount.
  ///
  /// In en, this message translates to:
  /// **'{n} stops'**
  String stopsCount(String n);

  /// No description provided for @savedAddresses.
  ///
  /// In en, this message translates to:
  /// **'Saved addresses'**
  String get savedAddresses;

  /// No description provided for @addAddress.
  ///
  /// In en, this message translates to:
  /// **'Add address'**
  String get addAddress;

  /// No description provided for @editAddress.
  ///
  /// In en, this message translates to:
  /// **'Edit address'**
  String get editAddress;

  /// No description provided for @labelHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get labelHome;

  /// No description provided for @labelWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get labelWork;

  /// No description provided for @labelOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get labelOther;

  /// No description provided for @addressLine.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLine;

  /// No description provided for @addressNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes (building, floor, landmark)'**
  String get addressNotes;

  /// No description provided for @deleteAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this address?'**
  String get deleteAddressTitle;

  /// No description provided for @noAddresses.
  ///
  /// In en, this message translates to:
  /// **'No saved addresses'**
  String get noAddresses;

  /// No description provided for @noAddressesBody.
  ///
  /// In en, this message translates to:
  /// **'Save your home, work and favourite places for faster ordering.'**
  String get noAddressesBody;

  /// No description provided for @addressSaved.
  ///
  /// In en, this message translates to:
  /// **'Address saved'**
  String get addressSaved;

  /// No description provided for @addressDeleted.
  ///
  /// In en, this message translates to:
  /// **'Address deleted'**
  String get addressDeleted;

  /// No description provided for @searchPlaces.
  ///
  /// In en, this message translates to:
  /// **'Search for a place'**
  String get searchPlaces;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use current location'**
  String get useCurrentLocation;

  /// No description provided for @nearbyPlaces.
  ///
  /// In en, this message translates to:
  /// **'Nearby places'**
  String get nearbyPlaces;

  /// No description provided for @confirmLocation.
  ///
  /// In en, this message translates to:
  /// **'Confirm location'**
  String get confirmLocation;

  /// No description provided for @enterAddressManually.
  ///
  /// In en, this message translates to:
  /// **'Type the full address'**
  String get enterAddressManually;

  /// No description provided for @buildingName.
  ///
  /// In en, this message translates to:
  /// **'Building name'**
  String get buildingName;

  /// No description provided for @apartmentNumber.
  ///
  /// In en, this message translates to:
  /// **'Apartment number'**
  String get apartmentNumber;

  /// No description provided for @addressRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter an address'**
  String get addressRequired;

  /// No description provided for @locationPickerHint.
  ///
  /// In en, this message translates to:
  /// **'Move the map, use GPS, search, or type the address'**
  String get locationPickerHint;

  /// No description provided for @useTypedAddress.
  ///
  /// In en, this message translates to:
  /// **'Use typed address'**
  String get useTypedAddress;

  /// No description provided for @moveMapToAdjust.
  ///
  /// In en, this message translates to:
  /// **'Move the map to adjust the pin'**
  String get moveMapToAdjust;

  /// No description provided for @pinnedLocation.
  ///
  /// In en, this message translates to:
  /// **'Pinned location'**
  String get pinnedLocation;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission is needed to use your current position'**
  String get locationPermissionDenied;

  /// No description provided for @searchOrPickOnMap.
  ///
  /// In en, this message translates to:
  /// **'Search or pick on the map'**
  String get searchOrPickOnMap;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResults;

  /// No description provided for @paymentsWallet.
  ///
  /// In en, this message translates to:
  /// **'Payments & rewards'**
  String get paymentsWallet;

  /// No description provided for @rushPoints.
  ///
  /// In en, this message translates to:
  /// **'Rush points'**
  String get rushPoints;

  /// No description provided for @pointsWorth.
  ///
  /// In en, this message translates to:
  /// **'Worth {amount}'**
  String pointsWorth(String amount);

  /// No description provided for @savedCards.
  ///
  /// In en, this message translates to:
  /// **'Payment methods'**
  String get savedCards;

  /// No description provided for @addCard.
  ///
  /// In en, this message translates to:
  /// **'Add card'**
  String get addCard;

  /// No description provided for @cardNumber.
  ///
  /// In en, this message translates to:
  /// **'Card number'**
  String get cardNumber;

  /// No description provided for @cardExpiry.
  ///
  /// In en, this message translates to:
  /// **'MM/YY'**
  String get cardExpiry;

  /// No description provided for @cardCvv.
  ///
  /// In en, this message translates to:
  /// **'CVV'**
  String get cardCvv;

  /// No description provided for @cardHolder.
  ///
  /// In en, this message translates to:
  /// **'Card holder name'**
  String get cardHolder;

  /// No description provided for @defaultMethod.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultMethod;

  /// No description provided for @makeDefault.
  ///
  /// In en, this message translates to:
  /// **'Make default'**
  String get makeDefault;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'Recent payments'**
  String get transactions;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No payments yet'**
  String get noTransactions;

  /// No description provided for @paymentSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Payment successful'**
  String get paymentSuccessful;

  /// No description provided for @transactionNumber.
  ///
  /// In en, this message translates to:
  /// **'Transaction number'**
  String get transactionNumber;

  /// No description provided for @downloadReceipt.
  ///
  /// In en, this message translates to:
  /// **'Download receipt'**
  String get downloadReceipt;

  /// No description provided for @receiptDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Receipt saved (demo)'**
  String get receiptDownloaded;

  /// No description provided for @receiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receiptTitle;

  /// No description provided for @paidAt.
  ///
  /// In en, this message translates to:
  /// **'Paid at'**
  String get paidAt;

  /// No description provided for @inviteFriends.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get inviteFriends;

  /// No description provided for @inviteBody.
  ///
  /// In en, this message translates to:
  /// **'Share your link and earn points when your friends sign up and complete orders.'**
  String get inviteBody;

  /// No description provided for @yourCode.
  ///
  /// In en, this message translates to:
  /// **'Your code'**
  String get yourCode;

  /// No description provided for @codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get codeCopied;

  /// No description provided for @cardAdded.
  ///
  /// In en, this message translates to:
  /// **'Card added'**
  String get cardAdded;

  /// No description provided for @cashLabel.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cashLabel;

  /// No description provided for @invalidCard.
  ///
  /// In en, this message translates to:
  /// **'Check your card details'**
  String get invalidCard;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get myProfile;

  /// No description provided for @profileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The details that keep you moving.'**
  String get profileSubtitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your RUSH, your way.'**
  String get settingsSubtitle;

  /// No description provided for @hereToHelp.
  ///
  /// In en, this message translates to:
  /// **'Here to help'**
  String get hereToHelp;

  /// No description provided for @helpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get helpSupport;

  /// No description provided for @helpSupportHint.
  ///
  /// In en, this message translates to:
  /// **'Delivery questions? Talk to us.'**
  String get helpSupportHint;

  /// No description provided for @settingsHint.
  ///
  /// In en, this message translates to:
  /// **'Language, notifications and security'**
  String get settingsHint;

  /// No description provided for @addNewAddress.
  ///
  /// In en, this message translates to:
  /// **'Add a new address'**
  String get addNewAddress;

  /// No description provided for @privacySecurity.
  ///
  /// In en, this message translates to:
  /// **'Privacy & security'**
  String get privacySecurity;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @setPassword.
  ///
  /// In en, this message translates to:
  /// **'Set password'**
  String get setPassword;

  /// No description provided for @setPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a password for your account.'**
  String get setPasswordSubtitle;

  /// No description provided for @changePasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update your password to keep your account secure.'**
  String get changePasswordSubtitle;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmNewPassword;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get passwordMinLength;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordMismatch;

  /// No description provided for @passwordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated'**
  String get passwordUpdated;

  /// No description provided for @passwordSet.
  ///
  /// In en, this message translates to:
  /// **'Password set'**
  String get passwordSet;

  /// No description provided for @savePassword.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get savePassword;

  /// No description provided for @myWallet.
  ///
  /// In en, this message translates to:
  /// **'My Wallet'**
  String get myWallet;

  /// No description provided for @loyaltyPoint.
  ///
  /// In en, this message translates to:
  /// **'Loyalty Point'**
  String get loyaltyPoint;

  /// No description provided for @deliveringAcross.
  ///
  /// In en, this message translates to:
  /// **'Delivering across Dubai, UAE.'**
  String get deliveringAcross;

  /// No description provided for @changeMobileRequiresSms.
  ///
  /// In en, this message translates to:
  /// **'Changing your mobile number requires SMS verification. Existing orders keep their original contact details.'**
  String get changeMobileRequiresSms;

  /// No description provided for @mobileNumberRegion.
  ///
  /// In en, this message translates to:
  /// **'Mobile number · UAE'**
  String get mobileNumberRegion;

  /// No description provided for @chooseYourLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseYourLanguage;

  /// No description provided for @englishDirectionHint.
  ///
  /// In en, this message translates to:
  /// **'English · Left to right'**
  String get englishDirectionHint;

  /// No description provided for @arabicDirectionHint.
  ///
  /// In en, this message translates to:
  /// **'Arabic · Right to left'**
  String get arabicDirectionHint;

  /// No description provided for @saveLanguage.
  ///
  /// In en, this message translates to:
  /// **'Save language'**
  String get saveLanguage;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileUpdated;

  /// No description provided for @ordersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} orders'**
  String ordersCount(String count);

  /// No description provided for @menuNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get menuNotifications;

  /// No description provided for @menuAbout.
  ///
  /// In en, this message translates to:
  /// **'About Rush'**
  String get menuAbout;

  /// No description provided for @menuTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms & privacy'**
  String get menuTerms;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get themeLabel;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @pushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get pushNotifications;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This will permanently remove your account and saved data.'**
  String get deleteAccountBody;

  /// No description provided for @logoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get logoutConfirm;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(String version);

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'A fast, reliable and convenient delivery service across the UAE.'**
  String get aboutBody;

  /// No description provided for @aboutTagline.
  ///
  /// In en, this message translates to:
  /// **'A fast, reliable and convenient delivery service across the UAE.'**
  String get aboutTagline;

  /// No description provided for @aboutPillarFast.
  ///
  /// In en, this message translates to:
  /// **'Fast Delivery'**
  String get aboutPillarFast;

  /// No description provided for @aboutPillarSafe.
  ///
  /// In en, this message translates to:
  /// **'Safe & Secure'**
  String get aboutPillarSafe;

  /// No description provided for @aboutPillarSupport.
  ///
  /// In en, this message translates to:
  /// **'Dedicated Support'**
  String get aboutPillarSupport;

  /// No description provided for @aboutMissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Our Mission'**
  String get aboutMissionTitle;

  /// No description provided for @aboutMissionBody.
  ///
  /// In en, this message translates to:
  /// **'To make delivery simple, fast, and reliable for everyone in the UAE.'**
  String get aboutMissionBody;

  /// No description provided for @aboutVisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Our Vision'**
  String get aboutVisionTitle;

  /// No description provided for @aboutVisionBody.
  ///
  /// In en, this message translates to:
  /// **'To be the most trusted and preferred delivery service in the region.'**
  String get aboutVisionBody;

  /// No description provided for @aboutWhyTitle.
  ///
  /// In en, this message translates to:
  /// **'Why Choose RUSH?'**
  String get aboutWhyTitle;

  /// No description provided for @aboutWhy1.
  ///
  /// In en, this message translates to:
  /// **'On-time and reliable delivery'**
  String get aboutWhy1;

  /// No description provided for @aboutWhy2.
  ///
  /// In en, this message translates to:
  /// **'Real-time order tracking'**
  String get aboutWhy2;

  /// No description provided for @aboutWhy3.
  ///
  /// In en, this message translates to:
  /// **'A smooth and secure experience'**
  String get aboutWhy3;

  /// No description provided for @aboutContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Get in touch'**
  String get aboutContactTitle;

  /// No description provided for @callUs.
  ///
  /// In en, this message translates to:
  /// **'Call Us'**
  String get callUs;

  /// No description provided for @supportPhoneMasked.
  ///
  /// In en, this message translates to:
  /// **'+971 ** **** ****'**
  String get supportPhoneMasked;

  /// No description provided for @whatsappSupport.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsappSupport;

  /// No description provided for @rushDeliveryServices.
  ///
  /// In en, this message translates to:
  /// **'RUSH Delivery Services'**
  String get rushDeliveryServices;

  /// No description provided for @myWalletTitle.
  ///
  /// In en, this message translates to:
  /// **'My Wallet'**
  String get myWalletTitle;

  /// No description provided for @availableBalance.
  ///
  /// In en, this message translates to:
  /// **'Available Balance'**
  String get availableBalance;

  /// No description provided for @historyOrders.
  ///
  /// In en, this message translates to:
  /// **'History Orders'**
  String get historyOrders;

  /// No description provided for @loyaltyPointTitle.
  ///
  /// In en, this message translates to:
  /// **'Loyalty Point'**
  String get loyaltyPointTitle;

  /// No description provided for @yourPoints.
  ///
  /// In en, this message translates to:
  /// **'Your Point'**
  String get yourPoints;

  /// No description provided for @goldMember.
  ///
  /// In en, this message translates to:
  /// **'Gold Member'**
  String get goldMember;

  /// No description provided for @keepGoingPoints.
  ///
  /// In en, this message translates to:
  /// **'Keep going! {count} points to reach Platinum.'**
  String keepGoingPoints(String count);

  /// No description provided for @redeemYourPoints.
  ///
  /// In en, this message translates to:
  /// **'Redeem Your Points'**
  String get redeemYourPoints;

  /// No description provided for @seeAllRewards.
  ///
  /// In en, this message translates to:
  /// **'See All Rewards'**
  String get seeAllRewards;

  /// No description provided for @pointsHistory.
  ///
  /// In en, this message translates to:
  /// **'Points History'**
  String get pointsHistory;

  /// No description provided for @rewardRedemption.
  ///
  /// In en, this message translates to:
  /// **'Reward Redemption'**
  String get rewardRedemption;

  /// No description provided for @aed10Off.
  ///
  /// In en, this message translates to:
  /// **'AED 10 Off'**
  String get aed10Off;

  /// No description provided for @freeDeliveryReward.
  ///
  /// In en, this message translates to:
  /// **'Free Delivery'**
  String get freeDeliveryReward;

  /// No description provided for @forOrdersAbove50.
  ///
  /// In en, this message translates to:
  /// **'For orders above AED 50'**
  String get forOrdersAbove50;

  /// No description provided for @onYourNextOrder.
  ///
  /// In en, this message translates to:
  /// **'On your next order'**
  String get onYourNextOrder;

  /// No description provided for @redeemPts.
  ///
  /// In en, this message translates to:
  /// **'Redeem {count} Pts'**
  String redeemPts(String count);

  /// No description provided for @notificationsToday.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get notificationsToday;

  /// No description provided for @notificationsYesterday.
  ///
  /// In en, this message translates to:
  /// **'YESTERDAY'**
  String get notificationsYesterday;

  /// No description provided for @unreadCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String unreadCountLabel(String count);

  /// No description provided for @supportEmail.
  ///
  /// In en, this message translates to:
  /// **'support@rush.ae'**
  String get supportEmail;

  /// No description provided for @termsBody.
  ///
  /// In en, this message translates to:
  /// **'1. Rush connects you with independent riders to deliver items you request.\n2. Prohibited items cannot be delivered.\n3. Prices shown before you confirm are final unless the route changes.\n4. Orders can be cancelled before a rider accepts.'**
  String get termsBody;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'We only use your location to match riders and show tracking. We never sell your personal data.'**
  String get privacyBody;

  /// No description provided for @guestProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to unlock your profile'**
  String get guestProfileTitle;

  /// No description provided for @guestProfileBody.
  ///
  /// In en, this message translates to:
  /// **'Manage orders, addresses and rewards in one place.'**
  String get guestProfileBody;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllRead;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get noNotifications;

  /// No description provided for @noNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'Updates about your orders will appear here.'**
  String get noNotificationsBody;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supportTitle;

  /// No description provided for @supportHeadline.
  ///
  /// In en, this message translates to:
  /// **'How can we help?'**
  String get supportHeadline;

  /// No description provided for @chatWithUs.
  ///
  /// In en, this message translates to:
  /// **'Chat with us'**
  String get chatWithUs;

  /// No description provided for @chatWithUsDesc.
  ///
  /// In en, this message translates to:
  /// **'We usually reply within a few minutes'**
  String get chatWithUsDesc;

  /// No description provided for @emailUs.
  ///
  /// In en, this message translates to:
  /// **'Email us'**
  String get emailUs;

  /// No description provided for @createTicket.
  ///
  /// In en, this message translates to:
  /// **'Create ticket'**
  String get createTicket;

  /// No description provided for @myTickets.
  ///
  /// In en, this message translates to:
  /// **'My tickets'**
  String get myTickets;

  /// No description provided for @ticketOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get ticketOpen;

  /// No description provided for @ticketInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get ticketInProgress;

  /// No description provided for @ticketResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get ticketResolved;

  /// No description provided for @ticketClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get ticketClosed;

  /// No description provided for @issueType.
  ///
  /// In en, this message translates to:
  /// **'Issue type'**
  String get issueType;

  /// No description provided for @issueDelay.
  ///
  /// In en, this message translates to:
  /// **'Delivery delay'**
  String get issueDelay;

  /// No description provided for @issueDamaged.
  ///
  /// In en, this message translates to:
  /// **'Damaged or missing item'**
  String get issueDamaged;

  /// No description provided for @issuePayment.
  ///
  /// In en, this message translates to:
  /// **'Payment issue'**
  String get issuePayment;

  /// No description provided for @issueAccount.
  ///
  /// In en, this message translates to:
  /// **'Account issue'**
  String get issueAccount;

  /// No description provided for @issueOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get issueOther;

  /// No description provided for @relatedTo.
  ///
  /// In en, this message translates to:
  /// **'Related to'**
  String get relatedTo;

  /// No description provided for @relatedAccount.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get relatedAccount;

  /// No description provided for @relatedOrder.
  ///
  /// In en, this message translates to:
  /// **'An order'**
  String get relatedOrder;

  /// No description provided for @orderNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Order number'**
  String get orderNumberLabel;

  /// No description provided for @orderNumberHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. RSH-123456'**
  String get orderNumberHint;

  /// No description provided for @subjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subjectLabel;

  /// No description provided for @issueDescription.
  ///
  /// In en, this message translates to:
  /// **'Issue description'**
  String get issueDescription;

  /// No description provided for @describeIssue.
  ///
  /// In en, this message translates to:
  /// **'Write the details here…'**
  String get describeIssue;

  /// No description provided for @attachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachments;

  /// No description provided for @attachmentHint.
  ///
  /// In en, this message translates to:
  /// **'PNG, JPG or PDF up to 10MB'**
  String get attachmentHint;

  /// No description provided for @fileAttached.
  ///
  /// In en, this message translates to:
  /// **'File attached'**
  String get fileAttached;

  /// No description provided for @ticketCreated.
  ///
  /// In en, this message translates to:
  /// **'Ticket created'**
  String get ticketCreated;

  /// No description provided for @ticketNumber.
  ///
  /// In en, this message translates to:
  /// **'Ticket #{id}'**
  String ticketNumber(String id);

  /// No description provided for @faqTitle.
  ///
  /// In en, this message translates to:
  /// **'Frequently asked questions'**
  String get faqTitle;

  /// No description provided for @faq1q.
  ///
  /// In en, this message translates to:
  /// **'How do I track my order?'**
  String get faq1q;

  /// No description provided for @faq1a.
  ///
  /// In en, this message translates to:
  /// **'Open Orders, choose your active order and tap Track order to see your rider live.'**
  String get faq1a;

  /// No description provided for @faq2q.
  ///
  /// In en, this message translates to:
  /// **'Can I cancel an order?'**
  String get faq2q;

  /// No description provided for @faq2a.
  ///
  /// In en, this message translates to:
  /// **'Yes, until a rider accepts it. Card payments are refunded to the original method.'**
  String get faq2a;

  /// No description provided for @faq3q.
  ///
  /// In en, this message translates to:
  /// **'How is the price calculated?'**
  String get faq3q;

  /// No description provided for @faq3a.
  ///
  /// In en, this message translates to:
  /// **'The price depends on the service, delivery speed and distance. You see the total before confirming.'**
  String get faq3a;

  /// No description provided for @faq4q.
  ///
  /// In en, this message translates to:
  /// **'What can I not send?'**
  String get faq4q;

  /// No description provided for @faq4a.
  ///
  /// In en, this message translates to:
  /// **'Illegal, dangerous or perishable-without-packaging items cannot be delivered.'**
  String get faq4a;

  /// No description provided for @noTickets.
  ///
  /// In en, this message translates to:
  /// **'No tickets yet'**
  String get noTickets;

  /// No description provided for @noTicketsBody.
  ///
  /// In en, this message translates to:
  /// **'Create a ticket and our team will get back to you.'**
  String get noTicketsBody;

  /// No description provided for @submittedOn.
  ///
  /// In en, this message translates to:
  /// **'Submitted {date}'**
  String submittedOn(String date);

  /// No description provided for @allTab.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allTab;

  /// No description provided for @aboutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who we are and how to stay connected'**
  String get aboutSubtitle;

  /// No description provided for @followUs.
  ///
  /// In en, this message translates to:
  /// **'Follow Us'**
  String get followUs;

  /// No description provided for @followUsHint.
  ///
  /// In en, this message translates to:
  /// **'Stay connected with RUSH for the latest updates & offers'**
  String get followUsHint;

  /// No description provided for @createTicketHero.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your issue'**
  String get createTicketHero;

  /// No description provided for @createTicketHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Create a support ticket and our team will get back to you soon.'**
  String get createTicketHeroBody;

  /// No description provided for @selectIssueType.
  ///
  /// In en, this message translates to:
  /// **'Select issue type'**
  String get selectIssueType;

  /// No description provided for @relatedToOptional.
  ///
  /// In en, this message translates to:
  /// **'Related To (Optional)'**
  String get relatedToOptional;

  /// No description provided for @orderNumberOptional.
  ///
  /// In en, this message translates to:
  /// **'Order Number (Optional)'**
  String get orderNumberOptional;

  /// No description provided for @describeTheIssue.
  ///
  /// In en, this message translates to:
  /// **'Describe the issue'**
  String get describeTheIssue;

  /// No description provided for @privacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Learn how RUSH collects, uses and protects your information.'**
  String get privacySubtitle;

  /// No description provided for @privacyCollectTitle.
  ///
  /// In en, this message translates to:
  /// **'Information We Collect'**
  String get privacyCollectTitle;

  /// No description provided for @privacyCollectBody.
  ///
  /// In en, this message translates to:
  /// **'The personal and usage information we may collect when you use RUSH.'**
  String get privacyCollectBody;

  /// No description provided for @privacyCollectDetail.
  ///
  /// In en, this message translates to:
  /// **'We may collect your name, phone number, email, delivery addresses, device information, and location data needed to match riders and complete deliveries.'**
  String get privacyCollectDetail;

  /// No description provided for @privacyUseTitle.
  ///
  /// In en, this message translates to:
  /// **'How We Use Your Information'**
  String get privacyUseTitle;

  /// No description provided for @privacyUseBody.
  ///
  /// In en, this message translates to:
  /// **'To provide, improve and personalize our services.'**
  String get privacyUseBody;

  /// No description provided for @privacyUseDetail.
  ///
  /// In en, this message translates to:
  /// **'We use your information to create and manage your account, process orders, communicate updates, improve the app, and keep the platform secure.'**
  String get privacyUseDetail;

  /// No description provided for @privacySecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Data Security'**
  String get privacySecurityTitle;

  /// No description provided for @privacySecurityBody.
  ///
  /// In en, this message translates to:
  /// **'How we keep your information safe and protected.'**
  String get privacySecurityBody;

  /// No description provided for @privacySecurityDetail.
  ///
  /// In en, this message translates to:
  /// **'We apply industry-standard safeguards, access controls, and encryption in transit where appropriate to protect your data.'**
  String get privacySecurityDetail;

  /// No description provided for @privacyShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Information Sharing'**
  String get privacyShareTitle;

  /// No description provided for @privacyShareBody.
  ///
  /// In en, this message translates to:
  /// **'When and with whom we may share your information.'**
  String get privacyShareBody;

  /// No description provided for @privacyShareDetail.
  ///
  /// In en, this message translates to:
  /// **'We share limited data with riders and partners only as needed to fulfill your delivery, and with service providers under confidentiality. We do not sell your personal data.'**
  String get privacyShareDetail;

  /// No description provided for @privacyCookiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Cookies'**
  String get privacyCookiesTitle;

  /// No description provided for @privacyCookiesBody.
  ///
  /// In en, this message translates to:
  /// **'How we use cookies to enhance your experience.'**
  String get privacyCookiesBody;

  /// No description provided for @privacyCookiesDetail.
  ///
  /// In en, this message translates to:
  /// **'We may use cookies and similar technologies for session management, preferences, analytics, and to improve performance.'**
  String get privacyCookiesDetail;

  /// No description provided for @privacyAgreeBanner.
  ///
  /// In en, this message translates to:
  /// **'By using RUSH, you agree to the terms of this Privacy Policy.'**
  String get privacyAgreeBanner;

  /// No description provided for @privacyLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: 3 November 2026.'**
  String get privacyLastUpdated;

  /// No description provided for @termsAndDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service & Disclaimer'**
  String get termsAndDisclaimer;

  /// No description provided for @termsImportantNotice.
  ///
  /// In en, this message translates to:
  /// **'Important notice'**
  String get termsImportantNotice;

  /// No description provided for @termsIntro.
  ///
  /// In en, this message translates to:
  /// **'By using RUSH delivery services, you acknowledge and agree to the following terms and conditions.'**
  String get termsIntro;

  /// No description provided for @termsPoint1Title.
  ///
  /// In en, this message translates to:
  /// **'Responsibility for Shipments'**
  String get termsPoint1Title;

  /// No description provided for @termsPoint1Body.
  ///
  /// In en, this message translates to:
  /// **'RUSH acts as an intermediary between customers and delivery drivers. We are not responsible for the contents of packages sent through our platform.'**
  String get termsPoint1Body;

  /// No description provided for @termsPoint2Title.
  ///
  /// In en, this message translates to:
  /// **'Prohibited Items'**
  String get termsPoint2Title;

  /// No description provided for @termsPoint2Body.
  ///
  /// In en, this message translates to:
  /// **'Users are prohibited from sending illegal, dangerous, hazardous, prohibited, or restricted items through the service.'**
  String get termsPoint2Body;

  /// No description provided for @termsPoint3Title.
  ///
  /// In en, this message translates to:
  /// **'Package Contents'**
  String get termsPoint3Title;

  /// No description provided for @termsPoint3Body.
  ///
  /// In en, this message translates to:
  /// **'The sender is solely responsible for ensuring that the package contents are lawful, properly packed, and accurately declared.'**
  String get termsPoint3Body;

  /// No description provided for @termsPoint4Title.
  ///
  /// In en, this message translates to:
  /// **'Loss or Damage'**
  String get termsPoint4Title;

  /// No description provided for @termsPoint4Body.
  ///
  /// In en, this message translates to:
  /// **'RUSH shall not be held liable for loss, damage, theft, leakage, or any consequences arising from the contents of a shipment, improper packaging, or inaccurate information provided by the sender.'**
  String get termsPoint4Body;

  /// No description provided for @termsPoint5Title.
  ///
  /// In en, this message translates to:
  /// **'Legal Compliance'**
  String get termsPoint5Title;

  /// No description provided for @termsPoint5Body.
  ///
  /// In en, this message translates to:
  /// **'The sender assumes full responsibility for any legal consequences, claims, penalties, or disputes related to the package contents.'**
  String get termsPoint5Body;

  /// No description provided for @termsPoint6Title.
  ///
  /// In en, this message translates to:
  /// **'Acceptance of Terms'**
  String get termsPoint6Title;

  /// No description provided for @termsPoint6Body.
  ///
  /// In en, this message translates to:
  /// **'By proceeding with your shipment, you confirm that you have read, understood, and agreed to this disclaimer.'**
  String get termsPoint6Body;

  /// No description provided for @termsTagline.
  ///
  /// In en, this message translates to:
  /// **'Delivering with care, moving with trust.'**
  String get termsTagline;

  /// No description provided for @supportTicketsTitle.
  ///
  /// In en, this message translates to:
  /// **'Support Tickets'**
  String get supportTicketsTitle;

  /// No description provided for @supportTicketsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a ticket for any issue and track its status until it\'s resolved.'**
  String get supportTicketsSubtitle;

  /// No description provided for @createNewTicket.
  ///
  /// In en, this message translates to:
  /// **'Create New Ticket'**
  String get createNewTicket;

  /// No description provided for @createTicketSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us what happened and we will follow up.'**
  String get createTicketSubtitle;

  /// No description provided for @commonTopics.
  ///
  /// In en, this message translates to:
  /// **'Common Topics'**
  String get commonTopics;

  /// No description provided for @topicOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders & Delivery'**
  String get topicOrders;

  /// No description provided for @topicPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments & Refunds'**
  String get topicPayments;

  /// No description provided for @topicAccount.
  ///
  /// In en, this message translates to:
  /// **'Account & Profile'**
  String get topicAccount;

  /// No description provided for @topicApp.
  ///
  /// In en, this message translates to:
  /// **'App & Technical'**
  String get topicApp;

  /// No description provided for @howItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it works?'**
  String get howItWorks;

  /// No description provided for @howItWorksBody.
  ///
  /// In en, this message translates to:
  /// **'Create a ticket, get a reference number, and follow its status here until it\'s resolved.'**
  String get howItWorksBody;

  /// No description provided for @optionalLabel.
  ///
  /// In en, this message translates to:
  /// **'(Optional)'**
  String get optionalLabel;

  /// No description provided for @orderNumberHintShort.
  ///
  /// In en, this message translates to:
  /// **'e.g. RS-78452'**
  String get orderNumberHintShort;

  /// No description provided for @describeIssueFigma.
  ///
  /// In en, this message translates to:
  /// **'Write the details of your issue...'**
  String get describeIssueFigma;

  /// No description provided for @submitTicket.
  ///
  /// In en, this message translates to:
  /// **'Submit Ticket'**
  String get submitTicket;

  /// No description provided for @notificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Order updates and account alerts'**
  String get notificationsSubtitle;

  /// No description provided for @inviteGoal.
  ///
  /// In en, this message translates to:
  /// **'Invite {count} friends who each complete {orders} orders'**
  String inviteGoal(String count, String orders);

  /// No description provided for @pointsFromInvites.
  ///
  /// In en, this message translates to:
  /// **'Friend invites reward'**
  String get pointsFromInvites;

  /// No description provided for @pointsRefunded.
  ///
  /// In en, this message translates to:
  /// **'Points returned'**
  String get pointsRefunded;

  /// No description provided for @pointsAdjusted.
  ///
  /// In en, this message translates to:
  /// **'Balance adjustment'**
  String get pointsAdjusted;

  /// No description provided for @pointsOpeningBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get pointsOpeningBalance;

  /// No description provided for @noPointsYet.
  ///
  /// In en, this message translates to:
  /// **'No points activity yet'**
  String get noPointsYet;

  /// No description provided for @inviteCodeOptional.
  ///
  /// In en, this message translates to:
  /// **'Invite code (optional)'**
  String get inviteCodeOptional;

  /// No description provided for @friendsJoined.
  ///
  /// In en, this message translates to:
  /// **'{count} joined'**
  String friendsJoined(String count);

  /// No description provided for @inviteLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite link copied'**
  String get inviteLinkCopied;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @licencePhotoRequired.
  ///
  /// In en, this message translates to:
  /// **'Please add a photo of your licence'**
  String get licencePhotoRequired;

  /// No description provided for @photoPickFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the photo. Check app permissions.'**
  String get photoPickFailed;

  /// No description provided for @stopPickup.
  ///
  /// In en, this message translates to:
  /// **'pickup'**
  String get stopPickup;

  /// No description provided for @stopDropoff.
  ///
  /// In en, this message translates to:
  /// **'dropdown'**
  String get stopDropoff;

  /// No description provided for @stopPickupN.
  ///
  /// In en, this message translates to:
  /// **'pickup {n} of {total}'**
  String stopPickupN(int n, int total);

  /// No description provided for @stopDropoffN.
  ///
  /// In en, this message translates to:
  /// **'dropdown {n} of {total}'**
  String stopDropoffN(int n, int total);

  /// No description provided for @headingTo.
  ///
  /// In en, this message translates to:
  /// **'On the way to {place}'**
  String headingTo(String place);

  /// No description provided for @newDriver.
  ///
  /// In en, this message translates to:
  /// **'New driver'**
  String get newDriver;

  /// No description provided for @deliveryCodeHint.
  ///
  /// In en, this message translates to:
  /// **'The receiver gets an SMS code to give the driver at delivery.'**
  String get deliveryCodeHint;

  /// No description provided for @queueTitle.
  ///
  /// In en, this message translates to:
  /// **'You are in the driver\'s queue'**
  String get queueTitle;

  /// No description provided for @queuePosition.
  ///
  /// In en, this message translates to:
  /// **'#{position}'**
  String queuePosition(int position);

  /// No description provided for @queueAhead.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The driver has 1 order to finish before yours.} other{The driver has {count} orders to finish before yours.}}'**
  String queueAhead(int count);

  /// No description provided for @queueStartsIn.
  ///
  /// In en, this message translates to:
  /// **'He will head to your pickup in about {minutes} min'**
  String queueStartsIn(int minutes);

  /// No description provided for @queueLiveSoon.
  ///
  /// In en, this message translates to:
  /// **'Live tracking opens automatically when your turn comes.'**
  String get queueLiveSoon;

  /// No description provided for @collectGoodsTitle.
  ///
  /// In en, this message translates to:
  /// **'Collect the goods value from the receiver'**
  String get collectGoodsTitle;

  /// No description provided for @collectGoodsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The driver takes the price of the goods in cash, whoever pays the delivery.'**
  String get collectGoodsSubtitle;

  /// No description provided for @whichReceiverPaysGoods.
  ///
  /// In en, this message translates to:
  /// **'Which receiver pays for the goods?'**
  String get whichReceiverPaysGoods;

  /// No description provided for @minOrderFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Minimum order fee'**
  String get minOrderFeeLabel;

  /// No description provided for @rushFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Rush In Minutes fee'**
  String get rushFeeLabel;

  /// No description provided for @minOrderFeeHint.
  ///
  /// In en, this message translates to:
  /// **'Minimum order fee {amount} is added to the per-km price.'**
  String minOrderFeeHint(String amount);

  /// No description provided for @officeNumber.
  ///
  /// In en, this message translates to:
  /// **'Office number'**
  String get officeNumber;

  /// No description provided for @placeTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Is this place home or work?'**
  String get placeTypeTitle;

  /// No description provided for @placeDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Help the driver find you: building and unit number.'**
  String get placeDetailsHint;

  /// No description provided for @senderLabel.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get senderLabel;

  /// No description provided for @receiverLabel.
  ///
  /// In en, this message translates to:
  /// **'Receiver'**
  String get receiverLabel;

  /// No description provided for @estimatedDeliveryAfterPickup.
  ///
  /// In en, this message translates to:
  /// **'Estimated delivery: {minutes} min after pickup.'**
  String estimatedDeliveryAfterPickup(String minutes);

  /// No description provided for @standardTimeNote.
  ///
  /// In en, this message translates to:
  /// **'Delivery time will show once your order is created and a driver is assigned, based on the orders the driver already has.'**
  String get standardTimeNote;

  /// No description provided for @stepPackage.
  ///
  /// In en, this message translates to:
  /// **'Package'**
  String get stepPackage;

  /// No description provided for @payReceiverCashLine.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery · Receiver pays at dropdown'**
  String get payReceiverCashLine;

  /// No description provided for @paySenderCashLine.
  ///
  /// In en, this message translates to:
  /// **'Cash · You pay the driver at pickup'**
  String get paySenderCashLine;

  /// No description provided for @totalDeliveryFee.
  ///
  /// In en, this message translates to:
  /// **'Total delivery fee'**
  String get totalDeliveryFee;

  /// No description provided for @whoPaysDelivery.
  ///
  /// In en, this message translates to:
  /// **'Who pays the delivery?'**
  String get whoPaysDelivery;

  /// No description provided for @pickOnMap.
  ///
  /// In en, this message translates to:
  /// **'Choose a new place on the map'**
  String get pickOnMap;

  /// No description provided for @assistantTitle.
  ///
  /// In en, this message translates to:
  /// **'Rush Assistant'**
  String get assistantTitle;

  /// No description provided for @assistantWelcome.
  ///
  /// In en, this message translates to:
  /// **'Hi! Ask me about your orders, tracking, prices or addresses, in Arabic or English.'**
  String get assistantWelcome;

  /// No description provided for @assistantHint.
  ///
  /// In en, this message translates to:
  /// **'Ask anything…'**
  String get assistantHint;

  /// No description provided for @assistantError.
  ///
  /// In en, this message translates to:
  /// **'The assistant is not reachable right now. Try again.'**
  String get assistantError;

  /// No description provided for @assistantConfirm.
  ///
  /// In en, this message translates to:
  /// **'Do you want me to do this?'**
  String get assistantConfirm;

  /// No description provided for @saveCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Save a card for faster checkout'**
  String get saveCardTitle;

  /// No description provided for @saveCardBody.
  ///
  /// In en, this message translates to:
  /// **'Your card details are entered in Stripe\'s secure form. Rush never sees or stores your full card number or CVV, only the brand, last 4 digits and expiry.'**
  String get saveCardBody;

  /// No description provided for @saveCardConsent.
  ///
  /// In en, this message translates to:
  /// **'I agree that Rush may save this card and charge it for my future Rush orders when I confirm them.'**
  String get saveCardConsent;

  /// No description provided for @addCardSecurely.
  ///
  /// In en, this message translates to:
  /// **'Add card securely'**
  String get addCardSecurely;

  /// No description provided for @cardSecureNote.
  ///
  /// In en, this message translates to:
  /// **'Secured by Stripe · 3-D Secure supported'**
  String get cardSecureNote;

  /// No description provided for @cardExpiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get cardExpiredLabel;

  /// No description provided for @deleteCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this card?'**
  String get deleteCardTitle;

  /// No description provided for @deleteCardBody.
  ///
  /// In en, this message translates to:
  /// **'{card} will be removed from your account.'**
  String deleteCardBody(String card);

  /// No description provided for @payWithLabel.
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get payWithLabel;

  /// No description provided for @newCardOption.
  ///
  /// In en, this message translates to:
  /// **'New card'**
  String get newCardOption;

  /// No description provided for @noSavedCards.
  ///
  /// In en, this message translates to:
  /// **'No saved cards yet.'**
  String get noSavedCards;

  /// No description provided for @pointsWord.
  ///
  /// In en, this message translates to:
  /// **'points'**
  String get pointsWord;

  /// No description provided for @ptsShort.
  ///
  /// In en, this message translates to:
  /// **'{count} Pts'**
  String ptsShort(String count);

  /// No description provided for @chooseLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Make RUSH feel right for you.'**
  String get chooseLanguageSubtitle;

  /// No description provided for @pushNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'Pickup and delivery updates'**
  String get pushNotificationsHint;

  /// No description provided for @englishShort.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get englishShort;

  /// No description provided for @arabicShort.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabicShort;

  /// No description provided for @cardsHeaderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pay faster with a saved card.'**
  String get cardsHeaderSubtitle;

  /// No description provided for @addNewCard.
  ///
  /// In en, this message translates to:
  /// **'Add a new card'**
  String get addNewCard;

  /// No description provided for @cardholderDefault.
  ///
  /// In en, this message translates to:
  /// **'Default card'**
  String get cardholderDefault;

  /// No description provided for @validThru.
  ///
  /// In en, this message translates to:
  /// **'VALID THRU'**
  String get validThru;

  /// No description provided for @redeemToBalanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn points into balance'**
  String get redeemToBalanceTitle;

  /// No description provided for @redeemToBalanceBody.
  ///
  /// In en, this message translates to:
  /// **'{points} points = {amount}'**
  String redeemToBalanceBody(String points, String amount);

  /// No description provided for @redeemAllPoints.
  ///
  /// In en, this message translates to:
  /// **'Redeem to balance'**
  String get redeemAllPoints;

  /// No description provided for @redeemedToBalance.
  ///
  /// In en, this message translates to:
  /// **'{amount} added to your balance'**
  String redeemedToBalance(String amount);

  /// No description provided for @earnPointsHint.
  ///
  /// In en, this message translates to:
  /// **'Earn points by inviting friends who complete their first orders.'**
  String get earnPointsHint;

  /// No description provided for @privacyAgreeNotice.
  ///
  /// In en, this message translates to:
  /// **'By using RUSH, you agree to the terms of this Privacy Policy.'**
  String get privacyAgreeNotice;

  /// No description provided for @editProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your contact details up to date.'**
  String get editProfileSubtitle;

  /// No description provided for @inviteCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite code copied'**
  String get inviteCodeCopied;

  /// No description provided for @inviteCopyMessage.
  ///
  /// In en, this message translates to:
  /// **'Copy invite message'**
  String get inviteCopyMessage;

  /// No description provided for @inviteShareMessage.
  ///
  /// In en, this message translates to:
  /// **'Join me on Rush for fast deliveries in the UAE. Use my invite code {code} when you sign up.'**
  String inviteShareMessage(String code);

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @deleteCodeSent.
  ///
  /// In en, this message translates to:
  /// **'Code sent by SMS'**
  String get deleteCodeSent;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted'**
  String get accountDeleted;

  /// No description provided for @deleteWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account is permanent. Please read what you will lose.'**
  String get deleteWarningTitle;

  /// No description provided for @deleteWhatYouLose.
  ///
  /// In en, this message translates to:
  /// **'What will be deleted'**
  String get deleteWhatYouLose;

  /// No description provided for @deleteLossProfile.
  ///
  /// In en, this message translates to:
  /// **'Your profile, name, phone number and email will be removed from Rush.'**
  String get deleteLossProfile;

  /// No description provided for @deleteLossPoints.
  ///
  /// In en, this message translates to:
  /// **'Your {points} loyalty points will be lost and cannot be converted later.'**
  String deleteLossPoints(String points);

  /// No description provided for @deleteLossWallet.
  ///
  /// In en, this message translates to:
  /// **'Your wallet balance of AED {amount} will be lost. Withdraw it first if you need it.'**
  String deleteLossWallet(String amount);

  /// No description provided for @deleteLossAddresses.
  ///
  /// In en, this message translates to:
  /// **'Your {count} saved addresses will be removed.'**
  String deleteLossAddresses(String count);

  /// No description provided for @deleteLossCards.
  ///
  /// In en, this message translates to:
  /// **'Your {count} saved cards will be removed.'**
  String deleteLossCards(String count);

  /// No description provided for @deleteLossOrders.
  ///
  /// In en, this message translates to:
  /// **'You will no longer see your {count} past orders or download their receipts.'**
  String deleteLossOrders(String count);

  /// No description provided for @deleteLossDevices.
  ///
  /// In en, this message translates to:
  /// **'You will be signed out on every device and stop receiving notifications.'**
  String get deleteLossDevices;

  /// No description provided for @deleteLossNoRestore.
  ///
  /// In en, this message translates to:
  /// **'A deleted account cannot be restored. You can sign up again with the same number, but as a new, empty account.'**
  String get deleteLossNoRestore;

  /// No description provided for @deleteBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'You cannot delete your account yet'**
  String get deleteBlockedTitle;

  /// No description provided for @deleteBlockedOrders.
  ///
  /// In en, this message translates to:
  /// **'You have active orders. Finish or cancel them first.'**
  String get deleteBlockedOrders;

  /// No description provided for @deleteBlockedDebt.
  ///
  /// In en, this message translates to:
  /// **'You owe money in your wallet. Settle it first.'**
  String get deleteBlockedDebt;

  /// No description provided for @deleteBlockedPayout.
  ///
  /// In en, this message translates to:
  /// **'A payout is still being processed. Wait until it completes.'**
  String get deleteBlockedPayout;

  /// No description provided for @deleteReasonOptional.
  ///
  /// In en, this message translates to:
  /// **'Why are you leaving? (optional)'**
  String get deleteReasonOptional;

  /// No description provided for @deleteUnderstand.
  ///
  /// In en, this message translates to:
  /// **'I understand that my account and everything in it will be deleted.'**
  String get deleteUnderstand;

  /// No description provided for @deleteEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm'**
  String get deleteEnterPassword;

  /// No description provided for @deleteCodeHint.
  ///
  /// In en, this message translates to:
  /// **'To confirm it is you, we will send a code to {phone}.'**
  String deleteCodeHint(String phone);

  /// No description provided for @deleteCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get deleteCodeLabel;

  /// No description provided for @deleteAccountForever.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccountForever;

  /// No description provided for @verifyNumberCta.
  ///
  /// In en, this message translates to:
  /// **'Verify number'**
  String get verifyNumberCta;

  /// No description provided for @createAccountCta.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccountCta;

  /// No description provided for @uploadPhotosOrFiles.
  ///
  /// In en, this message translates to:
  /// **'Upload photos or files'**
  String get uploadPhotosOrFiles;

  /// No description provided for @uploadFileTypesHint.
  ///
  /// In en, this message translates to:
  /// **'PNG, JPG or PDF (Max 10 MB)'**
  String get uploadFileTypesHint;

  /// No description provided for @relatedToLabel.
  ///
  /// In en, this message translates to:
  /// **'Related To'**
  String get relatedToLabel;

  /// No description provided for @orderNumberShort.
  ///
  /// In en, this message translates to:
  /// **'Order Number'**
  String get orderNumberShort;

  /// No description provided for @attachmentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachmentsLabel;

  /// No description provided for @storeOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} Orders'**
  String storeOrdersTitle(int count);

  /// No description provided for @pickedFromYourStore.
  ///
  /// In en, this message translates to:
  /// **'Will be picked up from your store'**
  String get pickedFromYourStore;

  /// No description provided for @storeOrderConfirmedBody.
  ///
  /// In en, this message translates to:
  /// **'Your delivery request has been successfully submitted. Sit back and let RUSH handle the deliveries.'**
  String get storeOrderConfirmedBody;

  /// No description provided for @mapPickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get mapPickup;

  /// No description provided for @mapDropoff.
  ///
  /// In en, this message translates to:
  /// **'Dropdown'**
  String get mapDropoff;

  /// No description provided for @milestonePending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get milestonePending;

  /// No description provided for @parcelReadyHint.
  ///
  /// In en, this message translates to:
  /// **'Please have your parcel ready'**
  String get parcelReadyHint;

  /// No description provided for @cancelFreeBeforeRider.
  ///
  /// In en, this message translates to:
  /// **'Free before a rider is assigned'**
  String get cancelFreeBeforeRider;

  /// No description provided for @cancelDeliveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this delivery?'**
  String get cancelDeliveryTitle;

  /// No description provided for @cancelDeliverySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us why. Your feedback helps us improve.'**
  String get cancelDeliverySubtitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
