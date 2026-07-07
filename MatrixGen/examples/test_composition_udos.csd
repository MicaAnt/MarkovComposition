<CsoundSynthesizer>
<CsOptions>
-nm0
</CsOptions>
<CsInstruments>

sr     = 44100
ksmps  = 32
nchnls = 2
0dbfs  = 1

; ---- material minimo: 1 estado, 4 variantes de 2 slots, todas com duracao > 0 ----
giN init 1
giPitchTest ftgen 0, 0, -2, -2, 60, 62
giRhyTest   ftgen 0, 0, -8, -2, 0.1,0.1,  0.2,0.2,  0.3,0.3,  0.4,0.4   ; 4 variantes

giMatBankTest   ftgen 0, 0, -1, -2, 0
giPitchBankTest ftgen 0, 0, -1, -2, 0
giModeBankTest  ftgen 0, 0, -1, -2, 0
giSlotsBankTest ftgen 0, 0, -1, -2, 2
giSeqOrderBank  ftgen 0, 0, -1, -2, 0
giSeqPosBank    ftgen 0, 0, -1, -2, 0

; matriz 1x1: fica sempre no mesmo estado (self-loop = 1.0)
giMatSelfLoop ftgen 0, 0, -1, -2, 1.0

giMatBank   init 0
giPitchBank init 0
giModeBank  init 0
giSlotsBank init 0
giPlayInstr init 1

#include "../orc/composition_udos.orc"

instr 1
  turnoff
endin

instr Setup
  giPlayInstr = 1
  tablew giRhyTest,   0, giMatBankTest
  tablew giPitchTest, 0, giPitchBankTest
  turnoff
endin

; modo 1: uniforme com repeticao
instr TesteModo1
  giMatBank   = giMatBankTest
  giPitchBank = giPitchBankTest
  giSlotsBank = giSlotsBankTest
  tablew 1, 0, giModeBankTest
  giModeBank = giModeBankTest
  itime = 0
  itime, iLastState PlayChain giMatSelfLoop, 1, 0, 20, itime, 0.5
endin

; modo 2: contador fixo ciclico
instr TesteModo2
  giMatBank   = giMatBankTest
  giPitchBank = giPitchBankTest
  giSlotsBank = giSlotsBankTest
  tablew 2, 0, giModeBankTest
  giModeBank = giModeBankTest
  iOrd InitVariantOrder 4
  tablew iOrd, 0, giSeqOrderBank
  tablew 0, 0, giSeqPosBank
  itime = 0
  itime, iLastState PlayChain giMatSelfLoop, 1, 0, 12, itime, 0.5
endin

; modo 0: saco embaralhado
instr TesteModo0
  giMatBank   = giMatBankTest
  giPitchBank = giPitchBankTest
  giSlotsBank = giSlotsBankTest
  tablew 0, 0, giModeBankTest
  giModeBank = giModeBankTest
  iOrd InitVariantOrder 4
  tablew iOrd, 0, giSeqOrderBank
  tablew 0, 0, giSeqPosBank
  itime = 0
  itime, iLastState PlayChain giMatSelfLoop, 1, 0, 16, itime, 0.5
endin

</CsInstruments>
<CsScore>
i "Setup"       0    0.01
i "TesteModo1"  0.02 0.1
i "TesteModo2"  0.03 0.1
i "TesteModo0"  0.04 0.1
e
</CsScore>
</CsoundSynthesizer>
