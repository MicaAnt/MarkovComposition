<CsoundSynthesizer>
<CsOptions>
-odac
</CsOptions>
<CsInstruments>

sr     = 48000
ksmps  = 32
nchnls = 2
0dbfs  = 1

seed 12345   ; determinismo -- mesma seed, mesma peca sempre

giSf  sfload "../../FluidR3_GM.sf2"
giPre sfpreset 0, 0, giSf, 1

; --- material (dados) ---
; dois bancos de pitch DIFERENTES -- estados podem usar qualquer um
giPitchLow  ftgen 0, 0, -5, -2, 60, 59.5, 59, 58.5, 61
giPitchHigh ftgen 0, 0, -5, -2, 72, 72.5, 73, 74, 61.5
giPitchUnique  ftgen 0, 0, -5, -2, 42, 42, 42, 42, 42

giLine0Rhy ftgen 0, 0, -20, -2, 0.2,0.2,0.2,0.2,-0.2,  0.2,0.2,0.2,0.2,0.2,  0.2,-0.2,0.2,0.3,0.2,  0.2,0.2,0.2,-0.2,0.2
giLine1Rhy ftgen 0, 0, -20, -2, 0.3,0.1,0.2,0.2,-0.2,  0.3,0.2,0.1,0.2,0.2,  0.2,-0.3,0.1,0.3,0.2,  0.2,0.2,0.3,-0.2,0.1
giLine2Rhy ftgen 0, 0, -20, -2, 0.3,0.1,0.3,0.1,-0.2,  0.3,0.2,0.1,0.2,0.2,  0.2,-0.3,0.1,0.3,0.2,  0.3,0.2,0.3,-0.1,0.1
giLine3Rhy ftgen 0, 0, -20, -2, 0.3,0.1,0.3,0.1,-0.2,  0.3,0.2,0.1,0.3,0.1,  0.2,-0.3,0.1,0.3,0.1,  0.3,0.2,0.3,-0.1,0.1

giMatBankDefault   ftgen 0, 0, -4, -2, 0, 0, 0, 0   ; preenchido no instr Setup: estado -> tabela de ritmo
giPitchBankDefault ftgen 0, 0, -4, -2, 0, 0, 0, 0   ; preenchido no instr Setup: estado -> tabela de pitch
giPitchBankAlt ftgen 0, 0, -4, -2, 0, 0, 0, 0   ; preenchido no instr Setup: 2a metade da peca
giModeBankDefault  ftgen 0, 0, -4, -2, 0, 0, 0, 0   ; preenchido no instr Setup: estado -> modo de selecao de variante
giSlotsBankDefault ftgen 0, 0, -4, -2, 5, 5, 5, 5   ; estado -> quantos slots tem cada variante (5, igual pros 4 estados)

giSeqOrderBank ftgen 0, 0, -4, -2, 0, 0, 0, 0   ; preenchido no instr Setup: estado -> tabela de ordem atual
giSeqPosBank   ftgen 0, 0, -4, -2, 0, 0, 0, 0   ; posicao atual por estado (comeca em 0)

giN init 4   ; usado pelas UDOs do modulo de matrizes (matrix_udos.orc)
giMatBank   init 0   ; setado por instr Setup / PlayMetaChain antes de cada PlayChain
giPitchBank init 0   ; idem, agora tambem por estado (nao mais uma tabela unica pra peca toda)
giModeBank  init 0   ; idem, modo de selecao de variante por estado
giSlotsBank init 0   ; idem, quantos slots tem cada variante do estado
giPlayInstr init 1   ; setado por instr Setup

; --- matrizes-base (dados) ---
; privilegia LINHA 0 (mesma logica do experimento5.csd)
giMatBase ftgen 0, 0, -16, -2,  0.50, 0.20, 0.15, 0.15, \
                                0.50, 0.15, 0.15, 0.10, \
                                0.50, 0.35, 0.075, 0.075, \
                                0.50, 0.075, 0.075, 0.35

; --- meta (dados): 2 meta-estados, cada um privilegia uma linha diferente ---
giMetaTrans ftgen 0, 0, -4, -2,  0.3, 0.7, \
                                 0.7, 0.3
giPlanTab   ftgen 0, 0, -16, -2, 0,0,0,0,0,0,0,0,  0,0,0,0,0,0,0,0   ; preenchido no instr Setup

#include "../orc/matrix_udos.orc"
#include "../orc/composition_udos.orc"

; instr 1: toca UMA nota de piano (identico ao experimento5.csd)
instr 1
  ivel  random 80, 127
  ixamp    = (ivel / 127) * 0.9
  inotenum = round(p4)
  ifreq    cpsmidinn p4
  ipan    = p5
  a1, a2   sfplay ivel, inotenum, ixamp, ifreq, giPre, 1, 0, 1
  amono    = (a1 + a2) * 0.5 / 32768
  aL, aR   pan2 amono, ipan
  outs aL, aR
endin

instr Setup
  giPlayInstr = 1

  ; banco de ritmo: estado i -> tabela de ritmo giLineIRhy
  tablew giLine0Rhy, 0, giMatBankDefault
  tablew giLine1Rhy, 1, giMatBankDefault
  tablew giLine2Rhy, 2, giMatBankDefault
  tablew giLine3Rhy, 3, giMatBankDefault

  ; banco de pitch: estados 0/1 usam giPitchLow, estados 2/3 usam giPitchHigh
  ; -- ritmo e pitch sao escolhidos de forma INDEPENDENTE por estado
  tablew giPitchLow,  0, giPitchBankDefault
  tablew giPitchLow,  1, giPitchBankDefault
  tablew giPitchHigh, 2, giPitchBankDefault
  tablew giPitchHigh, 3, giPitchBankDefault

  tablew giPitchHigh,   0, giPitchBankAlt
  tablew giPitchHigh,   1, giPitchBankAlt
  tablew giPitchUnique, 2, giPitchBankAlt
  tablew giPitchUnique, 3, giPitchBankAlt


  ; matriz derivada do modulo: giMatBase rotacionada -- privilegia LINHA 1
  giMatShift1 MatRotate giMatBase, 1, 0

  ; banco de sequencia (modo 0/saco-embaralhado): estado i -> tabela de ordem inicial [0,1,2,3]
  iOrd0 InitVariantOrder 4
  tablew iOrd0, 0, giSeqOrderBank
  iOrd1 InitVariantOrder 4
  tablew iOrd1, 1, giSeqOrderBank
  iOrd2 InitVariantOrder 4
  tablew iOrd2, 2, giSeqOrderBank
  iOrd3 InitVariantOrder 4
  tablew iOrd3, 3, giSeqOrderBank

  ; plano da meta-cadeia: [itransTab, iN, iStartState, iMatBank, iPitchBank, iModeBank, iSlotsBank, iVisits] por meta-estado
  ; meta-estado 0: usa giMatBase, comeca na linha 0, 8 visitas (1 variante por visita agora)
  tablew giMatBase,          0, giPlanTab
  tablew 4,                  1, giPlanTab
  tablew 0,                  2, giPlanTab
  tablew giMatBankDefault,   3, giPlanTab
  tablew giPitchBankDefault, 4, giPlanTab
  tablew giModeBankDefault,  5, giPlanTab
  tablew giSlotsBankDefault, 6, giPlanTab
  tablew 8,                  7, giPlanTab
  ; meta-estado 1: usa giMatShift1, comeca na linha 1, 8 visitas
  tablew giMatShift1,        8, giPlanTab
  tablew 4,                  9, giPlanTab
  tablew 1,                  10, giPlanTab
  tablew giMatBankDefault,   11, giPlanTab
  tablew giPitchBankDefault, 12, giPlanTab
  tablew giModeBankDefault,  13, giPlanTab
  tablew giSlotsBankDefault, 14, giPlanTab
  tablew 8,                  15, giPlanTab

  turnoff
endin

; instr PecaProcedural: modo procedural -- chama PlayChain a mao, encadeando
; itime entre as chamadas. Toca giMatBase (privilegia linha 0), depois
; giMatShift1 (privilegia linha 1, derivada por MatRotate).
instr PecaProcedural
  xtratim 40   ; da tempo pro motor terminar de agendar todas as notas (PlayChain nao faz isso sozinho)
  ipan = 0.5
  itime = p2   ; tempo absoluto da partitura -- comeca de quando este instr foi disparado
  giMatBank   = giMatBankDefault    ; modo procedural: quem compoe seta o material a mao
  giPitchBank = giPitchBankDefault  ; 1a metade: giPitchLow / giPitchHigh
  giModeBank  = giModeBankDefault
  giSlotsBank = giSlotsBankDefault
  itime, iLastState PlayChain giMatBase, 4, 0, 8, itime, ipan

  giPitchBank = giPitchBankAlt      ; 2a metade: giPitchHigh / giPitchUnique
  itime, iLastState PlayChain giMatShift1, 4, 1, 8, itime, ipan
  itime, iLastState PlayChain giMatBase, 4, 2, 8, itime, ipan
endin

; instr PecaMeta: modo meta-cadeia -- PlayMetaChain navega giMetaTrans,
; alternando entre os dois planos (linha 0 privilegiada / linha 1 privilegiada)
; definidos em giPlanTab.
instr PecaMeta
  xtratim 40   ; da tempo pro motor terminar de agendar todas as notas
  ipan = 0.5
  itime = p2   ; tempo absoluto da partitura -- comeca de quando este instr foi disparado
  itime = PlayMetaChain(giMetaTrans, giPlanTab, 2, 0, 4, itime, ipan)
endin

</CsInstruments>
<CsScore>
i "Setup"          0     0.01
i "PecaProcedural" 0.02  0.1
;i "PecaMeta"       34    0.1
e
</CsScore>
</CsoundSynthesizer>
