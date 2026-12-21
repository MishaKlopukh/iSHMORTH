# Chapter 3: Memory, Strings, Floating-Point & Files
> Part I: Learning Shmorth from Zero — Variables, heaps, safe blocks, C strings, 64-bit IEEE-754 floats, and multi-file workspaces

Once your programs grow beyond pure arithmetic, you need persistent variables, buffers, text formatting, floating-point math, and multi-file organization. Because Shmorth is a 64-bit language written in C11, its memory model is refreshingly direct — and it gives you three distinct tiers of memory management ranging from raw dictionary pointers to bounds-checked heap blocks.

---

## 3.1 Variables, Constants & Cell/Byte Memory Access

In Shmorth, every stack slot and dictionary cell is **64 bits wide (`8 bytes`, `int64_t`)**. Memory addresses are simply 64-bit unsigned numbers stored in cells!

### `CONSTANT` and `2CONSTANT` (Immutable Values)

A `CONSTANT` pops a value at definition time and **pushes that value directly** whenever you invoke its name:

```forth
42 CONSTANT ANSWER
1920 1080 2CONSTANT FULL-HD

ANSWER . CR         \ 42
FULL-HD . . CR      \ prints 1080 then 1920 (leaving stack order 1920 1080!)
```

### `VARIABLE` and `2VARIABLE` (Mutable Storage)

Unlike a constant, executing a `VARIABLE` does **not** push its current value — it pushes its **memory address** (`addr`) so you can either read (`@`, pronounced *"fetch"*) or write (`!`, pronounced *"store"*) it:

| Word | Pronunciation | Stack Effect | Meaning |
| --- | --- | --- | --- |
| `@` | *"fetch"* | `( addr -- x )` | Read 64-bit cell at `addr` |
| `!` | *"store"* | `( x addr -- )` | Write 64-bit cell `x` to `addr` (**value first, address second!**) |
| `+!` | *"plus-store"* | `( x addr -- )` | Add `x` in-place to the 64-bit cell at `addr` (`*addr += x`) |
| `2@` | *"two-fetch"* | `( addr -- x2 x1 )` | Read 2-cell pair (`p[1]` below, `p[0]` on top — round-trips `2!`) |
| `2!` | *"two-store"* | `( x2 x1 addr -- )` | Store TOS `x1` at `p[0]` and NOS `x2` at `p[1]` |
| `C@` | *"c-fetch"* | `( addr -- byte )` | Read unsigned 8-bit byte (`0..255`) at `addr` |
| `C!` | *"c-store"* | `( byte addr -- )` | Write low 8 bits of `byte` to `addr` |

```forth
VARIABLE score
0 score !           \ initialize score = 0
10 score +!         \ add 10
25 score +!         \ add 25
score @ . CR        \ fetch and print: 35

2VARIABLE cursor-xy
120 340 cursor-xy 2!
cursor-xy 2@  ." Y=" . ." X=" . CR
```

> [!TIP]
> **Mnemonic for `!` Argument Order:** Think *"put **what** (`42`) **where** (`score`) — store (`!`)"*: `42 score !`.

---

## 3.2 Three Tiers of Memory Allocation

Shmorth offers three ways to allocate arrays and buffers. Choosing the right one prevents bugs and wasted heap space:

| Tier | Vocabulary | Lifetime | Bounds-Checked? | Best Used For |
| --- | --- | --- | --- | --- |
| **1. Dictionary Heap** (`CREATE`, `HERE`, `ALLOT`, `,`, `C,`) | `FORTH` | Permanent (lives until VM reset) | No | App-lifetime string scratch buffers (`CREATE buf 256 ALLOT`), lookup tables, static arrays |
| **2. C `malloc` Heap** (`ALLOC`, `RESIZE`, `FREE`, `FILL`, `CMOVE`, `CELLS`, `[]`) | `ARRAY` | Manual (`ALLOC` … `FREE`) | No | Large temporary byte/cell buffers, C/file I/O buffers, dynamic resizable arrays |
| **3. Safe Managed Blocks** (`BLK-NEW`, `BLK-FREE`, `BLK-LEN`, `BLK@`, `BLK!`) | `BLOCK` | Manual (`BLK-NEW` … `BLK-FREE`) | **Yes!** (`ERR_HEAP_OVER` on out-of-bounds index) | Safe indexed cell arrays where you want length tracking, cloning (`BLK-COPY`), and bounds checks |

### Tier 1: Dictionary Data Space (`CREATE`, `ALLOT`, `,`, `CELLS`)

`HERE` returns the next free address on the dictionary heap (`65,536` cells = `512 KiB` by default).
- `, ( x -- )` appends one 64-bit cell at `HERE` and advances `HERE` by 8 bytes.
- `C, ( c -- )` appends 1 byte at `HERE` and advances `HERE` by 1 byte.
- `ALLOT ( n -- )` advances `HERE` by `n` bytes (rounded up to an 8-byte cell boundary!).

```forth
ALSO ARRAY   \ brings in CELLS ( n -- n*8 ) and [] ( base idx -- addr )

\ Initialized static lookup table using CREATE and ,
CREATE PRIMES  2 , 3 , 5 , 7 , 11 , 13 ,

PRIMES 0 [] @ .    \ 2
PRIMES 4 [] @ . CR \ 11

\ Uninitialized 4-cell scratch array
CREATE slots 4 CELLS ALLOT
999  slots 2 [] !
slots 2 [] @ . CR  \ 999

PREVIOUS
```

### Tier 2: Dynamic OS Memory (`ARRAY` Vocabulary)

`ALLOC ( bytes -- ptr )` allocates **zero-initialized** memory via `calloc(1, bytes)`. Pair it with `CELLS`, `[]`, `FILL`, `CMOVE`, `RESIZE`, and `FREE`:

```forth
ALSO ARRAY

10 CELLS ALLOC CONSTANT arr
123  arr 0 [] !
456  arr 9 [] !
arr 0 [] @  arr 9 [] @ + . CR   \ 579
arr FREE

PREVIOUS
```

### Tier 3: Bounds-Checked Heap Blocks (`BLOCK` Vocabulary)

Every `BLOCK` handle remembers its byte length (`BLK-LEN`) and verifies `(idx + 1) * 8 <= len` on every `BLK@` and `BLK!` (raising a clean `Heap overflow` error instead of corrupting memory if you index out of range!):

```forth
ALSO BLOCK

5 8 * BLK-NEW CONSTANT scores   \ 5 cells (40 bytes), zeroed
100 scores 0 BLK!
250 scores 1 BLK!
scores 0 BLK@  scores 1 BLK@ + . CR   \ 350
scores BLK-LEN . CR                   \ 40
scores BLK-FREE

PREVIOUS
```

---

## 3.3 Strings, Escape Sequences & Formatting (`STRING` Vocabulary)

In Shmorth, strings are **NUL-terminated UTF-8 C strings (`const char *`)** represented on the stack by their 64-bit pointer (`cstr`). Enable string primitives with `ALSO STRING`:

### `S" ..."` Literals and Escape Sequences

`S" text"` (note the mandatory space after `S"`!) pushes a `cstr` pointer. Inside `"`-delimited strings (`S"`, `."`, `ABORT"`, `DOC"`), Shmorth's lexer supports full C backslash escapes:

| Escape | Character | Escape | Character |
| --- | --- | --- | --- |
| `\"` | Double quote `"` | `\0` | NUL byte (`0`) |
| `\\` | Backslash `\` | `\e` | ESC (`27`, ANSI sequences) |
| `\n` | Newline (`10`) | `\a`, `\b`, `\f`, `\v` | Bell, Backspace, Formfeed, VTab |
| `\r` | Carriage return (`13`) | `\xHH` | Two-digit hex byte (e.g., `\x41` = `A`) |
| `\t` | Horizontal tab (`9`) | | |

> [!CAUTION]
> **Critical Lifetime Rule — Interpret-Mode Ring Buffer vs Compile-Mode Strings!**
> - **Inside a `: ... ;` definition (Compile Mode):** `S" hello"` duplicates the string permanently with `malloc`, so its pointer stays valid forever!
> - **At top-level (Interpret Mode) & when Swift iOS bridges push strings:** Shmorth writes the string into a **rotating ring buffer of 8 slots × 256 bytes**! After 8 more `S"` scans (or bridge string returns), slot 0 is overwritten!
> - **Rule of Thumb:** If you store a top-level or bridge-returned string pointer into a `VARIABLE` for long-term keeping, either copy it into a dedicated buffer (`my-buf SWAP S! DROP`) or heap-duplicate it with `STRDUP` (and `FREE` later).

### Inspecting, Copying, Concatenating, Searching & Parsing Strings

```forth
ALSO STRING

CREATE msg 256 ALLOT
CREATE sub 64 ALLOT

\ Copy (S! / STRCPY) and Concatenate (S+ / STRCAT) return dst on the stack:
msg S" Hello" S! DROP
msg S" , Shmorth!" S+ TYPE CR          \ Hello, Shmorth!

msg STRLEN . CR                        \ 16
msg 7 7 sub SUBSTR TYPE CR             \ Shmorth

\ Comparing strings: COMPARE (or STRCMP) returns 0 when equal!
sub S" Shmorth" COMPARE 0= . CR        \ -1 (true!)

\ Parsing integers (STR>NUM / STRINT): pushes ( n flag )
: SHOW-PARSED ( cstr -- )
    STR>NUM IF
        ." Parsed: " . CR
    ELSE
        DROP ." Invalid integer!" CR
    THEN ;

S" 2048" SHOW-PARSED
S" nope" SHOW-PARSED

PREVIOUS
```

### Formatting Numbers into Strings (`STRFORM` & `FSTRFORM`)

Whenever you update a SwiftUI label (`SET-TEXT`) or build a log message, format integers with `STRFORM ( n fmt dst -- dst )` (using `%lld` or `%ld` or `%x`) and floats with `FSTRFORM ( r fmt dst -- dst )` (using `%.2f`, `%.4g`, etc.):

```forth
ALSO STRING ALSO FLOAT

CREATE fmt-buf 128 ALLOT

42  S" Score: %lld pts" fmt-buf STRFORM  TYPE CR
355 S>F 113 S>F F/  S" Pi approx: %.5f" fmt-buf FSTRFORM  TYPE CR

PREVIOUS PREVIOUS
```

> [!NOTE]
> What about `%s`? Because a `cstr` is just a 64-bit pointer in a cell, `STRFORM` also works with `%s`! You'll see `NAME S" Device: %s" buf STRFORM` used cleanly in `ios-dashboard.sth`.

---

## 3.4 Floating-Point Numbers (`FLOAT` Vocabulary)

Shmorth takes an ingenious 64-bit architectural shortcut for floating-point math: because an IEEE-754 `double` (`real`) is **64 bits** — the exact same width as an integer `cell` — **floats live directly on the regular Data Stack**, bit-cast into `cell` slots!

What does that buy you?
1. Standard stack words (`DUP`, `DROP`, `SWAP`, `OVER`, `ROT`, `2DUP`), `VARIABLE`, `CONSTANT`, `@`, and `!` all work on floats automatically (alongside explicit aliases `FDUP`, `FSWAP`, `F@`, `F!`)!
2. You never have to synchronize a separate floating-point stack across control-flow branches.

### How to Push Floats onto the Stack

Remember Rule 2 from Chapter 1: Shmorth's core number parser (`parse_num`) only parses **integers** (`strtoll`). That means typing a bare `3.14` at the prompt will report `Undefined word '3.14'`! Instead, construct floats in one of three idiomatic ways:

```forth
ALSO STRING ALSO FLOAT

\ Way 1: Convert an integer with S>F (fastest and cleanest for whole numbers & ratios)
25 S>F FSQRT F. CR                      \ 5
18 S>F 100 S>F F/ F. CR                 \ 0.18

\ Way 2: Parse any decimal or scientific literal with STRREAL ( cstr -- r flag )
S" 3.14159265" STRREAL DROP  DUP F. CR  \ 3.14159
COS F. CR                               \ -1

\ Way 3: Store common float constants once with CONSTANT!
S" 3.141592653589793" STRREAL DROP CONSTANT PI
PI 2 S>F F/ SIN F. CR                   \ 1

PREVIOUS PREVIOUS
```

> [!TIP]
> **Compile-Time Float Literal Helper (`FLIT"`):** In Chapter 4, you'll see how a 3-line `IMMEDIATE` word lets you write `F" 3.14159"` inside any colon definition with zero runtime parsing overhead!

### Complete `FLOAT` Arithmetic, Comparison & Math Overview

- **Conversions & I/O:** `S>F ( n -- r )`, `F>S ( r -- n )` (truncates toward zero; add `0.5` before `F>S` to round positive floats!), `F. ( r -- )`
- **Arithmetic:** `F+`, `F-`, `F*`, `F/`, `FNEGATE`, `FABS`, `FMIN`, `FMAX`
- **Comparisons (return `-1` or `0`):** `F=`, `F<>`, `F<`, `F>`, `F<=`, `F>=`
- **Transcendentals & Short Aliases:** `FSQRT` / `SQRT`, `FPOW` / `POW`, `FSIN` / `SIN`, `FCOS` / `COS`, `FTAN` / `TAN`, `FASIN`, `FACOS`, `FATAN`, `FATAN2 ( y x -- rad )`, `FEXP` / `EXP`, `FLOG` / `LOG` (natural log $\ln$)

---

## 3.5 Multi-File Projects & File Streams (`FILEIO` Vocabulary)

`FILEIO` is included in the default search order in both iSHMORTH and the CLI.

### Splitting Projects Across Files with `INCLUDE`

`INCLUDE` reads the next whitespace-delimited filename token and evaluates that file in the current VM context:

```forth
INCLUDE math-demo.sth
6 SQUARE . CR
```

In iSHMORTH, `INCLUDE` is enhanced with **workspace-aware path resolution**:
1. Relative paths (`INCLUDE helpers/math.sth`) check your iSHMORTH workspace (`Documents/`) first, supporting nested folders created in the **Explorer** sidebar!
2. While loading an `INCLUDE`d file, iSHMORTH tracks the active filename and line number — if a syntax or runtime error occurs inside `helpers/math.sth` at line 14, the error bar displays a clickable `math.sth:14` pill that opens that file and highlights line 14!

### Reading and Writing Files (`FOPEN`, `FPUTS`, `FGETS`, `FREAD`, `FWRITE`, `FCLOSE`)

Stream words wrap standard C `FILE *` pointers (`fp`), which resolve relative paths inside your app's `Documents/` workspace directory:

```forth
ALSO STRING ALSO ARRAY

\ 1. Write two lines to a file
S" notes-test.txt" W/O FOPEN CONSTANT out-fp
S" First line\nSecond line\n" out-fp FPUTS
out-fp FCLOSE

\ 2. Read lines back until FGETS returns 0 (EOF)
256 ALLOC CONSTANT line-buf
S" notes-test.txt" R/O FOPEN CONSTANT in-fp

: DUMP-LINES ( fp -- )
    BEGIN
        line-buf 256 2 PICK FGETS
    WHILE
        ." > " line-buf TYPE
    REPEAT
    FCLOSE ;

in-fp DUMP-LINES
line-buf FREE
S" notes-test.txt" FDELETE DROP

PREVIOUS PREVIOUS
```

---

## 3.6 Hands-On Practice Exercises

1. **String Reverser in Place:** Allocate or `CREATE` a small buffer, copy `S" stressed"` into it, and reverse its bytes using `C@` and `C!` so `TYPE` prints `desserts`.
2. **Rounding Floats (`FROUND>S`):** Write `: FROUND>S ( r -- n )` that rounds a non-negative float to the nearest integer (`2.4` → `2`, `2.6` → `3`).
   - *Solution:* `: FROUND>S ( r -- n ) 5 S>F 10 S>F F/ F+ F>S ;`
