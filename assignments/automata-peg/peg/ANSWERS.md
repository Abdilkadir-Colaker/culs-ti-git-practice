# Task 3: answers

Answer in a few sentences each, in your own words.

1. Is the set of valid command lines a regular language? Argue why or why not. If it is, why is a PEG still a good tool for this task?

   Answer: Yes, it is a regular language because there is no unbounded nesting or counting—every component follows a finite pattern in a fixed sequence, which could be recognized by a DFA. However, a PEG is still a much better fit here because it keeps the grammar modular and easy to read, and its captures build the structured dictionary directly while parsing, whereas a DFA only gives a yes-or-no answer.

2. `add Pay rent due 2026-02-31` parses, but there is no 31 February. Is that a problem of syntax or of semantics? Where would you check it, and why not in the grammar?

   Answer: This is a problem of semantics rather than syntax: the string matches the expected `YYYY-MM-DD` structural format, even though February 31 does not exist on the calendar. It should be checked in normal code after parsing (where we can inspect the month length and leap-year rules), because encoding month lengths and leap years into grammar rules would make the parser unnecessarily messy and bloated.

3. What happens with `for 1h30m` if DURATION tries `Nh` before `NhMm`? Explain it with how ordered choice and the full-line match work.

   Answer: If `Nh` comes first, it immediately matches the `1h` prefix of `1h30m` and succeeds. Because ordered choice commits to the first matching branch and never backtracks to try `NhMm` later, the following `:eow` check fails on the leftover `30m` (and the full-line `-1` end-of-input anchor cannot be reached), causing the whole parse to return `nil`.

4. A context-free grammar can be ambiguous: one string, two parse trees. Why can a PEG never return two different results for one input? What does it give up in exchange?

   Answer: A PEG is deterministic because ordered choice always picks the first branch that succeeds at each step and discards all remaining alternatives, guaranteeing at most one parse result for any input. In exchange, it gives up true ambiguity and symmetric alternation—certain languages or longest-match behaviors cannot be expressed directly without carefully ordering the branches so earlier choices do not shadow later ones.

Sources and help used (if any):
