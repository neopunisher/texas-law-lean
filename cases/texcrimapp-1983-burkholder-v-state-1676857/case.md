# Burkholder v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 63901
- Decided: 9 November 1983 (660 S.W.2d 540)
- CourtListener cluster: 1676857
- Blocks: `TxLaw.Rules.PE.AssaultGrading`

## Facts (from the opinion)

On 31 March 1978 Burkholder went with Dawn Epps to her former residence. Her
estranged husband Charles drove up; words were exchanged, Burkholder drew a
pistol and fired a shot (in the air, he testified; past Charles's ear, Charles
testified). The indictment charged aggravated assault by intentionally and
knowingly threatening imminent bodily injury with a handgun. The judge, without
following Penal Code § 12.44, found him guilty of Class A misdemeanor assault.
No one was hurt.

## What the court decided

Reversed and reformed to an acquittal: a Class A assault under § 22.01(a)(1)
needs bodily injury, and there was none.

> "The record clearly reflects that appellant did not cause \"bodily injury to
> another\" as required for a conviction for Class A misdemeanor assault."

Result checked: these facts are not a Class A misdemeanor assault (rejected
trial-court result).

## Formalization notes

- Governing date: the offense, 31 March 1978.
- `injury := {}` (the record reflects none) and no injury mental state. The
  threat and the handgun are taken from the indictment and testimony.
- `simpleGradeOn` returns `notModelled` before 1 September 1994, so the claim
  uses today's text and is reported as stale. The words the holding rests on
  (bodily injury for the Class A form of assault) were already in the 1978 text
  the opinion quotes.
- Art. 37.09 appears only in Judge Teague's dissent (assault may be a lesser
  included offense of aggravated assault; he would reform to Class C). The
  majority did not reach it, so it is not claimed. Sec. 12.44 is not modelled.
