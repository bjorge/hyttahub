// Copyright (c) 2025 bjorge

import 'package:hyttahub/account_widgets/auth_submit_button.dart';
import 'package:hyttahub/auth_bloc/auth_bloc.dart';
import 'package:hyttahub/auth_bloc/auth_submit_bloc.dart';
import 'package:hyttahub/common_blocs/base_submit_bloc.dart';
import 'package:hyttahub/common_widgets/common_submit_form_layout.dart';
import 'package:hyttahub/l10n/intl_localizations.dart';
import 'package:hyttahub/proto/auth_bloc.pb.dart';
import 'package:hyttahub/proto/service_replay_bloc.pb.dart';
import 'package:hyttahub/service_widgets/login.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class OtpLoginForm extends StatefulWidget {
  const OtpLoginForm({
    super.key,
    required this.serviceLogin,
    required this.serviceState,
    required this.emailValidator,
  });

  final bool serviceLogin;
  final ServiceReplayBlocState serviceState;
  final String? Function(String, BuildContext, ServiceReplayBlocState)
  emailValidator;

  @override
  State<OtpLoginForm> createState() => _OtpLoginFormState();
}

class _OtpLoginFormState extends State<OtpLoginForm> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final localizations = HyttaHubLocalizations.of(context)!;
    final initialEvent = AuthBlocEvent(
      otpRequest: AuthBlocEvent_OtpRequest(
        serviceAdmin: widget.serviceLogin,
        email: '',
      ),
    );

    return BlocProvider<AuthSubmitBloc>(
      create: (_) =>
          AuthSubmitBloc('', initialEvent, authBloc: context.read<AuthBloc>()),
      child: BlocBuilder<AuthSubmitBloc, BaseSubmitState<AuthBlocEvent>>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              leading: context.canPop()
                  ? BackButton(onPressed: () => context.pop())
                  : null,
              title: Text(
                widget.serviceLogin
                    ? localizations.serviceLoginTitle
                    : localizations.loginTitle,
              ),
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
                      localizations.loginOtpInstructions,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  EmailFormField(
                    formKey: _formKey,
                    labelText: localizations.loginEmailLabel,
                    emailValidator: widget.emailValidator,
                    serviceState: widget.serviceState,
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
