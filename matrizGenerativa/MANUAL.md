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

## Composition engine (`composition_udos.orc`)

Built on top of the matrix module to actually compose with it. See
`BRIEF-partitura-modular-e-escuta.md` and `PLAN.md` Fase 4 for full context.

**`PlayChain(itransTab, iN, iStartState, iVisits, itime, ipan)` → `iEnd`**
Plays one Markov chain over `iN` states of musical material: always plays
`iStartState` first (no transition before the first visit), then for each
subsequent visit picks the next state via `NextMarkovState` and plays that
state's material in full (all its variants, shuffled without repetition).
Reads the state's rhythm table from the global `giMatBank` and its pitch
table from `giPitchBank` (each is a table whose cells are per-state
table-numbers — **rhythm and pitch vary independently per state**, they
don't have to be paired), and the instrument to trigger from `giPlayInstr`
— **the composer (or `PlayMetaChain`) must set these globals before
calling**. Returns the score time right after the last note, so calls chain
by feeding `iEnd` back in as the next `itime`.

**`PlayMetaChain(iMetaTab, iPlanTab, iM, iStartMeta, iMetaSteps, itime, ipan)` → `iEnd`**
A "chain of chains": navigates a meta transition matrix whose states are
entire `PlayChain` configurations. `iPlanTab` is `iM` rows × 6 columns,
row-major: `[itransTab, iN, iStartState, iMatBank, iPitchBank, iVisits]` per
meta-state. Sets `giMatBank` and `giPitchBank` from the plan before each
`PlayChain` call. Same building block one level up — nesting a 3rd level
would look identical.

**Important usage rules** (see `PLAN.md` Fase 4 for the bugs these fixed):
- Set `giMatBank`, `giPitchBank`, `giPlayInstr` before calling `PlayChain`
  directly (procedural mode). `PlayMetaChain` handles the two banks itself.
- Initialize `itime = p2` (not `0`) in the top-level instrument calling
  these, so scheduled notes land at the right absolute score time.
- The top-level instrument must call `xtratim` with enough margin to cover
  everything it will schedule — neither UDO calls `xtratim` itself.

See `peca_exemplo.csd` for a complete working example of both modes
(procedural and meta-chain).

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

## Status

- [x] MatInterp (linear + exponential) — implemented, tested with 4×4
      matrices (see `test_matrix_udos.csd`, `testeManualMatrizes.csd`)
- [x] MatEntropy — implemented (built on top of MatInterp), tested with 4×4
      matrices
- [x] MatRotate (mode 0: state relabeling, mode 1: privilege shift) —
      implemented, tested with 4×4 (mode 0) and 3×3 (mode 1)

Module complete for N=4/3. Still to validate: 5×5 (an explicit case in the
original plan, and not a power of 2 — good regression check for the
`ftgen` size fix above).

See `PLAN.md` for the full phase-by-phase plan and validation criteria.
