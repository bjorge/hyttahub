// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'intl_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class HyttaHubLocalizationsIt extends HyttaHubLocalizations {
  HyttaHubLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get loginTitle => 'Accesso';

  @override
  String get createAccountTitle => 'Crea Account';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginPasswordHelperText =>
      'La password deve contenere almeno 16 caratteri.';

  @override
  String get loginSuccessTitle => 'Accesso Riuscito';

  @override
  String get loginEmailEmptyError => 'L\'email non può essere vuota';

  @override
  String get loginEmailInvalidFormatError =>
      'Inserisci un formato email valido.';

  @override
  String get loginEmailReservedError =>
      'Il formato dell\'email (corrisponde a __.*__) non è consentito.';

  @override
  String get loginEmailTooLongError =>
      'L\'email è troppo lunga (max 1500 byte).';

  @override
  String get loginNotServiceAdminError =>
      'Non sei un amministratore del servizio';

  @override
  String get loginNotBetaUserError => 'Email non autorizzata';

  @override
  String get loginAgreeToTermsCheckbox => 'Accetto i Termini';

  @override
  String get loginAgreeToPrivacyPolicyCheckbox =>
      'Accetto l\'Informativa sulla Privacy';

  @override
  String get loginAlreadyHaveAccountButton => 'Hai già un account?';

  @override
  String get loginNeedToCreateAccountButton => 'Devi creare un account?';

  @override
  String get loginForgotPasswordButton => 'Password dimenticata?';

  @override
  String get loginGoToEmailResetPasswordMessage =>
      'Vai alla tua casella di posta elettronica, apri l\'email e clicca sul link per creare una nuova password. Quindi torna qui e accedi.';

  @override
  String get loginGoToEmailVerifyEmailMessage =>
      'Vai alla tua casella di posta elettronica, apri l\'email e clicca sul link per verificare il tuo indirizzo email. Quindi torna qui e accedi.';

  @override
  String app_versionInfo(String appVersion, num appBuildNumber) {
    return 'Versione $appVersion ($appBuildNumber)';
  }

  @override
  String get sites => 'Hub';

  @override
  String get noSites => 'nessun hub';

  @override
  String get initializingAccountTitle => 'Inizializzazione Account';

  @override
  String get serviceCreateAccountTitle => 'Crea Account Servizio';

  @override
  String get serviceLoginTitle => 'Accesso Servizio';

  @override
  String get accountSettingsTitle => 'Impostazioni Account';

  @override
  String get manageSitesTitle => 'Lascia';

  @override
  String get reorderSitesTitle => 'Riordina hub';

  @override
  String get removeAccountTitle => 'Rimuovi Account';

  @override
  String get logout => 'Logout';

  @override
  String get logoutDialogTitle => 'Disconnettersi?';

  @override
  String get logoutDialogMessage => 'Sei sicuro di voler uscire?';

  @override
  String get cancelButton => 'Annulla';

  @override
  String get createSiteTitle => 'Crea hub';

  @override
  String get joinSiteTitle => 'Uniti a un hub';

  @override
  String get unimplementedTitle => 'Non implementato';

  @override
  String get toBeImplemented => 'Prossimamente!';

  @override
  String get siteNameLabel => 'Nome';

  @override
  String get siteNameEmptyError => 'Il nome non può essere vuoto';

  @override
  String get userNameLabel => 'Nome Utente';

  @override
  String get userNameEmptyError => 'Il nome utente non può essere vuoto';

  @override
  String get pasteCodeTooltip => 'Incolla Codice';

  @override
  String get backspaceTooltip => 'Cancella';

  @override
  String get joinSiteCodeLabel => 'Inserisci il codice di 8 caratteri';

  @override
  String get siteCodeEmptyError => 'Il codice non può essere vuoto';

  @override
  String get siteCodeLengthError => 'Il codice deve essere di 8 caratteri';

  @override
  String get leaveSiteTooltip => 'Lascia';

  @override
  String get removeSiteTitle => 'Rimuovi';

  @override
  String get leaveSiteConfirmation =>
      'Lasciare? Solo un amministratore può aggiungerti di nuovo.';

  @override
  String get updateTermsTitle => 'Aggiorna Termini';

  @override
  String get viewTerms => 'Visualizza i Termini';

  @override
  String get viewPrivacyPolicy => 'Visualizza l\'Informativa sulla Privacy';

  @override
  String get agreeToTerms => 'Accetto i Termini di Servizio';

  @override
  String get agreeToPrivacyPolicy => 'Accetto l\'Informativa sulla Privacy';

  @override
  String get showAccountEventsState => 'Mostra Eventi e Stato Account';

  @override
  String get serviceAdminTitle => 'Amministrazione Servizio';

  @override
  String get serviceStatusTitle => 'Stato del Servizio';

  @override
  String get minRequiredVersionTitle => 'Versione Minima Richiesta';

  @override
  String get manageBetaUsersTitle => 'Gestisci Utenti Beta';

  @override
  String get errorFetchingBetaUsers => 'Errore nel recupero degli utenti beta';

  @override
  String get newTermsOfServiceTitle => 'Nuovi Termini di Servizio';

  @override
  String get newPrivacyPolicyTitle => 'Nuova Informativa sulla Privacy';

  @override
  String get manageServiceAdminsTitle => 'Gestisci Amministratori del Servizio';

  @override
  String get showServiceEventsStateTitle =>
      'Mostra Eventi e Stato del Servizio';

  @override
  String get serviceDownTitle => 'Servizio Non Disponibile';

  @override
  String get serviceDownMessage =>
      'Il servizio è temporaneamente non disponibile. Attendere mentre lavoriamo per ripristinarlo.';

  @override
  String get accountEventsTitle => 'Eventi Account (database)';

  @override
  String get accountStateTitle => 'Stato Account (replay locale)';

  @override
  String get serviceEventsTitle => 'Eventi di Servizio (database)';

  @override
  String get serviceStateTitle => 'Stato del Servizio (replay locale)';

  @override
  String get networkErrorTitle => 'Errore di Rete';

  @override
  String get serviceNetworkErrorMessage =>
      'Si è verificato un errore nel contattare il servizio. Controlla la tua connessione internet e riprova.';

  @override
  String get newVersionAvailableTitle => 'Nuova Versione Disponibile';

  @override
  String get newVersionAvailableMessage =>
      'Aggiorna il tuo browser o la tua app all\'ultima versione.';

  @override
  String get privacyPolicyTitle => 'Informativa sulla Privacy';

  @override
  String get noPrivacyPolicyAvailable =>
      'Nessuna informativa sulla privacy disponibile.';

  @override
  String get termsOfServiceTitle => 'Termini di Servizio';

  @override
  String get noTermsAvailable => 'Nessun termine disponibile.';

  @override
  String get initializeDataStoreTitle => 'Inizializza l\'Archivio Dati';

  @override
  String get errorTodo => 'Errore: da fare';

  @override
  String get initializeDataStoreBody =>
      'L\'archivio dati è vuoto. Crea il primo amministratore del servizio per inizializzare il sistema.';

  @override
  String get successfullySubmittedTodo =>
      'inviato con successo, todo: disabilita i campi';

  @override
  String get errorSubmittingForm => 'Errore durante l\'invio del modulo';

  @override
  String get disallowedCharactersError =>
      'I caratteri \'[\' e \']\' non sono ammessi';

  @override
  String get errorTitle => 'Errore';

  @override
  String get unexpectedError =>
      'Errore imprevisto, controlla la connessione internet, torna indietro e riprova';

  @override
  String get permissionDenied =>
      'Non hai il permesso di eseguire questa azione.';

  @override
  String get removedFromSite => 'Sei stato rimosso.';

  @override
  String get addMemberTitle => 'Aggiungi Membro';

  @override
  String get memberNameLabel => 'Nome Membro';

  @override
  String get memberNameEmptyError => 'Il nome del membro non può essere vuoto';

  @override
  String get memberNameExistsError => 'Il nome del membro esiste già';

  @override
  String get administratorLabel => 'Amministratore';

  @override
  String get emailExistsError => 'L\'email esiste già.';

  @override
  String get renameSiteTitle => 'Rinomina';

  @override
  String get manageSiteMembers => 'Membri';

  @override
  String get showSiteEventsState => 'Eventi e stato';

  @override
  String get showSiteAllowedEmails => 'Email autorizzate';

  @override
  String get siteSettingsTitle => 'Impostazioni';

  @override
  String get newSiteNameLabel => 'Nuovo nome';

  @override
  String get siteEmailsTitle => 'Email dell\'hub (database)';

  @override
  String get siteEventsTitle => 'Eventi dell\'hub (database)';

  @override
  String get siteStateTitle => 'Stato dell\'hub (replay locale)';

  @override
  String get membersTitle => 'Membri';

  @override
  String get serviceSettingsTitle => 'Impostazioni Servizio';

  @override
  String get termsOfServiceContentLabel => 'Contenuto dei Termini di Servizio';

  @override
  String get termsOfServiceContentEmptyError =>
      'Inserisci il contenuto dei termini di servizio.';

  @override
  String get contentTooShortError => 'Il contenuto è troppo corto.';

  @override
  String get privacyPolicyContentLabel =>
      'Contenuto dell\'Informativa sulla Privacy';

  @override
  String get privacyPolicyContentEmptyError =>
      'Inserisci il contenuto dell\'informativa sulla privacy.';

  @override
  String get serviceUnavailableLabel => 'Servizio Non Disponibile';

  @override
  String get minVersionLabel => 'Versione Minima';

  @override
  String get versionNumberEmptyError => 'Inserisci un numero di versione.';

  @override
  String get versionNumberInvalidError =>
      'Inserisci un numero positivo valido.';

  @override
  String get betaUserEmailsLabel => 'Email degli utenti beta';

  @override
  String get aliasLabel => 'Alias';

  @override
  String get nicknameEmptyError => 'Il soprannome non può essere vuoto';

  @override
  String get adminAliasExistsError =>
      'L\'alias dell\'amministratore esiste già';

  @override
  String get failedToLoadEmails => 'Impossibile caricare le email.';

  @override
  String get permissionDeniedViewList =>
      'Non hai il permesso di visualizzare questo elenco.';

  @override
  String get noEmailsFound => 'Nessuna email trovata.';

  @override
  String userId(int userId) {
    return 'ID utente: $userId';
  }

  @override
  String get removeMemberTooltip => 'Rimuovi Membro';

  @override
  String get removeMemberTitle => 'Rimuovi Membro';

  @override
  String get removeMemberConfirmation =>
      'Rimuovere il membro? Questa azione non può essere annullata.';

  @override
  String get updateMemberTooltip => 'Aggiorna membro';

  @override
  String get updateMemberTitle => 'Aggiorna membro';

  @override
  String get restoreMemberTooltip => 'Ripristina membro';

  @override
  String get restoreMemberTitle => 'Ripristina membro';

  @override
  String get removedMembersTitle => 'Membri rimossi';

  @override
  String get addAdminTitle => 'Aggiungi amministratore';

  @override
  String get updateAdminTitle => 'Aggiorna amministratore';

  @override
  String get removeAdminTitle => 'Rimuovi amministratore';

  @override
  String get removeAdminConfirmation =>
      'Rimuovere l\'amministratore? Questa azione non può essere annullata.';

  @override
  String get restoreAdminTitle => 'Ripristina amministratore';

  @override
  String get removeAccountConfirmation =>
      'Rimuovere l\'account? Questa azione non può essere annullata.';

  @override
  String get cannotRemoveAccountTitle => 'Impossibile Rimuovere l\'Account';

  @override
  String get cannotRemoveAccountContent =>
      'Devi lasciare tutti gli hub prima di poter rimuovere il tuo account.';

  @override
  String get cannotChangeEmailWhenOnlyAdminError =>
      'Non puoi cambiare la tua email quando sei l\'unico amministratore.';

  @override
  String get okButton => 'OK';

  @override
  String get copySiteIdTooltip => 'Copia ID';

  @override
  String get siteIdCopied => 'ID copiato negli appunti';

  @override
  String get and => 'e';

  @override
  String get mustAgreeToTermsError => 'Devi accettare i termini.';

  @override
  String get mustAgreeToPrivacyPolicyError =>
      'Devi accettare l\'informativa sulla privacy.';

  @override
  String get leadingTrailingSpacesError =>
      'Non sono consentiti spazi iniziali o finali.';

  @override
  String get emailLowercaseError => 'L\'email deve essere in minuscolo.';

  @override
  String get emailLeadingTrailingSpacesError =>
      'L\'email non può avere spazi iniziali o finali.';

  @override
  String get formSubmissionError =>
      'Errore durante l\'invio del modulo, controlla la connessione internet, torna indietro e riprova.';

  @override
  String failedToLoadEvents(String error) {
    return 'Impossibile caricare gli eventi: $error';
  }

  @override
  String get showEventsListTooltip => 'Mostra elenco eventi';

  @override
  String get showReplayStateTooltip => 'Mostra stato di riproduzione';

  @override
  String get toggleSortOrderTooltip => 'Cambiar ordine';

  @override
  String get noEventsToReplay => 'Nessun evento da riprodurre.';

  @override
  String eventVersion(int version) {
    return 'Versione: $version';
  }

  @override
  String get loadingTitle => 'Caricamento in corso...';

  @override
  String authenticationErrorWithDetails(String details) {
    return 'Errore di autenticazione: $details';
  }

  @override
  String get loadingEllipsis => '...';

  @override
  String get loginDismissSnackbar => 'Chiudi';

  @override
  String get passwordEmptyError => 'La password non può essere vuota.';

  @override
  String get passwordTooShortError => 'La password è troppo corta.';

  @override
  String get passwordTooLongError => 'La password è troppo lunga.';

  @override
  String get noEventsFound => 'Nessun evento trovato.';

  @override
  String get copySiteTitle => 'Copia';

  @override
  String get copySiteTooltip => 'Copia';

  @override
  String get copySiteConfirmTitle => 'Conferma copia';

  @override
  String get copySiteConfirmMessage =>
      'La copia creerà un hub privato duplicato per te. Tieni presente che la copia dei file multimediali potrebbe richiedere tempo. Potrai modificare il nome e aggiungere membri una volta completata la copia.';

  @override
  String errorAssigningUser(String error) {
    return 'Errore nell\'assegnazione dell\'utente: $error';
  }

  @override
  String get selectLanguage => 'Seleziona lingua';

  @override
  String get nightMode => 'Modalità notte';

  @override
  String get platform => 'Piattaforma';

  @override
  String get info => 'Informazioni';

  @override
  String get serviceLoginButton => 'Accesso al servizio';

  @override
  String get english => 'Inglese';

  @override
  String get italian => 'Italiano';

  @override
  String get spanish => 'Spagnolo';

  @override
  String get catalan => 'Catalano';

  @override
  String get portuguese => 'Portoghese';

  @override
  String get norwegian => 'Norvegese';

  @override
  String get dutch => 'Olandese';

  @override
  String get themeSettingsAutomatic => 'Automatico';

  @override
  String get themeSettingsAlwaysOff => 'Sempre disattivato';

  @override
  String get themeSettingsAlwaysOn => 'Sempre attivato';

  @override
  String get openSourceLicensesButton => 'Pacchetti open source';

  @override
  String get clearLocalStorageButton => 'Cancella tutta la memoria locale';

  @override
  String get refreshBrowserButton => 'Aggiorna il browser';

  @override
  String get openSourceLicensesTitle => 'Pacchetti open source';

  @override
  String get siteInfoTitle => 'Informazioni';

  @override
  String get siteEventCount => 'Numero di eventi';

  @override
  String get siteTotalSize => 'Dimensione totale';

  @override
  String bytesLabel(int size) {
    return '$size byte';
  }

  @override
  String kilobytesLabel(double size) {
    final intl.NumberFormat sizeNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String sizeString = sizeNumberFormat.format(size);

    return '$sizeString KB';
  }

  @override
  String megabytesLabel(double size) {
    final intl.NumberFormat sizeNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String sizeString = sizeNumberFormat.format(size);

    return '$sizeString MB';
  }

  @override
  String gigabytesLabel(double size) {
    final intl.NumberFormat sizeNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String sizeString = sizeNumberFormat.format(size);

    return '$sizeString GB';
  }

  @override
  String get siteFileCount => 'Numero di file';

  @override
  String get siteTotalFileSize => 'Dimensione totale dei file';

  @override
  String get errorFetchingFiles => 'Errore nel recupero dei file';

  @override
  String get refresh => 'Aggiorna';

  @override
  String eventSiteCreated(String siteName) {
    return 'Creato: $siteName';
  }

  @override
  String eventAddedMember(String memberName) {
    return 'Membro aggiunto: $memberName';
  }

  @override
  String eventRenamedSite(String siteName) {
    return 'Rinominato: $siteName';
  }

  @override
  String eventRemovedMember(int memberId) {
    return 'Membro rimosso: $memberId';
  }

  @override
  String eventMemberLeft(int memberId) {
    return 'Il membro ha lasciato: $memberId';
  }

  @override
  String eventRestoredMember(String memberName) {
    return 'Membro ripristinato: $memberName';
  }

  @override
  String eventUpdatedMember(String memberName) {
    return 'Membro aggiornato: $memberName';
  }

  @override
  String get eventSiteCopied => 'Copiato/Importato';

  @override
  String get eventAppSpecific => 'Evento specifico dell\'app';

  @override
  String get eventUnknown => 'Evento sconosciuto';

  @override
  String get syncStatusSynced => 'Sincronizzato con il server';

  @override
  String syncStatusPending(int count) {
    return 'Mossa inviata ($count in corso): in attesa del server';
  }

  @override
  String get syncStatusError =>
      'Errore di invio: risincronizzato con il server';

  @override
  String get syncStatusTimedOut =>
      'Il server non ha confermato in tempo: risincronizzato con il server';

  @override
  String get syncStatusConflict =>
      'Un\'altra mossa è arrivata prima: risincronizzato con il server';

  @override
  String get inactivityTimerTooltip => 'Timer del turno';

  @override
  String get inactivityClaimVictory => 'Reclama la vittoria';

  @override
  String inactivityKeepWaiting(int seconds) {
    return 'Continua ad aspettare (+${seconds}s)';
  }

  @override
  String get inactivityDialogTitle => 'L\'avversario ha esaurito il tempo';

  @override
  String inactivityDialogBody(String name) {
    return 'Aspettare ancora $name o reclamare subito la vittoria?';
  }

  @override
  String get inactivityDialogBodyUnnamed =>
      'Aspettare ancora l\'avversario o reclamare subito la vittoria?';

  @override
  String get loginOtpInstructions =>
      'Inserisci il tuo indirizzo email per ricevere una password monouso.';

  @override
  String loginOtpSentMessage(String email) {
    return 'Se $email è autorizzato, una password monouso è stata inviata alla tua email.';
  }

  @override
  String get loginOtpVerifyTitle => 'Inserisci la password monouso';

  @override
  String loginOtpEnterCodePrompt(String email) {
    return 'Inserisci la password monouso inviata a $email.';
  }

  @override
  String get loginOtpCodeLabel => 'Password monouso';

  @override
  String get loginOtpCodeEmptyError =>
      'La password monouso non può essere vuota.';

  @override
  String get loginOtpResendButton => 'Invia di nuovo il codice';

  @override
  String get loginOtpUseDifferentEmailButton => 'Usa un\'altra email';
}
