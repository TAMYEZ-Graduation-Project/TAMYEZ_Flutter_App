import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:tamyez_app/core/error/failures/app_failures.dart';
import 'package:tamyez_app/core/execution/operation_result.dart';
import 'package:tamyez_app/core/presentation/mixins/effects_handling_mixin.dart';
import 'package:tamyez_app/core/presentation/result/ui_effect.dart';
import 'package:tamyez_app/core/presentation/result/ui_result.dart';
import 'package:tamyez_app/core/presentation/routing/defined_routes.dart';
import 'package:tamyez_app/modules/auth/domain/entities/user_email_params.dart';
import 'package:tamyez_app/modules/auth/domain/use_case/resend_email_verification_use_case.dart';
import 'package:tamyez_app/modules/auth/ui/screens/resend_verification/view_model/resend_verification_email_event.dart';
import 'package:tamyez_app/modules/auth/ui/screens/resend_verification/view_model/resend_verification_email_state.dart';
import 'package:tamyez_app/modules/auth/ui/screens/resend_verification/view_model/resend_verification_email_view_model.dart';

import 'resend_verification_email_view_model.mocks.dart';

@GenerateNiceMocks([MockSpec<ResendEmailVerificationUseCase>()])
void main() {
  late MockResendEmailVerificationUseCase mockResendEmailVerificationUseCase;
  late ResendVerificationEmailViewModel resendVerificationEmailViewModel;

  setUpAll(() {
    provideDummy<OperationResult<bool>>(OperationSuccess<bool>(true));
    provideDummy<OperationResult<bool>>(
      OperationFailure<bool>(const NoInternetFailure()),
    );
  });

  setUp(() {
    mockResendEmailVerificationUseCase = MockResendEmailVerificationUseCase();
    resendVerificationEmailViewModel = ResendVerificationEmailViewModel(
      mockResendEmailVerificationUseCase,
    );
  });

  group('ResendOtpIntent test', () {
    blocTest(
      'Test ResendOtpIntent will call resendEmailVerificationUseCase function and emits [loading, success] if call succeeds',
      build: () => resendVerificationEmailViewModel,
      setUp: () {
        when(
          mockResendEmailVerificationUseCase(
            params: argThat(isA<UserEmailParams>(), named: 'params'),
          ),
        ).thenAnswer((realInvocation) async => OperationSuccess(true));
      },
      act: (bloc) => bloc.doIntent(const ResendOtpIntent('email')),
      expect: () {
        return [
          isA<ResendVerificationEmailState>().having(
            (s) => s.resendVerificationEmailResult,
            'resendVerificationEmailResult',
            isA<Loading<void>>(),
          ),
          isA<ResendVerificationEmailState>().having(
            (s) => s.resendVerificationEmailResult,
            'resendVerificationEmailResult',
            isA<Success<void>>(),
          ),
        ];
      },
      verify: (bloc) {
        verify(
          mockResendEmailVerificationUseCase(
            params: argThat(isA<UserEmailParams>(), named: 'params'),
          ),
        ).called(1);
      },
    );
    test(
      'Test event DisplaySuccessEffect and NavigateEffect will be triggered when resend email verification api call succeeds',
      () async {
        // arrange
        when(
          mockResendEmailVerificationUseCase(
            params: argThat(isA<UserEmailParams>(), named: 'params'),
          ),
        ).thenAnswer((realInvocation) async => OperationSuccess(true));
        final eventExpectation = expectLater(
          resendVerificationEmailViewModel.effectStream,
          emitsInAnyOrder([
            isA<DisplaySuccessEffect>(),
            isA<NavigateEffect>()
                .having((n) => n.route, 'route', DefinedRoutes.previousRoute)
                .having(
                  (n) => n.navigationType,
                  'navigationType',
                  NavigationTypeEnum.pop,
                ),
          ]),
        );

        // act
        resendVerificationEmailViewModel.doIntent(
          const ResendOtpIntent('email'),
        );

        // assert
        await eventExpectation;
      },
    );
    blocTest(
      'Test ResendOtpIntent will call resendEmailVerificationUseCase function and emits [loading, failure] if call fails',
      build: () => resendVerificationEmailViewModel,
      setUp: () {
        when(
          mockResendEmailVerificationUseCase(
            params: argThat(isA<UserEmailParams>(), named: 'params'),
          ),
        ).thenAnswer(
          (realInvocation) async => OperationFailure(const NoInternetFailure()),
        );
      },
      act: (bloc) => bloc.doIntent(const ResendOtpIntent('email')),
      expect: () {
        return [
          isA<ResendVerificationEmailState>().having(
            (s) => s.resendVerificationEmailResult,
            'resendVerificationEmailResult',
            isA<Loading<void>>(),
          ),
          isA<ResendVerificationEmailState>().having(
            (s) => s.resendVerificationEmailResult,
            'resendVerificationEmailResult',
            isA<Error<void>>().having(
              (e) => e.failure,
              'failure',
              isA<NoInternetFailure>(),
            ),
          ),
        ];
      },
      verify: (bloc) {
        verify(
          mockResendEmailVerificationUseCase(
            params: argThat(isA<UserEmailParams>(), named: 'params'),
          ),
        ).called(1);
      },
    );
    test(
      'Test event DisplayErrorEffect will be triggered when resend email verification api call fails',
      () async {
        // arrange
        when(
          mockResendEmailVerificationUseCase(
            params: argThat(isA<UserEmailParams>(), named: 'params'),
          ),
        ).thenAnswer(
          (realInvocation) async => OperationFailure(const NoInternetFailure()),
        );
        final eventExpectation = expectLater(
          resendVerificationEmailViewModel.effectStream,
          emitsInAnyOrder([isA<DisplayErrorEffect>()]),
        );

        // act
        resendVerificationEmailViewModel.doIntent(
          const ResendOtpIntent('email'),
        );

        // assert
        await eventExpectation;
      },
    );
  });
}
