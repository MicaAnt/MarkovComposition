<CsoundSynthesizer>
<CsOptions>
-odac
</CsOptions>
<CsInstruments>
sr      = 48000
ksmps   = 32
nchnls  = 2
0dbfs   = 1

seed 12345   ; fixa a semente pra sempre gerar a mesma sequencia (facilita comparar/inspecionar); troque o numero pra ter outra sequencia fixa diferente

giSf  sfload "FluidR3_GM.sf2"
giPre sfpreset 0, 0, giSf, 1

; pitches fixos, compartilhados por todas as linhas (nao mudam entre linhas)
giS4Pitch ftgen 0, 0, -5, -2, 60, 59.5, 59, 58.5, 61

; ---- as 4 LINHAS de ritmo (antes eram 1 ativa + 3 comentadas no experimento4;
; agora sao os 4 ESTADOS que a cadeia de Markov navega). Cada linha tem 4
; variantes de 5 slots, igual sempre foi.
giLine0Rhy ftgen 0, 0, -20, -2, 0.2,0.2,0.2,0.2,-0.2,  0.2,0.2,0.2,0.2,0.2,  0.2,-0.2,0.2,0.3,0.2,  0.2,0.2,0.2,-0.2,0.2
giLine1Rhy ftgen 0, 0, -20, -2, 0.3,0.1,0.2,0.2,-0.2,  0.3,0.2,0.1,0.2,0.2,  0.2,-0.3,0.1,0.3,0.2,  0.2,0.2,0.3,-0.2,0.1
giLine2Rhy ftgen 0, 0, -20, -2, 0.3,0.1,0.3,0.1,-0.2,  0.3,0.2,0.1,0.2,0.2,  0.2,-0.3,0.1,0.3,0.2,  0.3,0.2,0.3,-0.1,0.1
giLine3Rhy ftgen 0, 0, -20, -2, 0.3,0.1,0.3,0.1,-0.2,  0.3,0.2,0.1,0.3,0.1,  0.2,-0.3,0.1,0.3,0.1,  0.3,0.2,0.3,-0.1,0.1

; ---- matriz de transicao ENTRE LINHAS (estado = qual linha estou tocando) ----
; achatada em ordem de linha: indice = linhaAtual*4 + proximaLinha
;
; 4 BLOCOS CANDIDATOS (matriz + linha inicial) -- so UM bloco fica descomentado
; (ativo) por vez, os outros 3 ficam comentados pra comparar, igual voce ja
; faz com os bancos de ritmo (giLine0Rhy..giLine3Rhy). Cada bloco privilegia
; uma linha DIFERENTE como protagonista: giStartLine faz a cadeia COMECAR
; nela (nao faz sentido privilegiar uma linha e comecar em outra); essa linha
; tambem fica com self-loop mais alto (0.70, moderado -- ainda solta bastante,
; diferente do 0.90 extremo de antes). As outras 3 linhas tem 0.50 nelas
; mesmas, 0.35 de puxao forte pra linha protagonista, e o resto (0.15)
; espalhado igual entre as duas restantes.

; ---- protagonista = LINHA 0 (ATIVO) ----
giStartLine = 0
giLineTrans ftgen 0, 0, -16, -2,  0.50,   0.20,   0.15,  0.15,  \
                                  0.50,   0.15,   0.15,   0.10,  \
                                  0.50,  0.35,   0.075,   0.075,  \
                                  0.50,  0.075,  0.075,   0.35 

; ---- protagonista = LINHA 1 ----
;giStartLine = 1
;giLineTrans ftgen 0, 0, -16, -2,  0.50,   0.20,   0.15,  0.15,  \
;                                  0.50,   0.15,   0.15,   0.10,  \
;                                  0.50,  0.35,   0.075,   0.075,  \
;                                  0.50,  0.075,  0.075,   0.35  

; ---- protagonista = LINHA 2 ----
;giStartLine = 2
;giLineTrans ftgen 0, 0, -16, -2,  0.50,   0.075,  0.35,   0.075,  \
;                                  0.075,  0.50,   0.35,   0.075,  \
;                                  0.10,   0.10,   0.70,   0.10,  \
;                                  0.075,  0.075,  0.35,   0.50

; ---- protagonista = LINHA 3 ----
;giStartLine = 3
;giLineTrans ftgen 0, 0, -16, -2,  0.50,   0.075,  0.075,  0.35,   \
;                                  0.075,  0.50,   0.075,  0.35,   \
;                                  0.075,  0.075,  0.50,   0.35,   \
;                                  0.10,   0.10,   0.10,   0.70

; pesos iguais (random puro, sem privilegio nenhum) -- descomentar pra comparar:
;giStartLine = 0
;giLineTrans ftgen 0, 0, -16, -2,  0.25,0.25,0.25,0.25,   0.25,0.25,0.25,0.25,   0.25,0.25,0.25,0.25,   0.25,0.25,0.25,0.25

; opcode generico: dado o estado atual, uma matriz de transicao achatada e o
; numero de estados, sorteia e devolve o proximo estado. Nao sabe nada sobre
; ritmo ou linha -- so navega a matriz. Serve pra qualquer eixo (linha, altura,
; dinamica...) desde que se passe uma matriz e um N compativeis.
opcode NextMarkovState, i, iii
  istate, itransTab, inStates xin
  irand    random 0, 1        ; sorteio uniforme 0-1 pra comparar com a distribuicao acumulada
  icum     = 0
  inext    = inStates - 1     ; fallback (cobre erro de arredondamento no ultimo passo)
  indx     = 0
  buscando:
    iprob  table istate*inStates + indx, itransTab   ; prob. de istate ir pra indx
    icum   = icum + iprob
    if (irand < icum) igoto achou
    indx   = indx + 1
  if (indx < inStates) igoto buscando
  achou:
  inext    = indx
  xout inext
endop

; instr 1: toca UMA nota de piano (identico aos experimentos anteriores)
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

; instr 200: motor do State 4 reestruturado em dois niveis.
; Nivel de cima (Markov): escolhe qual LINHA tocar a seguir. A linha atual
; persiste (icurLine) e determina a proxima via giLineTrans -- isso e a
; cadeia de verdade (memoria entre visitas).
; Nivel de baixo (shuffle sem reposicao): ao ENTRAR numa linha, toca as 4
; variantes dela inteiras, em ordem embaralhada, sem repetir nenhuma ate
; esgotar as 4 (Fisher-Yates). So depois de tocar a linha inteira e que a
; cadeia decide a proxima linha.
instr 200
  inreps    = p4              ; quantas LINHAS visitar (cada visita = linha inteira = 4 variantes)
  ipan      = p5
  xtratim inreps * 4 * 1.3    ; cada linha ~4 variantes * ~1s cada, + margem
  itime     = 0
  icount    = 0
  icurLine  = giStartLine       ; comeca sempre na linha protagonista da matriz ativa
  iLineTabs[] fillarray giLine0Rhy, giLine1Rhy, giLine2Rhy, giLine3Rhy
  loop:
    if (icount > 0) then
      icurLine = NextMarkovState(icurLine, giLineTrans, 4)
    endif
    prints "==> entrando na LINHA %d (giLine%dRhy)\n", icurLine, icurLine
    irhyTab  = iLineTabs[icurLine]        ; tabela de ritmo desta linha especificamente

    ; shuffle Fisher-Yates das 4 variantes (0,1,2,3) -- sem reposicao dentro da visita
    iOrder[] fillarray 0, 1, 2, 3
    ii = 0
    embaralha:
      irestantes = 4 - ii
      ioffset    = int(random:i(0, irestantes - 0.001))
      ij         = ii + ioffset
      itmp       = iOrder[ii]
      iOrder[ii] = iOrder[ij]
      iOrder[ij] = itmp
    loop_lt ii, 1, 3, embaralha

    ividx = 0
    variantloop:
      ivariant = iOrder[ividx]            ; variante desta posicao no shuffle
      prints "    variante %d\n", ivariant  ; log: qual variante ritmica esta tocando agora
      islot    = 0
      slotloop:
        ipitch  table islot, giS4Pitch
        irhyidx = ivariant*5 + islot
        idur    table irhyidx, irhyTab
        iabsdur = abs(idur)
        if (idur > 0) then
          event_i "i", 1, itime, iabsdur, ipitch, ipan
        endif
        itime = itime + iabsdur
      loop_lt islot, 1, 5, slotloop
    loop_lt ividx, 1, 4, variantloop
  loop_lt icount, 1, inreps, loop
endin
</CsInstruments>
<CsScore>
i 200 0 1 8  0.5    ; dispara o motor: 8 = quantas LINHAS visitar (cada uma toca as 4 variantes inteiras)
</CsScore>
</CsoundSynthesizer>
