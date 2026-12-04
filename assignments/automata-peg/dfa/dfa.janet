# Task 1: deterministic finite automata.
# Self-check from assignments/automata-peg: janet dfa/test.janet
#
# Choose your own representation of a DFA. The tests only call the three
# functions below and read the four example automata by name.
# Representation: a DFA is a struct with :states, :alphabet, :start,
# :accept and :delta. Sets are tables {elem true}, so membership is one get.
# Symbols are bytes, written as (chr "a") for readability.

(defn accepts?
  ```
  True when `dfa` accepts the string `input`, false otherwise. A byte
  outside the alphabet, or a missing transition, rejects: never an error.
  ```
  [dfa input]
  (var state (dfa :start))
  (var valid true)
  (each ch input
    (if (and valid ((dfa :alphabet) ch))
      (if-let [next-state (get-in dfa [:delta state ch])]
        (set state next-state)
        (set valid false))
      (set valid false)))
  (and valid (truthy? ((dfa :accept) state))))

(defn complete?
  "True when `dfa` has a transition for every state and every symbol of its alphabet."
  [dfa]
  (all (fn [state]
         (all (fn [sym]
                (not (nil? (get-in dfa [:delta state sym]))))
              (keys (dfa :alphabet))))
       (keys (dfa :states))))

(defn state-count
  "The number of states of `dfa`."
  [dfa]
  (length (dfa :states)))

# Even number of `a`s, over {a, b}. Minimal and complete.
# :even = an even number of a's read so far, :odd = an odd number.
(def even-as
  {:states   {:even true :odd true}
   :alphabet {(chr "a") true (chr "b") true}
   :start    :even
   :accept   {:even true}
   :delta    {:even {(chr "a") :odd   (chr "b") :even}
              :odd  {(chr "a") :even  (chr "b") :odd}}})

# Binary numbers divisible by 3, over {0, 1}. Minimal and complete.
# :r0, :r1, :r2 = the value read so far has remainder 0, 1, 2 modulo 3.
(def div-by-3
  {:states   {:r0 true :r1 true :r2 true}
   :alphabet {(chr "0") true (chr "1") true}
   :start    :r0
   :accept   {:r0 true}
   :delta    {:r0 {(chr "0") :r0 (chr "1") :r1}
              :r1 {(chr "0") :r2 (chr "1") :r0}
              :r2 {(chr "0") :r1 (chr "1") :r2}}})

# Words that end with `ab`, over {a, b}. Minimal and complete.
# :q0 = no progress, :qa = last symbol is a, :qab = last two symbols are ab.
(def ends-with-ab
  {:states   {:q0 true :qa true :qab true}
   :alphabet {(chr "a") true (chr "b") true}
   :start    :q0
   :accept   {:qab true}
   :delta    {:q0  {(chr "a") :qa  (chr "b") :q0}
              :qa  {(chr "a") :qa  (chr "b") :qab}
              :qab {(chr "a") :qa  (chr "b") :q0}}})

# Exactly the word `ab`, over {a, b}, with no dead state, so incomplete.
# :q0 = nothing read, :q1 = read a, :q2 = read ab. Any other move is missing.
(def exactly-ab
  {:states   {:q0 true :q1 true :q2 true}
   :alphabet {(chr "a") true (chr "b") true}
   :start    :q0
   :accept   {:q2 true}
   :delta    {:q0 {(chr "a") :q1}
              :q1 {(chr "b") :q2}
              :q2 {}}})
