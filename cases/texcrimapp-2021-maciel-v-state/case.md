# Maciel v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0753-20
- Decided: 6 October 2021
- CourtListener cluster: 5288967
- Block: `TxLaw.Rules.PE.DwiGrading`

## Facts (from the opinion)

On 31 January 2016 Maciel, intoxicated, climbed into the driver's seat of her
car when her brother, who had been driving, stopped in the road to vomit; an
officer found her in the driver's seat with the engine running. "A jury
convicted Appellant of driving while intoxicated (DWI) with an alcohol
concentration level of 0.15 or more, a Class A misdemeanor. See TEX. PENAL CODE
§ 49.04(d)." Twenty days in jail and a $2,500 fine.

## What the court decided

The holding is that she was entitled to a jury instruction on necessity
(reversed and remanded for harm analysis). The grade is stated as background.

Results checked:

1. Class A misdemeanor under § 49.04(d).

## Formalization notes

- Governing date: the offense, 31 January 2016.
- The exact concentration is not stated, only "0.15 or more";
  `analysisResult := 150`, the least value consistent with the finding.
- No priors or open container mentioned.

## Analysis

**Dated rules (2026-12-11):** the claims now use `PE.DwiGrading`'s dated rules (`gradeOn`, version `v2011` on this date), so they are no longer stale, and they hold. What follows was written before the dated rules: § 49.09 (and for later dates § 49.04, S.B. 826 (2025)) was amended after the offense. The amendments listed (H.B. 2246 (2015), H.B. 2299 and H.B. 2908 / S.B. 1488 (2017), H.B. 3582 (2019), H.B. 1163 (2023), the 2025 acts adding the (b-2) subsections) concern other subsections (the (b-1)–(b-4) assault and manslaughter grades, deferred adjudication, interlock); the subsections used here kept their substance. The current text gives the court's result.

## Dated rules (2026-12-11)

The claims now use the dated rules of `PE.DwiGrading` (§ 4) with the governing
date, 31 January 2016, which picks version `v2011` of §§ 49.04–49.09. `gradeOn`. They hold.
