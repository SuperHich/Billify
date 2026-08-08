// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class L10nFr extends L10n {
  L10nFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Billify';

  @override
  String get navDashboard => 'Tableau de bord';

  @override
  String get navInvoices => 'Factures';

  @override
  String get navClients => 'Clients';

  @override
  String get navSettings => 'Réglages';

  @override
  String get goPro => 'Passer Pro';

  @override
  String get proBadge => 'PRO';

  @override
  String get upgradeBadge => 'PASSER PRO';

  @override
  String get docTypeInvoice => 'Facture';

  @override
  String get docTypeQuote => 'Devis';

  @override
  String get statusDraft => 'Brouillon';

  @override
  String get statusSent => 'Envoyée';

  @override
  String get statusAccepted => 'Acceptée';

  @override
  String get statusPaid => 'Payée';

  @override
  String get statusOverdue => 'En retard';

  @override
  String get filterAll => 'Tous';

  @override
  String get filterDrafts => 'Brouillons';

  @override
  String get filterSent => 'Envoyées';

  @override
  String get filterPaid => 'Payées';

  @override
  String get filterOverdue => 'En retard';

  @override
  String get filterQuotes => 'Devis';

  @override
  String vatRateLabel(String rate) {
    return '$rate %';
  }

  @override
  String get newDocument => 'Nouveau document';

  @override
  String get invoiceSubtitle => 'Demander un paiement à un client';

  @override
  String get quoteSubtitle => 'Envoyer une estimation pour validation';

  @override
  String get recentInvoices => 'Documents récents';

  @override
  String get seeAll => 'Tout voir';

  @override
  String get noDocumentsTitle => 'Aucun document';

  @override
  String get noDocumentsMessage =>
      'Créez votre première facture ou devis — cela prend environ une minute.';

  @override
  String get metricRevenueThisMonth => 'Chiffre d\'affaires du mois';

  @override
  String metricRevenueThisYear(String amount) {
    return '$amount cette année';
  }

  @override
  String get metricUnpaidInvoices => 'Factures impayées';

  @override
  String metricPending(int count) {
    return '$count en attente';
  }

  @override
  String metricPendingOverdue(int pending, int overdue) {
    return '$pending en attente · $overdue en retard';
  }

  @override
  String get metricActiveQuotes => 'Devis en cours';

  @override
  String metricAwaitingApproval(int count) {
    return '$count en attente de validation';
  }

  @override
  String get quotaExhausted =>
      'Limite gratuite atteinte. Passez Pro pour des documents illimités.';

  @override
  String quotaRemaining(int remaining, int total) {
    return '$remaining document(s) gratuit(s) sur $total restant(s) ce mois-ci.';
  }

  @override
  String get noClient => 'Aucun client';

  @override
  String deleteDocumentTitle(String number) {
    return 'Supprimer $number ?';
  }

  @override
  String get deleteDocumentBodyUndo =>
      'Le document sera supprimé de cet appareil. Vous pourrez annuler juste après.';

  @override
  String get deleteDocumentBody => 'Le document sera supprimé de cet appareil.';

  @override
  String get keep => 'Conserver';

  @override
  String get delete => 'Supprimer';

  @override
  String documentDeleted(String number) {
    return '$number supprimé';
  }

  @override
  String get undo => 'Annuler';

  @override
  String markAs(String number) {
    return 'Marquer $number comme';
  }

  @override
  String get convertToInvoice => 'Convertir en facture';

  @override
  String get allInvoicesTitle => 'Tous les documents';

  @override
  String get noMatchingTitle => 'Aucun document correspondant';

  @override
  String get noMatchingMessage =>
      'Essayez un autre terme de recherche ou un autre filtre.';

  @override
  String get searchHint => 'Rechercher par numéro ou client';

  @override
  String get colInvoiceNumber => 'N° DOC';

  @override
  String get colClient => 'CLIENT';

  @override
  String get colAmount => 'MONTANT';

  @override
  String get colDate => 'DATE';

  @override
  String get colDueDate => 'ÉCHÉANCE';

  @override
  String get colStatus => 'STATUT';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get appearance => 'Apparence';

  @override
  String get theme => 'Thème';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get language => 'Langue';

  @override
  String get languageSystem => 'Système';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageFrench => 'Français';

  @override
  String get companySection => 'Entreprise';

  @override
  String get addCompanyDetails =>
      'Ajoutez les informations de votre entreprise pour vos factures et devis';

  @override
  String get paymentDetails => 'Coordonnées bancaires';

  @override
  String get iban => 'IBAN';

  @override
  String get bic => 'BIC';

  @override
  String get notSet => 'Non renseigné';

  @override
  String get billifyPro => 'Billify Pro';

  @override
  String get upgradeToPro => 'Passer à Pro';

  @override
  String get proActiveSubtitle =>
      'Documents, signatures et image de marque illimités.';

  @override
  String get proUpsellSubtitle =>
      'Factures illimitées, signatures, export CSV.';

  @override
  String get companyDetails => 'Informations de l\'entreprise';

  @override
  String get companyName => 'Nom de l\'entreprise';

  @override
  String get address => 'Adresse';

  @override
  String get email => 'E-mail';

  @override
  String get phone => 'Téléphone';

  @override
  String get siret => 'SIRET / numéro d\'entreprise';

  @override
  String get vatNumber => 'Numéro de TVA';

  @override
  String get bankDetails => 'Coordonnées bancaires';

  @override
  String get bankName => 'Nom de la banque';

  @override
  String get saveCompanyDetails => 'Enregistrer les informations';

  @override
  String get defaultCompanyName => 'Votre entreprise';

  @override
  String get featureUnlimitedDocuments => 'Factures et devis illimités';

  @override
  String get featureSignature => 'Signature électronique sur place';

  @override
  String get featureCustomLogo => 'Logo et image de marque personnalisés';

  @override
  String get featureCsvExport => 'Export CSV / comptable';

  @override
  String get featureRemoveWatermark => 'Sans filigrane « Made with Billify »';

  @override
  String quotaBlockedReason(int total) {
    return 'Vous avez utilisé vos $total documents gratuits ce mois-ci.';
  }

  @override
  String featureIsPro(String feature) {
    return '$feature est une fonctionnalité Pro.';
  }

  @override
  String get paywallHeadlineDefault => 'Facturez comme un vrai studio';

  @override
  String paywallHeadlineDocuments(int total) {
    return 'Vous avez utilisé vos $total documents gratuits ce mois-ci';
  }

  @override
  String get paywallHeadlineSignature =>
      'Obtenez des validations signées sur place';

  @override
  String get paywallHeadlineLogo => 'Ajoutez votre logo sur chaque document';

  @override
  String get paywallHeadlineCsv => 'Exportez votre comptabilité en un geste';

  @override
  String get paywallSubtitle =>
      'Factures et devis illimités, votre image de marque, des validations signées et des exports propres pour votre comptable.';

  @override
  String get choosePlan => 'Choisissez votre formule';

  @override
  String get planMonthly => 'Mensuel';

  @override
  String get planAnnual => 'Annuel';

  @override
  String get planMonthlyCaption => 'par mois, résiliable à tout moment';

  @override
  String get planAnnualCaption => 'par an · 7 jours d\'essai gratuit';

  @override
  String get planSaveBadge => '-33 %';

  @override
  String get startFreeTrial => 'Démarrer l\'essai de 7 jours';

  @override
  String get continueLabel => 'Continuer';

  @override
  String get restore => 'Restaurer';

  @override
  String get close => 'Fermer';

  @override
  String get terms => 'CGU';

  @override
  String get privacy => 'Confidentialité';

  @override
  String get plansUnavailable =>
      'Les formules sont indisponibles pour le moment. Vérifiez votre connexion.';

  @override
  String get plansLoadFailed =>
      'Impossible de charger les formules. Vérifiez votre connexion et réessayez.';

  @override
  String get welcomeToPro => 'Bienvenue dans Pro. Tout est débloqué.';

  @override
  String purchaseFailed(String error) {
    return 'Échec de l\'achat. $error';
  }

  @override
  String get purchasesRestored => 'Achats restaurés.';

  @override
  String get noSubscriptionFound =>
      'Aucun abonnement actif trouvé pour ce compte.';

  @override
  String restoreFailed(String error) {
    return 'Échec de la restauration. $error';
  }

  @override
  String get subscriptionLegal =>
      'Les abonnements se renouvellent automatiquement sauf résiliation au moins 24 heures avant la fin de la période. Gérez ou résiliez à tout moment depuis votre compte.';

  @override
  String get pickClientBeforeSaving =>
      'Sélectionnez un client avant d\'enregistrer.';

  @override
  String get pickClientBeforePdf =>
      'Sélectionnez un client avant de générer le PDF.';

  @override
  String get pickClientBeforePrint =>
      'Sélectionnez un client avant d\'imprimer.';

  @override
  String documentSaved(String number) {
    return '$number enregistré';
  }

  @override
  String pdfFailed(String error) {
    return 'Impossible de générer le PDF. $error';
  }

  @override
  String get print => 'Imprimer';

  @override
  String get changeStatus => 'Changer le statut';

  @override
  String markAsStatus(String status) {
    return 'Marquer comme $status';
  }

  @override
  String get clientSection => 'Client';

  @override
  String get dates => 'Dates';

  @override
  String get issueDate => 'Date d\'émission';

  @override
  String get validUntil => 'Valable jusqu\'au';

  @override
  String get dueDate => 'Échéance';

  @override
  String get lineItems => 'Lignes';

  @override
  String get addItem => 'Ajouter une ligne';

  @override
  String get signatureSection => 'Signature';

  @override
  String get notesAndTerms => 'Notes et conditions';

  @override
  String get notesLabel => 'Notes visibles sur le document';

  @override
  String get paymentTermsLabel => 'Conditions de paiement';

  @override
  String get quickAddClient => 'Ajout rapide d\'un client';

  @override
  String get clientOrCompanyName => 'Nom du client ou de l\'entreprise';

  @override
  String get cancel => 'Annuler';

  @override
  String get add => 'Ajouter';

  @override
  String get billedTo => 'Facturé à';

  @override
  String get selectClient => 'Sélectionner un client';

  @override
  String get description => 'Description';

  @override
  String get removeItem => 'Supprimer la ligne';

  @override
  String get qty => 'Qté';

  @override
  String get unitPrice => 'Prix unitaire';

  @override
  String get vat => 'TVA';

  @override
  String itemTotals(String excl, String incl) {
    return '$excl HT · $incl TTC';
  }

  @override
  String get subtotalExclVat => 'Sous-total HT';

  @override
  String vatLine(String rate) {
    return 'TVA $rate %';
  }

  @override
  String get totalInclVat => 'Total TTC';

  @override
  String get clientSignature => 'Signature du client';

  @override
  String get signaturePrompt =>
      'Recueillez l\'accord du client à l\'écran. La signature est intégrée en bas du PDF.';

  @override
  String get signAgain => 'Signer à nouveau';

  @override
  String get signNow => 'Signer';

  @override
  String get signBelow => 'Signez ci-dessous';

  @override
  String get signSheetHint =>
      'Passez l\'appareil à votre client — lu et approuvé.';

  @override
  String get clear => 'Effacer';

  @override
  String get attachSignature => 'Joindre la signature';

  @override
  String get saveDraft => 'Enregistrer le brouillon';

  @override
  String get buildingPdf => 'Génération du PDF…';

  @override
  String get previewAndShare => 'Aperçu et partage';

  @override
  String get livePreview => 'Aperçu en direct';

  @override
  String get livePreviewMessage =>
      'Sélectionnez un client pour voir le PDF se mettre à jour pendant la saisie.';

  @override
  String get clientsTitle => 'Clients';

  @override
  String get searchClients => 'Rechercher un client';

  @override
  String get noClientsTitle => 'Aucun client';

  @override
  String get noClientsMessage =>
      'Ajoutez votre premier client pour commencer à facturer.';

  @override
  String get newClient => 'Nouveau client';

  @override
  String get editClient => 'Modifier le client';

  @override
  String deleteClientTitle(String name) {
    return 'Supprimer $name ?';
  }

  @override
  String get deleteClientBody =>
      'Le client sera supprimé de cet appareil. Les documents existants conservent leurs informations.';

  @override
  String get clientName => 'Nom';

  @override
  String get clientCompany => 'Entreprise';

  @override
  String get clientNotes => 'Notes';

  @override
  String get save => 'Enregistrer';

  @override
  String documentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
      zero: 'Aucun document',
    );
    return '$_temp0';
  }

  @override
  String get pdfInvoiceTitle => 'FACTURE';

  @override
  String get pdfQuoteTitle => 'DEVIS';

  @override
  String pdfContinued(String title, String number) {
    return '$title $number (suite)';
  }

  @override
  String get pdfBilledTo => 'FACTURÉ À';

  @override
  String get pdfIssueDate => 'Date d\'émission';

  @override
  String get pdfDueDate => 'Échéance';

  @override
  String get pdfValidUntil => 'Valable jusqu\'au';

  @override
  String get pdfStatus => 'Statut';

  @override
  String get pdfNumber => 'Numéro';

  @override
  String get pdfDescription => 'Description';

  @override
  String get pdfQty => 'Qté';

  @override
  String get pdfUnitPrice => 'Prix unitaire';

  @override
  String get pdfVat => 'TVA';

  @override
  String get pdfTotal => 'Total';

  @override
  String get pdfSubtotal => 'Sous-total HT';

  @override
  String get pdfDiscount => 'Remise';

  @override
  String get pdfNetTotal => 'Net HT';

  @override
  String get pdfVatRecap => 'Récapitulatif de TVA';

  @override
  String get pdfBase => 'Base';

  @override
  String get pdfTotalDue => 'Total TTC';

  @override
  String get pdfNotes => 'Notes';

  @override
  String get pdfPaymentTerms => 'Conditions de paiement';

  @override
  String get pdfBankDetails => 'Coordonnées bancaires';

  @override
  String get pdfSignature => 'Signature';

  @override
  String pdfPage(int current, int total) {
    return 'Page $current sur $total';
  }

  @override
  String get pdfDefaultPaymentTerms =>
      'Paiement à 30 jours à compter de la date de facture. Tout retard de paiement entraîne des intérêts au taux légal majoré de trois fois, ainsi qu\'une indemnité forfaitaire de recouvrement de 40 EUR.';

  @override
  String get clientManagement => 'Gestion des clients';

  @override
  String get noClientsShort => 'Ajoutez votre premier client.';

  @override
  String get selectClientMessage =>
      'Sélectionnez un client à gauche pour voir sa fiche.';

  @override
  String get noEmailOnFile => 'Aucun e-mail enregistré';

  @override
  String get clientProfile => 'Fiche client';

  @override
  String get editProfile => 'Modifier la fiche';

  @override
  String get deleteClient => 'Supprimer le client';

  @override
  String get addClient => 'Ajouter le client';

  @override
  String get saveChanges => 'Enregistrer les modifications';

  @override
  String get enterNameOrCompany => 'Saisissez un nom ou une entreprise.';

  @override
  String get pdfAmountDue => 'Montant dû';

  @override
  String get pdfTotalExcl => 'Total HT';

  @override
  String get pdfRate => 'Taux';

  @override
  String get pdfBaseExcl => 'Base HT';

  @override
  String get pdfVatAmount => 'Montant TVA';

  @override
  String get pdfVatSummary => 'Récapitulatif TVA';

  @override
  String pdfDiscountRate(String rate) {
    return 'Remise ($rate %)';
  }

  @override
  String get pdfTotalInclUpper => 'TOTAL TTC';

  @override
  String get pdfQuoteApproval =>
      'Bon pour accord — signez pour accepter ce devis.';

  @override
  String get pdfThankYou => 'Merci de votre confiance.';

  @override
  String pdfSignedOn(String date) {
    return 'Signé le $date';
  }

  @override
  String get pdfSignaturePlaceholder => 'Signature — lu et approuvé';

  @override
  String pdfPageOf(int current, int total) {
    return 'Page $current / $total';
  }
}
