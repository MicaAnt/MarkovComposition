<CsoundSynthesizer>
<CsOptions>
-odac
</CsOptions>
<CsInstruments>
sr = 48000
ksmps = 32
nchnls = 2
0dbfs = 1

giSf  sfload "FluidR3_GM.sf2"
giPre sfpreset 0, 0, giSf, 1

instr 1
  ivel     = 80
  inotenum = round(p4)
  ifreq    cpsmidinn p4
  a1, a2   sfplay ivel, inotenum, 0.3, ifreq, giPre, 1, 0, 1
  a1       = a1 / 32768
  a2       = a2 / 32768
  outs a1, a2
endin
</CsInstruments>
<CsScore>
i 1 0    0.5  60
i 1 0.5  0.5  60.5
i 1 1    0.5  61
i 1 1.5  0.5  61.5
i 1 2    1    62
</CsScore>
</CsoundSynthesizer>