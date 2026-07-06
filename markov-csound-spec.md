# Markov Chain Reimplementation in Csound
## Specification for Claude Code
## Source: Gestos: uma homenagem a Jaques Morelenbaum (Micael Antunes, 2022)
## Section: Microtonal gesture

---

## Context

This document specifies a reimplementation of the Markov chain compositional
model used in the microtonal section of *Gestos: uma homenagem a Jaques
Morelenbaum*. The original model was implemented in Max/MSP using:
- **ML.markov** (Machine Learning Toolkit) — builds and navigates the transition matrix
- **Bach library** — handles pitch and rhythm notation (see note below)

The goal is to reimplement the same logic in pure Csound, preserving the
three-layer architecture of the original patch.

---

## Note on Bach Library Notation

In the original Max patch, pitches and rhythms are encoded using the
**Bach library for Max** (www.bachproject.net):

- **Pitches** are in **MIDI cents**: integers where 6000 = middle C (C4),
  100 cents = 1 semitone. Microtonal values (e.g. 5950) represent
  quarter-tone inflections between standard pitches.
  - 5900 = Bb4, 5950 = B quarter-flat 4, 6000 = B4, 6200 = D5, etc.
  - Conversion to Hz: `Hz = 440 * 2^((midicents/100 - 69) / 12)`

- **Rhythms** are in **Bach rational notation**: fractions of a whole note.
  - `1/8` = eighth note, `1/12` = triplet eighth, `1/16` = sixteenth,
    `1/20` = quintuplet sixteenth, `3/16` = dotted eighth
  - Negative values indicate rests (e.g. `-1/20` = rest of duration 1/20)
  - `2/20` = accent/longer note within a quintuplet pattern
  - Conversion to seconds at 60 BPM (whole note = 4s):
    `duration_s = (numerator / denominator) * 4`

---

## Training Sequence

The transition matrix was derived from the following training sequence
(integers 1–9 representing state indices):

```
3 8 7 6 1 3 7 5 1 4 4 8 7 5 9 6 5 5 6 5 4 1 5 6 3 1 5 5 8 4
4 2 6 1 2 6 8 5 4 5 8 7 4 3 2 6 8 3 3 9 2 4 3 7 6 5 8 1 5 9
1 1 7 8 2 2 3 2 9 4 5 5 9 1 4 5 1 4 5 4 1 6 6 6 7 7 5 2 6 6
4 7 6 2 4 1 4 1 4 7 1 5 5 1 3 3 3 4 5 1 3 6 5 2 7 1 1 7 7 6
3 5 5 6 2 3 5 2 6 7 3 2 6 8 2 5 6 1 6 7 1 6 2 3 2 3 3 7
```

---

## Transition Matrix

Computed from the training sequence. Rows = from state, Cols = to state.
Values are probabilities (0.0–1.0). Each row sums to 1.0.

```
          →1     →2     →3     →4     →5     →6     →7     →8     →9
From 1: [ 0.10,  0.05,  0.15,  0.25,  0.20,  0.15,  0.10,  0.00,  0.00 ]
From 2: [ 0.00,  0.06,  0.25,  0.12,  0.06,  0.38,  0.06,  0.00,  0.06 ]
From 3: [ 0.06,  0.22,  0.22,  0.06,  0.11,  0.06,  0.17,  0.06,  0.06 ]
From 4: [ 0.24,  0.06,  0.12,  0.12,  0.29,  0.00,  0.12,  0.06,  0.00 ]
From 5: [ 0.16,  0.12,  0.00,  0.12,  0.20,  0.16,  0.00,  0.12,  0.12 ]
From 6: [ 0.14,  0.14,  0.09,  0.05,  0.18,  0.14,  0.14,  0.14,  0.00 ]
From 7: [ 0.20,  0.00,  0.07,  0.07,  0.20,  0.27,  0.13,  0.07,  0.00 ]
From 8: [ 0.11,  0.22,  0.11,  0.11,  0.11,  0.00,  0.33,  0.00,  0.00 ]
From 9: [ 0.40,  0.20,  0.00,  0.20,  0.00,  0.20,  0.00,  0.00,  0.00 ]
```

---

## State Definitions

---

### State 1 — stochastic
- **Pitches (MIDI cents):** 5900, 5950, 6000
- **Rhythms (Bach):** 1/12, 1/12, 1/12
- **Technique:** pizz nota 1
- **Behaviour:** single determined event, 3 notes in sequence

### State 2 — stochastic
- **Pitches (MIDI cents):** 8400
- **Rhythms (Bach):** 1/4
- **Technique:** x head
- **Behaviour:** single note

### State 3 — stochastic
- **Pitches (MIDI cents):** 6000, 6000, 6400
- **Rhythms (Bach):** 1/12, 1/12, 1/12
- **Technique:** x head nota 3
- **Behaviour:** single determined event, 3 notes in sequence

### State 4 — INTERNAL RANDOM
- **Pitches (MIDI cents):** 6000, 5950, 5900, 5850, 0 (0 = rest)
- **Rhythms:** 4 variants, one selected uniformly at random each time
  state 4 is entered:
  - Variant 0: 1/20,  1/20,  1/20,  1/20, -1/20
  - Variant 1: 1/20,  1/20,  1/20,  1/20,  1/20
  - Variant 2: 1/20, -1/20,  1/20,  1/20,  1/20
  - Variant 3: 1/20,  1/20,  1/20, -1/20,  1/20
- **Technique:** none
- **Behaviour:** pitches are fixed; rhythm variant is randomly selected
  on each visit (uniform distribution over 4 variants)

### State 5 — stochastic
- **Pitches (MIDI cents):** 5900, 5900, 5900, 5900
- **Rhythms (Bach):** 1/16, 1/16, 1/16, 1/16
- **Technique:** none
- **Behaviour:** 4 repeated notes

### State 6 — stochastic
- **Pitches (MIDI cents):** 5900, 5900, 5900, 6400
- **Rhythms (Bach):** 1/16, 1/16, 1/16, 1/16
- **Technique:** x head nota 4
- **Behaviour:** 4 notes, last one displaced upward

### State 7 — stochastic
- **Pitches (MIDI cents):** 6200
- **Rhythms (Bach):** 1/4
- **Technique:** none
- **Behaviour:** single note

### State 8 — stochastic
- **Pitches (MIDI cents):** 6400, 6050
- **Rhythms (Bach):** 1/8, 1/8, 1 (whole note)
- **Technique:** x head nota 1
- **Behaviour:** 2 short notes + one long note

### State 9 — DETERMINISTIC COUNTER
- **Behaviour:** a counter cycles through 5 sub-states in fixed order.
  Each visit to state 9 advances the counter by 1.
  After sub-state 5, counter resets to sub-state 1.
- **Sub-states (execute in order, one per visit):**

  **Sub-state 9.1**
  - Pitches: 5900, 6000, 5900, 5700, 5800, 5900, 5800, 5600, 5650
  - Rhythms: 1/20, 1/20, 1/20, 1/20, 2/20, 1/20, 1/20, 1/20, 1/20

  **Sub-state 9.2**
  - Pitches: 5900, 6100, 6000, 5800, 5900, 6000, 5900, 5700, 5750
  - Rhythms: 2/20, 1/20, 1/20, 1/20, 1/20, 1/20, 1/20, 1/20, 1/20

  **Sub-state 9.3**
  - Pitches: 5800, 5900, 5800, 5600, 5700, 5800, 5700, 5500, 5550
  - Rhythms: 1/20, 2/20, 1/20, 1/20, 1/20, 1/20, 1/20, 1/20, 1/20

  **Sub-state 9.4**
  - Pitches: 5500, 5600, 5500, 5300, 5400, 5500, 5400, 5200, 5250
  - Rhythms: 1/20, 1/20, 2/20, 1/20, 1/20, 1/20, 1/20, 1/20, 1/20

  **Sub-state 9.5**
  - Pitches: 6200, 6300, 6200, 6000, 6100, 6200, 6100, 5900, 5950
  - Rhythms: 1/20, 1/20, 1/20, 1/20, 1/20, 1/20, 1/20, 1/20, 2/20

---

## Existing Community Reference

A relevant example of Markov chains in Csound using Python (ctcsound):
- **Repository:** https://github.com/CarsonHerness/ctcsound-Example
- **File:** `music_markov.py`
- Uses Python to run the Markov navigation and generate a Csound score string
  passed to ctcsound. Separate probability matrices for pitch and duration.
- **Approach:** Python generates events → passes `.sco` string to Csound

This is the closest community precedent but uses ctcsound (Python+Csound).
The current task requires **pure Csound** — no Python wrapper.

---

## Implementation Requirements (Pure Csound)

### Approach
Generate a Csound score (`.sco`) using Csound's built-in score language
or lua/python score preprocessing. Two options:

**Option A — Score preprocessing (recommended):**
Use Python to run the Markov algorithm and write a `.sco` file, then
call Csound with that score. This is the simplest approach.

**Option B — Pure Csound orchestra:**
Implement Markov navigation inside the Csound orchestra using:
- `ftgen` — store transition matrix in f-tables
- `random` / `birnd` — random draws
- `table` / `tablei` — look up probabilities
- `scoreline` / `event` — trigger note events dynamically
- `global` variables — persistent counter for state 9

### Suggested p-fields for note events
```
i1  [start_time]  [duration_s]  [pitch_hz]  [technique_code]  [amplitude]
```
Technique codes: 0=normal, 1=pizz, 2=x_head, 3=x_head_nota_1,
4=x_head_nota_3, 5=x_head_nota_4

### Pitch conversion
```
Hz = 440 * 2^((midicents/100 - 69) / 12)
```
Example: 5950 MIDI cents = 59.5 MIDI = ~246.9 Hz (B quarter-flat 4)

### Rhythm conversion (at 60 BPM, whole note = 4 seconds)
```
duration_s = (numerator / denominator) * 4.0
```
Rests: negative Bach values → Csound rest (no `i` event for that duration)

### Number of steps
Suggested: 64–128 Markov steps for a complete section performance.
