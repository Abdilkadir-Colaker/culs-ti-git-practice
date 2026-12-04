# Task 3: a command language parsed with a PEG.
# Self-check from assignments/automata-peg: janet peg/test.janet
#
# Write the grammar from the spec as rules of one PEG. Convert numbers,
# escapes and durations with captures inside the grammar, so that :main
# captures exactly one value: the finished dictionary.

(def grammar
  (peg/compile
    ~{:S    (some " ")
      :_    (any " ")
      :eow  (> 0 (+ " " -1))
      :hh   (+ (* (range "01") (range "09")) (* "2" (range "03")))
      :mm   (* (range "05") (range "09"))
      :time (/ (* (number :hh) ":" (number :mm) :eow)
               ,(fn [h m] {:hour h :minute m}))
      :id   (number (* (range "19") (any (range "09"))))
      :stop (* "stop" :eow (constant :command) (constant :stop)
               (? (* :S "at" :eow :S (constant :time) :time)))
      :done (* "done" :eow (constant :command) (constant :done)
               :S (constant :id) :id :eow)
      :cmd  (+ :stop :done)
      :main (* :_ (/ (group :cmd) ,(fn [xs] (struct ;xs))) :_ -1)}))

(defn parse
  "The command `line` as a dictionary, or nil when it is not a command."
  [line]
  (first (peg/match grammar line)))
