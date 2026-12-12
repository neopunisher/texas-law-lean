# Ex parte Winton

- Court: Court of Criminal Appeals of Texas
- Docket: 54508
- Decided: 27 April 1977 (549 S.W.2d 751)
- CourtListener cluster: 1526926
- Blocks: `TxLaw.Rules.PE.CulpabilityAndParties`, `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Winton pleaded guilty to burglary on 9 July 1975 and was assessed twenty years;
he did not appeal. The indictment, under Penal Code § 30.02(a)(3), alleged that
he entered a building without the owner's consent and "therein attempted to
commit and committed theft", with no culpable mental state for the burglary.
Nothing shows an objection before the plea.

## What the court held

Relief granted. § 30.02(a)(3) does not plainly dispense with a mental element,
so § 6.02 requires one; an indictment that leaves it out is fundamentally
defective, which may be raised on habeas corpus. The conviction was set aside
and the indictment ordered dismissed.

> "This statutory definition of burglary does not plainly dispense with any
> mental element, and therefore one is required by Sec. 6.02, supra."

Results checked:

1. Burglary under § 30.02(a)(3) requires a culpable mental state.
2. The omission, a defect of substance, was not forfeited by pleading guilty
   without objection.

## Formalization notes

- Offense day not given; 1 January 1975 stands in (also for the indictment).
- The definition: `prescribes := none` (subdivision (3) names no mental state),
  `saysNoneRequired := false`, and it is not one of the definitions held to need
  none. The block then gives recklessness under § 6.02(c); the court said only
  that a mental state is required, so the claim says only that.
- `defect := .missingElement` follows from the first result.
- Later cases hold that alleging the intent or the completed theft may supply
  what (a)(3) needs; that is about what an indictment must allege, which no block
  computes, and was not checked here.
