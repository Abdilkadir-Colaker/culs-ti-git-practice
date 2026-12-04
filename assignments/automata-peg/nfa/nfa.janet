# Task 2: from NFA to DFA.
# Self-check from assignments/automata-peg: janet nfa/test.janet
# Bonus self-check: janet nfa/test-epsilon.janet
#
# Choose your own representation of an NFA. `nfa->dfa` returns a DFA in
# your own task 1 representation, so it runs on the functions imported here.

(import ../dfa/dfa)

(defn- move [nfa states sym]
  (def out @[])
  (each q states
    (array/concat out (or (get-in nfa [:delta q sym]) [])))
  (tuple ;(sort (distinct out))))

(defn nfa-accepts?
  ```
  True when `nfa` accepts the string `input`, false otherwise. Track the
  set of states the NFA can be in. A byte outside the alphabet rejects.
  ```
  [nfa input]
  (var states [(nfa :start)])
  (var valid true)
  (each ch input
    (if (and valid ((nfa :alphabet) ch))
      (set states (move nfa states ch))
      (set valid false)))
  (and valid (truthy? (some |((nfa :accept) $) states))))

(defn nfa->dfa
  ```
  The DFA that the subset construction builds from `nfa`: one state for
  each subset of NFA states reachable from the start, and no others.
  ```
  [nfa]
  (def start [(nfa :start)])
  (def states @{start true})
  (def accept @{})
  (def delta @{})
  (def todo @[start])
  (while (not (empty? todo))
    (def S (array/pop todo))
    (put delta S @{})
    (when (some |((nfa :accept) $) S)
      (put accept S true))
    (each x (keys (nfa :alphabet))
      (def T (move nfa S x))
      (put (delta S) x T)
      (unless (states T)
        (put states T true)
        (array/push todo T))))
  {:states states :alphabet (nfa :alphabet) :start start
   :accept accept :delta delta})

# Words whose third symbol from the end is `a`, over {a, b}. The 4-state
# NFA from the spec: q0 loops on a and b, guesses the `a`, counts two more.
(def third-from-end-a
  {:states   {:q0 true :q1 true :q2 true :q3 true}
   :alphabet {(chr "a") true (chr "b") true}
   :start    :q0
   :accept   {:q3 true}
   :delta    {:q0 {(chr "a") [:q0 :q1]  (chr "b") [:q0]}
              :q1 {(chr "a") [:q2]      (chr "b") [:q2]}
              :q2 {(chr "a") [:q3]      (chr "b") [:q3]}}})

# Words that end with `ab`, over {a, b}. The 3-state NFA from the spec.
(def ends-with-ab-nfa
  {:states   {:p0 true :p1 true :p2 true}
   :alphabet {(chr "a") true (chr "b") true}
   :start    :p0
   :accept   {:p2 true}
   :delta    {:p0 {(chr "a") [:p0 :p1]  (chr "b") [:p0]}
              :p1 {(chr "b") [:p2]}}})

# Bonus: ε-NFAs for a*b* and for a+ | b+, over {a, b}.
(def a-star-b-star nil) # TODO (bonus)
(def a-plus-or-b-plus nil) # TODO (bonus)
