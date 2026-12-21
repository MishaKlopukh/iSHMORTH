# Chapter 2: Defining Words, Control Flow & Factoring
> Part I: Learning Shmorth from Zero — Colon definitions, docstrings, arithmetic, conditionals, loops, the Return Stack, and factoring

In Chapter 1 you used Shmorth like an interactive super-calculator. Now you will turn stack expressions into reusable **words** — extending the language itself until your program reads like plain English tailored to your problem domain.

---

## 2.1 Defining Words (`:` ... `;`), Comments & Docstrings

To teach Shmorth a new word, start with `:` (colon), write the new word's name, write the words that make up its body, and finish with `;` (semicolon):

```forth
\ Line comments start with \ (followed by a space!) and run to end-of-line.
\ Inline comments use ( ... ) — note the mandatory space after ( !

: SQUARE ( n -- n^2 )
    DUP * ;
DOC" ( n -- n^2 ) Multiply an integer by itself"

: HYPOT-SQ ( a b -- a^2+b^2 )
    SQUARE SWAP SQUARE + ;
DOC" ( a b -- a^2+b^2 ) Sum of two squares"

3 4 HYPOT-SQ . CR
HELP HYPOT-SQ
```

Look closely at what just happened:

1. **`:` switches the VM into Compile Mode (`STATE` = `1`).** Instead of executing `DUP` and `*` right away, Shmorth appends pointers to `DUP` and `*` onto the dictionary heap.
2. **`;` is an *Immediate* word (`F_IMM`).** Even though the VM is compiling, `;` runs immediately: it writes a `NULL` terminator cell, unhides your new word, and switches `STATE` back to `0` (Interpret Mode).
3. **First-Class Documentation (`DOC"` and `HELP`):** Every word struct in Shmorth has a built-in `doc` pointer! Attaching `DOC" ( before -- after ) Summary"` immediately after `;` makes your word searchable in **HELP** *and* inside iSHMORTH's interactive **Dictionary** and **Autocomplete Bar** with a highlighted stack-effect badge! *(Tip: When you need a short one-off callback function without adding a name to the dictionary, Shmorth also provides `:NONAME ... ;` — covered in Chapter 4!)*

### Redefining Words & Hidden Shadowing (`F_HIDDEN`)

While `:` is compiling a new word, that incomplete header is flagged `F_HIDDEN` until `;` runs. That means:
- You can **wrap or upgrade an existing word** and call the *previous* version inside the new version!
- Words compiled *earlier* keep pointing directly to the older definition's `word *` address, while words compiled *after* `;` resolve the new one.

```forth
: GREET ( -- ) ." Hello" ;
: GREET ( -- ) ." [LOG] " GREET ." , world!" CR ;
GREET
```

---

## 2.2 Complete Integer Arithmetic, Bitwise & Comparison Toolkit

Before branching and looping, let's survey every arithmetic, bitwise, and comparison primitive in `FORTH`:

### Arithmetic & Fast Shortcuts

| Word(s) | Stack Effect | Behavior & Notes |
| --- | --- | --- |
| `+`, `-`, `*` | `( a b -- res )` | Signed 64-bit addition, subtraction (`a - b`), multiplication |
| `/`, `MOD` | `( a b -- res )` | Truncating integer division (`a / b`) and remainder (`a % b`); raises `ERR_DIV_ZERO` if `b == 0` |
| `/MOD` | `( a b -- rem quot )` | Computes both in one step (`rem` below, `quot` on top) |
| `1+`, `1-`, `2+`, `2-` | `( a -- a' )` | Fast in-place `+1`, `-1`, `+2`, `-2` on TOS |
| `2*`, `2/` | `( a -- a' )` | Arithmetic left/right shift by 1 bit (`a << 1`, `a >> 1`) |
| `NEGATE`, `ABS` | `( a -- a' )` | Two's-complement negation (`-a`) and absolute value (`|a|`) |
| `MIN`, `MAX` | `( a b -- res )` | Smaller or larger of two signed 64-bit cells |

### Bitwise Operations & Shifts

| Word(s) | Stack Effect | Behavior & Notes |
| --- | --- | --- |
| `AND`, `OR`, `XOR` | `( a b -- res )` | 64-bit bitwise AND, OR, exclusive-OR |
| `INVERT` | `( a -- ~a )` | 64-bit bitwise one's complement (`~a`) |
| `LSHIFT`, `RSHIFT` | `( a n -- res )` | Unsigned logical shift left (`(ucell)a << n`) or right (`(ucell)a >> n`) |
| `SHIFT` | `( a n -- res )` | Signed-count logical shift: shifts left if `n >= 0`, shifts right by `-n` if `n < 0` |

### Comparisons (All Return `-1` for True, `0` for False)

- **Two-argument:** `=`, `<>` (not equal), `<`, `>`, `<=`, `>=` — all `( a b -- flag )`
- **Zero-test:** `0=`, `0<>`, `0<`, `0>` — all `( a -- flag )`, plus `NOT` (alias for `0=`)

```forth
: CLAMP ( val lo hi -- clamped )
    ROT MIN MAX ;
DOC" ( val lo hi -- clamped ) Restrict val to [lo, hi]"

-5  0 100 CLAMP .    \ 0
42  0 100 CLAMP .    \ 42
250 0 100 CLAMP . CR \ 100
```

---

## 2.3 Conditionals (`IF ... ELSE ... THEN`) & Early `EXIT`

> [!IMPORTANT]
> **Compile-Only Rule:** Control-flow words (`IF`, `ELSE`, `THEN`, `BEGIN`, `UNTIL`, `WHILE`, `REPEAT`, `AGAIN`, `DO`, `?DO`, `LOOP`, `+LOOP`) compile jump offsets onto the heap and **must be used inside a `: ... ;` definition**.

In Shmorth, conditionals take their condition from TOS and follow the pattern:

```text
<condition> IF <when-true> THEN <continues-here>
<condition> IF <when-true> ELSE <when-false> THEN <continues-here>
```

*(Why `THEN` instead of `ENDIF`? Read it aloud as English narrative: "Is temperature below zero? **IF** so, turn on heater; **THEN** continue checking sensors.")*

`IF` **pops** the flag cell on top of the stack:
- If the popped cell is **non-zero** (such as `-1`), execution enters the `IF` branch.
- If the popped cell is **`0`**, execution jumps to `ELSE` (or past `THEN` if there is no `ELSE`).

```forth
: SIGN-TEXT ( n -- )
    DUP 0< IF
        DROP ." negative"
    ELSE
        0> IF ." positive" ELSE ." zero" THEN
    THEN CR ;

-12 SIGN-TEXT
0   SIGN-TEXT
99  SIGN-TEXT
```

### Flattening Nested `IF`s with `EXIT`

`EXIT ( -- )` returns immediately from the current colon definition (just like early `return` in C or Swift). Guard clauses with `EXIT` keep definitions flat and readable:

```forth
: FIZZBUZZ-ONE ( n -- )
    DUP 15 MOD 0= IF DROP ." FizzBuzz " EXIT THEN
    DUP  3 MOD 0= IF DROP ." Fizz "     EXIT THEN
    DUP  5 MOD 0= IF DROP ." Buzz "     EXIT THEN
    . ;

15 FIZZBUZZ-ONE  9 FIZZBUZZ-ONE  10 FIZZBUZZ-ONE  7 FIZZBUZZ-ONE  CR
```

> [!WARNING]
> **Keep Branches Stack-Balanced!**
> Make sure both the `IF` branch and the `ELSE` branch consume and produce the **same number of stack items** so code after `THEN` always sees a predictable stack! Also, never call `EXIT` while you still have temporary items sitting on the Return Stack (`>R` or inside an un-popped `DO ... LOOP` without cleaning up).

---

## 2.4 Indefinite Loops (`BEGIN` ... `UNTIL` / `WHILE ... REPEAT` / `AGAIN`)

Shmorth provides three general-purpose `BEGIN` loop structures:

### 1. Pre-Tested `BEGIN ... <cond> WHILE ... REPEAT` (Most Common!)

Works just like `while (cond) { body }` in C/Swift. If `<cond>` pops `0` on the very first check, the body after `WHILE` runs **zero times**:

```forth
\ Greatest Common Divisor (Euclid's algorithm)
: GCD ( a b -- gcd )
    BEGIN DUP 0<> WHILE
        TUCK MOD
    REPEAT DROP ;
DOC" ( a b -- gcd ) Greatest common divisor"

48 18 GCD . CR   \ 6
```

Look how clean `TUCK MOD` is inside `GCD`:
- Start with `( 48 18 )`. `DUP 0<>` tests `18 != 0` (`-1`, true).
- `TUCK` turns `( 48 18 )` into `( 18 48 18 )`.
- `MOD` turns `( 18 48 18 )` into `( 18 12 )`.
- Next iteration: `( 12 6 )` → `( 6 0 )` → `DUP 0<>` is `0`, `WHILE` exits to `DROP`, leaving `6`!

### 2. Post-Tested `BEGIN ... <cond> UNTIL`

Runs the body **at least once** and repeats **until** `<cond>` pops non-zero (true):

```forth
: COUNTDOWN ( n -- )
    BEGIN
        DUP .
        1- DUP 0=
    UNTIL
    DROP ." Liftoff!" CR ;

5 COUNTDOWN
```

### 3. Infinite `BEGIN ... AGAIN`

Loops forever until an inner `IF ... EXIT THEN` or `ABORT` breaks out.

---

## 2.5 Counted Loops (`DO`, `?DO`, `LOOP`, `+LOOP`, `I`, `J`, `LEAVE`)

When iterating over an integer range `[start, limit)`, use `DO ... LOOP`:

```text
<limit> <start> DO  ... I ...  LOOP
```

- Notice the argument order: **`limit` first, `start` second** (`10 0 DO` runs `I` from `0` through `9` — `10` iterations total!).
- **`?DO`** (`limit start ?DO ... LOOP`) is the safe zero-trip variant: if `limit == start` (e.g., `0 0 ?DO`), `?DO` skips the loop body completely, whereas `DO` always executes the body once before `LOOP` checks `idx < limit`.
- **`I ( -- n )`** pushes the current innermost loop index.
- **`J ( -- n )`** pushes the enclosing *outer* loop's index inside nested `DO` loops.
- **`+LOOP ( step -- )`** adds `step` (positive *or* negative!) instead of `1` on each iteration.
- **`LEAVE ( -- )`** sets the current loop index equal to the limit so the loop terminates as soon as it reaches `LOOP` or `+LOOP`.

```forth
: SUM-1-TO-N ( n -- sum )
    0 SWAP 1+ 1 ?DO
        I +
    LOOP ;

100 SUM-1-TO-N . CR   \ 5050

\ Nested loops with I and J, plus negative +LOOP
: MULT-ROW-DEMO ( -- )
    4 1 DO
        4 1 DO
            J I * .
        LOOP
        CR
    LOOP ;

MULT-ROW-DEMO

: EVENS-DOWN ( -- )
    0 10 DO  I .  -2 +LOOP CR ;

EVENS-DOWN   \ 10 8 6 4 2 0
```

---

## 2.6 The Return Stack (`>R`, `R>`, `R@`) — Clean Temporary Storage

Remember from the preface that the Shmorth VM actually has **two** stacks:
1. **The Data Stack**: Your workspace for arguments and return values.
2. **The Return Stack**: Where the VM pushes return addresses during nested colon-word calls *and* stores `(limit, index)` pairs during `DO`/`LOOP`.

Whenever three or four values on the Data Stack would force ugly `ROT -ROT OVER` gymnastics, you can park a value temporarily on the Return Stack!

| Word | Stack Effect | Action |
| --- | --- | --- |
| `>R` | `( x -- ) ( R: -- x )` | Pop `x` from Data Stack and push onto Return Stack |
| `R@` | `( -- x ) ( R: x -- x )` | Copy top of Return Stack onto Data Stack (non-destructive!) |
| `R>` | `( -- x ) ( R: x -- )` | Pop `x` back from Return Stack onto Data Stack |

Suppose we want `: LINEAR ( a b x -- a*x+b )`. Watch how effortless `>R` and `R>` make it:

```forth
\ Input: ( a b x ) -> park b on R, multiply a * x, bring b back and add!
: LINEAR ( a b x -- a*x+b )
    SWAP >R * R> + ;
DOC" ( a b x -- a*x+b ) Evaluate a*x + b"

3 10 5 LINEAR . CR   \ 3*5 + 10 = 25
```

> [!CAUTION]
> **The Two Golden Rules of the Return Stack:**
> 1. **Every `>R` MUST be matched by an `R>` inside the same word before `;` or `EXIT`!** Leaving an extra cell on the Return Stack corrupts the caller's return address (or triggers a stack error).
> 2. **Inside a `DO ... LOOP`, the loop's `limit` and `index` sit on the Return Stack.** If you push with `>R` inside a `DO` loop, pop it with `R>` *before* `I`, `J`, `LEAVE`, `LOOP`, or `EXIT`!

---

## 2.7 Defensive Checks & Error Recovery (`ABORT"`, `ABORT`, `QUIT`)

Use `ABORT" message"` (an immediate word used inside `: ... ;`) to validate preconditions cleanly:

```forth
: SAFE-SQRT-INT ( n -- root )
    DUP 0< ABORT" SAFE-SQRT-INT requires a non-negative integer!"
    0 BEGIN
        DUP 1+ DUP *  2 PICK <=
    WHILE
        1+
    REPEAT
    NIP ;

49 SAFE-SQRT-INT . CR   \ 7
```

- If TOS is non-zero (`-1`), `ABORT" ..."` prints your message, clears both Data and Return stacks, resets compile state to `0`, and halts execution with `ERR_SYNTAX`.
- `ABORT ( ... -- )` performs the same full stack clear and abort without a message.
- `QUIT ( -- )` resets the Return Stack, `STATE`, and error flag while leaving the Data Stack intact.

---

## 2.8 The Art of Factoring

In C or Python, a 30-line function is considered short. In idiomatic Shmorth, **most words are 1 to 4 lines long**!

Why? Because in a stack language, every small word you factor out:
1. Names an intermediate concept (`TAX-AMOUNT`, `FORMAT-PRICE`, `VALID-INPUT?`),
2. Can be tested **interactively in isolation** right at the `ok>` prompt in two seconds, and
3. Replaces comments and local variables with self-documenting building blocks.

Compare an unfactored monolith vs factored Shmorth:

```forth
\ Factored, testable, readable:
: C->F ( c -- f ) 9 * 5 / 32 + ;
: FREEZING? ( f -- flag ) 32 <= ;
: DESCRIBE-TEMP-C ( c -- )
    DUP . ." C is "
    C->F DUP . ." F "
    FREEZING? IF ." (freezing!)" ELSE ." (above freezing)" THEN CR ;

0  DESCRIBE-TEMP-C
25 DESCRIBE-TEMP-C
```

---

## 2.9 Hands-On Practice Exercises

*(All of these also appear as interactive auto-graded problems in **Learn → Challenges**!)*

1. **Factorial (`FACT`):** Write `: FACT ( n -- n! )` using `?DO ... LOOP` so `0 FACT` returns `1` and `5 FACT` returns `120`.
   - *Solution:* `: FACT ( n -- n! ) 1 SWAP 1+ 1 ?DO I * LOOP ;`
2. **Iterative Fibonacci (`FIB`):** Write `: FIB ( n -- fib_n )` so `0 FIB` = `0`, `1 FIB` = `1`, `10 FIB` = `55`.
   - *Solution:* `: FIB ( n -- fib ) 0 1 ROT 0 ?DO TUCK + LOOP DROP ;`
