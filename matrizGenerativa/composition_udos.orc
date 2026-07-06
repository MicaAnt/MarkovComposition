; ============================================================
; composition_udos.orc
; Composition engine UDOs: Markov chain navigation over musical
; material (PlayChain), and a "chain of chains" meta-composition
; layer built on top of it (PlayMetaChain).
;
; Convention (shared with matrix_udos.orc): everything is a table
; number. A "material bank" is an f-table whose N cells are the
; table numbers of each state's rhythm table (giMatBank) or pitch
; table (giPitchBank) -- so both rhythm AND pitch can differ freely
; per state, independently. Which banks and instrument to use are
; read from the globals giMatBank, giPitchBank, giPlayInstr -- set
; by the composer (or by PlayMetaChain, between chain calls) before
; calling PlayChain. This keeps PlayChain's signature minimal and
; lets each call use different material without an extra parameter.
; ============================================================

; ------------------------------------------------------------
; NextMarkovState - given the current state, a flattened N x N
; transition table and N, draws and returns the next state.
; Generic: knows nothing about rhythm/material, just navigates
; the matrix. (Same opcode already validated in experimento5.csd.)
; ------------------------------------------------------------
opcode NextMarkovState, i, iii
  istate, itransTab, inStates xin
  irand    random 0, 1
  icum     = 0
  inext    = inStates - 1
  indx     = 0
  buscando:
    iprob  table istate*inStates + indx, itransTab
    icum   = icum + iprob
    if (irand < icum) igoto achou
    indx   = indx + 1
  if (indx < inStates) igoto buscando
  achou:
  inext    = indx
  xout inext
endop


; ------------------------------------------------------------
; PlayChain - plays one Markov chain over N states of musical
; material. On each visit, plays the current state's material in
; full (all its variants, shuffled without repetition, Fisher-
; Yates), then transitions to the next state via NextMarkovState.
; Never transitions before the first visit -- the chain always
; starts by actually playing iStartState.
;
; iEnd  PlayChain  itransTab, iN, iStartState, iVisits, itime, ipan
;
;   itransTab   : flattened N x N transition matrix (table number)
;   iN          : number of states
;   iStartState : state the chain starts on (played first, no
;                 transition happens before this)
;   iVisits     : how many states to visit (each visit = full
;                 material of that state, all variants)
;   itime       : score time to start scheduling notes at
;   ipan        : pan value forwarded to each note event
;
; Reads globals: giMatBank (rhythm-table number per state) and
; giPitchBank (pitch-table number per state) -- both independent,
; so a state's rhythm and pitch material can vary freely -- plus
; giPlayInstr (instrument number triggered via event_i for each note).
;
; Returns iEnd: the score time right after the last note scheduled
; (so calls can be chained by feeding this back in as itime).
; ------------------------------------------------------------
opcode PlayChain, i, iiiiii
  itransTab, iN, iStartState, iVisits, itime, ipan xin

  icurState = iStartState
  icount = 0
  loop:
    if (icount > 0) then
      icurState = NextMarkovState(icurState, itransTab, iN)
    endif
    prints "==> PlayChain: entrando no ESTADO %d\n", icurState
    fprints "trace_states.csv", "%.4f,%d\n", itime, icurState
    irhyTab   table icurState, giMatBank
    ipitchTab table icurState, giPitchBank
    iNumSlots = ftlen(ipitchTab)
    iNumVariants = ftlen(irhyTab) / iNumSlots

    ; Fisher-Yates shuffle of the variants (0 .. iNumVariants-1)
    iOrder[] init iNumVariants
    iInit = 0
    until iInit == iNumVariants do
      iOrder[iInit] = iInit
      iInit += 1
    od
    ii = 0
    embaralha:
      irestantes = iNumVariants - ii
      ioffset = int(random:i(0, irestantes - 0.001))
      ij = ii + ioffset
      itmp = iOrder[ii]
      iOrder[ii] = iOrder[ij]
      iOrder[ij] = itmp
    loop_lt ii, 1, iNumVariants - 1, embaralha

    ividx = 0
    variantloop:
      ivariant = iOrder[ividx]
      prints "    variante %d\n", ivariant
      islot = 0
      slotloop:
        ipitch table islot, ipitchTab
        irhyidx = ivariant * iNumSlots + islot
        idur table irhyidx, irhyTab
        iabsdur = abs(idur)
        if (idur > 0) then
          event_i "i", giPlayInstr, itime, iabsdur, ipitch, ipan
          fprints "trace_notes.csv", "%.4f,%.4f,%.4f,%.4f\n", itime, iabsdur, ipitch, ipan
        endif
        itime = itime + iabsdur
      loop_lt islot, 1, iNumSlots, slotloop
    loop_lt ividx, 1, iNumVariants, variantloop
  loop_lt icount, 1, iVisits, loop

  xout itime
endop


; ------------------------------------------------------------
; PlayMetaChain - a "chain of chains": navigates a meta transition
; matrix whose states are entire low-level chain configurations
; (matrix, N, start state, material bank, visits), calling
; PlayChain for each meta-state visited and threading itime
; through. Same building block one level up -- a 3rd level would
; look identical.
;
; iEnd  PlayMetaChain  iMetaTab, iPlanTab, iM, iStartMeta, iMetaSteps, itime, ipan
;
;   iMetaTab    : flattened M x M meta transition matrix (table number)
;   iPlanTab    : flattened table, iM rows x 6 columns, row-major:
;                 [itransTab, iN, iStartState, iMatBank, iPitchBank, iVisits]
;                 per meta-state
;   iM          : number of meta-states
;   iStartMeta  : meta-state the piece starts on
;   iMetaSteps  : how many meta-states to visit
;   itime       : score time to start scheduling notes at
;   ipan        : pan value forwarded down to PlayChain/notes
;
; Sets giMatBank and giPitchBank before each PlayChain call (from
; iPlanTab); assumes giPlayInstr is already set once by the composer.
;
; Returns iEnd: the score time right after the last note scheduled.
; ------------------------------------------------------------
opcode PlayMetaChain, i, iiiiiii
  iMetaTab, iPlanTab, iM, iStartMeta, iMetaSteps, itime, ipan xin

  icurMeta = iStartMeta
  icount = 0
  metaloop:
    if (icount > 0) then
      icurMeta = NextMarkovState(icurMeta, iMetaTab, iM)
    endif
    prints "======> PlayMetaChain: entrando no META-ESTADO %d\n", icurMeta
    fprints "trace_meta.csv", "%.4f,%d\n", itime, icurMeta

    irow = icurMeta * 6
    itransTab   table irow,     iPlanTab
    iN          table irow + 1, iPlanTab
    iStartState table irow + 2, iPlanTab
    giMatBank   table irow + 3, iPlanTab
    giPitchBank table irow + 4, iPlanTab
    iVisits     table irow + 5, iPlanTab

    itime = PlayChain(itransTab, iN, iStartState, iVisits, itime, ipan)
  loop_lt icount, 1, iMetaSteps, metaloop

  xout itime
endop
