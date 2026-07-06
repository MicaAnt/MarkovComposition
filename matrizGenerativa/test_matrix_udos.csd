<CsoundSynthesizer>
<CsOptions>
-nm0
</CsOptions>
<CsInstruments>

sr     = 44100
ksmps  = 32
nchnls = 2
0dbfs  = 1

giN init 4   ; <-- único lugar que você muda o número de materiais

; matriz A: forte preferência por ficar no mesmo estado
giMatA ftgen 0, 0, giN*giN, -2, \
  0.7, 0.2, 0.1, 0.0, \
  0.1, 0.6, 0.2, 0.1, \
  0.0, 0.2, 0.6, 0.2, \
  0.1, 0.0, 0.2, 0.7

; matriz B: mais uniforme / caótica
giMatB ftgen 0, 0, giN*giN, -2, \
  0.4, 0.3, 0.2, 0.1, \
  0.2, 0.4, 0.3, 0.1, \
  0.1, 0.2, 0.4, 0.3, \
  0.3, 0.1, 0.2, 0.4

#include "matrix_udos.orc"

; ---- utilitário só pra este teste: imprime uma matriz NxN e a soma de cada linha ----
opcode PrintMat, 0, iS
  iTab, Slabel xin
  prints "%s\n", Slabel
  irow = 0
  until irow == giN do
    icol = 0
    Sline = ""
    isum = 0
    until icol == giN do
      indx = irow * giN + icol
      ival table indx, iTab
      Sline strcat Sline, sprintf("%.3f ", ival)
      isum = isum + ival
      icol += 1
    od
    Sline strcat Sline, sprintf("  (soma: %.3f)", isum)
    prints "%s\n", Sline
    irow += 1
  od
  prints "\n"
endop

instr 1
  prints "=== MatInterp linear, pos=0 (deve ser igual a A) ===\n"
  iOut0 MatInterp giMatA, giMatB, 0, 0
  PrintMat iOut0, "Resultado:"

  prints "=== MatInterp linear, pos=0.25 ===\n"
  iOut25 MatInterp giMatA, giMatB, 0.25, 0
  PrintMat iOut25, "Resultado:"

  prints "=== MatInterp linear, pos=0.5 ===\n"
  iOut50 MatInterp giMatA, giMatB, 0.5, 0
  PrintMat iOut50, "Resultado:"

  prints "=== MatInterp linear, pos=0.75 ===\n"
  iOut75 MatInterp giMatA, giMatB, 0.75, 0
  PrintMat iOut75, "Resultado:"

  prints "=== MatInterp linear, pos=1 (deve ser igual a B) ===\n"
  iOut1 MatInterp giMatA, giMatB, 1, 0
  PrintMat iOut1, "Resultado:"

  prints "=== MatInterp exponencial, pos=0.5 ===\n"
  iOutExp MatInterp giMatA, giMatB, 0.5, 1
  PrintMat iOutExp, "Resultado:"

  prints "=== MatEntropy amount=0 (deve ser igual a A) ===\n"
  iEntropy0 MatEntropy giMatA, 0
  PrintMat iEntropy0, "Resultado:"

  prints "=== MatEntropy amount=0.25 ===\n"
  iEntropy25 MatEntropy giMatA, 0.25
  PrintMat iEntropy25, "Resultado:"

  prints "=== MatEntropy amount=0.5 ===\n"
  iEntropy50 MatEntropy giMatA, 0.5
  PrintMat iEntropy50, "Resultado:"

  prints "=== MatEntropy amount=1 (deve ser uniforme, 0.25 em toda celula) ===\n"
  iEntropy1 MatEntropy giMatA, 1
  PrintMat iEntropy1, "Resultado:"

  prints "=== MatRotate shift=0, mode=0 (deve ser igual a A) ===\n"
  iRot0 MatRotate giMatA, 0, 0
  PrintMat iRot0, "Resultado:"

  prints "=== MatRotate shift=1, mode=0 (linha+coluna: atrator desloca do estado 0 pro 1) ===\n"
  iRot1 MatRotate giMatA, 1, 0
  PrintMat iRot1, "Resultado:"

  prints "=== MatRotate shift=-1, mode=0 (sentido inverso) ===\n"
  iRotNeg1 MatRotate giMatA, -1, 0
  PrintMat iRotNeg1, "Resultado:"

  prints "=== MatRotate shift=4, mode=0 (volta completa, deve ser igual a A) ===\n"
  iRot4 MatRotate giMatA, 4, 0
  PrintMat iRot4, "Resultado:"

  prints "=== MatRotate shift=1, mode=1 (so coluna: linhas ficam paradas) ===\n"
  iRotCol1 MatRotate giMatA, 1, 1
  PrintMat iRotCol1, "Resultado:"

  prints "=== MatRotate privilegio A->B (matriz coluna-dominante, shift=1, mode=1) ===\n"
  giN = 3
  giMatPriv ftgen 0, 0, -(giN*giN), -2, \
    0.8, 0.1, 0.1, \
    0.8, 0.2, 0.0, \
    0.8, 0.0, 0.2
  iPrivB MatRotate giMatPriv, 1, 1
  PrintMat iPrivB, "Resultado (coluna dominante deve migrar de A(col0) pra B(col1)):"
  giN = 4

  turnoff
endin

</CsInstruments>
<CsScore>
i 1 0 0.1
e
</CsScore>
</CsoundSynthesizer>
