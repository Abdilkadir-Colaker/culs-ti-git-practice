# Transducers – Answers

## 1. Mealy parity
- "" → "" · "101" → "OOE" · "1011" → "OOEO"
- Output length for input length n: n (one symbol per byte read).

## 2. Moore parity
- "" → "E" · "101" → "EOOE"
- Output length: n + 1 (the start state's symbol comes before any input).

## 3. Copier
- "" → "" · "0110" → "0110"
- The parity shortcut (output = destination's symbol) fails here: the copier
  has one state, so its output must come from the input bit, not the state.

## 5. Bonus: why no one-state Moore copier?
A Moore machine's output depends only on the state. With one state it would
always print the same symbol, so it cannot tell a 0 from a 1.

## 6. Invalid input
(mealy-parity "10x") → error "Expected 0 or 1", and nothing like "OO" is
returned first: the function raises before it returns any output.
