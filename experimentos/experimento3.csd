<CsoundSynthesizer>
<CsOptions>
-odac                            ; saida de audio direto pra placa de som
</CsOptions>
<CsInstruments>
sr      = 48000                  ; sample rate: 48000 amostras por segundo
ksmps   = 32                     ; tamanho do bloco de controle (k-rate)
nchnls  = 2                      ; 2 canais de saida = estereo
0dbfs   = 1                      ; volume maximo = 1.0 (convencao moderna)

seed 0                            ; semente aleatoria pelo relogio do sistema, senao repete sempre a mesma sequencia

giSf  sfload "FluidR3_GM.sf2"     ; carrega o soundfont, guarda referencia em giSf
giPre sfpreset 0, 0, giSf, 1      ; seleciona bank=0, program=0 (piano), guarda indice em giPre

; 6 pares (pitch, duracao). pitch = 0 quer dizer silencio.
; ftgen cria uma tabela: ifn, itime, isize, igen, ...dados...
;   ifn=0    -> deixa o Csound escolher o numero da tabela automaticamente
;   itime=0  -> cria a tabela em t=0, antes de tocar qualquer nota
;   isize=6  -> a tabela tem 6 celulas (indices 0 a 5), uma pra cada par
;   igen=-2  -> GEN02 com sinal NEGATIVO: copia os valores literais sem normalizar/reescalar
;              (sem o sinal de menos, o Csound reescala os dados pra caber entre -1 e 1, estragando os valores)
;   depois disso vem os DADOS de verdade: as notas MIDI (podem ser fracionarias = microtonalidade)
giPitch ftgen 0, 0, 6, -2, 60, 60.5, 64, 0, 67.5, 0
giDur   ftgen 0, 0, 6, -2, 0.5,  0.5,  0.75, 0.5, 0.5,  1
; indice:                0    1     2    3    4    5
; pitch:                60  60.5   64    0  67.5    0     <- 0 = silencio
; dur:                 0.5   0.5  0.75  0.5  0.5    1

; instr 1: toca UMA nota de piano (o "tocador")
instr 1
  ivel     = 80                  ; velocity (forca do toque), escala MIDI 0-127
  inotenum = round(p4)           ; p4 = nota vinda de quem chamou este instrumento; arredonda pois escolhe QUAL SAMPLE tocar
  ifreq    cpsmidinn p4          ; converte p4 (pode ser fracionario) em frequencia real em Hz - aqui mora a microtonalidade
  a1, a2   sfplay ivel, inotenum, 0.3, ifreq, giPre, 1, 0, 1
                                  ; toca o soundfont: ivel, inotenum, xamp=0.3, xfreq=ifreq (Hz absoluto por causa do iflag=1),
                                  ; giPre=preset, iflag=1, ioffset=0, ienv=1 (envelope que respeita p3)
  a1       = a1 / 32768          ; converte da escala antiga (16-bit, cheio=32768) pra escala do orc (cheio=1.0)
  a2       = a2 / 32768          ; mesma coisa pro canal direito
  outs a1, a2                    ; manda os dois canais pra saida de audio
endin

; instr 100: o motor aleatorio - sorteia pares da tabela e agenda as notas
instr 100
  inreps  = p4                   ; quantas vezes tocar, vem da partitura (o "argumento" que voce escolhe)
  xtratim inreps * 1.1           ; estica a vida desta instancia, senao o Csound corta o som antes do fim
  itime   = 0                    ; relogio interno: onde a proxima nota/silencio vai comecar
  icount  = 0                    ; contador de quantas vezes ja rodamos o loop
  loop:                          ; rotulo (label) que marca o inicio do loop
    iidx   random 0, 5.9999      ; sorteia um numero float entre 0 e 5 (6 pares: indices validos 0-5)
    iidx   = int(iidx)           ; trunca a parte decimal, vira indice inteiro (0,1,2,3,4 ou 5)
    ipitch table iidx, giPitch   ; busca o pitch guardado nessa posicao da tabela giPitch
    idur   table iidx, giDur     ; busca a duracao guardada na mesma posicao da tabela giDur
    if (ipitch > 0) then         ; pitch=0 e o marcador de silencio: so agenda nota se NAO for silencio
      event_i "i", 1, itime, idur, ipitch
                                  ; agenda uma nota do instr 1: comeca em itime, dura idur, toca a nota ipitch
    endif
    itime  = itime + idur        ; o relogio anda de qualquer jeito - silencio tambem ocupa tempo
  loop_lt icount, 1, inreps, loop  ; soma 1 em icount; enquanto icount < inreps, volta pro rotulo "loop"
endin
</CsInstruments>
<CsScore>
i 100 0 1 10      ; dispara o motor: comeca em 0s, dura 1s (sera esticado por xtratim), 8 = quantas vezes sortear e tocar
</CsScore>
</CsoundSynthesizer>
