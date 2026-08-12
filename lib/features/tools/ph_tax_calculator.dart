class TaxBracket {
  final double min;
  final double? max;
  final double base;
  final double rate;
  const TaxBracket(this.min, this.max, this.base, this.rate);
}

/// BIR graduated income tax schedule under the TRAIN law (RA 10963),
/// annual rates effective 2023 onward — the latest legislated schedule
/// at the time of writing, used here as the best available estimate for
/// 2026 filings absent newer legislation.
const kBirAnnualBrackets = <TaxBracket>[
  TaxBracket(0, 250000, 0, 0),
  TaxBracket(250000, 400000, 0, 0.15),
  TaxBracket(400000, 800000, 22500, 0.20),
  TaxBracket(800000, 2000000, 102500, 0.25),
  TaxBracket(2000000, 8000000, 402500, 0.30),
  TaxBracket(8000000, null, 2202500, 0.35),
];

double computeAnnualIncomeTax(double taxableAnnualIncome) {
  if (taxableAnnualIncome <= 0) return 0;
  for (final b in kBirAnnualBrackets) {
    if (taxableAnnualIncome > b.min && (b.max == null || taxableAnnualIncome <= b.max!)) {
      return b.base + (taxableAnnualIncome - b.min) * b.rate;
    }
  }
  return 0;
}

/// Approximate employee-share statutory deductions. Actual contribution
/// tables use fine-grained salary brackets published by SSS/PhilHealth/
/// Pag-IBIG; these use simplified floor/ceiling rate approximations.
double estimateMonthlySss(double monthlyCompensation) {
  final msc = monthlyCompensation.clamp(5000, 35000);
  return msc * 0.05;
}

double estimateMonthlyPhilHealth(double monthlyCompensation) {
  final base = monthlyCompensation.clamp(10000, 100000);
  return base * 0.025;
}

double estimateMonthlyPagIbig(double monthlyCompensation) {
  final base = monthlyCompensation < 10000 ? monthlyCompensation : 10000;
  final rate = monthlyCompensation <= 1500 ? 0.01 : 0.02;
  return base * rate;
}
