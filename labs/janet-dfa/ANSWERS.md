# Parity DFA – Answers

## Predictions
- (+ 2 (* 3 4)) → 14
- (= state :even) after (set state :odd) → false
- (get sample-row 49) → :odd
- (each byte "01" (print byte)) → prints 48 and 49

## Results
"" true · "0" true · "1" false · "101" true · "1011" false
(accepts? "10x") → error: byte 120 ('x') has no transition.

## Why does the empty word accept?
No symbol is read, so the machine stays in the start state :even,
which is accepting (zero 1s is an even number).

## Why is reaching :even partway not enough?
A DFA decides only by the state after the whole input is read.
"1011" is in :even after "101", but the last 1 moves it to :odd → rejected.