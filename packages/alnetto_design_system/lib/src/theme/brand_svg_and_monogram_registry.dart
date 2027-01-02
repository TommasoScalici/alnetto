/// Registries for bundled monochrome brand SVGs, typographic monograms,
/// and canonical brand display names (Single Source of Truth).
library;

import 'package:material_ui/material_ui.dart';

/// Relative asset paths for bundled monochrome brand SVG marks inside `alnetto_design_system`.
const Map<String, String> kCustomBrandSvgAssets = {
  // Telecom & Broadband
  'iliad': 'assets/icons/brands/iliad.svg',
  'tim': 'assets/icons/brands/tim.svg',
  'windtre': 'assets/icons/brands/windtre.svg',
  'fastweb': 'assets/icons/brands/fastweb.svg',
  'postemobile': 'assets/icons/brands/postemobile.svg',
  'eolo': 'assets/icons/brands/eolo.svg',

  // Energy & Gas
  'enel': 'assets/icons/brands/enel.svg',
  'eni_plenitude': 'assets/icons/brands/eni_plenitude.svg',
  'nen': 'assets/icons/brands/nen.svg',
  'octopus_energy': 'assets/icons/brands/octopus_energy.svg',
  'a2a': 'assets/icons/brands/a2a.svg',
  'edison': 'assets/icons/brands/edison.svg',
  'hera': 'assets/icons/brands/hera.svg',

  // Banks & Accounts
  'intesa_sanpaolo': 'assets/icons/brands/intesa_sanpaolo.svg',
  'unicredit': 'assets/icons/brands/unicredit.svg',
  'fineco': 'assets/icons/brands/fineco.svg',
  'poste_italiane': 'assets/icons/brands/poste_italiane.svg',
  'mediolanum': 'assets/icons/brands/mediolanum.svg',
  'bper': 'assets/icons/brands/bper.svg',
  'banco_bpm': 'assets/icons/brands/banco_bpm.svg',

  // Financing, BNPL & Payments
  'findomestic': 'assets/icons/brands/findomestic.svg',
  'agos': 'assets/icons/brands/agos.svg',
  'compass': 'assets/icons/brands/compass.svg',
  'scalapay': 'assets/icons/brands/scalapay.svg',
  'satispay': 'assets/icons/brands/satispay.svg',

  // Insurance & Mobility
  'generali': 'assets/icons/brands/generali.svg',
  'unipolsai': 'assets/icons/brands/unipolsai.svg',
  'telepass': 'assets/icons/brands/telepass.svg',
};

/// Compact typographic monogram marks (1-4 chars) for long-tail brands.
const Map<String, String> kBrandMonograms = {
  // Energy long-tail
  'iren': 'IR',
  'acea': 'AC',
  'sorgenia': 'SG',
  'pulsee': 'PL',
  'illumia': 'IL',
  'dolomiti_energia': 'DE',
  'alperia': 'AL',
  'estra': 'ES',
  'eon': 'EON',
  'engie': 'EN',
  'iberdrola': 'IB',
  'edf': 'EDF',

  // Telecom MVNO & Fiber long-tail
  'ho_mobile': 'ho.',
  'very_mobile': 'VR',
  'kena_mobile': 'KN',
  'coopvoce': 'CV',
  'tiscali': 'TS',
  'spusu': 'SP',
  'aruba': 'AR',
  'dimensione': 'DM',

  // Banks & Consumer Credit long-tail
  'bnl': 'BNL',
  'credit_agricole': 'CA',
  'mps': 'MPS',
  'credem': 'CR',
  'ing': 'ING',
  'bbva': 'BBVA',
  'hype': 'HY',
  'illimity': 'IL',
  'buddybank': 'bb',
  'cofidis': 'CF',
  'santander': 'SA',
  'ca_auto_bank': 'CA',
  'heylight': 'HL',

  // Insurance & Mobility long-tail
  'allianz': 'AZ',
  'axa': 'AXA',
  'zurich': 'Z',
  'prima': 'PR',
  'genertel': 'GT',
  'verti': 'VT',
  'linear': 'LN',
  'quixa': 'QX',
  'reale_mutua': 'RM',
  'unipolmove': 'UM',
  'mooneygo': 'MG',
  'trenitalia': 'TI',
  'italo': 'IT',
  'leasys': 'LS',
  'arval': 'AV',
  'ayvens': 'AY',
};

/// Resolves a domain-appropriate fallback [IconData] for custom SVG or monogram brand keys
/// when consumed by legacy [IconData]-only callers.
IconData? brandFallbackIconFor(String canonical) {
  return switch (canonical) {
    // Telecom
    'iliad' ||
    'tim' ||
    'windtre' ||
    'postemobile' ||
    'ho_mobile' ||
    'very_mobile' ||
    'kena_mobile' ||
    'coopvoce' ||
    'spusu' => Icons.smartphone_rounded,
    'fastweb' || 'eolo' || 'tiscali' || 'aruba' || 'dimensione' => Icons.wifi_rounded,

    // Energy
    'enel' ||
    'eni_plenitude' ||
    'nen' ||
    'octopus_energy' ||
    'a2a' ||
    'edison' ||
    'hera' ||
    'iren' ||
    'acea' ||
    'sorgenia' ||
    'pulsee' ||
    'illumia' ||
    'dolomiti_energia' ||
    'alperia' ||
    'estra' ||
    'eon' ||
    'engie' ||
    'iberdrola' ||
    'edf' => Icons.bolt_rounded,

    // Banks & Financing
    'intesa_sanpaolo' ||
    'unicredit' ||
    'fineco' ||
    'poste_italiane' ||
    'mediolanum' ||
    'bper' ||
    'banco_bpm' ||
    'bnl' ||
    'credit_agricole' ||
    'mps' ||
    'credem' ||
    'ing' ||
    'bbva' ||
    'hype' ||
    'illimity' ||
    'buddybank' ||
    'findomestic' ||
    'agos' ||
    'compass' ||
    'cofidis' ||
    'santander' ||
    'ca_auto_bank' => Icons.account_balance_rounded,

    // BNPL & Payments
    'scalapay' || 'satispay' || 'heylight' => Icons.payments_rounded,

    // Insurance
    'generali' ||
    'unipolsai' ||
    'allianz' ||
    'axa' ||
    'zurich' ||
    'prima' ||
    'genertel' ||
    'verti' ||
    'linear' ||
    'quixa' ||
    'reale_mutua' => Icons.health_and_safety_rounded,

    // Mobility
    'telepass' || 'unipolmove' || 'mooneygo' => Icons.toll_rounded,
    'trenitalia' || 'italo' => Icons.train_rounded,
    'leasys' || 'arval' || 'ayvens' => Icons.directions_car_rounded,
    _ => null,
  };
}
