import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:tamyez_app/core/constants/app_enums.dart';
import 'package:tamyez_app/core/entities/auth_token.dart';
import 'package:tamyez_app/core/entities/login_session_entity.dart';
import 'package:tamyez_app/core/entities/user_entity.dart';
import 'package:tamyez_app/core/error/failures/app_failures.dart';
import 'package:tamyez_app/core/execution/operation_result.dart';
import 'package:tamyez_app/core/presentation/mixins/effects_handling_mixin.dart';
import 'package:tamyez_app/core/presentation/result/ui_effect.dart';
import 'package:tamyez_app/core/presentation/result/ui_result.dart';
import 'package:tamyez_app/core/presentation/routing/defined_routes.dart';
import 'package:tamyez_app/modules/auth/domain/entities/login_response_entity.dart';
import 'package:tamyez_app/modules/auth/domain/entities/sign_up_params.dart';
import 'package:tamyez_app/modules/auth/domain/entities/sign_up_response_entity.dart';
import 'package:tamyez_app/modules/auth/domain/use_case/gmail_sign_up_use_case.dart';
import 'package:tamyez_app/modules/auth/domain/use_case/sign_up_use_case.dart';
import 'package:tamyez_app/modules/auth/ui/screens/sign_up/view_model/sign_up_intent.dart';
import 'package:tamyez_app/modules/auth/ui/screens/sign_up/view_model/sign_up_state.dart';
import 'package:tamyez_app/modules/auth/ui/screens/sign_up/view_model/sign_up_view_model.dart';

import '../../../../core/helpers/shared_test_mocks.mocks.dart';
import 'sign_up_view_model.mocks.dart';

@GenerateNiceMocks([MockSpec<SignUpUseCase>(), MockSpec<GmailSignUpUseCase>()])
void main() {
  late MockSignUpUseCase mockSignUpUseCase;
  late MockGmailSignUpUseCase mockGmailSignUpUseCase;
  late MockAppInitializer mockAppInitializer;
  late SignUpViewModel signUpViewModel;
  const SignUpResponseEntity signUpResponse = SignUpResponseEntity(
    message: 'message',
    success: true,
  );
  const LoginResponseEntity loginResponse = LoginResponseEntity(
    message: 'message',
    success: true,
    body: LoginSessionEntity(
      token: AuthToken(value: 'token', role: UserRoleEnum.user),
      notificationsEnabled: true,
      user: UserEntity(
        email: 'email',
        fullName: 'fullName',
        gender: 'gender',
        phoneNumber: 'phoneNumber',
        id: 'id',
      ),
    ),
  );
  setUpAll(() {
    provideDummy<OperationResult<SignUpResponseEntity>>(
      OperationSuccess<SignUpResponseEntity>(signUpResponse),
    );
    provideDummy<OperationResult<SignUpResponseEntity>>(
      OperationFailure<SignUpResponseEntity>(const NoInternetFailure()),
    );
    provideDummy<OperationResult<LoginResponseEntity>>(
      OperationSuccess<LoginResponseEntity>(loginResponse),
    );
    provideDummy<OperationResult<LoginResponseEntity>>(
      OperationFailure<LoginResponseEntity>(const NoInternetFailure()),
    );
  });

  setUp(() {
    mockSignUpUseCase = MockSignUpUseCase();
    mockGmailSignUpUseCase = MockGmailSignUpUseCase();
    mockAppInitializer = MockAppInitializer();
    signUpViewModel = SignUpViewModel(
      mockSignUpUseCase,
      mockGmailSignUpUseCase,
      mockAppInitializer,
    );
  });

  group('SystemSignUpIntent Test', () {
    blocTest(
      'Test SystemSignUpIntent will call signUpUseCase function and emits [loading, success] if call succeeds',
      build: () => signUpViewModel,
      setUp: () {
        when(
          mockSignUpUseCase.call(
            params: argThat(isA<SignUpParams>(), named: 'params'),
          ),
        ).thenAnswer(
          (realInvocation) async => OperationSuccess(signUpResponse),
        );
      },
      act: (bloc) => bloc.doIntent(
        const SystemSignUpIntent(
          email: 'email',
          fullName: 'fullName',
          gender: 'gender',
          phone: 'phoneNumber',
          password: 'password',
          confirmPassword: 'confirmPassword',
        ),
      ),
      expect: () {
        return [
          isA<SignUpState>().having(
            (state) => state.systemSignUpResult,
            'systemSignUpResult',
            isA<Loading<void>>(),
          ),
          isA<SignUpState>().having(
            (state) => state.systemSignUpResult,
            'systemSignUpResult',
            isA<Success<void>>(),
          ),
        ];
      },
      verify: (bloc) {
        verify(
          mockSignUpUseCase.call(
            params: argThat(isA<SignUpParams>(), named: 'params'),
          ),
        ).called(1);
      },
    );
    test(
      'Test event DisplaySuccessEffect and NavigateEffect will be triggered when login succeeds',
      () async {
        // arrange
        when(
          mockSignUpUseCase.call(
            params: argThat(isA<SignUpParams>(), named: 'params'),
          ),
        ).thenAnswer(
          (realInvocation) async => OperationSuccess(signUpResponse),
        );
        final futureExpect = expectLater(
          signUpViewModel.effectStream,
          emitsInAnyOrder([
            isA<DisplaySuccessEffect>(),
            isA<NavigateEffect>().having(
              (effect) => effect.navigationType,
              'navigationType',
              NavigationTypeEnum.pop,
            ),
          ]),
        );
        // act
        signUpViewModel.doIntent(
          const SystemSignUpIntent(
            email: 'email',
            fullName: 'fullName',
            gender: 'gender',
            phone: 'phoneNumber',
            password: 'password',
            confirmPassword: 'confirmPassword',
          ),
        );

        // assert
        await futureExpect;
      },
    );
    blocTest(
      'Test SystemSignUpIntent will call signUpUseCase function and emits [loading, error] if call fails',
      build: () => signUpViewModel,
      setUp: () {
        when(
          mockSignUpUseCase.call(
            params: argThat(isA<SignUpParams>(), named: 'params'),
          ),
        ).thenAnswer(
          (realInvocation) async => OperationFailure(const NoInternetFailure()),
        );
      },
      act: (bloc) => bloc.doIntent(
        const SystemSignUpIntent(
          email: 'email',
          fullName: 'fullName',
          gender: 'gender',
          phone: 'phoneNumber',
          password: 'password',
          confirmPassword: 'confirmPassword',
        ),
      ),
      expect: () {
        return [
          isA<SignUpState>().having(
            (state) => state.systemSignUpResult,
            'systemSignUpResult',
            isA<Loading<void>>(),
          ),
          isA<SignUpState>().having(
            (state) => state.systemSignUpResult,
            'systemSignUpResult',
            isA<Error<void>>().having(
              (error) => error.failure,
              'failure',
              const NoInternetFailure(),
            ),
          ),
        ];
      },
      verify: (bloc) {
        verify(
          mockSignUpUseCase.call(
            params: argThat(isA<SignUpParams>(), named: 'params'),
          ),
        ).called(1);
      },
    );
    test(
      'Test event DisplayErrorEffect will be triggered when login fails',
      () async {
        // arrange
        when(
          mockSignUpUseCase.call(
            params: argThat(isA<SignUpParams>(), named: 'params'),
          ),
        ).thenAnswer(
          (realInvocation) async => OperationFailure(const NoInternetFailure()),
        );
        final futureExpect = expectLater(
          signUpViewModel.effectStream,
          emitsInAnyOrder([isA<DisplayErrorEffect>()]),
        );
        // act
        signUpViewModel.doIntent(
          const SystemSignUpIntent(
            email: 'email',
            fullName: 'fullName',
            gender: 'gender',
            phone: 'phoneNumber',
            password: 'password',
            confirmPassword: 'confirmPassword',
          ),
        );

        // assert
        await futureExpect;
      },
    );
  });

  group('GoogleSignUpIntent Test', () {
    blocTest(
      'Test GoogleSignUpIntent will call signUpUseCase function and emits [loading, success] if call succeeds',
      build: () => signUpViewModel,
      setUp: () {
        when(
          mockGmailSignUpUseCase.call(),
        ).thenAnswer((realInvocation) async => OperationSuccess(loginResponse));
      },
      act: (bloc) => bloc.doIntent(const GoogleSignUpIntent()),
      expect: () {
        return [
          isA<SignUpState>().having(
            (state) => state.googleSignUpResult,
            'googleSignUpResult',
            isA<Loading<void>>(),
          ),
          isA<SignUpState>().having(
            (state) => state.googleSignUpResult,
            'googleSignUpResult',
            isA<Success<void>>(),
          ),
        ];
      },
      verify: (bloc) {
        verify(mockGmailSignUpUseCase.call()).called(1);
        verify(
          mockAppInitializer.initAuthAndUserProvider(
            session: loginResponse.body,
          ),
        ).called(1);
      },
    );
    test(
      'Test event DisplaySuccessEffect and NavigateEffect to homeRoute (when user have taken career assessment) will be triggered when login succeeds',
      () async {
        // arrange
        const LoginResponseEntity loginResponse = LoginResponseEntity(
          message: 'message',
          success: true,
          body: LoginSessionEntity(
            token: AuthToken(value: 'token', role: UserRoleEnum.user),
            notificationsEnabled: true,
            user: UserEntity(
              email: 'email',
              fullName: 'fullName',
              gender: 'gender',
              phoneNumber: 'phoneNumber',
              assessmentStatus: CareerAssessmentStatusEnum.completed,
              id: 'id',
            ),
          ),
        );
        when(
          mockGmailSignUpUseCase.call(),
        ).thenAnswer((realInvocation) async => OperationSuccess(loginResponse));
        final futureExpect = expectLater(
          signUpViewModel.effectStream,
          emitsInAnyOrder([
            isA<DisplaySuccessEffect>(),
            isA<NavigateEffect>()
                .having(
                  (effect) => effect.navigationType,
                  'navigationType',
                  NavigationTypeEnum.pushNamedAndRemoveUntil,
                )
                .having(
                  (effect) => effect.route,
                  'route',
                  DefinedRoutes.homeRoute,
                ),
          ]),
        );
        // act
        signUpViewModel.doIntent(const GoogleSignUpIntent());

        // assert
        await futureExpect;
      },
    );
    test(
      'Test event DisplaySuccessEffect and NavigateEffect to discoverYourPotentialRoute (when user have Not taken career assessment) will be triggered when login succeeds',
      () async {
        // arrange
        const LoginResponseEntity loginResponse = LoginResponseEntity(
          message: 'message',
          success: true,
          body: LoginSessionEntity(
            token: AuthToken(value: 'token', role: UserRoleEnum.user),
            notificationsEnabled: true,
            user: UserEntity(
              email: 'email',
              fullName: 'fullName',
              gender: 'gender',
              phoneNumber: 'phoneNumber',
              id: 'id',
            ),
          ),
        );
        when(
          mockGmailSignUpUseCase.call(),
        ).thenAnswer((realInvocation) async => OperationSuccess(loginResponse));
        final futureExpect = expectLater(
          signUpViewModel.effectStream,
          emitsInAnyOrder([
            isA<DisplaySuccessEffect>(),
            isA<NavigateEffect>()
                .having(
                  (effect) => effect.navigationType,
                  'navigationType',
                  NavigationTypeEnum.pushNamedAndRemoveUntil,
                )
                .having(
                  (effect) => effect.route,
                  'route',
                  DefinedRoutes.discoverYourPotentialRoute,
                ),
          ]),
        );
        // act
        signUpViewModel.doIntent(const GoogleSignUpIntent());

        // assert
        await futureExpect;
      },
    );
    blocTest(
      'Test GoogleSignUpIntent will call signUpUseCase function and emits [loading, error] if call fails',
      build: () => signUpViewModel,
      setUp: () {
        when(mockGmailSignUpUseCase.call()).thenAnswer(
          (realInvocation) async => OperationFailure(const NoInternetFailure()),
        );
      },
      act: (bloc) => bloc.doIntent(const GoogleSignUpIntent()),
      expect: () {
        return [
          isA<SignUpState>().having(
            (state) => state.googleSignUpResult,
            'googleSignUpResult',
            isA<Loading<void>>(),
          ),
          isA<SignUpState>().having(
            (state) => state.googleSignUpResult,
            'googleSignUpResult',
            isA<Error<void>>().having(
              (error) => error.failure,
              'failure',
              const NoInternetFailure(),
            ),
          ),
        ];
      },
      verify: (bloc) {
        verify(mockGmailSignUpUseCase.call()).called(1);
      },
    );
    test(
      'Test event DisplayErrorEffect will be triggered when login fails',
      () async {
        // arrange
        when(mockGmailSignUpUseCase.call()).thenAnswer(
          (realInvocation) async => OperationFailure(const NoInternetFailure()),
        );
        final futureExpect = expectLater(
          signUpViewModel.effectStream,
          emitsInAnyOrder([isA<DisplayErrorEffect>()]),
        );
        // act
        signUpViewModel.doIntent(const GoogleSignUpIntent());

        // assert
        await futureExpect;
      },
    );
  });
}
