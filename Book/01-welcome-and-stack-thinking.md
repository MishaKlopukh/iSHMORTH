# Chapter 1: Welcome to Shmorth & Thinking in Stacks
> Part I: Learning Shmorth from Zero — RPN, the Data Stack, stack diagrams, stack gymnastics, output, bases, and flags

If you have ever programmed in Python, Swift, JavaScript, or C, learning **Shmorth** feels like discovering a secret superpower. There is no complex grammar tree, no operator-precedence table to memorize, and no wall of parentheses, semicolons, and curly braces standing between you and the machine.

In Shmorth, **everything is either a number or a word**, separated by whitespace and executed strictly from left to right around a shared **stack**. Within an hour, you will be able to read and write compact definitions; by the end of Part III, you will be building multi-screen native SwiftUI apps with SQLite databases, GPS maps, charts, and hardware sensors.

---

## 1.1 The Two-Rule Execution Model

When Shmorth reads your code, its outer interpreter splits text purely on **whitespace** (spaces, tabs, and newlines) and applies just two rules to each token from left to right:

1. **Is the token a known word in the active dictionary?** If yes, execute it (or compile it if we are inside a `: ... ;` definition).
2. **Otherwise, is it an integer in the current number base?** If yes, push that 64-bit number onto the **Data Stack**. (If neither, report an `Undefined word` error!)

> [!IMPORTANT]
> **Whitespace Is Sacred in Shmorth!**
> Because tokens are separated *only* by whitespace, `2+3` is **not** `2 + 3` — Shmorth looks up a single word literally named `"2+3"`! Conversely, words can contain almost any punctuation character: `+`, `1+`, `S>`, `?DUP`, `LOW-POWER?`, `@`, `!`, and `STR>NUM` are all completely normal word names.

---

## 1.2 Reverse Polish Notation (RPN) & The Stack Mental Model

Picture a spring-loaded stack of cafeteria trays. You can place a new tray on **top** (**push**), or lift off the **top** tray (**pop**).

In everyday *infix* math, you write the operator in the middle: `3 + 4`.
In Shmorth's *postfix* (**Reverse Polish Notation**, or **RPN**), you hand the ingredients to the stack first, then name the action:

```forth
3 4 + . CR
```

Let's watch what happens step-by-step on the Data Stack:

| Step | Token Executed | What Happens | Data Stack (bottom → **TOP**) | Console Output |
| --- | --- | --- | --- | --- |
| 0 | *(start)* | Stack begins empty | *(empty)* | |
| 1 | `3` | Push integer `3` | `3` | |
| 2 | `4` | Push integer `4` | `3` **`4`** | |
| 3 | `+` | Pop `4` and `3`, push `3 + 4` | **`7`** | |
| 4 | `.` | Pop top value and print it | *(empty)* | `7 ` |
| 5 | `CR` | Print a newline (carriage return) | *(empty)* | `\n` |

### Why Postfix Eliminates Parentheses Forever

Suppose you want to calculate `(10 + 20) * (8 - 3)`. In Shmorth, there is zero ambiguity and zero need for parentheses:

```forth
10 20 +  8 3 -  *  . CR
```

Trace the stack left-to-right:
1. `10 20` → stack is `10 20`
2. `+` → pops `20` and `10`, pushes `30`. Stack is `30`
3. `8 3` → stack is `30 8 3`
4. `-` → pops `3` and `8`, computes `8 - 3 = 5`, pushes `5`. Stack is `30 5`
5. `*` → pops `5` and `30`, pushes `150`. Stack is `150`
6. `. CR` → pops and prints `150`!

> [!TIP]
> **Watch Order Matter on `-` and `/`!**
> Notice step 4: `8 3 -` computes `8 - 3` (`5`), **not** `3 - 8`! Think of binary operators as keeping the **left-to-right visual order** you wrote them in:
> - `8 3 -` means `8 - 3` (`5`)
> - `20 4 /` means `20 / 4` (`5`)
> - `10 3 <` asks `10 < 3` (`0`, false)

---

## 1.3 Your First 5 Minutes in iSHMORTH

In iSHMORTH, tap the **Console** bar at the bottom of the screen to expand the live REPL drawer:

1. **Live Stack Bar (`<0> stack empty`)**: Right above the console transcript, iSHMORTH renders every cell currently on the Data Stack as visual pills from bottom (left) to **Top of Stack** (highlighted in accent color on the right). You never have to guess what is on the stack!
2. **Prompt (`ok>` vs `...`)**: `ok>` means Shmorth is in **interpret mode** (executing words immediately). When compiling a new word between `:` and `;`, the prompt turns orange and displays `...`.
3. **Quick-Key Bar**: One-tap buttons for `.`, `.S`, `DUP`, `DROP`, `SWAP`, `OVER`, `+`, `-`, `*`, `/`, `:`, `;`, and `WORDS`.

Try running this snippet to see non-destructive stack inspection with `.S` versus destructive printing with `.`:

```forth
100 200 300
.S CR
. . . CR
.S CR
```

Notice how `.S` prints `<3> 100 200 300` **without removing anything**, whereas each `.` pops and prints the **top** item first (`300 200 100`) until `<0>` remains!

---

## 1.4 How to Read Stack Effect Diagrams

Every word in Shmorth documents its inputs and outputs using a **stack effect diagram**:

```text
( before -- after )
```

- Everything **left of `--`** shows the top items the word expects (and consumes) from the stack.
- Everything **right of `--`** shows the items the word leaves on the stack when it finishes.
- **The rightmost item on either side is ALWAYS the Top of Stack (TOS).** The second item from the right is called **Next on Stack (NOS)**.

Let's practice reading four real stack diagrams:

| Word | Stack Diagram | Plain-English Meaning |
| --- | --- | --- |
| `DUP` | `( x -- x x )` | Takes 1 item `x`; leaves the original `x` plus a copy on top. |
| `-` | `( a b -- a-b )` | Expects `a` pushed first and `b` on top; pops both, pushes `a - b`. |
| `/MOD` | `( a b -- rem quot )` | Divides `a` by `b`; pushes remainder `rem` first and quotient `quot` on top! |
| `SWAP` | `( x y -- y x )` | Flips the top two items so `x` becomes the new TOS. |

Let's verify `/MOD` (`17` divided by `5` has quotient `3` and remainder `2`):

```forth
17 5 /MOD .S CR
." Quotient: " . ." Remainder: " . CR
```

---

## 1.5 Mastering Stack Gymnastics

Because you don't name temporary local variables for every intermediate value, Shmorth gives you crisp **stack combinators** to duplicate, discard, reorder, or reach items near the top of the stack.

### The Core Six (95% of Everyday Code)

Memorize these six words and you can read almost any Shmorth program:

| Word | Stack Effect | Mnemonic / Visual Action |
| --- | --- | --- |
| `DUP` | `( x -- x x )` | **Duplicate** top item (`5` → `5 5`) |
| `DROP` | `( x -- )` | **Discard** top item (`5 9` → `5`) |
| `SWAP` | `( x y -- y x )` | **Swap** top two items (`1 2` → `2 1`) |
| `OVER` | `( x y -- x y x )` | Leapfrog a copy of the 2nd item **over** the top (`1 2` → `1 2 1`) |
| `ROT` | `( x y z -- y z x )` | **Rotate** the 3rd item up to the top (`1 2 3` → `2 3 1`) |
| `-ROT` | `( x y z -- z x y )` | **Reverse-rotate** top down to 3rd (`1 2 3` → `3 1 2`) |

Try watching all six in action (or tap **Step** in the Book Reader to watch each cell move in **Stack Lab**!):

```forth
CLEAR
10 20 DUP   .S CR   \ <3> 10 20 20
DROP        .S CR   \ <2> 10 20
SWAP        .S CR   \ <2> 20 10
OVER        .S CR   \ <3> 20 10 20
DROP 30     .S CR   \ <3> 20 10 30
ROT         .S CR   \ <3> 10 30 20
-ROT        .S CR   \ <3> 20 10 30
CLEAR
```

### Handy Helpers: `NIP`, `TUCK`, and `?DUP`

- `NIP ( x y -- y )`: Drops the *second* item (`SWAP DROP` in a single fast primitive).
- `TUCK ( x y -- y x y )`: Copies the top item *under* the second item (`SWAP OVER` — great when you need a value both right now and again after consuming the item below it).
- `?DUP ( x -- x x | 0 )`: Duplicates TOS **only if it is non-zero**! That avoids leaving a useless second `0` on the stack when followed by `IF`.

```forth
10 99 NIP  .S CR  CLEAR    \ <1> 99
10 99 TUCK .S CR  CLEAR    \ <3> 99 10 99
42 ?DUP    .S CR  CLEAR    \ <2> 42 42
0  ?DUP    .S CR  CLEAR    \ <1> 0
```

### Cell-Pair Words (`2DUP`, `2DROP`, `2SWAP`, `2OVER`, `2ROT`)

When working with coordinate pairs `(x, y)`, bounds `(lo, hi)`, or 2-cell variables, Shmorth provides pair combinators that treat two cells as a single unit:

```forth
1 2  3 4  2DUP  .S CR  2DROP
2SWAP           .S CR
2OVER           .S CR
CLEAR
```

### Indexed Access & Diagnostics (`PICK`, `ROLL`, `DEPTH`, `CLEAR`)

- `PICK ( xn ... x0 n -- xn ... x0 xn )`: Copies the `n`-th item below TOS (`0 PICK` is `DUP`; `1 PICK` is `OVER`).
- `ROLL ( xn ... x0 n -- xn-1 ... x0 xn )`: Pulls the `n`-th item out and moves it to TOS (`1 ROLL` is `SWAP`; `2 ROLL` is `ROT`).
- `DEPTH ( -- n )`: Pushes the number of items currently on the Data Stack (before `DEPTH` itself pushed `n`).
- `CLEAR ( ... -- )`: Empties the entire Data Stack instantly.

> [!WARNING]
> **Idiomatic Style Tip:** If you find yourself reaching for `4 PICK` or `5 ROLL`, stop! Deep stack juggling makes code hard to read. In Chapters 2 and 3 you will learn how factoring small words, using `>R` / `R>`, or storing state in a `VARIABLE` keeps your stack shallow (1–3 items) and crystal clear.

---

## 1.6 Console Output (`CONIO`), Number Bases & Boolean Flags

### Printing Numbers, Characters, and Inline Text

In both iSHMORTH and the `shmorth` CLI, the `CONIO` vocabulary is active in the default search order:

- `. ( x -- )`: Pops TOS and prints it as a signed 64-bit integer followed by a trailing space.
- `." text" ( -- )`: Prints inline text immediately (supports C escape sequences like `\n` and `\t`, and works both at the console and inside `: ... ;` definitions!). **Note the required space after `."`!**
- `CR ( -- )`: Prints a newline (`\n`).
- `SPACE ( -- )` / `SPACES ( n -- )`: Prints one space, or `n` spaces.
- `EMIT ( c -- )`: Pops an ASCII byte code and prints that character (`65 EMIT` prints `A`).

```forth
." Answer = " 6 7 * . CR
65 EMIT 66 EMIT 67 EMIT  4 SPACES  ." <- ABC!" CR
```

### Switching Number Bases (`DECIMAL`, `HEX`, `BASE`)

Shmorth stores the active radix in a 64-bit cell variable exposed by `BASE ( -- addr )`:

- `DECIMAL` sets `BASE` to `10`.
- `HEX` sets `BASE` to `16` (so `FF` parses as `255`!). Note that `.` still formats integers in base 10 in C (`%lld`), while iSHMORTH's **Live Stack Bar** formats cells as `0x...` whenever Base 16 is active.
- You can even set arbitrary bases (like binary base 2!) by storing into `BASE`:

```forth
HEX FF DECIMAL . CR          \ prints 255
2 BASE !  101010  DECIMAL . CR   \ binary 101010 = 42!
```

### Boolean Flags: Why True Is `-1`!

In C, `1 == 1` produces `1`. In Shmorth (following Forth-83 / ANS Forth tradition):
- **Canonical False** is **`0`** (`0x0000000000000000` — all 64 bits `0`).
- **Canonical True** is **`-1`** (`0xFFFFFFFFFFFFFFFF` — all 64 bits `1` in two's complement!).
- Conditionals (`IF`, `WHILE`, `UNTIL`, `ABORT"`) treat **any non-zero cell** as truthy and **`0`** as false.

Why `-1` instead of `1`? Because when every bit of a true flag is `1`, bitwise `AND`, `OR`, `XOR`, and `INVERT` work as boolean logic operators **and** bitmasks without needing separate `&&`/`||` keywords!

```forth
5 3 > . CR                   \ -1 (true)
5 3 < . CR                   \ 0  (false)
5 3 >  10 10 =  AND . CR     \ -1 (true AND true = -1)
5 3 >  INVERT . CR           \ 0  (bitwise NOT of -1 is 0!)
42 NOT . CR                  \ 0  (logical NOT turns any non-zero value into 0, and 0 into -1)
```

> [!NOTE]
> **`NOT` vs `INVERT`:** On canonical flags (`-1` and `0`), `NOT` and `INVERT` return the exact same result. On arbitrary integers like `42`, `42 INVERT` flips every bit (`-43`), whereas `42 NOT` tests `42 == 0` and returns canonical `0`! Prefer `NOT` (or `0=`) when negating arbitrary truthy integers.

---

## 1.7 Hands-On Practice Exercises

Try these in the Console or in **Learn → Stack Lab**:

1. ** Warm-Up Expression:** Compute `(15 + 25) / (12 - 4)` in RPN and print the result.
   - *Solution:* `15 25 + 12 4 - / . CR` → prints `5`.
2. **No-Variable Quadratic:** Given `7` on the stack, compute $x^2 + 2x + 1$ using only stack words and arithmetic.
   - *Solution:* `7  DUP DUP *  SWAP 2 * +  1 +  . CR` (or factor `(x + 1)^2`: `7  1 + DUP *  . CR` → `64`!).
3. **Swap Division:** Suppose `4` was pushed first and `100` was pushed second (`4 100`), and you want `100 / 4`.
   - *Solution:* `4 100 SWAP / . CR` → `25`.
