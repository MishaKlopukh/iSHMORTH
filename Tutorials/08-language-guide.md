# Complete Shmorth Language Guide
> Stacks, syntax, memory, control flow, metaprogramming, floats, and vocabularies

Shmorth is a postfix (**Reverse Polish Notation**), stack-based language in the Forth family. Tokens are separated by whitespace, evaluated left to right, and word lookup is **case-insensitive**.

## Execution Model & Stacks

Shmorth executes using two stacks:

- **Data stack**: Holds 64-bit signed integers (`cell`), pointers, and bit-cast IEEE-754 doubles (`real`). Most words pop arguments from and push results onto the data stack.
- **Return stack**: Holds saved instruction pointers for nested word calls, temporary values moved with `>R`, `R>`, and `R@`, and loop bounds/indices for `DO`/`LOOP`.

Numbers are parsed in the current `BASE` (default `10`). Use `HEX` and `DECIMAL` (or store directly into `BASE`) to switch bases. Flags follow the Forth convention: **`-1`** (all bits set) is true, **`0`** is false, and any non-zero value is treated as true by conditionals.

```forth
\ Number bases and boolean flags
HEX FF DECIMAL . CR
5 3 > . CR
5 3 < . CR
```

## Stack Manipulation & Comments

Inline comments use `( ... )` with a required space after `(`, and line comments use `\`. By convention, stack-effect comments `( before -- after )` place the **top of stack (TOS)** on the right.

Core stack words: `DUP`, `DROP`, `SWAP`, `OVER`, `ROT`, `-ROT`, `NIP`, `TUCK`, `2DUP`, `2DROP`, `2SWAP`, `PICK`, and return-stack transfers `>R`, `R>`, `R@`.

```forth
1 2 3 .S CR
ROT .S CR
>R SWAP R> .S CR
DROP DROP DROP
```

## Defining & Documenting Words

Colon definitions (`:` ... `;`) compile new words into the current compilation vocabulary. A word being compiled is marked `F_HIDDEN` until `;` finishes, so redefining an existing word can still call its previous definition. Use `EXIT` to return early from a word.

Attach first-class documentation with `DOC"`, inspect it with `HELP`, and list visible words with `WORDS`.

```forth
: SQUARE ( n -- n^2 ) DUP * ;
DOC" ( n -- n^2 ) Square a number"

: SUM-OF-SQUARES ( a b -- a^2+b^2 )
    SQUARE SWAP SQUARE + ;
DOC" ( a b -- a^2+b^2 ) Compute a^2 + b^2"

3 4 SUM-OF-SQUARES . CR
HELP SUM-OF-SQUARES
```

## Variables, Constants & Memory

Shmorth exposes a flat, byte-addressable dictionary heap starting at `HERE`:

- `VARIABLE` / `2VARIABLE` allocate 1 or 2 cells of storage and push their address when executed.
- `CONSTANT` / `2CONSTANT` bind 1 or 2 values directly.
- `@`, `!`, `+!` fetch, store, and increment 64-bit cells (`2@` and `2!` operate on cell pairs; `C@` and `C!` operate on bytes).
- `HERE` pushes the current heap pointer, `ALLOT` advances it (cell-aligned), `CELLS` scales a count by cell size, and `,` / `C,` compile a cell or byte onto the heap.

```forth
VARIABLE counter
0 counter !
5 counter +!
counter @ . CR

42 CONSTANT answer
answer . CR

CREATE buf 3 CELLS ALLOT
10 buf !
20 buf 1 CELLS + !
30 buf 2 CELLS + !
buf @ buf 1 CELLS + @ buf 2 CELLS + @ + + . CR
```

## Custom Defining Words (CREATE / DOES>)

`CREATE` makes a named dictionary entry whose data field starts at `HERE`. `DOES>` attaches shared runtime behavior to the most recently `CREATE`d word: when an instance runs, its data-field address is pushed onto the stack before executing the `DOES>` body.

```forth
: ADDER ( n -- )
    CREATE ,
    DOES> ( x addr -- x+n ) @ + ;

10 ADDER +10
5 +10 . CR
```

## Control Flow & Errors

All control-flow words are immediate and must be used inside colon definitions:

- **Conditionals**: `IF ... THEN` and `IF ... ELSE ... THEN`
- **Indefinite loops**: `BEGIN ... UNTIL` (post-tested), `BEGIN ... WHILE ... REPEAT` (pre-tested), and `BEGIN ... AGAIN` (infinite, exit with `EXIT` or `ABORT`)
- **Counted loops**: `limit start DO ... LOOP` (or `+LOOP`), `?DO` (skips if `limit == start`), `I` (inner index), `J` (outer index), and `LEAVE` (exit loop at next `LOOP`/`+LOOP`)
- **Errors**: `ABORT` (clears stacks and exits compile state), `ABORT" msg"` (aborts if TOS is non-zero), and `QUIT` (resets return stack and compile state)

```forth
: SIGN-LABEL ( n -- )
    DUP 0< IF DROP ." negative"
    ELSE 0> IF ." positive" ELSE ." zero" THEN
    THEN CR ;

-7 SIGN-LABEL
0 SIGN-LABEL

: SUM-1-TO-N ( n -- sum )
    0 SWAP 1+ 1 DO I + LOOP ;

10 SUM-1-TO-N . CR
```

## Execution Tokens & Metaprogramming

An execution token (`xt`) is a direct pointer to a dictionary `word` entry:

- `'` (interpret-time) and `[']` (compile-time) look up the next word and push its `xt`; `EXECUTE` runs an `xt`.
- `:NONAME ... ;` compiles an anonymous colon definition without adding a name to the dictionary and pushes its `xt` onto the stack (ideal for callbacks and dispatch tables).
- `IMMEDIATE` marks the latest word to execute even while compiling.
- `[` and `]` switch between interpret state (`STATE` = `0`) and compile state (`STATE` = `1`).
- `LITERAL` compiles the top of stack as a literal inside a definition.
- `COMPILE` and `[COMPILE]` compile the next word (including immediate words).
- **Input stream & syntax expansion:** `PARSE-NAME ( -- cstr | 0 )` parses the next whitespace-delimited token, `PARSE ( char -- cstr )` scans up to a delimiter character, `CHAR` / `[CHAR]` push or compile the first character of the next token, and `>IN ( -- addr )` pushes the address of the input stream pointer.
- Header inspection words: `>BODY`, `>NAME`, `>DOC`, `>LINK`, `>FLAGS` (`F_IMM=1`, `F_HIDDEN=2`, `F_USED=4`), `FIND`, and `FORGET`.

```forth
: COMPILED-SEVEN [ 3 4 + ] LITERAL ;
COMPILED-SEVEN . CR

6 ' SQUARE EXECUTE . CR
```

## Strings & Output

Inline output uses `." text"` (works in both interpret and compile mode), alongside `.`, `EMIT`, `CR`, `SPACE`, `SPACES`, `TYPE`, and `.S`.

With the `STRING` vocabulary, `S" text"` pushes a NUL-terminated C string pointer, and words such as `STRLEN`, `STRCMP`/`COMPARE`, `STRCPY`/`S!`, `STRCAT`/`S+`, `STRFIND`, `STRDUP`, `SUBSTR`, `STR>NUM`/`STRINT`, `STRREAL`, and `STRFORM` are available.

```forth
ALSO STRING
S" Shmorth" STRLEN . CR
PREVIOUS
```

## Floating-Point Numbers

With the `FLOAT` vocabulary, IEEE-754 `double` values (`real`) are stored bit-cast directly on the 64-bit data stack. Because `sizeof(real) == sizeof(cell)`, standard stack words (`DUP`, `DROP`, `SWAP`, `VARIABLE`, `CONSTANT`) work alongside `FDUP`, `FSWAP`, `F@`, `F!`, `S>F`, `F>S`, `F+`, `F-`, `F*`, `F/`, `FSQRT`, `F.`, and short math aliases (`SIN`, `COS`, `TAN`, `SQRT`, `POW`, `EXP`, `LOG`).

```forth
ALSO FLOAT
2 S>F FSQRT F. CR
3 S>F 4 S>F F* 2 S>F F/ F. CR
PREVIOUS
```

## Vocabularies & Built-in Modules

Shmorth supports dynamic namespaces via a search-order stack (up to 16 entries):

- `VOCABULARY name` creates a new vocabulary.
- `DEFINITIONS` sets the compilation vocabulary (`current`) to the top of the search order.
- `ONLY` resets the search order to `FORTH`.
- `ALSO` duplicates the top of the search order before switching slot `0`.
- `PREVIOUS` drops the top of the search order; `ORDER` prints the search order and compilation vocabulary.

Built-in vocabularies include `FORTH`, `CONIO`, `FILEIO`, `FLOAT`, `STRING`, `ARRAY`, `SYSTEM`, `DEBUG`, `DECOMP`, `BLOCK`, `THREADS`, `ASYNC`, `TIMER`, `RAND`, `REGEX`, `NET`, `JSON`, `HTTP`, plus iSHMORTH's `UI` and `NOTIFY` bridges.

```forth
VOCABULARY GEOM
ALSO GEOM DEFINITIONS
: AREA ( w h -- w*h ) * ;
ONLY DEFINITIONS

ALSO GEOM
5 8 AREA . CR
PREVIOUS
```

## Debugging & Diagnostics

- `1 TRACE` / `0 TRACE` — print each word as it executes.
- `1 WALKBACK` / `0 WALKBACK` — print the active call stack on error (up to 64 frames).
- `ALSO DECOMP` -> `SEE word` — decompile a colon definition.
- `ALSO DEBUG` -> `MEMSTAT`, `WORDSUSED`, `WORDSUNUSED` — inspect memory usage and word coverage.

```forth
ALSO DECOMP
SEE SUM-OF-SQUARES
PREVIOUS

ALSO DEBUG
MEMSTAT
PREVIOUS
```
