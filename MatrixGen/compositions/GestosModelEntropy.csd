<CsoundSynthesizer>
<CsOptions>
-o audio/GestosModelEntropy.wav
</CsOptions>
<CsInstruments>

; ============================================================
; GestosModelEntropy.csd -- demonstracao de MatEntropy: giMatGestosA
; (privilegia indice 3, ver GestosModelMatrizA.csd) relaxando pra
; uniforme em 4 passos (iamount = 0, 0.33, 0.67, 1).
;
; A cadeia e continua de verdade entre os 4 passos (PlayChain
; devolve iEnd, iEndState; ver composition_udos.orc) -- so a MATRIZ
; muda no meio da peca. ~20 visitas por passo (~15s cada, ~1min
; total).
; ============================================================

sr     = 48000
ksmps  = 32
nchnls = 2
0dbfs  = 1

seed 12345   ; determinismo -- mesma seed, mesma peca sempre

giSf  sfload "../../FluidR3_GM.sf2"
giPre sfpreset 0, 0, giSf, 1

giN init 9   ; 9 estados, igual ao spec

; ---- material por estado (identico ao GestosModelMatrizA.csd) ----

; estado 0 (spec State1): 3 notas fixas
giS0Pitch ftgen 0, 0, -3, -2, 59.0, 59.5, 60.0
giS0Rhy   ftgen 0, 0, -3, -2, 0.3333, 0.3333, 0.3333

; estado 1 (spec State2): 1 nota
giS1Pitch ftgen 0, 0, -1, -2, 84.0
giS1Rhy   ftgen 0, 0, -1, -2, 1.0

; estado 2 (spec State3): 3 notas fixas
giS2Pitch ftgen 0, 0, -3, -2, 60.0, 60.0, 64.0
giS2Rhy   ftgen 0, 0, -3, -2, 0.3333, 0.3333, 0.3333

; estado 3 (spec State4 -- INTERNAL RANDOM): pitch fixo, 4 variantes de ritmo,
; sorteio uniforme COM repeticao (modo 1) -- ver cabecalho do composition_udos.orc
giS3Pitch ftgen 0, 0, -5, -2, 60.0, 59.5, 59.0, 58.5, 0.0
giS3Rhy   ftgen 0, 0, -20, -2, \
   0.2,  0.2,  0.2,  0.2, -0.2, \
   0.2,  0.2,  0.2,  0.2,  0.2, \
   0.2, -0.2,  0.2,  0.2,  0.2, \
   0.2,  0.2,  0.2, -0.2,  0.2

; estado 4 (spec State5): 4 notas fixas
giS4Pitch ftgen 0, 0, -4, -2, 59.0, 59.0, 59.0, 59.0
giS4Rhy   ftgen 0, 0, -4, -2, 0.25, 0.25, 0.25, 0.25

; estado 5 (spec State6): 4 notas fixas, ultima deslocada
giS5Pitch ftgen 0, 0, -4, -2, 59.0, 59.0, 59.0, 64.0
giS5Rhy   ftgen 0, 0, -4, -2, 0.25, 0.25, 0.25, 0.25

; estado 6 (spec State7): 1 nota
giS6Pitch ftgen 0, 0, -1, -2, 62.0
giS6Rhy   ftgen 0, 0, -1, -2, 1.0

; estado 7 (spec State8): 2 notas curtas + 1 longa
giS7Pitch ftgen 0, 0, -3, -2, 64.0, 60.5, 60.5
giS7Rhy   ftgen 0, 0, -3, -2, 0.5, 0.5, 4.0

; estado 8 (spec State9 -- CONTADOR DETERMINISTICO): 5 sub-estados, pitch por-variante
giS8Pitch ftgen 0, 0, -45, -2, \
   59.0, 60.0, 59.0, 57.0, 58.0, 59.0, 58.0, 56.0, 56.5, \
   59.0, 61.0, 60.0, 58.0, 59.0, 60.0, 59.0, 57.0, 57.5, \
   58.0, 59.0, 58.0, 56.0, 57.0, 58.0, 57.0, 55.0, 55.5, \
   55.0, 56.0, 55.0, 53.0, 54.0, 55.0, 54.0, 52.0, 52.5, \
   62.0, 63.0, 62.0, 60.0, 61.0, 62.0, 61.0, 59.0, 59.5
giS8Rhy   ftgen 0, 0, -45, -2, \
   0.2, 0.2, 0.2, 0.2, 0.4, 0.2, 0.2, 0.2, 0.2, \
   0.4, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, \
   0.2, 0.4, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, \
   0.2, 0.2, 0.4, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, \
   0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.4

; ---- bancos por estado ----
giMatBankGestos   ftgen 0, 0, -9, -2, 0,0,0,0,0,0,0,0,0   ; preenchido no instr Setup
giPitchBankGestos ftgen 0, 0, -9, -2, 0,0,0,0,0,0,0,0,0
giModeBankGestos  ftgen 0, 0, -9, -2, 0,0,0,0,0,0,0,0,0
giSlotsBankGestos ftgen 0, 0, -9, -2, 0,0,0,0,0,0,0,0,0

giSeqOrderBank ftgen 0, 0, -9, -2, 0,0,0,0,0,0,0,0,0
giSeqPosBank   ftgen 0, 0, -9, -2, 0,0,0,0,0,0,0,0,0

; ---- matriz A: MESMOS parametros de GestosModelMatrizA.csd ----
giTargetBoost ftgen 0, 0, -9, -2, 1,1,2,6,2,1,2,5,2
giSelfBoost   ftgen 0, 0, -9, -2, 0,0,0,-2,0,0,0,-4,0
giTemperature init 2.0

giMatBank   init 0
giPitchBank init 0
giModeBank  init 0
giSlotsBank init 0
giPlayInstr init 1

#include "../orc/matrix_udos.orc"
#include "../orc/composition_udos.orc"
#include "../orc/utilFunctions.orc"

; instr 1: toca UMA nota de piano (identico as outras pecas)
instr 1
  ivel  random 80, 127
  ixamp    = (ivel / 127) * 0.9
  inotenum = round(p4)
  ifreq    cpsmidinn p4
  ipan    = p5
  a1, a2   sfplay ivel, inotenum, ixamp, ifreq, giPre, 1, 0, 1
  amono    = (a1 + a2) * 0.7 / 32768
  aL, aR   pan2 amono, ipan
  outs aL, aR
endin

instr Setup
  giPlayInstr = 1

  tablew giS0Rhy, 0, giMatBankGestos
  tablew giS1Rhy, 1, giMatBankGestos
  tablew giS2Rhy, 2, giMatBankGestos
  tablew giS3Rhy, 3, giMatBankGestos
  tablew giS4Rhy, 4, giMatBankGestos
  tablew giS5Rhy, 5, giMatBankGestos
  tablew giS6Rhy, 6, giMatBankGestos
  tablew giS7Rhy, 7, giMatBankGestos
  tablew giS8Rhy, 8, giMatBankGestos

  tablew giS0Pitch, 0, giPitchBankGestos
  tablew giS1Pitch, 1, giPitchBankGestos
  tablew giS2Pitch, 2, giPitchBankGestos
  tablew giS3Pitch, 3, giPitchBankGestos
  tablew giS4Pitch, 4, giPitchBankGestos
  tablew giS5Pitch, 5, giPitchBankGestos
  tablew giS6Pitch, 6, giPitchBankGestos
  tablew giS7Pitch, 7, giPitchBankGestos
  tablew giS8Pitch, 8, giPitchBankGestos

  tablew 0, 0, giModeBankGestos
  tablew 0, 1, giModeBankGestos
  tablew 0, 2, giModeBankGestos
  tablew 1, 3, giModeBankGestos
  tablew 0, 4, giModeBankGestos
  tablew 0, 5, giModeBankGestos
  tablew 0, 6, giModeBankGestos
  tablew 0, 7, giModeBankGestos
  tablew 2, 8, giModeBankGestos

  tablew 3, 0, giSlotsBankGestos
  tablew 1, 1, giSlotsBankGestos
  tablew 3, 2, giSlotsBankGestos
  tablew 5, 3, giSlotsBankGestos
  tablew 4, 4, giSlotsBankGestos
  tablew 4, 5, giSlotsBankGestos
  tablew 1, 6, giSlotsBankGestos
  tablew 3, 7, giSlotsBankGestos
  tablew 9, 8, giSlotsBankGestos

  iOrd0 InitVariantOrder 1
  tablew iOrd0, 0, giSeqOrderBank
  iOrd1 InitVariantOrder 1
  tablew iOrd1, 1, giSeqOrderBank
  iOrd2 InitVariantOrder 1
  tablew iOrd2, 2, giSeqOrderBank
  iOrd4 InitVariantOrder 1
  tablew iOrd4, 4, giSeqOrderBank
  iOrd5 InitVariantOrder 1
  tablew iOrd5, 5, giSeqOrderBank
  iOrd6 InitVariantOrder 1
  tablew iOrd6, 6, giSeqOrderBank
  iOrd7 InitVariantOrder 1
  tablew iOrd7, 7, giSeqOrderBank
  iOrd8 InitVariantOrder 5
  tablew iOrd8, 8, giSeqOrderBank

  giMatGestosA BuildBiasedMatrix giTargetBoost, giSelfBoost, giTemperature

  turnoff
endin

; instr Peca: 4 passos de MatEntropy sobre giMatGestosA, encadeados
; (a cadeia continua de onde parou, so a matriz muda).
instr Peca
  xtratim 60
  ipan = 0.5
  itime = p2
  giMatBank   = giMatBankGestos
  giPitchBank = giPitchBankGestos
  giModeBank  = giModeBankGestos
  giSlotsBank = giSlotsBankGestos

  iMatStep1 MatEntropy giMatGestosA, 1.00
  iMatStep2 MatEntropy giMatGestosA, 0.75
  iMatStep3 MatEntropy giMatGestosA, 0.50
  iMatStep4 MatEntropy giMatGestosA, 0.25
  iMatStep5 MatEntropy giMatGestosA, 0.00

  prints "\n===== passo 1/5 (amount=1.00, = Matriz A original) =====\n"
  itime, iState PlayChain iMatStep1, 9, 0, 15, itime, ipan
  prints "\n===== passo 2/5 (amount=0.75) =====\n"
  itime, iState PlayChain iMatStep2, 9, iState, 15, itime, ipan
  prints "\n===== passo 3/5 (amount=0.50) =====\n"
  itime, iState PlayChain iMatStep3, 9, iState, 15, itime, ipan
  prints "\n===== passo 4/5 (amount=0.25, = uniforme) =====\n"
  itime, iState PlayChain iMatStep4, 9, iState, 15, itime, ipan
  prints "\n===== passo 5/5 (amount=0.00, = uniforme) =====\n"
  itime, iState PlayChain iMatStep5, 9, iState, 15, itime, ipan
endin

</CsInstruments>
<CsScore>
i "Setup" 0    0.01
i "Peca"  0.02 0.1
e
</CsScore>
</CsoundSynthesizer>
