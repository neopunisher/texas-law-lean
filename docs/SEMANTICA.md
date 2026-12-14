# Semantica pilot: do the thresholds say what the quotes say?

[Semantica](https://github.com/richardsondx/semantica) reads a sentence of law,
grounds the parts it can into comparisons (`age ≥ 18`, `amount < 75000` cents,
`days ≤ 15`), and checks a formalization against them over every boundary
point. It comes from the author of lean-canadian-law, and its grounding rules
were written on Canadian federal text.

`tools/semantica_check.py` runs it over the rules blocks. It is a pilot. It is
optional, it is not part of the build or CI, and Semantica is pinned to commit
`0b70dd0`.

```
pip install "git+https://github.com/richardsondx/semantica@0b70dd0e6a63da09b3bd658804afce1efc241ae0"
python3 -I tools/semantica_check.py .
```

It looks at each definition in `TxLaw/Rules` whose doc comment quotes the text
and whose body is a conjunction of comparisons on one number, such as
`def e2A (f : Facts) : Bool := 100_00 ≤ f.value && f.value < 750_00`. Yes/no
facts in the body are left out, the same way Semantica leaves out words it can
only carry as opaque. A field named in minutes, hours, days, months or years
is compared after an exact conversion. One row per definition goes to
`results/semantica.csv`, and the totals go to `results/semantica.json`.

## Results (2026-12-13, 791 definitions)

| Verdict | Count | Meaning |
|---|---|---|
| VERIFIED | 116 | The quote grounds fully and the comparisons agree. In each one, moving the boundary by one (`<` to `≤`) is refuted, so the check is not vacuous. |
| ATOMS_MATCH | 13 | Every comparison Semantica grounded is in the definition, but the quote has a number it could not ground ("but less than $20,000"). |
| COMPLEMENT | 3 | The definition tests the other side of the quoted line (a child is under the "18 years of age or older" adult). |
| REFUTED | 2 | Read by hand below. Neither is an error in the rules. |
| UNPAIRED | 17 | The comment quotes several clauses or heads a run of definitions, so the quote may belong to another definition. |
| UPSTREAM_BUG | 133 | The quote uses wording that Semantica grounds wrongly at this commit (below). Not checked. |
| NO_MATCH | 18 | The units can't be paired (business days, a count of inspections against "within 30 days"), or there is more than one variable. |
| NOT_GROUNDED | 489 | Semantica grounded no comparison in the quote. That includes `Theft.lean`'s "$100 or more but less than $750". |

So 116 of the 791 thresholds are checked against their own words, and none of
the rules is shown to be wrong. Most of the rest is out of Semantica's reach.
Its "$N or more" and "but less than" forms do not ground, and most numbers in
the codes are inside longer sentences.

### The two REFUTED, read by hand

- `AL/FurnishingAlcoholAndDramShop.lean` `adult`: `18 ≤ age`, quoting "An
  adult 21 years of age or older". The comment quotes § 2.02(c) on purpose, to
  show that "adult" alone does not already mean 21. This is a deliberate
  reading, not an error.
- `Houston/Ch10Nuisances.lean` `graffitiHearingRequestTimely`: `days ≤ 10`.
  The comment quotes two clauses of § 10-543. Semantica could not ground the
  one the definition encodes ("within ten days following the date the city
  mails or delivers"), and it checked the other ("at least ten days prior"),
  which belongs to the hearing notice and isn't modelled. This is not an error.

## Semantica grounding bugs found on Texas wording

At commit `0b70dd0`, these clauses ground to the wrong comparison, not to an
opaque one, so a wrong model would be VERIFIED and a right one REFUTED:

| Source | Semantica | Should be |
|---|---|---|
| "The notice must be given not less than three days before the hearing." | `days < 3` | `days ≥ 3` |
| "for a period of not more than 30 days" | `days > 30` | `days ≤ 30` |
| "in no event less than 15 days" | `days < 15` | `days ≥ 15` |
| "Towed vehicles that are not redeemed within 30 days shall be subject to disposition" | `days ≥ 30` | `days > 30` |
| "The investment must be at least $3 million." | `amount ≥ 300` (cents, so $3) | `amount ≥ 300000000` |

The negation is handled correctly in "a fine of not more than $500". It is
lost or flipped when a time word follows. The tool sets aside every quote with
a negation before "more/less than" or "within", and every quote that says
"million" or "billion", until these are fixed upstream.

## What it does not do

- It does not compile Lean. It reads the definition's text, and only the
  simple shape above. Semantica's own Lean bridge can import only its own
  library, and it takes only Nat, Int and Bool parameters, so it can't load
  these files, which import `TxLaw.Rules.Core` and lean-law-core.
- It checks only that the numbers match the quote. It does not check that the
  quote is the right clause, or that the yes/no facts are right.
- A VERIFIED depends on Semantica's grounding of the quote, which is a trusted
  premise.
