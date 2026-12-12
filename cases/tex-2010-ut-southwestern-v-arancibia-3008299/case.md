# University of Texas Southwestern Medical Center at Dallas v. Estate of Arancibia

- Court: Supreme Court of Texas
- Docket: 08-0215
- Decided: 22 October 2010
- CourtListener cluster: 3008299
- Block: `TxLaw.Rules.CP.CommonClaims` (§ 101.106(f))

## Facts (from the opinion)

Irene Arancibia had hernia surgery at Parkland on 4 September 2003 and died of
a perforated bowel. Her family first sued the operating physicians, among them
Dr. Watson, an assistant professor at UT Southwestern. Watson's answer, filed
months before any motion, mentioned § 101.106 and prayed for dismissal. On
20 January 2005 he moved to dismiss under § 101.106. Eight days later the
family amended to name Southwestern, and later nonsuited the physicians.

## What the court decided

Watson's answer was not a § 101.106(f) motion, so the 30 days ran from the
motion of 20 January 2005 and the substitution was timely. (Southwestern also
had actual notice under § 101.101(c).)

> "Watson’s answer was not a motion to dismiss under section 101.106(f)."

Results checked:

1. Southwestern was substituted in time.
2. So § 101.106 does not bar the suit against Southwestern.
3. Watson is out.
4. Southwestern's reading (the answer started the 30 days) rejected.

## Formalization notes

- Governing date: the filing of suit, after the death in September 2003 and so
  under the 2003 text. The exact day is not stated; 1 March 2004 is a stand-in.
- `sued := .employeeThenUnit`; `withinScope := true` (Watson's affidavit, not
  contested here).
- `employeeMoved` is 20 January 2005 and `unitNamed` 28 January 2005. Whether a
  pleading is a "motion" is not computed: that holding fixes which date goes in,
  so claims 1 and 2 test the 30-day count and the effect of substitution, not
  that holding.
- For claim 4 the answer's date is not stated; "months earlier" is taken as
  1 October 2004. Any date before 29 December 2004 gives the same result.
- `unitConsents := false`: no consent apart from the Act appears.
- Actual notice (§ 101.101) is not modelled.
