# Task 3: a command language parsed with a PEG.
# Self-check from assignments/automata-peg: janet peg/test.janet
#
# Write the grammar from the spec as rules of one PEG. Convert numbers,
# escapes and durations with captures inside the grammar, so that :main
# captures exactly one value: the finished dictionary.

# Structure: every command rule pushes flat key/value captures
# (:command :stop :time {...}). :main groups them and turns the list into
# one struct. An optional part that does not match pushes nothing, so its
# key is simply missing from the dictionary.
(def grammar
  (peg/compile
    ~{# Spaces: :S is one or more (between tokens), :_ is zero or more (line edges).
      :S    (some " ")
      :_    (any " ")
      # End of word: a space or the end of the line must follow. Consumes nothing.
      :eow  (> 0 (+ " " -1))

      # TIME: HH:MM with hours 00-23 and minutes 00-59 -> {:hour h :minute m}.
      :hh   (+ (* (range "01") (range "09")) (* "2" (range "03")))
      :mm   (* (range "05") (range "09"))
      :time (/ (* (number :hh) ":" (number :mm) :eow)
               ,(fn [h m] {:hour h :minute m}))

      # ID: a positive integer without leading zeros -> a number.
      :id   (number (* (range "19") (any (range "09"))))

      # TAGS: zero or more #name tags -> :tags with a list of names, always present.
      :tagch  (+ (range "az" "09") "-")
      :tag    (* "#" (<- (some :tagch)) :eow)
      :tags   (* (constant :tags) (group (any (* :S :tag))))

      # Range word for list -> :range :today, :week or :all.
      :range  (* (constant :range)
                 (+ (* "today" (constant :today))
                    (* "week" (constant :week))
                    (* "all" (constant :all)))
                 :eow)

      # TITLE, quoted: "..." with \" and \\ as the only escapes.
      :qchar  (+ (* "\\" (<- (set "\"\\")))
                 (<- (if-not (set "\"\\") 1)))
      :quoted (* "\"" (% (some :qchar)) "\"" :eow)
      # TITLE, bare: words up to a keyword or a tag, spaces kept as written.
      :kw     (* (+ "at" "due" "for") :eow)
      :word   (* (! "#") (! :kw) (some (if-not (set " \"") 1)))
      :bare   (<- (* :word (any (* :S :word))))
      :title  (* (constant :title) (+ :quoted :bare))

      # [at TIME], shared by start and stop.
      :at-time (? (* :S "at" :eow :S (constant :time) :time))

      # DATE: YYYY-MM-DD, month 01-12, day 01-31 -> {:year :month :day}.
      :yyyy   (repeat 4 (range "09"))
      :month  (+ (* "0" (range "19")) (* "1" (range "02")))
      :day    (+ (* "0" (range "19")) (* (range "12") (range "09")) (* "3" (range "01")))
      :date   (/ (* (number :yyyy) "-" (number :month) "-" (number :day) :eow)
                 ,(fn [y m d] {:year y :month m :day d}))

      # DURATION: NhMm, Nh or Mm -> minutes. NhMm is tried first.
      :digits (some (range "09"))
      :duration (* (+ (/ (* (number :digits) "h" (number :digits) "m")
                         ,(fn [h m] (+ (* 60 h) m)))
                      (/ (* (number :digits) "h") ,(fn [h] (* 60 h)))
                      (* (number :digits) "m"))
                   :eow)

      # Commands.
      # add TITLE TAGS [due DATE [at TIME]] [for DURATION]
      :due    (? (* :S "due" :eow :S (constant :date) :date :at-time))
      :for    (? (* :S "for" :eow :S (constant :duration) :duration))
      :add    (* "add" :eow (constant :command) (constant :add)
                 :S :title :tags :due :for)
      # stop [at TIME]
      :stop (* "stop" :eow (constant :command) (constant :stop) :at-time)
      # start TITLE TAGS [at TIME]
      :start  (* "start" :eow (constant :command) (constant :start)
                 :S :title :tags :at-time)
      # done ID
      :done (* "done" :eow (constant :command) (constant :done)
               :S (constant :id) :id :eow)
      # list [today | week | all] TAGS
      :list   (* "list" :eow (constant :command) (constant :list)
                 (? (* :S :range)) :tags)

      :cmd    (+ :add :start :stop :done :list)
      # Whole line: optional edge spaces, one command, then the end of input.
      :main (* :_ (/ (group :cmd) ,(fn [xs] (struct ;xs))) :_ -1)}))

(defn parse
  "The command `line` as a dictionary, or nil when it is not a command."
  [line]
  (first (peg/match grammar line)))
