# Phillips v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 26 May 1999
- CourtListener cluster: 2425741
- Blocks: `TxLaw.Rules.PE.RepeatFelonyOffenders`, `TxLaw.Rules.PE.DwiGrading`

## Facts (from the opinion)

Phillips committed a DWI on 4 July 1996. The indictment alleged four prior DWI
convictions (1986, 1987, 1990, 1991) to make it a felony, and four prior felony
convictions to make him a habitual offender: DWI in 1991, DWI in 1990, burglary
of a building in 1984 and burglary of a vehicle in 1983 (printed "198B"). The
1984 offense did not occur after the 1983 conviction became final. He pleaded
true to all four and was sentenced to 45 years.

## What the court decided

The Tenth Court of Appeals held counsel ineffective for not objecting to the
use of the 1990 and 1991 DWI convictions for both enhancements. The Court of
Criminal Appeals reversed: no prejudice, since other convictions would have
served.

> "The appellant was eligible for the forty-five year sentence."

> "Showing that the appellant had been convicted of the two burglaries would not show that he was an habitual felony offender"

Results checked:

1. With one (or both) of the 1990 and 1991 DWIs held for habitual punishment,
   the rest still make the DWI a third degree felony.
2. Either burglary with either of the 1990 or 1991 DWIs makes him habitual:
   life, or 25 to 99 years, so 45 years is within range.
3. The two burglaries alone do not.

## Formalization notes

- Days within the named years are not given; 1 June stands in. The burglary
  convictions are taken to have become final on 1 January 1985, after both
  burglaries (the opinion's statement that the 1984 offense did not follow the
  1983 conviction's finality) and before the 1990 DWI. The DWI convictions are
  taken as final six months after their offenses.
- All four are felonies other than state jail felonies (the opinion calls them
  "four felony offenses").
- `punishmentOn` picks the text of § 12.42 on 4 July 1996.
- `gradeOn` has no version before 2000, so the DWI grade uses `gradeIn .v2000`
  (the H.B. 1059 text) as a stand-in for the 1995 text, which for two priors
  reads the same: the block's notes say the earlier text differs only in lacking
  amusement rides. § 49.09(f) of 1995 is today's (g), `availableUnder4909`.
- Not modelled: ineffective assistance of counsel.
