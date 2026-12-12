# Segundo v. State (the DNA database)

- Court: Court of Criminal Appeals of Texas, No. AP-75,604, delivered 29 October 2008, rehearing opinion 10 December 2008, 270 S.W.3d 79 (unanimous)
- CourtListener cluster 1590541
- Block: `TxLaw.Rules.CR.DnaTesting` (§ 6, the database)

This is the Texas decision found on genetic privacy and the state DNA database.
No Texas court decision was found applying Business and Commerce Code ch. 503A,
Occupations Code ch. 58 or Labor Code §§ 21.401–21.405; the cases for those are
invented.

## Facts

From the opinion. In February 2000 a blood sample was taken from Segundo in
prison under the DNA database statute; he testified that he was told he would be
disciplined if he refused. His parole expired in July 2000. In 2005 a routine
CODIS run matched his profile to the 1986 rape and murder of an eleven-year-old.
He was convicted of capital murder.

## What the court held (results checked)

1. The sample needed no warrant: the statute "does not require individualized
   suspicion or probable cause as a predicate for taking a blood sample", and
   such collection passes the Fourth Amendment under the totality of the
   circumstances. (The Texas constitutional point was overruled with it.)
2. Keeping the profile after supervision ended was not unconstitutional.

## Formalization notes

- Governing date: 28 February 2000, the day of the draw. The court read
  Gov't Code §§ 411.141–411.154 as they then stood; this project's block reads
  today's text and has no dated rule for them. The checker marks both claims
  *stale*: they say what today's words give, not what the words of 2000 gave. The constitutional holdings are not something a statute block can prove.
- `confinedTdcj := true`: the opinion places the draw in a TDCJ unit.
- What is checked: that today's text requires a sample from such a person, and
  that the end of supervision, by itself, is none of the events that require
  expunging it. The opinion speaks of "certain inmates", so the law of 2000 was
  narrower than today's; the first claim says nothing about 2000.
- Under today's §§ 411.146 and 411.1471(d) the collection rules differ
  (for arrestees blood may not be taken); not modelled for 2000.

Not legal advice.
