# MarkovComposition

Composição musical generativa em Csound, baseada em cadeias de Markov e
manipulação de matrizes de transição.

## Estrutura

```
experimentos/       estudos de Csound, do básico ao motor de Markov
  experimento1.csd     sintaxe basica de um .csd (CsOptions/CsInstruments/CsScore)
  experimento2.csd     MIDI e microtonalidade (cpsmidinn)
  experimento3.csd     piano via soundfont + motor aleatorio (sfplay)
  experimento4.csd     "State 4": material fixo + 4 variantes ritmicas sorteadas
  experimento5.csd     cadeia de Markov de verdade entre "linhas" de material
  teste.csd            tom de teste simples

matrizGenerativa/    modulo de matrizes de transicao + motor de composicao
  matrix_udos.orc         UDOs: MatInterp, MatEntropy, MatRotate
  composition_udos.orc    UDOs: NextMarkovState, PlayChain, PlayMetaChain
  MANUAL.md               como usar as UDOs (assinaturas, exemplos, regras de uso)
  peca_exemplo.csd        exemplo de referencia validado (nao editar pra experimentar)
  experimentoComposicao.csd  playground para compor/experimentar
  test_matrix_udos.csd    testes numericos do modulo de matrizes
  testeManualMatrizes.csd testes manuais de MatInterp/MatEntropy/MatRotate

markov-csound-spec.md   especificacao original do "State 4"
referenciasDiversas.md  referencias soltas
```

## Rodando

Requer [Csound](https://csound.com/) instalado (`csound --version` pra
conferir) e um soundfont General MIDI — os arquivos em `matrizGenerativa/`
esperam `FluidR3_GM.sf2` na raiz do repositório (não versionado aqui, baixe
separadamente e coloque em `./FluidR3_GM.sf2`).

```
csound experimentos/experimento5.csd
csound matrizGenerativa/experimentoComposicao.csd
```

Os `.csd` em `experimentos/` e `matrizGenerativa/peca_exemplo.csd` renderizam
pra arquivo (`-o algumacoisa.wav`); `experimentoComposicao.csd` toca em tempo
real (`-odac`).

## Módulo de matrizes (`matrizGenerativa/matrix_udos.orc`)

Matrizes de transição N×N são f-tables lineares (row-major), com N definido
por uma variável global (`giN`). Três operações, todas generalizadas para
qualquer N:

- **`MatInterp`** — interpola entre duas matrizes (linear ou exponencial).
- **`MatEntropy`** — empurra uma matriz rumo à distribuição uniforme (por grau).
- **`MatRotate`** — permuta ciclicamente os estados (dois modos: relabeling
  completo, ou só a coluna/privilégio).

Ver `matrizGenerativa/MANUAL.md` para assinaturas e exemplos completos.

## Motor de composição (`matrizGenerativa/composition_udos.orc`)

Toca cadeias de Markov sobre material musical (ritmo + pitch por estado),
com dois modos: **procedural** (você escreve as chamadas) e **meta-cadeia**
(uma matriz de nível mais alto decide sozinha entre configurações
diferentes). Ver `MANUAL.md` para detalhes e `experimentoComposicao.csd`
para um ponto de partida editável.
