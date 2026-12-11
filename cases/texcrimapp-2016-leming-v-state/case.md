# Leming v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0072-15
- Decided: 13 April 2016 (493 S.W.3d 552)
- CourtListener cluster: 5447022
- Block: `TxLaw.Rules.PE.DwiGrading`

## Facts (from the opinion)

On the afternoon of 20 January 2012 a Longview police officer stopped a Jeep
after a citizen reported it "swerving from side to side". The driver, Leming,
"pled guilty to, and was convicted of, the offense of driving while
intoxicated, a felony in this instance—because he had two prior DWI
convictions. Tex. Penal Code § 49.09(b)(2)." The trial court assessed ten
years' imprisonment.

## What the court decided

The holding is about the stop (reasonable suspicion under Transp. Code
§ 545.060 and for DWI); the court reversed the court of appeals and upheld the
denial of the motion to suppress. The grade is stated as background, not
contested:

> "a felony in this instance—because he had two prior DWI convictions"

Results checked:

1. The offense was a felony (third degree) under § 49.09(b)(2).

## Formalization notes

- Governing date: the offense, 20 January 2012. The block reads the current
  (2025) text and has no dated rules; § 49.09(b)(2) itself is unchanged in
  substance since then, but the checker lists any later amendment.
- `priorOther := 2`: "two prior DWI convictions", assumed final under
  § 49.09(d). No prior § 49.08 conviction is mentioned.
- No BAC, open container or school-zone facts appear in the opinion; left at
  their defaults (none).
- Not modelled: the habitual-offender enhancements of § 12.42 (none alleged
  here); the 10-year sentence is within the third-degree range.

## Analysis

The claims are stale, not failing: `PE.DwiGrading` reads the 2025 text and has no dated rules, and § 49.09 (and for later dates § 49.04, S.B. 826 (2025)) was amended after the offense. The amendments listed (H.B. 2246 (2015), H.B. 2299 and H.B. 2908 / S.B. 1488 (2017), H.B. 3582 (2019), H.B. 1163 (2023), the 2025 acts adding the (b-2) subsections) concern other subsections (the (b-1)–(b-4) assault and manslaughter grades, deferred adjudication, interlock); the subsections used here kept their substance. The current text gives the court's result.

## Dated rules (2026-12-11)

The claims now use the dated rules of `PE.DwiGrading` (§ 4) with the governing
date, 20 January 2012, which picks version `v2011` of §§ 49.04–49.09. `gradeOn` and `s4909b2On`: (b)(2) has read "two times of any other offense" since 2001. They hold.
