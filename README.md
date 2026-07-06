# MarkovComposition

Generative musical composition in Csound, based on Markov chains and
transition matrix manipulation.

## Structure

```
experimentos/       Csound studies, from basics to a Markov-driven engine
  experimento1.csd     basic .csd syntax (CsOptions/CsInstruments/CsScore)
  experimento2.csd     MIDI and microtonality (cpsmidinn)
  experimento3.csd     soundfont piano + random engine (sfplay)
  experimento4.csd     "State 4": fixed material + 4 shuffled rhythmic variants
  experimento5.csd     a real Markov chain between "lines" of material
  teste.csd            simple test tone

matrizGenerativa/    transition matrix module + composition engine
  matrix_udos.orc         UDOs: MatInterp, MatEntropy, MatRotate
  composition_udos.orc    UDOs: NextMarkovState, PlayChain, PlayMetaChain
  MANUAL.md               how to use the UDOs (signatures, examples, usage rules)
  peca_exemplo.csd        validated reference example (don't edit to experiment)
  experimentoComposicao.csd  playground for composing/experimenting
  test_matrix_udos.csd    numeric tests for the matrix module
  testeManualMatrizes.csd manual tests for MatInterp/MatEntropy/MatRotate

markov-csound-spec.md   original "State 4" specification
referenciasDiversas.md  assorted references
```

## Running

Requires [Csound](https://csound.com/) installed (`csound --version` to
check) and a General MIDI soundfont — files in `matrizGenerativa/` expect
`FluidR3_GM.sf2` at the repo root (not versioned here, download it
separately and place it at `./FluidR3_GM.sf2`).

```
csound experimentos/experimento5.csd
csound matrizGenerativa/experimentoComposicao.csd
```

The `.csd` files in `experimentos/` and `matrizGenerativa/peca_exemplo.csd`
render to a file (`-o something.wav`); `experimentoComposicao.csd` plays in
real time (`-odac`).

## Matrix module (`matrizGenerativa/matrix_udos.orc`)

N×N transition matrices are linear f-tables (row-major), with N set via a
global variable (`giN`). Three operations, all generalized for any N:

- **`MatInterp`** — interpolates between two matrices (linear or exponential).
- **`MatEntropy`** — pushes a matrix toward the uniform distribution (by degree).
- **`MatRotate`** — cyclically permutes states (two modes: full relabeling,
  or column-only/privilege shift).

See `matrizGenerativa/MANUAL.md` for full signatures and examples.

## Composition engine (`matrizGenerativa/composition_udos.orc`)

Plays Markov chains over musical material (rhythm + pitch per state), with
two modes: **procedural** (you write the calls) and **meta-chain** (a
higher-level matrix decides on its own between different configurations).
See `MANUAL.md` for details and `experimentoComposicao.csd` for an editable
starting point.
