# Diamond v. State

- Court: Court of Criminal Appeals of Texas (opinion on rehearing)
- Docket: PD-1299-18
- Decided: 16 December 2020
- CourtListener cluster: 4841295
- Block: `TxLaw.Rules.PE.DwiGrading`

## Facts (from the opinion)

A Harris County deputy stopped Diamond after a long pursuit; she failed field
sobriety tests and refused a breath or blood sample; a blood draw by warrant
showed a BAC of 0.193. The jury found her guilty of DWI and, in a special
issue, that the analysis showed 0.15 or more. "The judge pronounced that
Appellant was convicted of a Class A misdemeanor", five days in jail and a
$2,000 fine. No prior convictions are mentioned.

## What the court decided

The holding is about a *Brady* claim (undisclosed impeachment evidence about
the lab analyst was not material); the CCA reversed the court of appeals and
upheld denial of habeas relief, noting the evidence sustained the
"conviction for Class A misdemeanor DWI".

Results checked:

1. Class A misdemeanor under § 49.04(d).

## Formalization notes

- Governing date: the opinion does not give the offense date. § 49.04(d)
  (0.15 or more) took effect 1 September 2011 and the court applied it, so the
  offense was on or after that day; that earliest date is used, so the
  checker lists every later amendment. The real date is probably 2013–2015.
- `analysisResult := 193` (0.193, thousandths).
- No open container, school zone or priors in the opinion.

## Analysis

The claims are stale, not failing: `PE.DwiGrading` reads the 2025 text and has no dated rules, and § 49.09 (and for later dates § 49.04, S.B. 826 (2025)) was amended after the offense. The amendments listed (H.B. 2246 (2015), H.B. 2299 and H.B. 2908 / S.B. 1488 (2017), H.B. 3582 (2019), H.B. 1163 (2023), the 2025 acts adding the (b-2) subsections) concern other subsections (the (b-1)–(b-4) assault and manslaughter grades, deferred adjudication, interlock); the subsections used here kept their substance. The current text gives the court's result.

## Dated rules (2026-12-11)

The claims now use the dated rules of `PE.DwiGrading` (§ 4) with the governing
date, 1 September 2011 (earliest possible; the opinion gives no offense date, and every day up to 31 August 2017 picks the same version), which picks version `v2011` of §§ 49.04–49.09. `gradeOn` and `s4904dOn`: § 49.04(d) took effect that day (H.B. 1199). They hold.
