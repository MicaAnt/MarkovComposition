# Generative Matrix Module — Manual

A Csound toolkit for generating families of Markov transition matrices from a
few base matrices, for use in generative composition.

## Concept

You define **N musical materials** (states) and one or more **N×N transition
matrices**, where cell `[i,j]` is the probability of moving from material `i`
to material `j`. Each row sums to 1.

Instead of hand-drawing dozens of matrices, this module derives new matrices
from a small set of base matrices using transformation operations.

Matrices are stored as Csound f-tables, linearized row-major (size N²). N is
not fixed — set it once via a global variable (`giN`) before including the
UDOs.

**Folder layout** (all paths below and elsewhere in this document are named
relative to this): `../orc/` holds the UDOs (`#include`d by every `.csd`),
`../compositions/` holds the finished pieces (`pecaGestos.csd`,
`GestosModel*.csd` — their rendered `.wav` files live in
`../compositions/audio/`), `../examples/` holds generic engine demos and dev
test scripts (`peca_exemplo.csd`, `test_*.csd`, `brincarComMatrizes.csd`,
etc.), and `../docs/` (this folder) holds the docs. Run any `.csd` from
*inside* its own folder (`compositions/` or `examples/`) — Csound resolves
`-o`/`fprints` output paths relative to the current working directory, not
to the `.csd` file's location.

## Setup

```
giN init 4   ; number of materials/states

giMatA ftgen 0, 0, giN*giN, -2, \
  0.7, 0.2, 0.1, 0.0, \
  0.1, 0.6, 0.2, 0.1, \
  0.0, 0.2, 0.6, 0.2, \
  0.1, 0.0, 0.2, 0.7

#include "matrix_udos.orc"
```

A matrix variable (e.g. `giMatA`) does not hold the matrix data itself — it
holds the **table number** (an integer handle) pointing to where the N²
values are stored. UDOs read/write individual cells with `table`/`tablew`
using that handle.

## MatInterp — interpolate between two matrices

```
iTabOut MatInterp iTabA, iTabB, ipos, itype
```

| Param   | Meaning                                              |
|---------|-------------------------------------------------------|
| iTabA   | source matrix (table number)                          |
| iTabB   | target matrix (table number)                           |
| ipos    | position 0–1 (0 = pure A, 1 = pure B)                  |
| itype   | 0 = linear, 1 = exponential (geometric)                |

Returns the table number of a new matrix.

**Behavior:**
- Linear (`itype = 0`): straight-line blend, `ia + (ib - ia) * ipos`. A cell
  that is `0` in A opens up smoothly and proportionally as `ipos` increases.
- Exponential (`itype = 1`): geometric blend. A cell that is `0` in A stays
  close to zero for most of the range and grows sharply only near `ipos = 1`
  (a more "dramatic"/late-onset curve than linear). Rows are renormalized
  after the blend so each row still sums to 1 (geometric blending does not
  preserve row sums on its own; linear blending already does).

**Example:**
```
iMix MatInterp giMatA, giMatB, 0.5, 0   ; halfway blend, linear
```

## MatEntropy — push a matrix toward uniform distribution

```
iTabOut MatEntropy iTabSrc, iamount
```

| Param    | Meaning                                              |
|----------|-------------------------------------------------------|
| iTabSrc  | source matrix (table number)                          |
| iamount  | 0–1: 0 = original matrix, 1 = fully uniform (1/N per cell) |

Returns the table number of a new matrix.

**Behavior:** deterministic — same `iamount` always gives the same result.
Internally builds a uniform matrix (every cell = `1/giN`) and calls
`MatInterp(iTabSrc, uniform, iamount, 0)` (linear). Named after entropy: a
uniform transition matrix is the maximum-entropy matrix (all transitions
equally likely, least structure/predictability). As `iamount` rises, the
matrix's "attractor" states get washed out and structural zeros relax
toward `1/N`, same relaxation behavior already validated in `MatInterp`.

**Example:**
```
iChaosA MatEntropy giMatA, 0.3   ; A pulled 30% of the way toward uniform
```

**Design note:** an earlier version of this opcode was called `MatNoise` and
perturbed each cell with clamped Gaussian noise (with a `kthresh` and a
`iseed` for reproducibility). That was replaced — the composer's intent was
entropy control (push toward a random/uniform-like matrix), not per-cell
perturbation, so the noise/seed machinery was dropped in favor of reusing
`MatInterp` against a uniform target.

## MatRotate — cyclically permute the states of a matrix

```
iTabOut MatRotate iTabSrc, ishift, imode
```

| Param    | Meaning                                                        |
|----------|-----------------------------------------------------------------|
| iTabSrc  | source matrix (table number)                                    |
| ishift   | cyclic shift amount (int; negative or ≥ N both allowed, wraps via mod N) |
| imode    | 0 = shift rows AND columns together; 1 = shift columns only, rows untouched |

Returns the table number of a new matrix.

**Two modes, for two different matrix shapes:**
- **`imode = 0`** (state relabeling): use for **diagonal-dominant** matrices,
  where each state's strongest tendency is to stay in itself (the attractor
  sits on the diagonal). Shifting rows and columns together is equivalent to
  renaming every state by `ishift` positions — the whole matrix keeps
  describing the same behavior, just centered on a different state. Zeros
  and every other relationship between cells are preserved exactly, only
  relocated.
- **`imode = 1`** (privilege shift): use for **column-dominant** matrices,
  where one column is a strong attractor regardless of which state you
  start from (e.g. "no matter the origin, there's an 80% chance of ending up
  in material A"). Shifting only the column swaps which state holds that
  privileged position, without touching which row represents which origin.
  Using `imode = 0` on this kind of matrix would scramble the diagonal
  instead of cleanly moving the privileged column; using `imode = 1` on a
  diagonal-dominant matrix would scramble the diagonal similarly — pick the
  mode that matches the matrix's actual structure.

**Example (diagonal-dominant, state relabeling):**
```
iShifted MatRotate giMatA, 1, 0   ; attractor moves from state 0 to state 1
```

**Example (column-dominant, privilege shift):**
```
; giMatPriv: everyone converges toward material A (column 0), regardless of origin
iPrivB MatRotate giMatPriv, 1, 1   ; now everyone converges toward material B instead
```

## BuildBiasedMatrix — generate a matrix from affinity scores, not hand-typed probabilities

```
iTabOut BuildBiasedMatrix iTargetBoostTab, iSelfBoostTab, iTemperature
```

| Param             | Meaning                                                        |
|-------------------|-------------------------------------------------------------------|
| iTargetBoostTab   | f-table (size `giN`): cell `j` = bonus applied to column `j` in **every** row (a general pull toward state `j`, from any origin) |
| iSelfBoostTab     | f-table (size `giN`): cell `i` = extra bonus applied only at `[i,i]` (a tendency for state `i` to stay in itself) |
| iTemperature      | controls how sharp the result is — low = scores dominate (peaked rows), high = flattens toward uniform |

Returns the table number of a new matrix. A cell with no boost still gets a
score of `0` and therefore a nonzero probability after softmax — there's no
separate "baseline" parameter, every state stays reachable automatically.

**How it works:** for every cell `[i,j]`, `score = targetBoost[j] +
(selfBoost[i] if i==j else 0)`, then `p[i][j] = exp(score/T) / (row sum of
exp)` — the standard softmax. Implemented with the same two-pass
loop-then-normalize-by-row pattern as `MatInterp`'s exponential branch.

**Example** (from `test_biased_matrix.csd`, `giN = 9`, states 0-indexed —
"state 3" in conversation = index `2`, "state 7" = index `6`, "state 9" =
index `8`):
```
; strong self-loop on state 2, everyone pulled toward 2, secondary pull to 6
iTargetBoost ftgen 0, 0, -9, -2, 0,0,2,0,0,0,1,0,0
iSelfBoost   ftgen 0, 0, -9, -2, 0,0,3,0,0,0,0,0,0
iMat BuildBiasedMatrix iTargetBoost, iSelfBoost, 1
; -> row for state 2 itself: 93.9% stay, 1.7% -> state 6, ~0.6% each elsewhere
; -> row for any other state: 43.2% -> state 2, 15.9% -> state 6, ~5.8% each elsewhere
```
Want every state to have its own small distinct personality (not just state
2)? Put different small values in `iSelfBoostTab` for other states too — the
mechanism doesn't care which cells are nonzero.

## ExportMatrixCsound — write a matrix as ready-to-paste Csound text (`export_udos.orc`)

```
ExportMatrixCsound iMatTab, Sname, Sfilename
```

| Param     | Meaning                                                              |
|-----------|------------------------------------------------------------------------|
| iMatTab   | matrix to export (table number, size `giN*giN`)                        |
| Sname     | variable name to give it in the exported text (e.g. `"giMatBiased"`)   |
| Sfilename | output text file path                                                  |

Writes a block like:
```
giMatBiased ftgen 0, 0, -81, -2, \
  0.9386, 0.0063, 0.0063, ..., \
  ...
```
— one line per matrix row, `\` continuation on every row but the last, no
trailing comma — literally copy-pasteable into a `.csd`. Lives in its own
file (`export_udos.orc`, not `matrix_udos.orc`) because it writes a file as
a side effect, unlike the pure matrix UDOs.

**Gotcha for anyone editing `export_udos.orc`**: to get a literal `\`
character out of `fprints`, the Csound source needs **four** backslashes
(`\\\\`) — Csound's own string-literal parsing and `fprints`'s
printf-style formatting each collapse one level of escaping (`\\` → `\`),
so it takes two rounds to survive down to a single backslash in the file.
Anything fewer (1–3 source backslashes) silently produces *no* backslash at
all — verified empirically, not documented anywhere obvious.

Calling `ExportMatrixCsound` more than once for the *same* filename within
one `.csd` run appends (useful for dumping several matrices into one file);
a fresh `.csd` run starts the file over.

**Example:**
```
ExportMatrixCsound iMat, "giMatBiased", "matrizes_geradas.txt"
```

## Print/debug utilities (`utilFunctions.orc`)

`PrintMat` and `PrintMatHeat` used to be copy-pasted into every test/manual
`.csd` — now they live in one shared file, `#include`d wherever needed
(`test_matrix_udos.csd`, `testeManualMatrizes.csd`, `test_biased_matrix.csd`,
`brincarComMatrizes.csd`). Both assume `giN` is already defined.

- **`PrintMat iTab, Slabel`** — prints the exact numeric values of an N×N
  matrix, plus each row's sum (should read ~1.0 for a valid transition
  matrix).
- **`PrintMatHeat iTab, Slabel`** — prints the same matrix as a compact text
  "heatmap": one digit per cell (`0` = near-zero probability, `9` =
  near-certain), for a quick visual read of where probability concentrates
  without parsing exact numbers.

## Composition engine (`composition_udos.orc`)

Built on top of the matrix module to actually compose with it. See
`PLAN.md` Fase 4 for full design history.

**`PlayChain(itransTab, iN, iStartState, iVisits, itime, ipan)` → `iEnd, iEndState`**
Plays one Markov chain over `iN` states of musical material: always plays
`iStartState` first (no transition before the first visit), then for each
subsequent visit picks the next state via `NextMarkovState`. **A visit plays
exactly ONE variant of the current state's material** — one visit = one
Markov step = one musical gesture (this is what "visit" means everywhere in
this module; earlier versions played *all* variants per visit, which was
changed to match the usual sense of a Markov chain step, and the Gestos
material in `pecaGestos.csd`).

Reads four banks (parallel tables, one cell per state) plus one instrument
number, all globals the caller must set before calling:

| Global         | Meaning                                                    |
|----------------|-------------------------------------------------------------|
| `giMatBank`    | rhythm-table number per state                               |
| `giPitchBank`  | pitch-table number per state                                |
| `giModeBank`   | variant-selection mode per state (`0`/`1`/`2`, see below)    |
| `giSlotsBank`  | how many slots (notes) per variant, per state                |
| `giPlayInstr`  | instrument number triggered via `event_i` for each note       |

Rhythm and pitch vary independently per state (they don't have to be
paired). Pitch can also vary **per variant**, not just per state: if the
state's pitch table has exactly `iNumSlots` cells, the same pitches are used
for every variant (the common case); if it has `iNumVariants * iNumSlots`
cells instead (same shape as the rhythm table), each variant gets its own
pitches — detected automatically from the table's length. Needed for
material like the Gestos "State 9" sub-states, which change pitch and rhythm
together each time.

Returns **two** values: `iEnd` (the score time right after the last note)
and `iEndState` (the state the chain ended on). Both are meant to be fed
into the next call when chaining — `iEnd` as the next `itime`, `iEndState`
as the next `iStartState` — so the chain stays genuinely continuous across
calls, e.g. when the transition matrix changes mid-piece (see
`GestosModelInterpolation.csd`/`GestosModelEntropy.csd`, which morph the
matrix in steps while the chain keeps flowing through them). Because it has
two outputs, `PlayChain` **can't** use the single-value functional call
syntax (`itime = PlayChain(...)`) — call it the traditional way instead:
```
itime, iState PlayChain itransTab, iN, iStartState, iVisits, itime, ipan
```
If you don't need the end state for a particular call, just capture it into
a throwaway variable and ignore it (see `PlayMetaChain`'s own internal call
to `PlayChain`, which does exactly that).

### Variant-selection modes (`giModeBank`)

Three modes decide which variant gets served on a given visit:
- **`0` — shuffle bag**: serves variants in a shuffled order without
  repeating any until all have been served, then reshuffles and starts over.
  Good general-purpose default (even spread, no immediate repeats).
- **`1` — uniform with repetition**: draws a variant uniformly at random
  every visit, fully independent each time — can repeat at any point,
  including back-to-back. Matches Gestos "State 4" (INTERNAL RANDOM).
- **`2` — fixed cyclic counter**: no randomness — always serves variants in
  the same order, `0, 1, 2, ..., N-1, 0, 1, ...`, forever. For a
  deterministic sub-state cycle, like Gestos "State 9".

Modes `0` and `2` share the same mechanism: a per-state "current order"
table (`giSeqOrderBank`) and a per-state position pointer (`giSeqPosBank`),
both persisted between calls. On wraparound (`pos >= iNumVariants`), the
position resets to `0`, and — mode `0` only — the order table is reshuffled
(Fisher-Yates) before continuing; mode `2` just keeps the same fixed order
forever. Mode `1` needs no persisted state at all (stateless draw). States
with a single variant are unaffected by any mode — they always serve that
one variant.

**`InitVariantOrder(iNumVariants)` → table number**
Small helper: builds and returns a fresh `[0, 1, ..., iNumVariants-1]` table,
used in `instr Setup` to seed `giSeqOrderBank` for each state that uses mode
`0` or `2` (also harmless — and easiest — to seed for every state,
regardless of its mode).

**`PlayMetaChain(iMetaTab, iPlanTab, iM, iStartMeta, iMetaSteps, itime, ipan)` → `iEnd`**
A "chain of chains": navigates a meta transition matrix whose states are
entire `PlayChain` configurations. `iPlanTab` is `iM` rows × 8 columns,
row-major: `[itransTab, iN, iStartState, iMatBank, iPitchBank, iModeBank,
iSlotsBank, iVisits]` per meta-state. Sets all four banks from the plan
before each `PlayChain` call. Same building block one level up — nesting a
3rd level would look identical.

**Simplification**: `giSeqOrderBank`/`giSeqPosBank` are *not* part of the
plan — they're shared globals indexed by raw state number, not per
meta-configuration. Fine as long as different meta-states don't reuse the
same state index for unrelated material.

**Important usage rules** (see `PLAN.md` Fase 4 for the bugs these fixed):
- Set `giMatBank`, `giPitchBank`, `giModeBank`, `giSlotsBank`, `giPlayInstr`
  before calling `PlayChain` directly (procedural mode). `PlayMetaChain`
  handles the four banks itself (still needs `giPlayInstr` set once).
- Initialize `itime = p2` (not `0`) in the top-level instrument calling
  these, so scheduled notes land at the right absolute score time.
- The top-level instrument must call `xtratim` with enough margin to cover
  everything it will schedule — neither UDO calls `xtratim` itself.
- `NextMarkovState` clamps to the last state if a row's probabilities don't
  sum to exactly `1.0` (rounding in source data) and the random draw falls
  past the cumulative sum — this can happen with hand-transcribed matrices
  (e.g. from an external spec) that round to two decimal places.

See `examples/peca_exemplo.csd`/`examples/experimentoComposicao.csd` for the
procedural and meta-chain modes with mode-`0` material, and
`compositions/pecaGestos.csd` for a full example using all three
variant-selection modes (reimplementing the Markov material from
`markov-csound-spec.md`, in this same `docs/` folder).

## Design decisions log

- **Zero cells / Interpolation**: a `0` in matrix A is treated as just the
  value of A at that point on the morphing curve, not a rigid mask — it can
  relax toward B's value as `ipos` increases.
- **Exponential row sums**: geometric interpolation does not naturally
  preserve row sums, so `MatInterp` renormalizes each row when `itype = 1`.
- **MatEntropy replaces MatNoise**: see design note above — entropy control
  toward a uniform matrix, not random per-cell perturbation.
- **MatRotate has two modes**: diagonal-dominant matrices need row+column
  shift together (state relabeling); column-dominant matrices need
  column-only shift (privilege shift). Neither mode is "more correct" — they
  serve different matrix shapes.
- **Table size must be negative for non-power-of-2 N**: Csound's `ftgen`
  silently rounds a *positive* size argument to the nearest power of 2
  (e.g. `9` becomes `8`, silently dropping a cell). All three UDOs create
  their output/scratch tables with `ftgen 0, 0, -iSize, -2, 0` (note the
  minus sign on the size) to force the exact size. Any new f-table created
  in this module (or in test/manual scripts) for a non-power-of-2 N must do
  the same, or data will be silently truncated.
- **"Visit" plays one variant, not the whole state**: originally `PlayChain`
  played every variant of a state (shuffled) on each visit. Redefined to
  play exactly one variant per visit — matches the standard sense of a
  Markov chain step, and was required to reimplement Gestos' "State 4"
  (INTERNAL RANDOM), which draws one variant per visit with repetition
  allowed. `giModeBank` picks the drawing strategy per state (see composition
  engine section above).
- **`NextMarkovState` fallback bug**: its "rounding error" fallback
  (`inext = inStates - 1`) was dead code — always overwritten by
  `inext = indx` right after the search loop, so a row summing to slightly
  under `1.0` (e.g. `0.99`, from a hand-transcribed spec) could return an
  out-of-range state with no error at all. Fixed by clamping at the point
  `inext` is actually set.

## Status

- [x] MatInterp (linear + exponential) — implemented, tested with 4×4
      matrices (see `test_matrix_udos.csd`, `testeManualMatrizes.csd`)
- [x] MatEntropy — implemented (built on top of MatInterp), tested with 4×4
      matrices
- [x] MatRotate (mode 0: state relabeling, mode 1: privilege shift) —
      implemented, tested with 4×4 (mode 0) and 3×3 (mode 1)
- [x] PlayChain / PlayMetaChain — one variant per visit, 3 variant-selection
      modes (shuffle bag / uniform with repetition / fixed cyclic counter),
      per-variant pitch support — tested with a synthetic 1-state chain
      (`test_composition_udos.csd`) and with the full Gestos material
      (`pecaGestos.csd`, 9 states, all three modes in use)
- [x] BuildBiasedMatrix + ExportMatrixCsound — generate matrices from
      affinity scores (softmax) instead of hand-typing probabilities, export
      as paste-ready Csound text — tested with two worked examples
      (`test_biased_matrix.csd`, `giN=9`), including a round-trip check
      (export → paste into a scratch `.csd` → compile → values match)
- [x] `PlayChain`'s second return value (`iEndState`) — lets multiple
      `PlayChain` calls chain with real continuity (not just `itime`, the
      Markov state too) even as the transition matrix changes between calls
      — demonstrated in `GestosModelMatrizB.csd` (`MatRotate`),
      `GestosModelInterpolation.csd` (`MatInterp`, 4 steps) and
      `GestosModelEntropy.csd` (`MatEntropy`, 4 steps), all built on the
      reference matrix from `GestosModelMatrizA.csd`; continuity verified via
      `trace_states.csv` (end state of one segment = start state of the next)

Module complete for N=4/3 (matrix ops) and N=9 (composition engine, Gestos).
Still to validate: 5×5 for the matrix ops (an explicit case in the original
plan, and not a power of 2 — good regression check for the `ftgen` size fix
above).

See `PLAN.md` for the full phase-by-phase plan and validation criteria.
