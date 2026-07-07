<CsoundSynthesizer>
<CsOptions>
-nm0
</CsOptions>
<CsInstruments>

; ============================================================
; brincarComMatrizes.csd -- playground pra testar combinacoes de
; target_boost / self_boost / temperatura no BuildBiasedMatrix
; (ver matrix_udos.orc e MANUAL.md) sem precisar rodar uma peca
; inteira. So mexe nos numeros da secao "EDITE AQUI" e roda de
; novo -- nao precisa entender o resto do arquivo.
; ============================================================

sr     = 44100
ksmps  = 32
nchnls = 2
0dbfs  = 1

; ---- EDITE AQUI ----------------------------------------------
giN init 9   ; quantos estados

; target_boost[j] = o quanto TODA linha eh empurrada pra coluna j
; (de qualquer origem). 0 = sem empurrao. Precisa de giN numeros.
giTargetBoost ftgen 0, 0, -9, -2, 1,1,2,6,2,1,2,5,2

; self_boost[i] = empurrao EXTRA so quando origem==destino==i
; (tendencia do estado i "ficar nele mesmo"). 0 = sem empurrao.
giSelfBoost   ftgen 0, 0, -9, -2, 0,0,0,-2,0,0,0,-4,0

; temperaturas pra comparar lado a lado (baixa = mais extremo,
; alta = mais uniforme) -- pode deixar so uma, ou varias
giTemps ftgen 0, 0, -3, -2, 1.0, 2.0, 3.0
; ---- FIM DA EDICAO ---------------------------------------------

#include "../orc/matrix_udos.orc"
#include "../orc/utilFunctions.orc"

instr 1
  itnum = 0
  until itnum == 3 do
    iT table itnum, giTemps
    iMat BuildBiasedMatrix giTargetBoost, giSelfBoost, iT
    prints "\n========== temperatura = %.2f ==========\n", iT
    PrintMat iMat, "Matriz:"
    PrintMatHeat iMat, "Matriz:"
    itnum += 1
  od
  turnoff
endin

</CsInstruments>
<CsScore>
i 1 0 0.1
e
</CsScore>
</CsoundSynthesizer>
