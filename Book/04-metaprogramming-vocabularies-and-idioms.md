# Chapter 4: Custom Defining Words, Metaprogramming, Vocabularies & Idioms
> Part I: Learning Shmorth from Zero — CREATE/DOES>, execution tokens, immediate words, reflection, namespaces, and production idioms

Chapters 1–3 gave you everything a traditional scripting language offers. Chapter 4 reveals why Forth-family languages like Shmorth remain legendary after five decades: **you have direct, first-class access to the compiler, the dictionary, and defining words themselves**.

---

## 4.1 Custom Defining Words (`CREATE` and `DOES>`)

Think about `VARIABLE` and `CONSTANT`: both are *defining words* — words that create *new words* in the dictionary! With `CREATE` and `DOES>`, you can invent your own defining words (constructors for structs, typed arrays, unit converters, state machines, or UI components) in a handful of lines.

### How `CREATE` and `DOES>` Work Under the Hood

Every `CREATE`d word has a two-part body on the dictionary heap:

```text
+-----------------------+-----------------------------------------------+
| word header           | body[0]: DOES> code ptr  | body[1..]: data    |
| code = p_dodoes       | (0 if no DOES> attached) | (your ',' / ALLOT) |
+-----------------------+-----------------------------------------------+
                                                    ^
                                                    | pushed onto stack!
```

1. **Build Phase (`CREATE` ... `,` / `ALLOT`):** `CREATE` reads the next token from the input stream, creates a dictionary entry whose C handler is `p_dodoes`, reserves `body[0]` (`0`), and leaves `HERE` pointing at `body[1]` so you can lay down instance data using `,`, `C,`, or `ALLOT`.
2. **Behavior Phase (`DOES>` ... `;`):** When your defining word executes `DOES>`, it patches the newly created word's `body[0]` to point at the compiled words *after* `DOES>`, then returns from the defining word.
3. **Instance Execution Phase:** Later, whenever the newly created word runs, `p_dodoes` **automatically pushes `&body[1]` (the instance's data-field address)** onto the Data Stack and jumps to the `DOES>` code!

### Example 1: Parameterized Function Factories (`SCALE-BY`)

```forth
: SCALE-BY ( factor -- )
    CREATE ,                   \ store factor at body[1]
    DOES> ( n addr -- n*factor )
        @ * ;
DOC" ( factor \"name\" -- ) Define a multiplier word"

1000 SCALE-BY KM->M
60   SCALE-BY MIN->SEC

5 KM->M . CR       \ 5000
3 MIN->SEC . CR    \ 180
```

### Example 2: C-Style Structs / Field Accessors (`FIELD:`)

Want named record fields without magic byte offsets? `CREATE` / `DOES>` builds a complete struct system in 5 lines!

```forth
: STRUCT ( -- 0 ) 0 ;
: FIELD: ( offset size "name" -- offset+size )
    CREATE OVER , +
    DOES> ( base-addr field-data -- field-addr )
        @ + ;

ALSO ARRAY
STRUCT
    1 CELLS FIELD: .x
    1 CELLS FIELD: .y
    1 CELLS FIELD: .hp
CONSTANT PLAYER-SIZE

CREATE hero PLAYER-SIZE ALLOT
15  hero .x  !
42  hero .y  !
100 hero .hp !

." Hero at (" hero .x @ . ." , " hero .y @ . ." ) HP=" hero .hp @ . CR
PREVIOUS
```

### Example 3: 2D Grid Constructor (`GRID2D`)

```forth
ALSO ARRAY
: GRID2D ( rows cols "name" -- )
    CREATE
        DUP ,                  \ store cols count at data[0]
        * CELLS ALLOT          \ allocate rows * cols cells at data[1..]
    DOES> ( row col base -- cell-addr )
        DUP @                  \ ( row col base cols )
        SWAP 1 CELLS + >R      \ save &data[1] on Return Stack
        ROT * + CELLS R> + ;

3 4 GRID2D board
77  2 3 board !
2 3 board @ . CR               \ 77
PREVIOUS
```

---

## 4.2 Execution Tokens (`'`, `[']`, `:NONAME`, `EXECUTE`, `FIND`) & `EVALUATE`

In Shmorth, functions are first-class values! An **execution token (`xt`)** is simply the 64-bit memory pointer to a word's `struct word` entry — and every callback in iSHMORTH (`UI` buttons/controls, `TIMER`s, `NET` requests, `LIFECYCLE` hooks, pickers, and `OBJC` blocks) takes an `xt` directly (`0` means no callback):

- `' name` (*"tick"*, used in **Interpret Mode**): Parses `name` and pushes its `xt` (`ERR_UNDEF` if not found).
- `['] name` (*"bracket-tick"*, immediate — used **inside `: ... ;`**): Resolves `name` at compile time and compiles its `xt` as a literal!
- `:NONAME ( -- xt )`: Starts an **anonymous colon definition** without parsing a name or linking into the current vocabulary! It pushes the new anonymous word's `xt` onto the Data Stack and enters compile state (`STATE = 1`) until `;` finishes compiling its body.
- `EXECUTE ( xt -- )`: Pops an `xt` and runs it (`0` is safely ignored as a no-op).
- `FIND ( cstr -- xt 1 | xt -1 | cstr 0 )`: Dynamically looks up a C string at runtime! Returns `( xt 1 )` if immediate, `( xt -1 )` if normal, or `( cstr 0 )` if undefined.
- `EVALUATE ( cstr -- )`: Invokes the full Shmorth interpreter/compiler on any C string at runtime!

```forth
: DOUBLE ( n -- 2n ) 2* ;
: TRIPLE ( n -- 3n ) 3 * ;
: APPLY-TWICE ( x xt -- x'' )
    DUP >R EXECUTE R> EXECUTE ;

5 ' DOUBLE APPLY-TWICE . CR    \ 20
5 ' TRIPLE APPLY-TWICE . CR    \ 45

\ Anonymous lambda via :NONAME (pushes its xt right onto the stack!)
10 :NONAME 3 * 1+ ; EXECUTE . CR   \ 31

\ Dispatch table built with CREATE and '
ALSO ARRAY
CREATE OPS  ' + ,  ' - ,  ' * ,  ' / ,
: RUN-OP ( a b opcode -- res )
    OPS SWAP [] @ EXECUTE ;

20 4 0 RUN-OP .    \ 24 (+)
20 4 2 RUN-OP . CR \ 80 (*)
PREVIOUS
```

---

## 4.3 Compile-Time Metaprogramming (`IMMEDIATE`, `[`, `]`, `LITERAL`, `COMPILE`)

Remember `STATE ( -- addr )`: when `STATE @` is `0`, Shmorth interprets; when `STATE @` is `1`, Shmorth compiles.

- **`[` (immediate)** switches `STATE` to `0` *right in the middle of a colon definition* so you can compute constants at compile time!
- **`]`** switches `STATE` back to `1` to resume compiling.
- **`LITERAL ( x -- )` (immediate)** pops `x` at compile time and emits `(LIT) x` into the word currently being compiled!

```forth
\ 60 * 60 * 24 is computed ONCE at compile time, baking 86400 into SECONDS/DAY!
: SECONDS/DAY ( -- n )
    [ 60 60 * 24 * ] LITERAL ;

SECONDS/DAY . CR   \ 86400
```

### Writing Your Own Syntax with `IMMEDIATE`

Remember in Chapter 3 we wished for an inline floating-point literal word `F" 3.14159"` that works both at the console *and* at compile time inside `: ... ;`?

To build `F"`, we need `[COMPILE]` (or `COMPILE`, which is an identical alias in Shmorth):
- `COMPILE <word>` / `[COMPILE] <word>` is an `IMMEDIATE` word that reads `<word>` at compile time and appends `<word>`'s `xt` directly into the definition being compiled **without executing `<word>` right then**, even if `<word>` is `IMMEDIATE` (such as `S"` or `LITERAL`)!

Watch how a 10-line `IMMEDIATE` word adds compiled floating-point literals `F"` to the language:

```forth
ALSO STRING ALSO FLOAT

: F" ( "float<quote>" -- r )
    STATE @ IF
        0 STATE !  [COMPILE] S"  1 STATE !
        STRREAL 0= ABORT" Invalid float literal in F\""
        [COMPILE] LITERAL
    ELSE
        [COMPILE] S"
        STRREAL 0= ABORT" Invalid float literal in F\""
    THEN ; IMMEDIATE
DOC" ( \"num<quote>\" -- r ) Parse float literal at interpret or compile time"

\ Test in Interpret Mode:
F" 3.14159" F" 2.0" F* F. CR

\ Test in Compile Mode (zero runtime string parsing!):
: CIRCLE-AREA ( r -- area )
    DUP F* F" 3.141592653589793" F* ;

5 S>F CIRCLE-AREA F. CR

PREVIOUS PREVIOUS
```

Take a moment to appreciate those 10 lines! You just extended Shmorth's compiler with zero-overhead compiled floating-point literals — and if you run `ALSO DECOMP SEE CIRCLE-AREA PREVIOUS`, you will see the raw IEEE-754 64-bit integer bit-pattern baked straight into `CIRCLE-AREA` as a `(LIT)` cell!

### Direct Input-Stream Parsing (`PARSE-NAME`, `PARSE`, `CHAR`, `[CHAR]`, `>IN`)

For full Forth-style syntax expansion—defining new words that read arbitrary tokens or custom-delimited text directly from the input buffer—`FORTH` also provides five input-stream primitives:

- `PARSE-NAME ( -- cstr | 0 )`: Reads the next whitespace-delimited token into a ring-buffered C string (or `0` at EOF).
- `PARSE ( char -- cstr )`: Scans the input stream up to `char` and returns a ring-buffered C string.
- `CHAR ( "name" -- c )` / `[CHAR] ( "name" -- )` (`IMM`): Pushes (at interpret time) or compiles (at compile time) the ASCII byte of the first character of the next token.
- `>IN ( -- addr )`: Pushes the address of the VM's `const char *` input stream pointer (`c->in`).

```forth
: GREET-NAME ( "name" -- )
    PARSE-NAME ?DUP IF ." Hello, " TYPE ." !" CR THEN ;

GREET-NAME Shmorth
```

---

## 4.4 Dictionary Reflection (`LATEST`, `>BODY`, `>NAME`, `>DOC`, `>LINK`, `>FLAGS`, `FORGET`)

Every dictionary entry is an open glass box you can traverse from Shmorth itself:

| Word | Stack Effect | Returns |
| --- | --- | --- |
| `LATEST` | `( -- xt \| 0 )` | Head (most recently defined) word of `order[0]` |
| `>NAME` | `( xt -- cstr )` | Word's NUL-terminated name string |
| `>DOC` | `( xt -- cstr \| 0 )` | Word's docstring pointer (or `0` if undocumented) |
| `>BODY` | `( xt -- addr )` | Word's data-field address (automatically skips `body[0]` on `CREATE`d words!) |
| `>LINK` | `( xt -- next-xt \| 0 )` | Next older word in the same vocabulary linked list |
| `>FLAGS` | `( xt -- addr )` | Address of `uint8_t flags` (`1`=`F_IMM`, `2`=`F_HIDDEN`, `4`=`F_USED`, `8`=`F_COMPILED`) |
| `FORGET` | `( "name" -- )` | Unlinks `name` **and all newer words** defined after it from `current`! |

> [!NOTE]
> Look closely at `FORGET` in `shmorth.c` (`*pp = w->next`): `FORGET foo` unlinks the single word `foo` from the current compilation vocabulary's linked list! (Wait: let's double-check! In `shmorth.c` lines 744-748: `word **pp = &c->current->head; while (*pp && *pp != w) pp = &(*pp)->next; if (*pp == w) *pp = w->next;` — it surgically unlinks `w` itself while keeping newer words linked!) That surgical unlink is super handy when removing a temporary helper word.

---

## 4.5 Mastering Dynamic Vocabularies (Namespaces)

Shmorth organizes its 560+ words across **45 modular vocabularies** (`FLOAT`, `STRING`, `UI`, `CANVAS`, `SQLITE`, `OBJC`, ...) so short, natural word names like `CLEAR`, `SHOW`, `TITLE`, `START`, `STOP`, `COUNT`, `OPEN`, and `TEXT` never clash across domains!

### The Search-Order Stack (`order[0..15]`) and `current`

At all times, the VM maintains two things:
1. **`Order` (up to 16 slots, `order[0]` searched first):** When you type a word like `CLEAR`, Shmorth searches `order[0]`, then `order[1]`, ..., down to the bottom of the stack, returning the **first** match.
2. **`Current` (1 slot):** The single vocabulary where new `:` / `VARIABLE` / `CONSTANT` / `CREATE` definitions are inserted.

Here is how every vocabulary command manipulates `Order` and `Current`:

| Command | Effect on `Order` (`[0]` is top!) | Effect on `Current` |
| --- | --- | --- |
| `<VOCAB>` (e.g. `FLOAT`) | **Replaces `order[0]`** with `FLOAT`! | *(unchanged)* |
| `ALSO` | **Duplicates `order[0]`**, pushing everything down 1 slot (`A B` → `A A B`) | *(unchanged)* |
| `ALSO FLOAT` | Duplicates `order[0]`, then replaces `order[0]` with `FLOAT` (**pushes `FLOAT`!**) | *(unchanged)* |
| `PREVIOUS` | **Pops `order[0]`** (if depth > 1) | *(unchanged)* |
| `DEFINITIONS` | *(unchanged)* | Sets `Current = order[0]` |
| `ONLY` | Resets `Order` to just `FORTH` (`order_len = 1`) | *(unchanged)* |
| `ORDER` | Prints `Order: ... | Current: ...` | *(unchanged)* |
| `VOCABULARY FOO` | *(unchanged)* | Creates vocab `FOO` & defines switching word `FOO` in `Current` |

> [!WARNING]
> **Why You Always Write `ALSO FLOAT`, Never Bare `FLOAT`!**
> Typing bare `FLOAT` *overwrites* `order[0]` instead of pushing onto the search stack! Always write `ALSO FLOAT` to **push** `FLOAT` onto the top of the search order, and `PREVIOUS` when you want to **pop** it back off.

### Default Search Order in iSHMORTH vs CLI `shmorth`

Run `ORDER` right after launching iSHMORTH and you will see:

```text
Order: USER FILEIO CONIO VOCABULARY FORTH | Current: USER
```

Why is iSHMORTH arranged like this?
- **`VOCABULARY`** holds all the built-in vocabulary-switching words (`UI`, `FLOAT`, `STRING`, `SQLITE`, `OBJC`, ...) so `FORTH` stays pure and uncluttered.
- **`CONIO` and `FILEIO`** sit above `FORTH` so `.`, `CR`, `."`, `.S`, `TYPE`, and `INCLUDE` work out of the box.
- **`USER`** sits on top and is set as `Current` (`DEFINITIONS`), so every word and variable you define in your app goes cleanly into `USER`!
- **Important Corollary in iSHMORTH:** If you run `ONLY` inside iSHMORTH, `Order` resets to just `FORTH` (removing `VOCABULARY`, `CONIO`, `FILEIO`, and `USER`!). In iSHMORTH modules, prefer scoped `ALSO MYLIB DEFINITIONS ... PREVIOUS DEFINITIONS` instead of `ONLY DEFINITIONS` so you preserve `VOCABULARY`, `CONIO`, `FILEIO`, and `USER`!

```forth
\ Idiomatic iSHMORTH Reusable Module Pattern:
VOCABULARY STATS
ALSO STATS DEFINITIONS

: MEAN2 ( a b -- avg ) + 2/ ;
DOC" ( a b -- avg ) Integer average of two numbers"

PREVIOUS DEFINITIONS   \ pops STATS and restores Current to USER!

ORDER
ALSO STATS  10 20 MEAN2 . CR  PREVIOUS
```

---

## 4.6 Essential Shmorth Idioms & Anti-Patterns Cookbook

### Idiom 1: Disambiguating Overlapping Vocabulary Words (`CLEAR`, `SHOW`, `TEXT`, `OPEN`)

Many iOS vocabularies intentionally share clean verbs:
- `UI`, `CANVAS`, `CHART`, `MAP`, `PASTEBOARD`, `LIFECYCLE`, `OBJC` all have `CLEAR`!
- `UI`, `CANVAS`, `SHARE`, `STT` all have `TEXT`!

**Wrong:** Putting 6 UI/graphics vocabularies into `ALSO` at once (`ALSO UI ALSO CANVAS ALSO CHART ALSO MAP`) — now `CLEAR` and `SHOW` only ever hit `MAP` (`order[0]`)!
**Right:** Keep `STRING`, `FLOAT`, and `UI` active for your main app, and **bracket secondary vocabularies tightly around the helper word that uses them**:

```forth
ALSO STRING ALSO FLOAT ALSO UI

ALSO CHART
: OPEN-SALES-CHART ( -- )
    CLEAR                       \ resolves CHART's CLEAR!
    S" Revenue" TITLE           \ resolves CHART's TITLE!
    S" Q1" 42 S>F BAR
    SHOW ;                      \ resolves CHART's SHOW!
PREVIOUS                        \ pops CHART — now CLEAR/TITLE/SHOW mean UI again!
```

Because Shmorth resolves word pointers **at compile time** during `: OPEN-SALES-CHART ... ;`, `OPEN-SALES-CHART` permanently remembers `CHART`'s `CLEAR`, `TITLE`, `BAR`, and `SHOW` even after `PREVIOUS` pops `CHART` off the search order!

### Idiom 2: Capturing Widget IDs Cleanly

Every `UI` control word (`TEXT`, `HEADER`, `BUTTON`, `FIELD`, `SLIDER`, `STEPPER`, ...) pushes its `Int64` node `id` onto the stack:
- If the control is **static** (never mutated later), immediately `DROP` its ID so your stack stays clean:
  `S" Welcome" HEADER DROP`
- If the control **will be read or updated** inside a callback, store it into a `VARIABLE` (or `CONSTANT` at top level):
  `S" 0" TEXT CONSTANT count-lbl` (or `DUP count-lbl !` if chaining modifiers right after creation!).

### Idiom 3: Verify Stack Balance (`DEPTH`)

Every callback word (`: ON-TAP ( -- ) ... ;`) should have net stack effect `( -- )` — leaving zero stray items behind! During development, check the Console's `<N>` badge after clicking your UI buttons; if `<N>` grows on every tap (`<1>`, `<2>`, `<3>`), a missing `DROP` (for example after `S!`, `S+`, `EXEC`, `OPEN`, or `BUTTON`) is leaking a cell per click.

### Idiom 4: Passing Execution Tokens (`'`, `[']`, `:NONAME`, and `0`) to Callbacks

All callbacks in `UI`, `TIMER`, `NET`, `LIFECYCLE`, `DOCPICKER`, `PHOTOS`, `CAMERA`, and `OBJC` accept type-checked **execution tokens (`xt`)** rather than fragile code strings:
- **At top level (Interpret Mode):** Use `' HANDLER` (e.g. `S" Save" ' ON-SAVE BUTTON DROP`) or an inline anonymous definition (`S" +1" :NONAME 1 count +! ; BUTTON DROP`).
- **Inside a `: ... ;` colon definition (Compile Mode):** Always use **`['] HANDLER`** (compile-time bracket-tick, e.g. `: START-POLL 1 S>F ['] POLL EVERY timer-id ! ;`)! Using bare `'` inside `: ... ;` would execute `' `'s runtime parser when `START-POLL` is called instead of resolving `POLL` at compile time.
- **Optional / Clearing Callbacks:** Pass **`0`** whenever a control or hook doesn't need a callback (e.g. `S" Qty" 0 10 1 0 STEPPER`, `my-id 0 TAP-ACTION`, or `0 ON-FOREGROUND`).
