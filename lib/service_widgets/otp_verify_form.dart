// Copyright (c) 2025 bjorge

import 'package:hyttahub/account_widgets/auth_submit_button.dart';
import 'package:hyttahub/auth_bloc/auth_bloc.dart';
import 'package:hyttahub/auth_bloc/auth_submit_bloc.dart';
import 'package:hyttahub/common_blocs/base_submit_bloc.dart';
import 'package:hyttahub/common_widgets/common_form.dart';
import 'package:hyttahub/common_widgets/common_submit_form_layout.dart';
import 'package:hyttahub/l10n/intl_localizations.dart';
import 'package:hyttahub/proto/auth_bloc.pb.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class OtpVerifyForm extends StatefulWidget {
  const OtpVerifyForm({
    super.key,
    required this.email,
    required this.otpId,
    required this.serviceLogin,
  });

  final String email;
  final String otpId;
  final bool serviceLogin;

  @override
  State<OtpVerifyForm> createState() => _OtpVerifyFormState();
}

class _OtpVerifyFormState extends State<OtpVerifyForm> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final localizations = HyttaHubLocalizations.of(context)!;
    final initialEvent = AuthBlocEvent(
      otpVerify: AuthBlocEvent_OtpVerify(
        email: widget.email,
        otpId: widget.otpId,
        code: '',
        serviceAdmin: widget.serviceLogin,
      ),
    );

    return BlocProvider<AuthSubmitBloc>(
      key: ValueKey('${widget.email}:${widget.otpId}'),
      create: (_) =>
          AuthSubmitBloc('', initialEvent, authBloc: context.read<AuthBloc>()),
      child: BlocBuilder<AuthSubmitBloc, BaseSubmitState<AuthBlocEvent>>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              leading: context.canPop()
                  ? BackButton(onPressed: () => context.pop())
                  : null,
              title: Text(localizations.loginOtpVerifyTitle),
              actions: [AuthSubmitIconButton(formKey: _formKey)],
            ),
            body: Form(
              key: _formKey,
              child: CommonSubmitFormLayout<AuthBlocEvent>(
                submitState: state,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0.0),
                    child: Text(
                      localizations.loginOtpEnterCodePrompt(widget.email),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  _OtpCodeFormField(
                    formKey: _formKey,
                    labelText: localizations.loginOtpCodeLabel,
                  ),
                  TextButton(
                    onPressed: () {
                      context.read<AuthBloc>().add(
                        AuthBlocEvent(
                          otpRequest: AuthBlocEvent_OtpRequest(
                            email: widget.email,
                            serviceAdmin: widget.serviceLogin,
                          ),
                        ),
                      );
                    },
                    child: Text(localizations.loginOtpResendButton),
                  ),
                  TextButton(
                    onPressed: () {
                      context.read<AuthBloc>().add(
                        AuthBlocEvent(otpCancel: AuthBlocEvent_OtpCancel()),
                      );
                    },
                    child: Text(localizations.loginOtpUseDifferentEmailButton),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OtpCodeFormField
    extends
        BaseTextFormField<AuthSubmitBloc, AuthEventSubmission, AuthBlocEvent> {
  const _OtpCodeFormField({
    required super.formKey,
    required super.labelText,
  }) : super(
         eventFactory: authEventSubmissionFactory,
         maxLength: 32,
         keyboardType: TextInputType.number,
         autofillHints: const [AutofillHints.oneTimeCode],
       );

  @override
  String getValueFromPayload(AuthBlocEvent payload) {
    return payload.otpVerify.code;
  }

  @override
  AuthBlocEvent updatePayload(AuthBlocEvent originalPayload, String newValue) {
    final copy = originalPayload.deepCopy();
    copy.otpVerify.code = newValue;
    return copy;
  }

  @override
  String? validator(BuildContext context, String value) {
    final localizations = HyttaHubLocalizations.of(context)!;
    if (value.trim().isEmpty) {
      return localizations.loginOtpCodeEmptyError;
    }
    return null;
  }
}
