# Jordan v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 1 March 1978
- CourtListener cluster: 2457324
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.23)

## Facts (from the opinion)

Officer Barnwell of the Dallas police found appellant in the Playmate Club,
asked him outside, had him put his hands on the wall and patted him down. A
pistol was in his left boot. Barnwell saw no crime in the club. On rebuttal he
testified that Betty Pruitt had told him, just before he went in, that
appellant always carried a .357 Magnum in that boot and was armed and
dangerous. Pruitt, testifying for the defense, denied telling him any of it.
The trial court refused an art. 38.23 instruction. Conviction for carrying a
handgun on licensed premises, twelve years.

## What the court held

Reversed and remanded. A pat-down needs specific and articulable facts.
Barnwell's account supplied them, Pruitt's testimony denied them, and that
fact issue had to go to the jury:

> "reversible error was committed when the trial court refused to instruct the jury"

Results checked:

1. On Barnwell's account the pat-down was supported (art. 38.23 does not
   exclude the pistol).
2. The refused art. 38.23 instruction was due.

## Formalization notes

- The pat-down is entered as `act := .personSearch`, which is what it was.
  `specificFacts` is true on Barnwell's account (the tip) and false on
  Pruitt's (there was no tip). No other ground for the search is set: there was
  no warrant or consent, the arrest came after the find, and Barnwell saw no
  offense.
- `contestedByEvidence := true`: Pruitt's own testimony, not only questions.
- The date of the arrest is not in the opinion; 1 January 1976 is assumed. Any
  day before 1 September 1987 gives the same answer.
- The offense, the enhancement and the warrantless-arrest argument in
  footnote 1 are not modelled or not reached by the court.
- Not legal advice.

## Analysis: both claims fail, a gap in the block

`justified` gives `.personSearch` five grounds: warrant, consent, incident to a
lawful arrest, contraband seen or smelled, and plain view. `specificFacts`
counts only for `act := .stop`. So a protective pat-down on reasonable
suspicion (*Terry v. Ohio*, which this opinion applies) is a violation on
either account: the block excludes the pistol on Barnwell's own testimony,
and therefore finds nothing material to instruct on.

Art. 38.23(a) keeps out evidence obtained "in violation of any provisions of
the Constitution or laws". The constitutions allow a weapons pat-down on
specific and articulable facts, so the statute's words do not reach the
search the court described. The court is consistent with the text; the block
is missing the frisk ground. A field such as a protective frisk on specific
facts that the person is armed, counted for `.personSearch`, would fix it
(entering the event as `.stop` would make the claims pass, but that describes
the stop, not the search that produced the pistol). The block was not edited.

## Block change since the analysis above (December 2026)

The block now has a protective frisk ground (`weaponsFrisk`). Both claims hold.
