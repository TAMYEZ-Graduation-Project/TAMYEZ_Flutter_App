import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:tamyez_app/core/di/di.dart';
import 'package:tamyez_app/core/presentation/result/ui_effect.dart';
import 'package:tamyez_app/modules/auth/ui/constants/auth_widgets_keys.dart';
import 'package:tamyez_app/modules/auth/ui/screens/login/login_screen.dart';
import 'package:tamyez_app/modules/auth/ui/screens/login/sections/auth_helper_section.dart';
import 'package:tamyez_app/modules/auth/ui/screens/login/sections/login_actions_section.dart';
import 'package:tamyez_app/modules/auth/ui/screens/login/sections/login_form.dart';
import 'package:tamyez_app/modules/auth/ui/screens/login/view_model/login_state.dart';
import 'package:tamyez_app/modules/auth/ui/screens/login/view_model/login_view_model.dart';

import '../../../../core/shared/build_widget.dart';
import '../../../../core/shared/widget_testing_shared_setups.dart';
import '../../../../startup/ui/onboarding/onboarding_screen_test.mocks.dart';

@GenerateNiceMocks([MockSpec<LoginViewModel>()])
void main() {
  final WidgetTestingSharedSetups widgetTestingSharedSetups =
      WidgetTestingSharedSetups();
  late MockLoginViewModel mockLoginViewModel;
  late StreamController<UiEffect> effectStreamController;
  late LoginState loginState;

  setUp(() {
    widgetTestingSharedSetups.sharedSetup();
    mockLoginViewModel = MockLoginViewModel();
    if (getIt.isRegistered<LoginViewModel>()) {
      getIt.unregister<LoginViewModel>();
    }
    getIt.registerFactory<LoginViewModel>(() => mockLoginViewModel);
    effectStreamController = StreamController<UiEffect>();
    when(
      mockLoginViewModel.effectStream,
    ).thenAnswer((_) => effectStreamController.stream);
    loginState = const LoginState();
    when(mockLoginViewModel.state).thenReturn(loginState);
  });

  tearDown(() async {
    effectStreamController.close();
  });

  Widget loginWidget() {
    return buildWidget(
      home: const LoginScreen(),
      localizationManager: widgetTestingSharedSetups.mockLocalizationManager,
      themeManager: widgetTestingSharedSetups.mockThemeManager,
      navigatorObserver: widgetTestingSharedSetups.mockNavigatorObserver,
    );
  }

  group('Test widgets existence in the LoginScreen', () {
    testWidgets('Test if login form and action buttons is appearing or not', (
      widgetTester,
    ) async {
      // arrange
      await widgetTester.pumpWidget(loginWidget());
      // act
      final Finder loginFormFinder = find.byType(LoginForm);
      final Finder loginEmailFieldFinder = find.descendant(
        of: loginFormFinder,
        matching: find.byKey(const Key(AuthWidgetsKeys.loginEmailFieldKey)),
      );
      final Finder loginPasswordFieldFinder = find.descendant(
        of: loginFormFinder,
        matching: find.byKey(const Key(AuthWidgetsKeys.loginPasswordFieldKey)),
      );

      final Finder visibilityButtonPasswordFieldFinder = find.descendant(
        of: loginPasswordFieldFinder,
        matching: find.byType(IconButton),
      );

      final Finder authHelperSectionFinder = find.byType(AuthHelperSection);
      final Finder rememberMeCheckboxFinder = find.descendant(
        of: authHelperSectionFinder,
        matching: find.byType(Checkbox),
      );
      final Finder forgetPasswordButtonFinder = find.descendant(
        of: authHelperSectionFinder,
        matching: find.byKey(
          const Key(AuthWidgetsKeys.forgetPasswordButtonKey),
        ),
      );
      final Finder resendVerificationEmailButtonFinder = find.descendant(
        of: authHelperSectionFinder,
        matching: find.byKey(
          const Key(AuthWidgetsKeys.resendVerificationEmailButtonKey),
        ),
      );

      final Finder loginActionsSectionFinder = find.byType(LoginActionsSection);
      final Finder signInButtonFinder = find.descendant(
        of: loginActionsSectionFinder,
        matching: find.byKey(const Key(AuthWidgetsKeys.loginButtonKey)),
      );
      final Finder googleButtonFinder = find.descendant(
        of: loginActionsSectionFinder,
        matching: find.byKey(const Key(AuthWidgetsKeys.googleButtonKey)),
      );

      final Finder richTextFinder = find.byKey(
        const Key(AuthWidgetsKeys.doNotHaveAccountRichTextKey),
      );
      final Finder signUpButtonFinder = find.descendant(
        of: richTextFinder,
        matching: find.byKey(
          const Key(AuthWidgetsKeys.richTextSignUpButtonKey),
        ),
      );

      // assert
      expect(loginFormFinder, findsOneWidget);
      expect(loginEmailFieldFinder, findsOneWidget);
      expect(loginPasswordFieldFinder, findsOneWidget);
      expect(visibilityButtonPasswordFieldFinder, findsOneWidget);
      expect(authHelperSectionFinder, findsOneWidget);
      expect(rememberMeCheckboxFinder, findsOneWidget);
      expect(forgetPasswordButtonFinder, findsOneWidget);
      expect(resendVerificationEmailButtonFinder, findsOneWidget);
      expect(loginActionsSectionFinder, findsOneWidget);
      expect(signInButtonFinder, findsOneWidget);
      expect(googleButtonFinder, findsOneWidget);
      expect(richTextFinder, findsOneWidget);
      expect(
        widgetTester
            .widget<RichText>(richTextFinder)
            .text
            .toPlainText()
            .contains(
              widgetTestingSharedSetups.appLocalizations.dontHaveAnAccount,
            ),
        isTrue,
      );
      expect(signUpButtonFinder, findsOneWidget);
    });
  });

  group('Test text form fields validation', () {
    testWidgets(
      'Test if email field is empty, required validation message appears',
      (widgetTester) async {
        // arrange
        await widgetTester.pumpWidget(loginWidget());

        // act
        final Finder loginFormFinder = find.byType(LoginForm);
        final Finder loginEmailFieldFinder = find.descendant(
          of: loginFormFinder,
          matching: find.byKey(const Key(AuthWidgetsKeys.loginEmailFieldKey)),
        );
        await widgetTester.enterText(loginEmailFieldFinder, ' ');

        final Finder requiredValidationMessage = find.text(
          widgetTestingSharedSetups.appLocalizations.fieldRequired,
        );
        await widgetTester.pumpAndSettle();

        // assert
        expect(
          requiredValidationMessage,
          findsExactly(2),
        ); // cause password field get validation message too because of autovalidateMode: AutovalidateMode.onUserInteraction
      },
    );
    testWidgets(
      'Test if email field has invalid format, invalid email validation message appears',
      (widgetTester) async {
        // arrange
        await widgetTester.pumpWidget(loginWidget());

        // act
        final Finder loginFormFinder = find.byType(LoginForm);
        final Finder loginEmailFieldFinder = find.descendant(
          of: loginFormFinder,
          matching: find.byKey(const Key(AuthWidgetsKeys.loginEmailFieldKey)),
        );
        await widgetTester.enterText(loginEmailFieldFinder, 'user1gmail.com');

        final Finder requiredValidationMessage = find.text(
          widgetTestingSharedSetups.appLocalizations.pleaseEnterValidEmail,
        );
        await widgetTester.pumpAndSettle();

        // assert
        expect(requiredValidationMessage, findsOneWidget);
      },
    );
    testWidgets(
      'Test if password field is empty, required validation message appears',
      (widgetTester) async {
        // arrange
        await widgetTester.pumpWidget(loginWidget());

        // act
        final Finder loginFormFinder = find.byType(LoginForm);
        final Finder loginPasswordFieldFinder = find.descendant(
          of: loginFormFinder,
          matching: find.byKey(
            const Key(AuthWidgetsKeys.loginPasswordFieldKey),
          ),
        );
        await widgetTester.enterText(loginPasswordFieldFinder, ' ');

        final Finder requiredValidationMessage = find.text(
          widgetTestingSharedSetups.appLocalizations.fieldRequired,
        );
        await widgetTester.pumpAndSettle();

        // assert
        expect(
          requiredValidationMessage,
          findsExactly(2),
        ); // cause email field get validation message too because of autovalidateMode: AutovalidateMode.onUserInteraction
      },
    );
    testWidgets(
      'Test if password field has week password, invalid password validation message appears',
      (widgetTester) async {
        // arrange
        await widgetTester.pumpWidget(loginWidget());

        // act
        final Finder loginFormFinder = find.byType(LoginForm);
        final Finder loginPasswordFieldFinder = find.descendant(
          of: loginFormFinder,
          matching: find.byKey(
            const Key(AuthWidgetsKeys.loginPasswordFieldKey),
          ),
        );
        await widgetTester.enterText(
          loginPasswordFieldFinder,
          'user1gmail.com',
        );

        final Finder requiredValidationMessage = find.text(
          widgetTestingSharedSetups.appLocalizations.invalidPassword,
        );
        await widgetTester.pumpAndSettle();

        // assert
        expect(requiredValidationMessage, findsOneWidget);
      },
    );
  });
}
