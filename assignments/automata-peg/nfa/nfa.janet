# Task 2: from NFA to DFA.
# Self-check from assignments/automata-peg: janet nfa/test.janet
# Bonus self-check: janet nfa/test-epsilon.janet
#
# Choose your own representation of an NFA. `nfa->dfa` returns a DFA in
# your own task 1 representation, so it runs on the functions imported here.
# Representation: an NFA uses the same struct as a DFA, but each :delta cell
# holds a tuple of target states. Epsilon moves are stored under the :eps key.
# A DFA state built from an NFA is a sorted tuple of NFA states.

(import ../dfa/dfa)

# move: all states reachable from `states` by reading one symbol `sym`.
(defn- move [nfa states sym]
  (def out @[])
  (each q states
    (array/concat out (or (get-in nfa [:delta q sym]) [])))
  (tuple ;(sort (distinct out))))

# closure: `states` plus every state reachable by epsilon moves alone.
(defn- closure [nfa states]
  (def seen @{})
  (def todo (array ;states))
  (while (not (empty? todo))
    (def q (array/pop todo))
    (unless (seen q)
      (put seen q true)
      (each r (or (get-in nfa [:delta q :eps]) [])
        (array/push todo r))))
  (tuple ;(sort (keys seen))))

(defn nfa-accepts?
  ```
  True when `nfa` accepts the string `input`, false otherwise. Track the
  set of states the NFA can be in. A byte outside the alphabet rejects.
  ```
  [nfa input]
  (var states (closure nfa [(nfa :start)]))
  (var valid true)
  (each ch input
    (if (and valid ((nfa :alphabet) ch))
      (set states (closure nfa (move nfa states ch)))
      (set valid false)))
  (and valid (truthy? (some |((nfa :accept) $) states))))

(defn nfa->dfa
  ```
  The DFA that the subset construction builds from `nfa`: one state for
  each subset of NFA states reachable from the start, and no others.
  ```
  [nfa]
  (def start (closure nfa [(nfa :start)]))
  (def states @{start true})
  (def accept @{})
  (def delta @{})
  # Work list: only subsets reachable from the start are built.
  (def todo @[start])
  (while (not (empty? todo))
    (def S (array/pop todo))
    (put delta S @{})
    (when (some |((nfa :accept) $) S)
      (put accept S true))
    (each x (keys (nfa :alphabet))
      (def T (closure nfa (move nfa S x)))
      (put (delta S) x T)
      (unless (states T)
        (put states T true)
        (array/push todo T))))
  {:states states :alphabet (nfa :alphabet) :start start
   :accept accept :delta delta})

# Words whose third symbol from the end is `a`, over {a, b}. The 4-state
# NFA from the spec: q0 loops on a and b, guesses the `a`, counts two more.
# q0 = still waiting, q1/q2/q3 = read the guessed `a` plus 0/1/2 more symbols.
(def third-from-end-a
  {:states   {:q0 true :q1 true :q2 true :q3 true}
   :alphabet {(chr "a") true (chr "b") true}
   :start    :q0
   :accept   {:q3 true}
   :delta    {:q0 {(chr "a") [:q0 :q1]  (chr "b") [:q0]}
              :q1 {(chr "a") [:q2]      (chr "b") [:q2]}
              :q2 {(chr "a") [:q3]      (chr "b") [:q3]}}})

# Words that end with `ab`, over {a, b}. The 3-state NFA from the spec.
# p0 = still waiting, p1 = just read the final `a`, p2 = read the final `ab`.
(def ends-with-ab-nfa
  {:states   {:p0 true :p1 true :p2 true}
   :alphabet {(chr "a") true (chr "b") true}
   :start    :p0
   :accept   {:p2 true}
   :delta    {:p0 {(chr "a") [:p0 :p1]  (chr "b") [:p0]}
              :p1 {(chr "b") [:p2]}}})

# Bonus: ε-NFAs for a*b* and for a+ | b+, over {a, b}.
# s0 = reading the a's, s1 = reading the b's; epsilon switches s0 -> s1.
(def a-star-b-star
  {:states   {:s0 true :s1 true}
   :alphabet {(chr "a") true (chr "b") true}
   :start    :s0
   :accept   {:s1 true}
   :delta    {:s0 {(chr "a") [:s0]  :eps [:s1]}
              :s1 {(chr "b") [:s1]}}})

# t0 = start, epsilon splits into the a-branch (a0, a1) and the b-branch (b0, b1).
# a0/b0 = no symbol read yet in the branch, a1/b1 = at least one read (accepting).
(def a-plus-or-b-plus
  {:states   {:t0 true :a0 true :a1 true :b0 true :b1 true}
   :alphabet {(chr "a") true (chr "b") true}
   :start    :t0
   :accept   {:a1 true :b1 true}
   :delta    {:t0 {:eps [:a0 :b0]}
              :a0 {(chr "a") [:a1]}
              :a1 {(chr "a") [:a1]}
              :b0 {(chr "b") [:b1]}
              :b1 {(chr "b") [:b1]}}})
