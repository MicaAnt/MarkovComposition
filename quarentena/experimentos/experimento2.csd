<CsoundSynthesizer>
<CsOptions>
-odac                          ; saida de audio: toca direto na placa de som (dac = digital-to-analog converter)
</CsOptions>
<CsInstruments>
sr      = 48000                ; sample rate: 48000 amostras de audio por segundo (qualidade padrao)
ksmps   = 32                   ; a cada 32 amostras de audio, o Csound recalcula os controles "k"
nchnls  = 2                    ; numero de canais de saida: 2 = estereo
0dbfs   = 1                    ; define "volume maximo" = 1.0 (convencao moderna de ponto flutuante)

giSf  sfload "FluidR3_GM.sf2"  ; carrega o soundfont inteiro na memoria, guarda referencia (handle) em giSf
giPre sfpreset 0, 0, giSf, 1   ; seleciona bank=0, program=0 (Acoustic Grand Piano no GM); guarda o indice em giPre

instr 1                        ; comeca a definicao do instrumento numero 1
  ivel     = 80                ; velocity (forca do toque), escala MIDI 0-127, fixo em 80
  inotenum = round(p4)         ; p4 = nota vinda da partitura; arredonda pra inteiro pois escolhe QUAL SAMPLE tocar
  ifreq    cpsmidinn p4        ; converte p4 (pode ser fracionario) em frequencia real em Hz - aqui mora a microtonalidade
  a1, a2   sfplay ivel, inotenum, 0.3, ifreq, giPre, 1, 0, 1
                                ; toca o soundfont, gera dois sinais (a1=esquerdo, a2=direito):
                                ;   ivel      = velocity (80)
                                ;   inotenum  = qual sample usar como base (nota arredondada)
                                ;   0.3       = xamp, multiplicador de amplitude (ganho)
                                ;   ifreq     = frequencia real a tocar (respeitando o iflag abaixo)
                                ;   giPre     = qual preset do soundfont usar (o piano carregado)
                                ;   1         = iflag: diz que "ifreq" e Hz absoluto (nao multiplicador)
                                ;   0         = ioffset: nao pula nada no inicio do sample
                                ;   1         = ienv: liga envelope de amplitude que respeita a duracao da nota (p3)
  a1       = a1 / 32768        ; converte a1 da escala antiga (16-bit, cheio=32768) pra escala do orc (cheio=1.0)
  a2       = a2 / 32768        ; mesma coisa pro canal direito
  outs a1, a2                  ; manda os dois canais pra saida de audio (out stereo)
endin                           ; fim da definicao do instrumento
</CsInstruments>
<CsScore>
i 1 0    0.5  60                ; toca instr 1, comeca em 0s, dura 0.5s, nota MIDI 60 (Do central)
i 1 0.5  0.5  60.5              ; comeca em 0.5s, dura 0.5s, nota 60.5 (quarto de tom acima de Do)
i 1 1    0.5  61                ; comeca em 1s, dura 0.5s, nota 61 (Do#)
i 1 1.5  0.5  61.5              ; comeca em 1.5s, dura 0.5s, nota 61.5 (quarto de tom acima de Do#)
i 1 2    1    62                ; comeca em 2s, dura 1s, nota 62 (Re)
</CsScore>
</CsoundSynthesizer>
