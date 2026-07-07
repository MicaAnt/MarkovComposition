<CsoundSynthesizer>
<CsOptions>
-odac
</CsOptions>
<CsInstruments>
sr      = 48000
ksmps   = 32
nchnls  = 2
0dbfs   = 1

seed 0                            ; semente aleatoria pelo relogio, senao repete sempre a mesma sequencia

giSf  sfload "FluidR3_GM.sf2"     ; carrega o soundfont
giPre sfpreset 0, 0, giSf, 1      ; seleciona bank=0, program=0 (piano)

; State 4 do markov-csound-spec.md: 5 pitches fixos (MIDI cents / 100 = nota MIDI),
; o "0" (rest) do spec original foi trocado por 6100 -> 61, a seu pedido.
; ATENCAO: o tamanho da tabela tem que ser NEGATIVO (-5), senao o Csound
; arredonda o tamanho e descarta o ultimo valor (foi um bug real que apareceu
; testando isso agora - com "5" positivo, o 61 sumia e o indice 4 repetia 58.5).
giS4Pitch ftgen 0, 0, -5, -2, 60, 59.5, 59, 58.5, 61
; indice:              0    1    2    3    4
; pitch:              60  59.5   59  58.5   61

; as 4 variantes ritmicas originais do spec (Bach 1/20 * 4s = 0.2s cada),
; sinal negativo = rest NAQUELA posicao. Tabela achatada: variante*5 + slot.

giS4Rhy   ftgen 0, 0, -20, -2, 0.2,0.2,0.2,0.2,-0.2,  0.2,0.2,0.2,0.2,0.2,  0.2,-0.2,0.2,0.3,0.2,  0.2,0.2,0.2,-0.2,0.2
; variante 0:  0.2   0.2   0.2   0.2  -0.2   <- rest na posicao 4
; variante 1:  0.2   0.2   0.2   0.2   0.2   <- sem rest
; variante 2:  0.2  -0.2   0.2   0.2   0.2   <- rest na posicao 1
; variante 3:  0.2   0.2   0.2  -0.2   0.2   <- rest na posicao 3

;giS4Rhy   ftgen 0, 0, -20, -2, 0.3,0.1,0.2,0.2,-0.2,  0.3,0.2,0.1,0.2,0.2,  0.2,-0.3,0.1,0.3,0.2,  0.2,0.2,0.3,-0.2,0.1
;giS4Rhy   ftgen 0, 0, -20, -2, 0.3,0.1,0.3,0.1,-0.2,  0.3,0.2,0.1,0.2,0.2,  0.2,-0.3,0.1,0.3,0.2,  0.3,0.2,0.3,-0.1,0.1

;giS4Rhy   ftgen 0, 0, -20, -2, 0.3,0.1,0.3,0.1,-0.2,  0.3,0.2,0.1,0.3,0.1,  0.2,-0.3,0.1,0.3,0.1,  0.3,0.2,0.3,-0.1,0.1

; instr 1: toca UMA nota de piano (identico aos experimentos anteriores)
instr 1
  ivel  random 80, 127
  ixamp    = (ivel / 127) * 0.9     ; converte velocity em ganho real, na mao
  inotenum = round(p4)
  ifreq    cpsmidinn p4
  ipan    = p5 ; recebe o pan que o instr 200 repassou
  a1, a2   sfplay ivel, inotenum, ixamp, ifreq, giPre, 1, 0, 1
  amono    = (a1 + a2) * 0.5 / 32768
  aL, aR   pan2 amono, ipan
  outs aL, aR
endin

; instr 200: motor do State 4 - visita o estado p4 vezes, sorteando uma
; variante ritmica nova a cada visita, tocando os 5 pitches fixos (pulando
; a posicao onde a variante sorteada tem duracao negativa)
instr 200
  inreps  = p4                   ; quantas vezes visita o State 4
  ipan    = p5                    
  xtratim inreps * 1.2            ; cada visita soma ~1.0s (5 * 0.2s), + margem de seguranca
  itime   = 0                     ; relogio interno (tempo absoluto acumulado)
  icount  = 0                     ; contador de visitas
  loop:                            ; rotulo do loop externo (uma volta = uma visita ao estado)
    ivariant random 0, 3.9999     ; sorteia float 0-3 (4 variantes)
    ivariant = int(ivariant)      ; trunca pra indice inteiro 0,1,2 ou 3
    islot     = 0                 ; posicao dentro da visita atual (0 a 4)
    slotloop:                     ; rotulo do loop interno (uma volta = um dos 5 slots)
      ipitch  table islot, giS4Pitch        ; pitch fixo da posicao (igual em qualquer variante)
      irhyidx = ivariant*5 + islot          ; indice achatado na tabela de ritmos
      idur    table irhyidx, giS4Rhy        ; duracao da posicao NESSA variante (sinal = rest)
      iabsdur = abs(idur)                   ; duracao sempre positiva pra tocar/esperar
      if (idur > 0) then                    ; so agenda nota se NAO for rest
        event_i "i", 1, itime, iabsdur, ipitch, ipan
      endif
      itime = itime + iabsdur               ; relogio anda de qualquer jeito, com ou sem som
    loop_lt islot, 1, 5, slotloop           ; repete pros 5 slots (0..4) desta visita
  loop_lt icount, 1, inreps, loop           ; repete pra proxima visita, ate inreps
endin
</CsInstruments>
<CsScore>
i 200 0 1 30  0.5    ; dispara o motor: 6 = quantas vezes visita o State 4 (ajustavel)
;i 200 0.5 1 30  0.66    ; dispara o motor: 6 = quantas vezes visita o State 4 (ajustavel)
</CsScore>
</CsoundSynthesizer>
