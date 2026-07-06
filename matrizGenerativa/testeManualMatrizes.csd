<CsoundSynthesizer>
<CsInstruments>

sr = 44100
ksmps = 32
nchnls = 2
0dbfs = 1

giN init 4   ; <-- único lugar que você muda o número de materiais

giMatA ftgen 0, 0, giN*giN, -2, \
  0.7, 0.2, 0.1, 0.0, \
  0.1, 0.6, 0.2, 0.1, \
  0.0, 0.2, 0.6, 0.2, \
  0.1, 0.0, 0.2, 0.7

giMatB ftgen 0, 0, giN*giN, -2, \
  0.4, 0.3, 0.2, 0.1, \
  0.2, 0.4, 0.3, 0.1, \
  0.1, 0.2, 0.4, 0.3, \
  0.3, 0.1, 0.2, 0.4

  #include "matrix_udos.orc"

  opcode PrintMat, 0, iS
  iTab, Slabel xin
  prints "%s\n", Slabel
  irow = 0
  until irow == giN do
    icol = 0
    Sline = ""
    until icol == giN do
      indx = irow * giN + icol
      ival table indx, iTab
      Sline strcat Sline, sprintf("%.3f ", ival)
      icol += 1
    od
    prints "%s\n", Sline
    irow += 1
  od
  prints "\n"
  endop

  instr 1
    iN = p4 ; qual das 10 interpolacoes voce quer ver (0 a 9)
    iInterps[] init 10
    idx = 0
    until idx == 10 do
        ipos = idx / 9
        iInterps[idx] MatInterp giMatA, giMatB, ipos, 1
        idx += 1
    od

    PrintMat iInterps[iN], sprintf("Resultado da interpolacao %d (pos=%.2f):", iN, iN/9)

    iEntropyA MatEntropy giMatA, 1
    PrintMat iEntropyA, "Matriz ruidosa 1 (A com ruido):"

    iEntropyInterp MatEntropy iInterps[iN], 0.1
    PrintMat iEntropyInterp, "Matriz ruidosa 2 (interpolacao escolhida com ruido):"

    iRot MatRotate giMatA, 1, 0
    PrintMat iRot, "Matriz A rotacionada (shift=N, mode=0 linha+coluna):"

    iPato MatRotate giMatA, 1, 1
    PrintMat iPato, "Matriz A rotacionada (shift=N, mode=0 linha+coluna):"

    turnoff

  endin

</CsInstruments>
<CsScore>
i 1 0 0.1 1
e
</CsScore>
</CsoundSynthesizer>
