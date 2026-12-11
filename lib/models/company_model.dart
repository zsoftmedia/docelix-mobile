class CompanyModel {
  final int id;
  final String name;
  final String? legalName;
  final String? legalForm;
  final String? contactEmail;
  final String? phoneNumber;
  final String? telNumber;
  final String? website;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? postalCode;
  final String? country;
  final String? countryCode;
  final String? vatNumber;
  final String? taxId;
  final String? fnNumber;
  final String? gisaNumber;
  final String? iban;
  final String? bic;
  final String? currencyCode;
  final String? footer;
  final String? logoUrl;
  final String? myRole;
  final String? myAccessLevel;
  final bool? vatRegistered;
  final String? defaultLocale;

  CompanyModel({
    required this.id,
    required this.name,
    this.legalName,
    this.legalForm,
    this.contactEmail,
    this.phoneNumber,
    this.telNumber,
    this.website,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.postalCode,
    this.country,
    this.countryCode,
    this.vatNumber,
    this.taxId,
    this.fnNumber,
    this.gisaNumber,
    this.iban,
    this.bic,
    this.currencyCode,
    this.footer,
    this.logoUrl,
    this.myRole,
    this.myAccessLevel,
    this.vatRegistered,
    this.defaultLocale,
  });

  factory CompanyModel.fromJson(Map<String, dynamic> json) {
    return CompanyModel(
      id: json['id'] is int ? json['id'] : (int.tryParse(json['id']?.toString() ?? '0') ?? 0),
      name: json['name']?.toString() ?? '',
      legalName: json['legal_name']?.toString(),
      legalForm: json['legal_form']?.toString(),
      contactEmail: json['contact_email']?.toString(),
      phoneNumber: json['phone_number']?.toString() ?? json['tel_number']?.toString(),
      telNumber: json['tel_number']?.toString() ?? json['phone_number']?.toString(),
      website: json['website']?.toString(),
      addressLine1: json['address_line1']?.toString(),
      addressLine2: json['address_line2']?.toString(),
      city: json['city']?.toString(),
      postalCode: json['postal_code']?.toString(),
      country: json['country']?.toString(),
      countryCode: json['country_code']?.toString(),
      vatNumber: json['vat_number']?.toString(),
      taxId: json['tax_id']?.toString(),
      fnNumber: json['fn_number']?.toString(),
      gisaNumber: json['gisa_number']?.toString(),
      iban: json['iban']?.toString(),
      bic: json['bic']?.toString(),
      currencyCode: json['currency_code']?.toString(),
      footer: json['footer']?.toString(),
      logoUrl: json['logo_url']?.toString(),
      myRole: json['my_role']?.toString(),
      myAccessLevel: json['my_access_level']?.toString(),
      vatRegistered: json['vat_registered'] is bool
          ? json['vat_registered']
          : (json['vat_registered']?.toString().toLowerCase() == 'true'),
      defaultLocale: json['default_locale']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (legalName != null) 'legal_name': legalName,
      if (legalForm != null) 'legal_form': legalForm,
      if (contactEmail != null) 'contact_email': contactEmail,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (telNumber != null) 'tel_number': telNumber,
      if (website != null) 'website': website,
      if (addressLine1 != null) 'address_line1': addressLine1,
      if (addressLine2 != null) 'address_line2': addressLine2,
      if (city != null) 'city': city,
      if (postalCode != null) 'postal_code': postalCode,
      if (country != null) 'country': country,
      if (countryCode != null) 'country_code': countryCode,
      if (vatNumber != null) 'vat_number': vatNumber,
      if (taxId != null) 'tax_id': taxId,
      if (fnNumber != null) 'fn_number': fnNumber,
      if (gisaNumber != null) 'gisa_number': gisaNumber,
      if (iban != null) 'iban': iban,
      if (bic != null) 'bic': bic,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (footer != null) 'footer': footer,
      if (logoUrl != null) 'logo_url': logoUrl,
      if (myRole != null) 'my_role': myRole,
      if (myAccessLevel != null) 'my_access_level': myAccessLevel,
      if (vatRegistered != null) 'vat_registered': vatRegistered,
      if (defaultLocale != null) 'default_locale': defaultLocale,
    };
  }
}