# Task 2: answers

Answer in a few sentences each, in your own words.

1. Your representation: how do you write an NFA, and how is a DFA state named after a set of NFA states? Did you have to change task 1 for it?

   Answer: An NFA uses the exact same five-key struct as a DFA, except each entry in `:delta` holds a collection (such as a tuple or array) of target states instead of a single state. In the converted DFA, each state is named as a sorted tuple of unique NFA states, which works cleanly because Janet compares tuples by value and treats identical tuples as the same table key. Because `accepts?` from Task 1 simply looks up states in tables without assuming they are keywords, I did not have to change Task 1 at all.

2. An NFA with n states can need a DFA with up to 2ⁿ states. Why exactly 2ⁿ, and why is that an upper bound?

   Answer: Each state in the converted DFA corresponds to a subset of the NFA's states, and a set of size n has exactly 2ⁿ possible subsets (since each NFA state is either in the subset or not). Because a subset construction can never create more states than the total number of subsets, 2ⁿ is an upper bound, though in practice many subsets are often unreachable.

3. Why does `third-from-end-a` need all 8 states, so that no smaller DFA exists? Hint: what must the DFA remember about the last three symbols? Find two words that end in different states and a suffix that tells them apart.

   Answer: A DFA reading from left to right does not know when the input will end, so it must remember the last three symbols seen at every step, giving 2³ = 8 possible combinations. Any two words with different three-symbol endings can be separated by appending an appropriate suffix. For example, `"aab"` and `"abb"` end in different states: appending `"b"` gives `"aabb"` (accepted, the third symbol from the end is `a`) and `"abbb"` (rejected, the third symbol from the end is `b`).

4. Your construction builds only reachable subsets. For `third-from-end-a`, how many of the 16 subsets of {q0, q1, q2, q3} are never reached, and why do all reached ones contain q0?

   Answer: Out of the 16 possible subsets, 16 − 8 = 8 are never reached. Because the start state `q0` has self-loops on both `a` and `b`, once the automaton starts in `{q0}`, `q0` remains active after every single symbol, so all 8 subsets that do not contain `q0` are unreachable.

5. Bonus only: what is the ε-closure, and where in `nfa-accepts?` and `nfa->dfa` did you have to apply it?

   Answer: The ε-closure of a set of states is the set itself together with every state reachable from it using zero or more consecutive ε-transitions, which I compute using a worklist traversal over `:eps` transitions in `:delta` (using `:eps` as the key works cleanly because it is a keyword rather than a byte, so it never collides with input symbols). In `nfa-accepts?`, I apply `closure` once to the initial state set `[(nfa :start)]` before reading any input, and again immediately after every `move` on an input byte. In `nfa->dfa`, I apply it in the exact same two places: to compute the initial DFA state `start` from `[(nfa :start)]`, and after each `move` on a symbol `x` to form the target subset `T`.

Sources and help used (if any):
