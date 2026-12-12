# Teeter v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1169-09 (marked "Do not publish")
- Decided: 22 September 2010
- CourtListener cluster: 2943046
- Block: `TxLaw.Rules.PE.AssaultGrading`

## Facts (from the opinion)

On 25 February 2007 deputies came to Teeter's ranch on a domestic disturbance
call. After a struggle over his truck, Sergeant Watt saw Teeter pointing a
pistol at him. Teeter was convicted of attempted capital murder of Watt and of
aggravated assault of him; the latter count alleged that he intentionally and
knowingly threatened Watt, a peace officer on duty whom he knew to be one, with
imminent bodily injury by using a deadly weapon.

## What the court held

The State argued that a threat requires the victim's awareness, which attempted
capital murder does not, so the two were different offenses. The court held a
threat needs no perception; pointing a gun with intent to kill takes in the
threat; aggravated assault was a lesser included offense, and that conviction
was vacated (double jeopardy).

> "a threat does not require a result-that a victim knew of a threat-but it does require proof that, by his conduct, a defendant intended to cause an apprehension of imminent bodily injury."

Results checked:

1. A threat is made out without any perception by the victim.
2. The pleaded conduct is aggravated assault by use of a deadly weapon.

## Formalization notes

- Governing date: the offense, 25 February 2007.
- `threatPerceived := false` is what the analysis on the pleadings comes to:
  perception is not one of the facts that must be proved. In fact Watt saw the
  pistol.
- Grade: the opinion does not state one, so none is claimed. The block gives
  first degree on the pleaded peace-officer facts (§ 22.02(b)(2)(B)).
- The holding bears on `CaseLaw.threatNeedNotBePerceived` and agrees with the
  block's assumed reading. The opinion is unpublished, so it does not settle
  the question as precedent (Tex. R. App. P. 77.3).
- The lesser-included holding is not claimed. `CR.JuryChargeAndPunishment`
  matches facts as written, so the decisive step (pointing a gun to kill
  contains the threat) would have to be typed into the facts. It would also
  answer "not included" for any completed offense against a charged attempt:
  see `cases/texcrimapp-1983-rocha-v-state-2407723/`.
- The checker marks claim 1 (`s2201a2`) stale only because that helper takes no date; the
  block's dated functions use the same helper for every day.

Not legal advice.
