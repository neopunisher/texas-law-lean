# Ex parte Byrd

- Court: Court of Criminal Appeals of Texas (unanimous, Keller, P.J.)
- Docket: AP-74,993 and AP-74,994
- Decided: 4 May 2005
- CourtListener cluster: 2936896
- Block: `TxLaw.Rules.PE.AssaultGrading`

## Facts (from the opinion)

On 31 January 1986 Byrd committed "aggravated assault on a peace officer". His
indictment alleged no deadly weapon, the judgment mentions none, and the
seven-year sentence fits a third degree felony. He was released to mandatory
supervision in 2000; a pre-revocation warrant issued on 12 May 2002. He asked
for street-time credit under Gov't Code § 508.283, which is withheld from a
person described by § 508.149(a) (among others, a first or second degree felony
under Penal Code § 22.02).

## What the court held

Byrd gets the credit. His 1986 offense was third degree, and its successor in
the 2002 code is simple assault, not aggravated assault:

> "the statutory successor to the 1986 offense is actually found in the 2002
> version of Texas Penal Code §22.01"

The 2002 § 22.02 asks for serious bodily injury or a deadly weapon; the 1986
offense needed neither.

Results checked:

1. The conduct is not an offense under the 2002 § 22.02.
2. It is a third degree felony under the 2002 § 22.01 (public servant).
3. Rejected: it is a first or second degree § 22.02 felony.

## Formalization notes

- Governing date: 12 May 2002, the warrant, because the court compared the text
  in force at revocation (assuming, as it did, the State's reading of
  § 508.283). The 1986 offense date does not govern the comparison.
- `injury := { pain := true }`: the conviction fixes some bodily injury (the
  statute quoted asks for a threat with a deadly weapon or bodily injury, and no
  weapon was alleged). The opinion does not describe the injury.
- `injuryMens := some .reckless`: not stated; the least that supports a
  bodily-injury assault.
- `performingDuty`: the 1986 text covers an officer on duty or retaliation; the
  opinion does not say which. Both give the same 2002 result.
- Not modelled: Gov't Code §§ 508.149 and 508.283 and the precursor rule of
  *Ex parte Ervin*. The 1986 grade itself: the block returns `notModelled` for
  § 22.02 from 1 September 1979 to 31 August 1994, so it is not claimed. The
  opinion quotes the 1986 § 22.02(a)(2) text, which could help fill that window.
- Cluster 2165206 is the reporter copy of this opinion.

Not legal advice.
