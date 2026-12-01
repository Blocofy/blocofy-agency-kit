# Concept process (Phase 2)

Phase 2 is a loop with the client, not one skill call. A concept the client
has only read about is not approved: approval means they saw it and picked it.

## Steps

| # | Step | Output | Client says |
|---|---|---|---|
| 1 | Specialist brief | one page per specialist | nothing yet |
| 2 | Direction board and home comp | `concept/comp/index.html` (complete home page) + `concept/directions.html` (1–2 alternatives) | picks one, in words |
| 3 | Coverage matrix | `concept/coverage.md` | confirms or corrects |
| 4 | Capture | `design-dna.json` v2 | nothing |
| 5 | Family boards | one board per asset family the comp does not show (`blocofy-media` `asset-system.md`) | picks per family; families shown in the comp are picked with it |
| 6 | Independent review | `concept/review.md` | sees the findings |

### 1. Specialist brief

Before drawing anything, give each specialist brief to a separate agent
(`SKILL.md`, Terms): art direction always; motion, copy and UX when the brief
touches them. Before the briefs, run the taste pairs in
`creative-direction.md` § Taste. Each specialist reads `brief.md` and
`creative-direction.md` and returns, per direction, everything under "What
every direction must define", plus what it rules out. Briefs follow
§ Brief depth. The orchestrator merges; it does not invent the concept
alone, and it does not design a round without a specialist.

The art-direction specialist also returns, per direction:

- **Design read:** one line naming page kind, audience, vibe and aesthetic
  family ("B2B services site for procurement managers; calm, exact;
  editorial print").
- **Dials**, each 1–10 with one sentence of reason:
  `variance` (1 strict grid and symmetry, 10 broken grid and asymmetry),
  `motion` (1 static, 10 cinematic and scroll-driven),
  `density` (1 airy gallery, 10 packed dashboard).

These go into `design-dna.json` (`design_read`, `dials`) for the picked
direction; the reasons stay in the specialist's brief. Nothing outside this kit is needed to produce them. An installed
design-direction skill may be given to the specialist as extra input; its
absence changes nothing.

### 2. Direction board and home comp

The client's first look is a presentation, not a sketch. It has two parts,
shown together.

**A. Home comp (one, the direction you recommend).** A static HTML home page
at `concept/comp/index.html`, served locally and opened live, never shown as
screenshots only:

- every scene of the home page from the merged scene plan (captured as
  `scenes[]` in step 4), in order, at 1440 and 390;
- real copy in the site's language from `brief.md`; a fact nobody supplied
  is a visibly marked slot, never invented and never lorem;
- the produced image world: the brand frame for the first screen and the
  series for at least the two largest picture scenes, at display resolution
  (concept budget, `blocofy-media` ground rule 2);
- motion running as designed on the kit's motion engine: the entrance, one
  scroll-driven anchor scene (pin or scrub), hover and focus states;
  reduced-motion and no-JS safe. A site the client asked to keep still
  (`motion.intensity: low`) has entrance reveals only and a still anchor
  scene (`creative-direction.md` § Bar, item 4);
- header and footer in the concept's own language, not a stand-in, with the
  real logo.

The comp is written port-ready, because Phase 4 turns it into Liquid scene
by scene: colours, type and spacing only through the token names of
`css-tokens.md`; one file (or one clearly delimited block) per scene;
business values that a section setting will carry (prices, phone numbers,
counts) in `data-*` attributes or markup, never computed in JS; no state on
`body` or `html` that one scene sets and another reads; no seed or sample
data that is not marked as a slot.

**B. Alternatives (one or two).** For each: the concept in one sentence,
palette and type rendered with the site language's special letters and an
uppercase sample (a display face can fail on dotted/dotless capitals), the
signature element drawn, the first screen at 1440×900 and 390×844 with real
copy, one sample image, and a scene strip (one thumbnail and one line per
scene).

Directions differ in idea, not in colour. Three palettes on one layout is
one direction. The client picks in words. If they pick an alternative, build
its comp before any theme code.

Before the client sees either part, score the comp against
`creative-direction.md` § Bar, have a separate agent score it from the
running page, and fix what falls below the threshold. A first screen alone,
a placeholder page or a page without its motion is never shown for
approval.

### 3. Coverage matrix

The chosen concept must reach every surface, or the site reads as a default
theme with a decorated hero. Fill one row per surface:

| Surface | How the concept shows here | Asset family | Status |
|---|---|---|---|
| header and menu | | | |
| first screen | | | |
| inner page heads | | | |
| cards, lists, FAQ | | | |
| buttons, links, hover and focus | | | |
| forms and their success state | | | |
| footer and closing call | | | |
| 404, cookie banner | | | |
| favicon, share image | | | |
| blog or case covers | | | |

A row that says "standard" or is empty fails the gate. A surface that
deliberately stays plain says so and why.

### 4. Capture

Write `design-dna.json` per the v2 contract: `visual_language.concept`,
`vocabulary`, one `families[]` entry per row group of the matrix, and the
first `decisions[]` entries (what the client picked and what they rejected,
in their words).

### 5. Family boards

A family the home comp already shows is picked with the comp. Every other
asset family gets its own small board and its own client pick. A family
can use a different medium from the others (drawn objects, photographic
covers). Process and series rule: `blocofy-media` `references/asset-system.md`.

### 6. Independent review

A separate agent that did not work on the concept (`SKILL.md`, Terms)
reviews board, comp, matrix and DNA against the brief and writes
`concept/review.md`. The reviewer scores the home comp against
`creative-direction.md` § Bar from the running page at 1440 and 390, not
from the documents. Record in STATE.md whether the review was independent.
Run it again after any revision that changes a family or
the first screen, and before publish.

## New area on an approved concept

When the client asks for "something like X, but different" for another area:

1. Take the idea only (what made X work).
2. Give a specialist brief to a separate agent (`SKILL.md`, Terms) to plan
   the new area: its own scene or device,
   layout, interaction, mobile behaviour, and at least two discarded
   alternatives with the reason.
3. Lay the scene out with a schematic placeholder and measure it (ratio,
   empty area for text, horizon or vanishing point). The schematic is for
   measuring only; it is never shown for approval.
4. Generate the asset to the measured spec after the spend gate
   (`blocofy-media` ground rule 2): cheapest model while exploring, the
   frame the client will see at display resolution. Measure the real file
   again.
5. Show the scene as a visual draft at the fidelity of the home comp (real
   copy, the picture, motion) and ask for a yes on the concept itself. A
   layout note from the client is a layout note, not approval. The section
   goes into the theme after the yes.

The approved asset is never mirrored, recropped or varied to fill the new
area, not even as a temporary placeholder in a preview.

Family and references: if the new asset belongs to an existing family, it
uses that family's entry and needs no new board. The whole approved frame is
not passed to the generator as a reference, because the model repeats its
composition. Pass the family's `style_ref`, and when a character or object
must recur, a crop of only that character or object.

## Revision

The client's word overrides the DNA. In the same turn:

1. Append to `decisions[]`: date, what changed, the client's words, the rule
   it produces.
2. Change the affected DNA fields and raise `meta.revision`.
3. Re-run the coverage matrix rows the change touches.

Gate: no ban in the DNA is contradicted by what is live.

## Gate (Phase 2 exit)

- The home comp exists, runs with motion, has zero unmarked placeholders,
  and scored 12 of 16 or more with no 0 in both the self-review and the
  independent review (`concept/review.md`). On the prototype-first route
  the signed-off prototype stands in for the comp (`phases.md`, When
  `site-build-method` calls this orchestrator).
- Client picked a direction after seeing the complete home comp; the pick
  is quoted in `decisions[0]`. A client who says "you choose" still gets the board, with
  one direction marked as recommended, and answers yes or names another.
- Coverage matrix has no empty or "standard" row. The client is shown the
  matrix and the review findings; they need no separate sign-off.
- Every family in the matrix has a `families[]` entry with `style_ref` set or
  marked `pending board`. Phase 2 writes the picked `style_ref` into the DNA
  after each family board; a family still `pending board` blocks generating
  that family's assets, not Phase 3.
- Independent review has no open critical finding.
- Contract fields non-empty; `on_accent` passes AA.
- Summary synced to the server Site DNA.

## Signals that the concept is not landing

| Client says something like | It means | Do |
|---|---|---|
| "ordinary", "like every site" | chrome and inner pages are default | coverage matrix, rows 1, 3, 7 |
| "don't just restyle it" | CSS changed, layout and content did not | specialist brief again, change structure |
| "too artificial" / "too shabby" | photo family has no setting class or liveliness rule | fill `families[].setting`, new board |
| "you reused the same image" | approved sample treated as a template | new-area steps above; series rule |
| "it works but it's still a form" | function approved, experience never shown | direction board for the experience |
| "it looks like a <wrong place>" | scene does not read as the business | add the setting test to the acceptance list |
| "only the style changes", "looks like a prototype", "all boxes" | structure and components are generic | new `scenes[]` and a new home comp; never a re-skin |
| "not creative", "no agency feel", "weak as a presentation" | no image world, no device, or a slice was shown | `creative-direction.md` from the top; open the concept budget |
| a rejection with no reason | the difference was not visible enough to name | one question with two rendered options (`creative-direction.md` § When a draft is rejected) |
