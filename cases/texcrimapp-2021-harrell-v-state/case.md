# Harrell v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0985-19
- Decided: 21 April 2021
- CourtListener cluster: 4877149
- Block: `TxLaw.Rules.PE.DwiGrading`

## Facts (from the opinion)

In March 2017, around 4 a.m., Van Alstyne police found Harrell in the driver's
seat of a minivan reported as driven erratically; he admitted driving, failed
field sobriety tests and was arrested. A blood sample three hours later showed
a BAC "over .09". "[T]he State alleged a Class A misdemeanor because it
alleged that Appellant had been previously convicted of DWI once before. Id.
§ 49.09(a)."

## What the court decided

The holding is on the corpus delicti rule and sufficiency (reversed and
remanded). The grade is stated in a footnote as background.

Results checked:

1. Class A misdemeanor under § 49.09(a), one prior DWI.

## Formalization notes

- Governing date: "March 2017"; 1 March 2017 is used.
- `priorOther := 1`: one prior DWI conviction, assumed final.
- `analysisResult := 90`: "over .09" (below 0.15, so § 49.04(d) is not met
  either way).

## Analysis

**Dated rules (2026-12-11):** the claims now use `PE.DwiGrading`'s dated rules (`gradeOn`, version `v2011` on this date), so they are no longer stale, and they hold. What follows was written before the dated rules: § 49.09 (and for later dates § 49.04, S.B. 826 (2025)) was amended after the offense. The amendments listed (H.B. 2246 (2015), H.B. 2299 and H.B. 2908 / S.B. 1488 (2017), H.B. 3582 (2019), H.B. 1163 (2023), the 2025 acts adding the (b-2) subsections) concern other subsections (the (b-1)–(b-4) assault and manslaughter grades, deferred adjudication, interlock); the subsections used here kept their substance. The current text gives the court's result.

## Dated rules (2026-12-11)

The claims now use the dated rules of `PE.DwiGrading` (§ 4) with the governing
date, 1 March 2017 (all of March 2017 picks the same version), which picks version `v2011` of §§ 49.04–49.09. `gradeOn` and `s4909aOn`. They hold.
