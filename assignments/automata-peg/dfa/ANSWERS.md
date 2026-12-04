# Task 1: answers

Answer in a few sentences each, in your own words.

1. Your representation: how do you write Q, Σ, δ, q₀ and F? Why did you choose it?

   Answer: I represent a DFA as a five-key struct (`:states` for Q, `:alphabet` for Σ, `:delta` for δ, `:start` for q₀, and `:accept` for F). Sets like Q, Σ, and F are stored as tables mapping elements to `true` because checking membership takes a single fast lookup. Symbols are written as `(chr "a")` instead of raw integer byte values so the transition tables stay easy to read, and δ is a nested lookup structure mapping each state and input byte directly to the next state.

2. Why is the empty word accepted by `even-as` and `div-by-3`? Which state does your automaton end in on it?

   Answer: When reading the empty word, no symbols are consumed, so both automata simply stay in their start states: `:even` for `even-as` and `:r0` for `div-by-3`. Both of these start states are also accepting states. This makes sense because the empty string contains zero `a`s (and 0 is an even number), and its numeric value is treated as 0, which is divisible by 3.

3. `exactly-ab` is incomplete. Add the missing dead state on paper. Which transitions lead to it? Compare two choices for a byte outside Σ: rejecting it, as `accepts?` must, or raising an error. Why is rejecting consistent with the definition of a language over Σ?

   Answer: If we add a dead state `:dead`, the missing transitions leading into it are `b` from `:q0`, `a` from `:q1`, and both `a` and `b` from `:q2` (plus both `a` and `b` looping from `:dead` back to itself). When `accepts?` sees a byte outside Σ, simply returning `false` treats the input cleanly instead of crashing the program with an error. Since a language over Σ is defined strictly as a subset of Σ*, any string containing a symbol outside Σ cannot belong to the language, so rejecting it matches the formal definition.

4. Why can `div-by-3` not have fewer than 3 states? Give, for each pair of its states, a word that is accepted from one state and rejected from the other.

   Answer: Every pair of states in `div-by-3` behaves differently on at least one suffix, so no two states can be merged:
   - `:r0` vs `:r1`: the empty word `""` is accepted from `:r0` but rejected from `:r1`.
   - `:r0` vs `:r2`: the empty word `""` is accepted from `:r0` but rejected from `:r2`.
   - `:r1` vs `:r2`: the word `"1"` moves `:r1` to `:r0` (accepted), whereas from `:r2` it loops back to `:r2` (rejected).
   Because all three states are pairwise distinguishable, any DFA for this language needs at least 3 states.
