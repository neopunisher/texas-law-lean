# Ex parte McKay

- Court: Court of Criminal Appeals of Texas (en banc), No. 70850
- Decided: 12 September 1990, rehearing denied 4 December 1991 (819 S.W.2d 478)
- CourtListener cluster: 1663938
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

McKay was convicted of capital murder and sentenced to death on 5 August 1982;
affirmed on direct appeal in 1985. State habeas relief was denied on 27 February
and 3 March 1987. A federal petition was dismissed by agreement on 3 November
1988 so that he could file an amended application in the Court of Criminal
Appeals. This art. 11.07 application complains that the trial court barred a
proper voir dire question on the special issues. The complaint was not raised
on direct appeal (Clinton, J., concurring).

## What the court decided

The claim is cognizable, the restriction violated the Texas constitutional right
to counsel, and relief is granted (a plurality opinion on cognizability).

> "We further find, for the reasons stated, that applicant's claim is cognizable under habeas corpus."

## Formalization notes

- Governing date: the application; after 3 November 1988, that day stands in.
- `disposition := .death`. `couldHaveAppealed := true`: the voir dire ruling is
  in the trial record.
- The two 1987 denials are entered as earlier applications decided on the
  merits; their filing days are not given (1 February and 1 March 1987 stand
  in).

## Analysis

- **Fails, suspected block error:** the block answers `art11071` for every death
  sentence, whatever the day, so `screen1107` says `wrongArticle`. Art. 11.071
  and the words of art. 11.07, § 1, "a felony judgment imposing a penalty other
  than death", came with Acts 1995, 74th Leg., ch. 319, effective 1 September
  1995 (source note to art. 11.07: "Amended by Acts 1995, 74th Leg., ch. 319,
  Sec. 5, eff. Sept. 1, 1995"). Before then art. 11.07 covered every final felony
  conviction: "After final conviction in any felony case, the writ must be made
  returnable to the Court of Criminal Appeals". McKay's death case was properly
  under art. 11.07. `vehicle` takes no day; `screen1107` has the filing day and
  could use it. The theorem `death_is_never_1107` is true only from that date.
  The bare `vehicle death` claim is reported *stale*, not failing, only because
  `vehicle` takes no day; the `screen1107` claim, which has the filing day,
  fails for the same reason.
- **Fails, change in case law:** `cognizable` applies the forfeiture rule as it
  stands now (*Townsend*, 2004) "whatever the date" (block docstring): a claim
  that could have been appealed and was not is `notCognizable`. In 1990 the
  plurality held it cognizable. Not marked `#disputed`: no statute words settle
  it.
- No bar on successive applications before 1995: holds.

## Resolution (block review)

The vehicle error is fixed (`vehicleOn`; art. 11.07 before 1 September 1995). The forfeiture difference is a change in case law and is now recorded as `#disputed`.
