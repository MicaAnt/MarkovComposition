<CsoundSynthesizer>
<CsOptions>
-nm0
</CsOptions>
<CsInstruments>

sr     = 44100
ksmps  = 32
nchnls = 2
0dbfs  = 1

giN init 9

#include "../orc/matrix_udos.orc"
#include "../orc/export_udos.orc"
#include "../orc/utilFunctions.orc"

instr 1
  ; ---- Exemplo 1: forte tendencia a ficar no estado 2 (0-idx), puxao secundario pro 6 ----
  iTargetBoost1 ftgen 0, 0, -9, -2, 0,0,2,0,0,0,1,0,0   ; estado2:+2, estado6:+1
  iSelfBoost1   ftgen 0, 0, -9, -2, 0,0,3,0,0,0,0,0,0   ; estado2:+3 (so ficar nele mesmo)
  iMat1 BuildBiasedMatrix iTargetBoost1, iSelfBoost1, 1
  PrintMat iMat1, "Exemplo 1 (ficar no estado 2, puxao secundario pro 6):"

  ; ---- Exemplo 2: equilibrado entre estado 2 e 8, menos no 6, bem menos no resto ----
  iTargetBoost2 ftgen 0, 0, -9, -2, 0,0,2,0,0,0,1,0,2   ; estado2:+2, estado6:+1, estado8:+2
  iSelfBoost2   ftgen 0, 0, -9, -2, 0,0,0,0,0,0,0,0,0    ; sem bonus de "ficar"
  iMat2 BuildBiasedMatrix iTargetBoost2, iSelfBoost2, 1
  PrintMat iMat2, "Exemplo 2 (equilibrado entre 2 e 8, menos no 6, bem menos no resto):"

  ; ---- exportar os dois pra um arquivo de texto colavel ----
  ExportMatrixCsound iMat1, "giMatExemplo1", "matrizes_geradas.txt"
  ExportMatrixCsound iMat2, "giMatExemplo2", "matrizes_geradas.txt"

  turnoff
endin

</CsInstruments>
<CsScore>
i 1 0 0.1
e
</CsScore>
</CsoundSynthesizer>
