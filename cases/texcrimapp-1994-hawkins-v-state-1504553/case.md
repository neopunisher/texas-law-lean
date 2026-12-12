# Hawkins v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 954-93 (891 S.W.2d 257)
- Decided: 22 June 1994
- CourtListener cluster: 1504553
- Block: `TxLaw.Rules.PE.AssaultGrading`

## Facts (from the opinion)

Hawkins was the live-in boyfriend of an infant's mother; he was not the father,
not married to her, and had not lived with the child for six months. On four
occasions she beat the infant in his presence; the last, on 5 April 1991, caused
permanent brain damage. He was charged with intentionally and knowingly causing
serious bodily injury by omission (failing to remove the child), having assumed
care, custody and control. Convicted; twenty years.

## What the court decided

Reversed the court of appeals (which had ordered an acquittal for want of a
familial relationship) and remanded. A duty under § 22.04(b)(2) arises from
assumed care, custody or control, with no Family Code duty needed.

> "We hold the plain meaning of Section 22.04(b)(2) does not require that the
> actor possess a duty under the Texas Family Code to protect the child victim."

Results checked:

1. With assumed care and no other legal duty, the omission is within § 22.04.
2. The court of appeals' contrary result is rejected.

## Formalization notes

- Governing date: the last attack, 5 April 1991 (the indictment says about
  22 March 1991; the same text governs).
- `injuryGradeOn` answers `notModelled` for days from 29 August 1977 to
  31 August 1994, so no grade is claimed. The claims use the element function
  `s2204a` (with `s2204b`), whose words the opinion quotes as in force at the
  time: "(1) the actor has a legal or statutory duty to act; or (2) the actor
  has assumed care, custody, or control". The result therefore tests that
  element only, on text the block has not versioned.
- `assumedCare := true` is the allegation the jury accepted, not the court's
  holding (the court decided only that this route needs no familial duty, and
  left the rest to the court of appeals). `legalDuty := false`.
- "Permanent brain damage": protracted impairment of an organ's function.
- The infant's age is not given in months; `age := 0`.
