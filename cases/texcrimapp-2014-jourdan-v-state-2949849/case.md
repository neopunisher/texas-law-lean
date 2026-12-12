# Jourdan v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0446-13
- Decided: 2 April 2014 (428 S.W.3d 86)
- CourtListener cluster: 2949849
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

On 23 September 2010 Jourdan followed an adult library cleaner into a bathroom,
beat, kicked and stomped her, and sexually assaulted her. She testified he
contacted and penetrated her sexual organ with his penis; other evidence was
that he penetrated it with a finger. The indictment alleged he placed her in
fear that death or serious bodily injury would be imminently inflicted. The
jury charge joined the penile and digital theories in the disjunctive. The
court of appeals held they were separate offenses needing jury unanimity, found
egregious harm and reversed.

## What the court held

Reversed. Penile and digital penetration of one orifice of one victim in one
transaction are one offense; unanimity on the means was not required. (Any
error about penile contact against digital penetration was not egregiously
harmful; that is harm analysis and is not tested.)

> "The jury was not required to reach unanimity with respect to whether the
> appellant penetrated Kemp with his penis or his finger during that
> transaction."

Results checked:

1. Aggravated sexual assault, first degree, on either means.
2. Penile and digital penetration of the sexual organ are one offense.
3. Rejected (court of appeals): they are separate offenses.

## Formalization notes

- Governing date: 23 September 2010.
- The victim's age is not stated; she was a working adult (default 30).
- `usedForceOrViolence` (the beating) and `fearOfImminentDeathInjuryKidnap`
  (the indictment's allegation, which the jury found) supply lack of consent
  and aggravation.
- `separateOffenses` was written from this holding (it cites *Jourdan*), so
  claims 2 and 3 are regression tests of that definition.
- The opinion says a "substantial argument" can be made that contact and
  penetration are two offenses but does not decide it; no claim is made.
