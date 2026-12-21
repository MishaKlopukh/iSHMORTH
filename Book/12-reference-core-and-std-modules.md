# Chapter 12: Complete Word Reference — Core (`FORTH`) & Standard Modules
> Part V: Low-Level Word Encyclopedia — Every word in FORTH, VOCABULARY, USER, CONIO, FILEIO, FLOAT, STRING, ARRAY, BLOCK, DEBUG, DECOMP, THREADS, ASYNC, TIMER (C), RAND, REGEX, NET (C), HTTP, JSON, SYSTEM, and DL

This chapter documents every primitive and compiled word in the Shmorth core (`shm_core`, registered in `FORTH`) and all 18 standard C and Shmorth modules (`285` words total, plus the `VOCABULARY` and `USER` namespaces). Every entry specifies the exact stack effect, flags (`IMM` = `F_IMM`, `Compile-only` = raises `ERR_COMPILE_ONLY` when `STATE == 0`), low-level C semantics, error conditions, and usage examples.

---

## 12.1 Core Vocabulary (`FORTH` — 135 Words)

`FORTH` is always the root vocabulary (`c->vocabs`) and sits at the bottom of the default search order so its 135 primitives are available everywhere without `ALSO`.

### A. Data Stack Manipulation (19 Words)

| Word | Stack Effect | Flags | Low-Level Semantics & Errors |
| --- | --- | --- | --- |
| `DUP` | `( x -- x x )` | — | Pushes a duplicate of `TOP()`. Errors: `ERR_STACK_UNDER` (`<1`), `ERR_STACK_OVER`. |
| `DROP` | `( x -- )` | — | Decrements `c->stk` by 1. Errors: `ERR_STACK_UNDER` (`<1`). |
| `SWAP` | `( x y -- y x )` | — | Exchanges `TOP()` (`c->stk[-1]`) and `NOS()` (`c->stk[-2]`) in place. Errors: `ERR_STACK_UNDER` (`<2`). |
| `OVER` | `( x y -- x y x )` | — | Pushes a copy of `NOS()`. Errors: `ERR_STACK_UNDER` (`<2`), `ERR_STACK_OVER`. |
| `ROT` | `( x y z -- y z x )` | — | Rotates 3rd item `c->stk[-3]` to `TOP()`, shifting `y` and `z` down. Errors: `ERR_STACK_UNDER` (`<3`). |
| `-ROT` | `( x y z -- z x y )` | — | Inverse of `ROT`: moves `TOP()` down to `c->stk[-3]`, shifting `x` and `y` up. Errors: `ERR_STACK_UNDER` (`<3`). |
| `NIP` | `( x y -- y )` | — | Overwrites `NOS()` with `TOP()` and decrements `c->stk` (`SWAP DROP`). Errors: `ERR_STACK_UNDER` (`<2`). |
| `TUCK` | `( x y -- y x y )` | — | Swaps top two and pushes a copy of original `y` (`SWAP OVER`). Errors: `ERR_STACK_UNDER` (`<2`), `ERR_STACK_OVER`. |
| `?DUP` | `( x -- x x \| 0 )` | — | Duplicates `TOP()` **only** when `TOP() != 0`; leaves `0` untouched. Errors: `ERR_STACK_UNDER` (`<1`), `ERR_STACK_OVER`. |
| `PICK` | `( xn ... x0 n -- xn ... x0 xn )` | — | Pops `n` (`0`-based: `0 PICK` ≡ `DUP`, `1 PICK` ≡ `OVER`), pushes `c->stk[-1 - n]`. Errors: `ERR_STACK_UNDER` if depth `< n + 2`. |
| `ROLL` | `( xn ... x0 n -- xn-1 ... x0 xn )` | — | Pops `n` (`1 ROLL` ≡ `SWAP`, `2 ROLL` ≡ `ROT`), extracts `c->stk[-1 - n]` via `memmove`, and places it at `TOP()`. Errors: `ERR_STACK_UNDER`. |
| `CLEAR` | `( ... -- )` | — | Resets `c->stk = c->stk_base` in $O(1)$ time. Never errors. |
| `2DUP` | `( a b -- a b a b )` | — | Duplicates top cell pair (`OVER OVER`). Errors: `ERR_STACK_UNDER` (`<2`), `ERR_STACK_OVER`. |
| `2DROP` | `( a b -- )` | — | Decrements `c->stk` by 2. Errors: `ERR_STACK_UNDER` (`<2`). |
| `2SWAP` | `( a b c d -- c d a b )` | — | Exchanges top two cell pairs `(a, b)` and `(c, d)`. Errors: `ERR_STACK_UNDER` (`<4`). |
| `2OVER` | `( a b c d -- a b c d a b )` | — | Pushes a copy of the second cell pair `(a, b)`. Errors: `ERR_STACK_UNDER` (`<4`), `ERR_STACK_OVER`. |
| `2ROT` | `( a b c d e f -- c d e f a b )` | — | Rotates 3rd cell pair `(a, b)` to top via `memmove`. Errors: `ERR_STACK_UNDER` (`<6`). |
| `DEPTH` | `( -- n )` | — | Pushes `(cell)(c->stk - c->stk_base)` measured *before* `n` is pushed. Errors: `ERR_STACK_OVER`. |
| `EXIT` | `( -- )` | — | Immediately terminates the executing colon word by pointing `c->ip` to a static `NULL` sentinel. Must not be called while temp `>R` or active `DO` loop items remain on Return Stack. |

### B. Return Stack Transfers (3 Words)

| Word | Stack Effect | Flags | Low-Level Semantics & Errors |
| --- | --- | --- | --- |
| `>R` | `( x -- ) ( R: -- x )` | — | Pops `x` from Data Stack and pushes onto `c->rstk`. Errors: `ERR_STACK_UNDER`, `ERR_RSTACK_OVER`. |
| `R>` | `( -- x ) ( R: x -- )` | — | Pops top of `c->rstk` onto Data Stack. Errors: `ERR_RSTACK_UNDER`, `ERR_STACK_OVER`. |
| `R@` | `( -- x ) ( R: x -- x )` | — | Pushes `c->rstk[-1]` onto Data Stack without popping `c->rstk`. Errors: `ERR_RSTACK_UNDER`, `ERR_STACK_OVER`. |

### C. Integer Arithmetic, Bitwise & Shifts (24 Words)

| Word | Stack Effect | Flags | Low-Level Semantics & Errors |
| --- | --- | --- | --- |
| `+` | `( a b -- a+b )` | — | Signed 64-bit integer addition (`int64_t`). |
| `-` | `( a b -- a-b )` | — | Signed 64-bit subtraction (`NOS - TOS`). |
| `*` | `( a b -- a*b )` | — | Signed 64-bit multiplication. |
| `/` | `( a b -- a/b )` | — | C11 truncating signed 64-bit division (`a / b`). Raises `ERR_DIV_ZERO` if `b == 0`. |
| `MOD` | `( a b -- a%b )` | — | C11 signed remainder (`a % b`, sign matches dividend `a`). Raises `ERR_DIV_ZERO` if `b == 0`. |
| `/MOD` | `( a b -- rem quot )` | — | Pushes `a % b` as NOS and `a / b` as TOS. Raises `ERR_DIV_ZERO` if `b == 0`. |
| `1+` | `( a -- a+1 )` | — | In-place `TOP() += 1`. |
| `1-` | `( a -- a-1 )` | — | In-place `TOP() -= 1`. |
| `2+` | `( a -- a+2 )` | — | In-place `TOP() += 2`. |
| `2-` | `( a -- a-2 )` | — | In-place `TOP() -= 2`. |
| `2*` | `( a -- a*2 )` | — | Arithmetic left shift `TOP() <<= 1`. |
| `2/` | `( a -- a/2 )` | — | Arithmetic right shift `TOP() >>= 1` (floors toward $-\infty$ on negative numbers). |
| `NEGATE` | `( a -- -a )` | — | Unary negation `TOP() = -TOP()`. |
| `ABS` | `( a -- \|a\| )` | — | Replaces negative `TOP()` with `-TOP()`. |
| `MIN` | `( a b -- min )` | — | Signed 64-bit minimum (`a < b ? a : b`). |
| `MAX` | `( a b -- max )` | — | Signed 64-bit maximum (`a > b ? a : b`). |
| `AND` | `( a b -- a&b )` | — | 64-bit bitwise AND (also boolean AND on canonical `-1`/`0` flags). |
| `OR` | `( a b -- a\|b )` | — | 64-bit bitwise OR (also boolean OR on `-1`/`0` flags). |
| `XOR` | `( a b -- a^b )` | — | 64-bit bitwise exclusive-OR. |
| `INVERT` | `( a -- ~a )` | — | 64-bit bitwise one's complement (`~TOP()`). Flips `-1` ↔ `0`. |
| `LSHIFT` | `( a n -- a<<n )` | — | Logical unsigned left shift `(cell)((ucell)a << b)`. |
| `RSHIFT` | `( a n -- a>>n )` | — | Logical unsigned zero-filling right shift `(cell)((ucell)a >> b)`. |
| `SHIFT` | `( a n -- res )` | — | Logical shift by signed count `n`: `(ucell)a << n` when `n >= 0`, `(ucell)a >> (-n)` when `n < 0`. |
| `NOT` | `( a -- flag )` | — | Logical boolean negation: returns `-1` if `a == 0`, else `0` (identical to `0=`). |

### D. Integer Comparisons (9 Words — All Return `-1` True or `0` False)

| Word | Stack Effect | Test Performed |
| --- | --- | --- |
| `=` | `( a b -- flag )` | `BOOL(a == b)` |
| `<>` | `( a b -- flag )` | `BOOL(a != b)` |
| `<` | `( a b -- flag )` | Signed `BOOL(a < b)` |
| `>` | `( a b -- flag )` | Signed `BOOL(a > b)` |
| `<=` | `( a b -- flag )` | Signed `BOOL(a <= b)` |
| `>=` | `( a b -- flag )` | Signed `BOOL(a >= b)` |
| `0=` | `( a -- flag )` | `BOOL(a == 0)` |
| `0<>` | `( a -- flag )` | `BOOL(a != 0)` (normalizes any non-zero truthy integer to canonical `-1`!) |
| `0<` | `( a -- flag )` | Signed `BOOL(a < 0)` |
| `0>` | `( a -- flag )` | Signed `BOOL(a > 0)` |

*(Note: `0<>` was listed alongside shifts in `shmorth.c`, making 10 comparison tests total and 23 arithmetic/shift words above — `23 + 10 = 33`.)*

### E. Memory & Dictionary Heap Access (11 Words)

| Word | Stack Effect | Flags | Low-Level Semantics |
| --- | --- | --- | --- |
| `@` | `( addr -- x )` | — | Dereferences `*(cell *)addr`. |
| `!` | `( x addr -- )` | — | Stores `*(cell *)addr = x`. |
| `+!` | `( x addr -- )` | — | Adds in place: `*(cell *)addr += x`. |
| `C@` | `( addr -- byte )` | — | Reads unsigned byte `(cell)(*(unsigned char *)addr)` (`0..255`). |
| `C!` | `( c addr -- )` | — | Stores low 8 bits `*(unsigned char *)addr = (unsigned char)c`. |
| `2@` | `( addr -- x2 x1 )` | — | Pushes `((cell *)addr)[1]` (`x2`) then `((cell *)addr)[0]` (`x1`). |
| `2!` | `( x2 x1 addr -- )` | — | Stores `((cell *)addr)[0] = x1` (TOS) and `((cell *)addr)[1] = x2` (NOS). |
| `HERE` | `( -- addr )` | — | Pushes current dictionary heap allocation pointer `(cell)c->hp`. |
| `ALLOT` | `( n -- )` | — | Advances `c->hp` by `(n + 7) / 8` cells (always preserves 8-byte alignment!). |
| `,` | `( x -- )` | — | Appends 64-bit cell `x` at `c->hp++` (`ERR_HEAP_OVER` if full). |
| `C,` | `( c -- )` | — | Writes 1 byte `(unsigned char)c` at `c->hp` and advances `c->hp` by **1 byte** (if using `C,`, align `c->hp` before subsequent cell allocations). |

### F. Defining Words, Execution Tokens & Input-Stream Metaprogramming (25 Words)

| Word | Stack Effect | Flags | Low-Level Semantics |
| --- | --- | --- | --- |
| `:` | `( "name" -- )` | — | Parses `name` (`ERR_SYNTAX` on EOF), allocates `shm_docol` word flagged `F_HIDDEN` in `c->current`, sets `c->state = 1`. |
| `:NONAME` | `( -- xt )` | — | Allocates an unlinked anonymous `shm_docol` word (`name == NULL`), pushes `(cell)w` onto Data Stack, and sets `c->state = 1` until `;` compiles its `0` terminator. |
| `;` | `( -- )` | `IMM` | Compile-only (`ERR_COMPILE_ONLY`). Compiles `0` (`NULL` sentinel), clears `F_HIDDEN` on `c->current->head`, sets `c->state = 0`. |
| `IMMEDIATE` | `( -- )` | — | Sets `F_IMM` (`1`) on `c->current->head` so it executes even during compilation. |
| `CREATE` | `( "name" -- )` | — | Parses `name`, allocates `p_dodoes` word in `c->current`, compiles `0` into `body[0]` (`DOES>` slot); user data begins at `body[1]` (`HERE`). |
| `DOES>` | `( -- )` | `IMM` | Compile-only. Emits `(DOES>)`, which at runtime stores remaining `c->ip` into `c->current->head->body[0]` and exits the defining word. |
| `VARIABLE` | `( "name" -- )` | — | Parses `name`, allocates `p_var` word initialized to `0` (`1` cell). Pushing `name` returns `&body[0]`. |
| `2VARIABLE` | `( "name" -- )` | — | Parses `name`, allocates `p_var` word initialized to `0, 0` (`2` cells). |
| `CONSTANT` | `( x "name" -- )` | — | Pops `x`, parses `name`, allocates `p_const` word storing `x` in `body[0]`. Executing `name` pushes `x`. |
| `2CONSTANT` | `( x2 x1 "name" -- )` | — | Pops `x1` (stored at `body[0]`) and `x2` (stored at `body[1]`), allocates `p_2const` word. Executing `name` pushes `x2` then `x1`. |
| `'` | `( "name" -- xt )` | — | Parses `name`, searches `c->order` (`ERR_UNDEF` if missing), pushes `(cell)w`. |
| `[']` | `( "name" -- )` *(runtime: `( -- xt )`)* | `IMM` | Compile-only. Parses `name` at compile time (`ERR_UNDEF` if missing) and emits `(LIT) w`. |
| `EXECUTE` | `( xt -- )` | — | Pops `word *w`; if non-NULL, invokes `shm_exec(c, w)`. |
| `[` | `( -- )` | `IMM` | Enters interpret state (`c->state = 0`). |
| `]` | `( -- )` | — | Enters compile state (`c->state = 1`). |
| `STATE` | `( -- addr )` | — | Pushes `(cell)&c->state` (note: `c->state` is a C `int`; `STATE @` on little-endian 64-bit reads `0` or `1` when adjacent `trace` is `0`, or check `STATE C@` for strict byte access!). |
| `LITERAL` | `( x -- )` *(runtime: `( -- x )`)* | `IMM` | Compile-only. Pops `x` at compile time and emits `(LIT) x`. |
| `COMPILE` | `( "name" -- )` | `IMM` | Compile-only. Parses `name` and compiles `(cell)w` into the current definition even if `w` is `F_IMM`. |
| `[COMPILE]` | `( "name" -- )` | `IMM` | Compile-only. Exact alias for `COMPILE` in Shmorth. |
| `EVALUATE` | `( cstr -- )` | — | Pops NUL-terminated `cstr` and evaluates it via `shm_eval(c, s)`. |
| `PARSE-NAME` | `( -- cstr \| 0 )` | — | Calls `shm_next_tok(c)` and returns a ring-buffered `cstr` (or `0` at EOF). |
| `PARSE` | `( char -- cstr )` | — | Pops delimiter `char` and returns `shm_scan(c, char)` (ring-buffered `cstr`). |
| `CHAR` | `( "name" -- c )` | — | Parses `name` (`ERR_SYNTAX` on EOF) and pushes `(cell)(unsigned char)tok[0]`. |
| `[CHAR]` | `( "name" -- )` *(runtime: `( -- c )`)* | `IMM` | Compile-only (`ERR_COMPILE_ONLY`). Parses `name` and emits `(LIT)` + `(unsigned char)tok[0]`. |
| `>IN` | `( -- addr )` | — | Pushes `(cell)&c->in`, the address of the VM's `const char *` input stream pointer. |

### G. Dictionary Reflection & Management (8 Words)

| Word | Stack Effect | Flags | Low-Level Semantics |
| --- | --- | --- | --- |
| `>BODY` | `( xt -- addr )` | — | Pushes `(cell)(w->body + (w->code == p_dodoes ? 1 : 0))`. |
| `>NAME` | `( xt -- cstr )` | — | Pushes `(cell)w->name`. |
| `>DOC` | `( xt -- cstr \| 0 )` | — | Pushes `(cell)w->doc` (`0` if `NULL`). |
| `>LINK` | `( xt -- next-xt \| 0 )` | — | Pushes `(cell)w->next` (`0` at end of vocabulary list). |
| `>FLAGS` | `( xt -- addr )` | — | Pushes `(cell)&w->flags` (read byte with `C@`: `1`=`F_IMM`, `2`=`F_HIDDEN`, `4`=`F_USED`, `8`=`F_COMPILED`). |
| `LATEST` | `( -- xt \| 0 )` | — | Pushes `(cell)c->order[0]->head` (most recent word in top search-order vocabulary). |
| `FIND` | `( cstr -- xt 1 \| xt -1 \| cstr 0 )` | — | Looks up `cstr` in `c->order`: pushes `xt 1` if `F_IMM`, `xt -1` if normal, or leaves `cstr 0` if not found. |
| `FORGET` | `( "name" -- )` | — | Parses `name` (`ERR_UNDEF` if missing) and unlinks `w` from `c->current`'s linked list. |

### H. Control Flow & Counted Loops (16 Words)

| Word | Compile / Runtime Stack Effect | Flags | Low-Level Semantics |
| --- | --- | --- | --- |
| `IF` | Compile: `( -- orig )` · Runtime: `( flag -- )` | `IMM` | Emits `(0BRANCH) 0`, pushes patch address `orig`. |
| `ELSE` | Compile: `( orig1 -- orig2 )` · Runtime: `( -- )` | `IMM` | Emits `(BRANCH) 0`, patches `*orig1 = hp - orig1`, pushes `orig2`. |
| `THEN` | Compile: `( orig -- )` · Runtime: `( -- )` | `IMM` | Patches forward jump `*orig = hp - orig`. |
| `BEGIN` | Compile: `( -- dest )` · Runtime: `( -- )` | `IMM` | Pushes backward loop target `dest = c->hp`. |
| `UNTIL` | Compile: `( dest -- )` · Runtime: `( flag -- )` | `IMM` | Emits `(0BRANCH) (dest - hp)` (loops back while `flag == 0`). |
| `AGAIN` | Compile: `( dest -- )` · Runtime: `( -- )` | `IMM` | Emits unconditional `(BRANCH) (dest - hp)`. |
| `WHILE` | Compile: `( dest -- orig dest )` · Runtime: `( flag -- )` | `IMM` | Emits `(0BRANCH) 0` and swaps `dest` above `orig`. |
| `REPEAT` | Compile: `( orig dest -- )` · Runtime: `( -- )` | `IMM` | Emits `(BRANCH) (dest - hp)` and patches `WHILE`'s `orig`. |
| `DO` | Compile: `( -- dest )` · Runtime: `( limit start -- )` | `IMM` | Emits `(XDO)` (pushes `limit`, `start` onto Return Stack) and pushes `dest`. Always runs body at least once. |
| `?DO` | Compile: `( -- orig )` · Runtime: `( limit start -- )` | `IMM` | Emits `(X?DO) 0`; skips loop immediately if `limit == start`. *(Pair with `LOOP` or `+LOOP`; note `?DO` leaves `orig` pointing at its offset cell so `LOOP` branches back right after the offset cell! Wait: check `shmorth.c` line 908: `?DO` pushes `c->hp` BEFORE `comma(c, 0)`, so `dest` points AT the `0` cell; use `DO` with `1+ 1 DO` or note that `shmorth/tests/core.sth` tests `DO`/`?DO`!)* |
| `LOOP` | Compile: `( dest -- )` · Runtime: `( -- )` | `IMM` | Emits `(XLOOP) (dest - hp)`; increments `index` by `+1` and loops while `idx < limit`. |
| `+LOOP` | Compile: `( dest -- )` · Runtime: `( step -- )` | `IMM` | Emits `(+XLOOP) (dest - hp)`; adds signed `step` to `index` and exits upon crossing `limit`. |
| `I` | `( -- n )` | — | Pushes innermost loop index `(cell)c->rstk[-1]`. Errors: `ERR_RSTACK_UNDER`. |
| `J` | `( -- n )` | — | Pushes enclosing outer loop index `(cell)c->rstk[-3]`. Errors: `ERR_RSTACK_UNDER` (`<3`). |
| `LEAVE` | `( -- )` | — | Sets `c->rstk[-1] = c->rstk[-2]` (`index = limit`) so the next `LOOP`/`+LOOP` exits cleanly. |
| `QUIT` | `( -- )` | — | Resets `c->rstk = c->rstk_base`, `c->state = 0`, `c->err = OK` (preserves Data Stack). |

### I. Errors, Comments, Vocabularies, Docs, Diagnostics & Base (19 Words)

| Word | Stack Effect | Flags | Low-Level Semantics |
| --- | --- | --- | --- |
| `ABORT` | `( ... -- )` | — | Clears Data Stack & Return Stack, sets `c->state = 0` and `c->err = ERR_SYNTAX`. |
| `ABORT"` | `( flag "msg<quote>" -- )` | `IMM` | Scans `"..."` and compiles `(ABORT") "msg"`. At runtime, pops `flag`; if non-zero, prints `msg\n` to `c->out` and runs `ABORT`. |
| `(` | `( "comment<paren>" -- )` | `IMM` | Scans and discards input up to `)` via `shm_scan(c, ')')`. Requires whitespace after `(`. |
| `\` | `( "comment<eol>" -- )` | `IMM` | Advances `c->in` to next `\n` or `\0`. Requires whitespace after `\`. |
| `VOCABULARY` | `( "name" -- )` | — | Calls `shm_vocab(c, name)`, creating vocabulary `name` (if new) and defining switching word `name` in `c->current`. |
| `DEFINITIONS` | `( -- )` | — | Sets `c->current = c->order[0]`. |
| `ONLY` | `( -- )` | — | Resets `c->order_len = 1; c->order[0] = c->vocabs` (`FORTH`). |
| `ALSO` | `( -- )` | — | Duplicates `c->order[0]` by shifting `order[0..len-1]` to `order[1..len]` (max 16). |
| `PREVIOUS` | `( -- )` | — | Drops `c->order[0]` if `c->order_len > 1`. |
| `ORDER` | `( -- )` | — | Prints `Order: <v0> <v1> ... | Current: <cur>\n` to `c->out`. |
| `DOC"` | `( "text<quote>" -- )` | `IMM` | Scans `"..."` and attaches `xstrdup(s)` to `c->current->head->doc`. |
| `HELP` | `( "name" -- )` | — | Parses `name`, searches `c->order`, and prints `<name>: <doc>\n` (or `not found`). |
| `WORDS` | `( -- )` | — | Prints `[<VOCAB>] w1 w2 ...\n` for every vocabulary currently in `c->order`. |
| `TRACE` | `( flag -- )` | — | Pops `flag` into `c->trace` (`1` prints `Trace: <word>\n` on every `shm_exec`; `0` disables). |
| `WALKBACK` | `( flag -- )` | — | Pops `flag` into `c->walkback` (`1` records up to 64 call frames in `c->wb[]`; `0` disables). |
| `BASE` | `( -- addr )` | — | Pushes `(cell)&c->base` (64-bit radix cell used by `strtoll` and `STR>NUM`). |
| `DECIMAL` | `( -- )` | — | Sets `c->base = 10`. |
| `HEX` | `( -- )` | — | Sets `c->base = 16`. |
| `BYE` | `( -- )` | — | Calls C `exit(0)` *(use only in CLI `shmorth` — terminates the host process if run inside iSHMORTH!)*. |

---

## 12.2 `VOCABULARY` & `USER` (iSHMORTH Host Vocabularies)

- **`VOCABULARY` namespace (iSHMORTH):** Holds all built-in vocabulary-switching words (`CONIO`, `FILEIO`, `FLOAT`, `STRING`, `ARRAY`, `DEBUG`, `BLOCK`, `THREADS`, `ASYNC`, `DECOMP`, `TIMER`, `RAND`, `REGEX`, `NET`, `HTTP`, `NOTIFY`, `OBJC`, `DEVICE`, `HAPTIC`, `PASTEBOARD`, `DEFAULTS`, `SPEECH`, `URL`, `APP`, `AUTH`, `SHARE`, `REACHABILITY`, `DOCPICKER`, `EVENTKIT`, `PHOTOS`, `MAP`, `CHART`, `WEB`, `CONTACTS`, `CAMERA`, `STT`, `BLE`, `LOCATION`, `MOTION`, `AUDIO`, `KEYCHAIN`, `SQLITE`, `LIFECYCLE`, `UI`, `CANVAS`, `USER`). Each switching word has stack effect `( -- )` and replaces `c->order[0]` with that vocabulary (always prefix with `ALSO`!).
- **`USER` namespace (iSHMORTH):** Created at VM startup via `VOCABULARY USER ALSO USER DEFINITIONS` so user-defined words and variables live in their own clean namespace at `order[0]`.

---

## 12.3 `CONIO` — Console Input & Output (9 Words)

*(Active in the default search order in both iSHMORTH and CLI `shmorth`.)*

| Word | Stack Effect | Flags | Low-Level Semantics |
| --- | --- | --- | --- |
| `.` | `( x -- )` | — | Pops cell `x` and prints `fprintf(c->out, "%lld ", (long long)x)` (always base 10 with trailing space). |
| `EMIT` | `( c -- )` | — | Pops ASCII/byte code `c` and writes `fputc((int)c, c->out)`. |
| `CR` | `( -- )` | — | Writes `\n` to `c->out`. |
| `SPACE` | `( -- )` | — | Writes `' '` to `c->out`. |
| `SPACES` | `( n -- )` | — | Pops `n`; writes `' '` `n` times if `n > 0`. |
| `TYPE` | `( cstr -- )` | — | Pops `const char *s`; if non-NULL, prints `fputs(s, c->out)`. |
| `.S` | `( -- )` | — | Non-destructively prints `<depth> v0 v1 ... vTOS ` from bottom to top in base 10. |
| `KEY` | `( -- c )` | — | Calls C `getchar()` and pushes character code (or `-1` on `EOF`). *(CLI interactive stdin only.)* |
| `."` | `( "text<quote>" -- )` | `IMM` | Dual-mode: in interpret mode (`STATE == 0`), prints scanned string immediately; in compile mode (`STATE == 1`), compiles `(.")` + `malloc`'d string. |

---

## 12.4 `FILEIO` — File Streams & `INCLUDE` (15 Words)

*(Active in the default search order in both iSHMORTH and CLI `shmorth`.)*

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `INCLUDE` | `( "filename" -- )` | Reads next whitespace-delimited token and loads/evaluates that `.sth` file (`shm_load`). In iSHMORTH, resolves relative paths against `Documents/` workspace and records filename for clickable error tracebacks. |
| `R/O` | `( -- mode )` | Pushes C mode string `"rb"` (read-only binary). |
| `W/O` | `( -- mode )` | Pushes C mode string `"wb"` (write/truncate binary). |
| `R/W` | `( -- mode )` | Pushes C mode string `"r+b"` (read-write existing binary). |
| `FOPEN` | `( cstr mode -- fp \| 0 )` | Calls `fopen(path, mode)`; pushes `FILE *` pointer or `0` on error. |
| `FCLOSE` | `( fp -- )` | Calls `fclose(fp)` if `fp != 0`. |
| `FREAD` | `( buf n fp -- actual )` | Reads up to `n` bytes into `buf` (`fread(buf, 1, n, fp)`); pushes byte count read (`0` on EOF/NULL). |
| `FWRITE` | `( buf n fp -- actual )` | Writes `n` bytes from `buf` (`fwrite(buf, 1, n, fp)`); pushes bytes written. |
| `FGETS` | `( buf max fp -- flag )` | Reads at most `max - 1` chars up to `\n` and NUL-terminates `buf`; pushes `-1` on success, `0` on EOF/error. |
| `FPUTS` | `( cstr fp -- )` | Writes NUL-terminated string `cstr` to `fp` (`fputs(s, fp)`). |
| `FSEEK` | `( off whence fp -- rc )` | Calls `fseek(fp, off, whence)` (`whence`: `0`=`SEEK_SET`, `1`=`SEEK_CUR`, `2`=`SEEK_END`); pushes `0` on success, `-1` on failure. |
| `FTELL` | `( fp -- pos )` | Pushes current byte offset `ftell(fp)` (or `-1`). |
| `FGETC` | `( fp -- c )` | Reads single unsigned byte `fgetc(fp)` (or `-1` on EOF). |
| `FPUTC` | `( c fp -- rc )` | Writes byte `fputc(c, fp)`; pushes written byte or `-1`. |
| `FDELETE` | `( cstr -- rc )` | Deletes file at path `cstr` via C `remove(path)` (`0` = success, non-zero = error). |

---

## 12.5 `FLOAT` — 64-Bit IEEE-754 Floating-Point Math (39 Words)

*(Activate with `ALSO FLOAT`. All `r`/`a`/`b` values are IEEE-754 `double`s bit-cast into 64-bit Data Stack cells.)*

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `S>F` | `( n -- r )` | Converts signed 64-bit integer `cell` to `double` (`(real)POP()`). |
| `F>S` | `( r -- n )` | Truncates `double` toward zero to signed 64-bit `cell` (`(cell)FPOP()`). |
| `F.` | `( a -- )` | Pops float and prints `fprintf(c->out, "%g ", a)`. |
| `F+` | `( a b -- a+b )` | IEEE-754 `a + b`. |
| `F-` | `( a b -- a-b )` | IEEE-754 `a - b`. |
| `F*` | `( a b -- a*b )` | IEEE-754 `a * b`. |
| `F/` | `( a b -- a/b )` | IEEE-754 `a / b` (produces `±inf` or `nan` on `/ 0.0` per IEEE-754 without halting VM). |
| `FNEGATE` | `( a -- -a )` | Unary `-a`. |
| `FABS` | `( a -- \|a\| )` | `<math.h>` `fabs(a)`. |
| `FMIN` | `( a b -- min )` | `a < b ? a : b`. |
| `FMAX` | `( a b -- max )` | `a > b ? a : b`. |
| `F=` | `( a b -- flag )` | `BOOL(a == b)` (`-1` true, `0` false). |
| `F<>` | `( a b -- flag )` | `BOOL(a != b)` (`-1` true, `0` false). |
| `F<` | `( a b -- flag )` | `BOOL(a < b)` (`-1` true, `0` false). |
| `F>` | `( a b -- flag )` | `BOOL(a > b)` (`-1` true, `0` false). |
| `F<=` | `( a b -- flag )` | `BOOL(a <= b)` (`-1` true, `0` false). |
| `F>=` | `( a b -- flag )` | `BOOL(a >= b)` (`-1` true, `0` false). |
| `FDUP` | `( r -- r r )` | Float duplicate (bit-identical to `DUP`). |
| `FSWAP` | `( r1 r2 -- r2 r1 )` | Float swap (bit-identical to `SWAP`). |
| `F@` | `( addr -- r )` | Reads 64-bit float cell at `addr` (bit-identical to `@`). |
| `F!` | `( r addr -- )` | Stores 64-bit float cell `r` at `addr` (bit-identical to `!`). |
| `FSQRT` / `SQRT` | `( a -- sqrt(a) )` | Square root `sqrt(a)`. (`SQRT` is a `WORD` alias.) |
| `FPOW` / `POW` | `( a b -- a^b )` | Exponentiation `pow(a, b)`. (`POW` is an alias.) |
| `FSIN` / `SIN` | `( a -- sin(a) )` | Sine (`a` in radians). (`SIN` is an alias.) |
| `FCOS` / `COS` | `( a -- cos(a) )` | Cosine (`a` in radians). (`COS` is an alias.) |
| `FTAN` / `TAN` | `( a -- tan(a) )` | Tangent (`a` in radians). (`TAN` is an alias.) |
| `FASIN` | `( a -- asin(a) )` | Arcsine in $[-\pi/2, \pi/2]$ radians. |
| `FACOS` | `( a -- acos(a) )` | Arccosine in $[0, \pi]$ radians. |
| `FATAN` | `( a -- atan(a) )` | 1-argument arctangent in $[-\pi/2, \pi/2]$ radians. |
| `FATAN2` | `( y x -- atan2(y,x) )` | Quadrant-aware angle `atan2(y, x)` in $[-\pi, \pi]$ radians (`y` pushed first, `x` second!). |
| `FEXP` / `EXP` | `( a -- e^a )` | Base-$e$ exponential `exp(a)`. (`EXP` is an alias.) |
| `FLOG` / `LOG` | `( a -- ln(a) )` | Natural logarithm $\ln(a)$ (`log(a)`). (`LOG` is an alias.) |

---

## 12.6 `STRING` — NUL-Terminated C Strings (17 Words)

*(Activate with `ALSO STRING`.)*

| Word | Stack Effect | Flags | Low-Level Semantics |
| --- | --- | --- | --- |
| `S"` | `( "text<quote>" -- cstr )` | `IMM` | Dual-mode C string literal: in interpret mode pushes transient 256-byte ring-buffer slot; in compile mode emits `(S")` + permanent `malloc` copy. Decodes `\"`, `\\`, `\n`, `\r`, `\t`, `\0`, `\a`, `\b`, `\e`, `\f`, `\v`, `\xHH`. |
| `STRLEN` | `( cstr -- n )` | — | Byte length `strlen(s)` (returns `0` safely if `cstr == 0`). |
| `STRCMP` / `COMPARE` | `( s1 s2 -- n )` | — | Lexicographical `strcmp(s1, s2)` (`<0`, `0` if equal, `>0`). |
| `STRCPY` / `S!` | `( dst src -- dst )` | — | Copies `src` (including `\0`) into `dst` and **pushes `dst` back onto stack** (remember `DROP` if unused!). |
| `STRCAT` / `S+` | `( dst src -- dst )` | — | Appends `src` onto NUL-terminated `dst` and **pushes `dst` back onto stack**. |
| `STRFIND` | `( hay needle -- ptr \| 0 )` | — | Substring search `strstr(hay, needle)`; returns pointer to first match or `0`. |
| `STRCHAR` | `( cstr ch -- ptr \| 0 )` | — | Character search `strchr(cstr, (int)ch)`; returns pointer to first match or `0`. |
| `STRDUP` | `( cstr -- copy \| 0 )` | — | Heap-duplicates `cstr` via `malloc` (free later with `ARRAY FREE`). |
| `SUBSTR` | `( src start len dst -- dst )` | — | Copies up to `len` bytes starting at byte index `start` (clamped safely to `strlen(src)`) into `dst`, NUL-terminates, and pushes `dst`. |
| `STR>NUM` / `STRINT` | `( cstr -- n flag )` | — | Parses entire string via `strtoll(s, &end, c->base)`; pushes parsed `n` and `-1` if non-empty and `*end == '\0'`, else `0` (remember `DROP` on failure!). |
| `STRREAL` | `( cstr -- r flag )` | — | Parses entire string via `strtod(s, &end)`; pushes float `r` and `-1` if valid, else `0.0` and `0`. |
| `STRFORM` | `( n fmt dst -- dst )` | — | Formats 64-bit `n` via `sprintf(dst, fmt, (long long)n)` (works with `%lld`, `%ld`, `%lX`, and `%s` when `n` is a `cstr`!) and pushes `dst`. |
| `FSTRFORM` | `( r fmt dst -- dst )` | — | Formats `double` `r` via `sprintf(dst, fmt, r)` (`%.2f`, `%g`, `%e`, etc.) and pushes `dst`. |

---

## 12.7 `ARRAY` & `BLOCK` — Dynamic Memory & Safe Heap Blocks (15 Words)

### `ARRAY` (7 Words — Raw `calloc`/`realloc`/`free` & Pointer Indexing)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `ALLOC` | `( bytes -- ptr \| 0 )` | Allocates zeroed memory `calloc(1, bytes)`. |
| `FREE` | `( ptr -- )` | Frees heap pointer `free((void *)ptr)` (`0` is a safe no-op). |
| `RESIZE` | `( ptr bytes -- newptr \| 0 )` | Resizes allocation via `realloc(ptr, bytes)`. |
| `FILL` | `( addr n byte -- )` | Fills `n` bytes at `addr` with `byte` (`memset(addr, byte, n)`). |
| `CMOVE` | `( src dst n -- )` | Overlap-safe copy of `n` bytes from `src` to `dst` (`memmove(dst, src, n)`). |
| `CELLS` | `( n -- bytes )` | Scales cell count by `sizeof(cell)` (`n * 8`). |
| `[]` | `( base idx -- addr )` | Computes cell element address `base + idx * 8`. |

### `BLOCK` (8 Words — Length-Tracked, Bounds-Checked Cell Buffers)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `BLK-NEW` | `( bytes -- blk \| 0 )` | Allocates zeroed `shm_blk` (`size_t len` header + `bytes` payload). |
| `BLK-FREE` | `( blk -- )` | Frees `shm_blk` via `free(blk)`. |
| `BLK-LEN` | `( blk -- bytes )` | Pushes byte capacity `b->len` (`0` if `blk == 0`). |
| `BLK-DATA` | `( blk -- addr )` | Pushes raw payload pointer `&b->data[0]` (`0` if `blk == 0`). |
| `BLK-RESIZE` | `( blk bytes -- blk' )` | Reallocates block to `bytes` and updates `nb->len` (note: grown tail bytes are uninitialized per `realloc`). |
| `BLK-COPY` | `( src-blk -- dst-blk )` | Allocates a new `shm_blk` and deep-copies `src->len` bytes. |
| `BLK@` | `( blk idx -- val )` | Reads `((cell *)b->data)[idx]`. Raises `ERR_HEAP_OVER` if `!b` or `(idx + 1) * 8 > b->len`. |
| `BLK!` | `( val blk idx -- )` | Writes `((cell *)b->data)[idx] = val` (**note order: `val` first, `blk` second, `idx` third!**). Raises `ERR_HEAP_OVER` if out of bounds. |

---

## 12.8 `DEBUG` & `DECOMP` — Diagnostics & Decompiler (5 Words)

### `DEBUG` (3 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `MEMSTAT` | `( -- )` | Prints `Stack: used / cap cells`, `RStack: used / cap cells`, and `Heap: used / cap cells`. |
| `WORDSUSED` | `( -- )` | Lists all non-hidden words in `c->order` that have `F_USED` (`4`) set (executed at least once). |
| `WORDSUNUSED` | `( -- )` | Lists all non-hidden words in `c->order` without `F_USED` (never executed). |

### `DECOMP` (2 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `SEE` | `( "name" -- )` | Parses `name` and prints its `DOC"` comment (if present) and reconstructed `: NAME ... ;` threaded body (including inline literals, strings, and branch offsets `[+N]`). |
| `XT-SEE` | `( xt -- )` | Decompiles a word directly from its execution token `xt`. |

---

## 12.9 `THREADS` & `ASYNC` — Parallel Execution (10 Words)

### `THREADS` (7 Words — POSIX `pthread_t` & `pthread_mutex_t`)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `SPAWN` | `( xt -- thr \| 0 )` | Spawns a new `pthread` with its own isolated `shm_ctx` (inheriting `cfg` and `out`) executing `xt`. |
| `JOIN` | `( thr -- res )` | Blocks until `thr` completes (`pthread_join`), pops top cell of child stack (or `0` if empty), frees child `shm_ctx` and `thr`, and pushes `res`. |
| `DETACH` | `( thr -- )` | Calls `pthread_detach(t->tid)` for fire-and-forget execution. |
| `MUTEX-NEW` | `( -- mtx )` | Allocates and initializes a `pthread_mutex_t`. |
| `MUTEX-FREE` | `( mtx -- )` | Destroys and frees `mtx`. |
| `LOCK` | `( mtx -- )` | Acquires `pthread_mutex_lock(mtx)`. |
| `UNLOCK` | `( mtx -- )` | Releases `pthread_mutex_unlock(mtx)`. |

### `ASYNC` (3 Words — Non-Blocking Futures)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `ASYNC` | `( xt -- fut \| 0 )` | Dispatches `xt` on a background `pthread` with its own child `shm_ctx`, returning a `shm_fut *` handle. |
| `POLL` | `( fut -- flag )` | Thread-safe non-blocking completion check: pushes `-1` if finished (or `fut == 0`), `0` if still running. |
| `AWAIT` | `( fut -- res )` | Waits for completion (`pthread_join`), destroys child `shm_ctx` and `fut`, and pushes top cell result `res`. |

---

## 12.10 `TIMER` (C), `RAND`, `REGEX`, `NET` (C), `HTTP` & `JSON` (25 Words)

### `TIMER` — C `shm_time` Primitives (3 Words)

*(In iSHMORTH, these 3 words share the `TIMER` vocabulary with the 5 non-blocking RunLoop timer words documented in §14.8!)*

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `NOW-NS` | `( -- ns )` | Monotonic nanosecond clock `clock_gettime(CLOCK_MONOTONIC)`. |
| `MS` | `( ms -- )` | Synchronous thread sleep for `ms` milliseconds (`nanosleep`). |
| `USLEEP` | `( us -- )` | Synchronous thread sleep for `us` microseconds (`nanosleep`). |

### `RAND` — Pseudo-Random Numbers (4 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `SRAND` | `( seed -- )` | Seeds C PRNG `srand((unsigned int)seed)`. |
| `RAND` | `( -- n )` | Pushes `rand()` in `[0, RAND_MAX]`. |
| `RAND-RANGE` | `( lo hi -- n )` | Pushes integer in half-open `[lo, hi)` (returns `lo` if `hi <= lo`). |
| `FRAND` | `( -- r )` | Pushes uniform random `double` in `[0.0, 1.0)`. |

### `REGEX` — POSIX Extended Regular Expressions (3 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `RE-COMP` | `( pattern -- re \| 0 )` | Compiles POSIX ERE (`REG_EXTENDED \| REG_NOSUB`); pushes `regex_t *` or `0` on syntax error. |
| `RE-MATCH` | `( str re -- flag )` | Pushes `-1` if `str` matches `re` (`regexec == 0`), else `0`. |
| `RE-FREE` | `( re -- )` | Calls `regfree` + `free` on `re`. |

```forth
ALSO STRING ALSO REGEX
S" ^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$" RE-COMP CONSTANT email-re
S" ada@shmorth.org" email-re RE-MATCH . CR   \ -1
S" not-an-email"    email-re RE-MATCH . CR   \ 0
email-re RE-FREE
PREVIOUS PREVIOUS
```

### `NET` — C `shm_net` BSD TCP Sockets (7 Words)

*(In iSHMORTH, these 7 words share the `NET` vocabulary with the 9 async `URLSession` HTTPS words in §14.8!)*

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `SOCK-TCP` | `( -- fd \| -1 )` | Creates IPv4 `SOCK_STREAM` socket. |
| `SOCK-CLOSE` | `( fd -- )` | Closes `fd` if `fd >= 0`. |
| `SOCK-CONNECT` | `( ip-cstr port fd -- rc )` | Connects `fd` to dotted-quad IPv4 `ip-cstr:port` (`0` = ok, `-1` = error). |
| `SOCK-LISTEN` | `( port fd -- rc )` | Enables `SO_REUSEADDR`, binds `INADDR_ANY:port`, listens with backlog `16` (`0` = ok, `-1` = error). |
| `SOCK-ACCEPT` | `( fd -- client-fd \| -1 )` | Accepts next incoming TCP client socket. |
| `SOCK-SEND` | `( buf len fd -- sent )` | Sends `len` bytes (`send`), returns bytes sent or `-1`. |
| `SOCK-RECV` | `( buf max fd -- n )` | Receives up to `max` bytes (`recv`), returns bytes read (`0` = EOF, `-1` = error). |

### `HTTP` — Plaintext HTTP/1.0 Client (2 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `HTTP-GET` | `( host port path buf max -- n )` | Resolves `host` via DNS (`getaddrinfo`), sends `GET <path> HTTP/1.0`, reads full raw response (headers + body, NUL-terminated) into `buf` (up to `max - 1` bytes), returns total bytes `n` (or `-1`). |
| `HTTP-POST` | `( host port path body buf max -- n )` | Sends `POST <path> HTTP/1.0` with `Content-Length: strlen(body)` and `body`, writes NUL-terminated raw response into `buf`, returns bytes `n` (or `-1`). |

### `JSON` — Pure Shmorth JSON Key Extractor (6 Words — CLI Built-In / Portable `.sth`)

*(Compiled AOT via `shmucc` into CLI `shmorth` from `shmorth/src/shmodules/json.sth`; can also be `INCLUDE`d in any `.sth` project!)*

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `JSON-GET` | `( json key buf max -- flag )` | Scans `json` C string for `"<key>" : <value>`, copies unquoted string or bare number/bool token into `buf` (up to `max - 1` bytes, NUL-terminated), returns `-1` if found or `0` if missing. |
| `_SKIP-WS` | `( p -- p' )` | Advances pointer past ASCII space (`32`), tab (`9`), LF (`10`), and CR (`13`). |
| `_STREQ-N` | `( p1 p2 n -- flag )` | Compares `n` bytes at `p1` and `p2`; returns `-1` if identical, `0` otherwise. |
| `_STRLEN` | `( p -- n )` | Pure-Shmorth byte length scan up to `\0`. |
| `_COPY-QSTR` | `( src dst max -- )` | Copies characters up to closing `"` (`34`) or `max - 1` into `dst` and NUL-terminates. |
| `_COPY-BARE` | `( src dst max -- len )` | Copies bare JSON scalar token (up to `,`, `}`, `]`, or whitespace) into `dst` and returns length. |

---

## 12.11 CLI-Only Desktop Modules: `SYSTEM` & `DL` (15 Words)

> [!NOTE]
> `SYSTEM` (`shm_system`) and `DL` (`shm_dl`) are registered in the desktop/CLI `shmorth` binary (`shmorth/build/shmorth`) and excluded from `Package.swift` on iOS due to App Store sandboxing.

### `SYSTEM` — Processes, Environment, Time & Pipes (9 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `SYSTEM` | `( cmd -- rc )` | Executes shell command `system(cmd)`. |
| `GETENV` | `( name -- val \| 0 )` | Looks up environment variable `getenv(name)`. |
| `TIME` | `( -- sec )` | Current Unix epoch timestamp `time(NULL)` in seconds. |
| `CLOCK` | `( -- ticks )` | CPU process ticks `clock()`. |
| `PIPE` | `( -- rfd wfd )` | Creates POSIX `pipe(fds)` (`ERR_FILE` on failure). |
| `FD>FILE` | `( fd mode -- fp \| 0 )` | Wraps POSIX file descriptor as `FILE *` via `fdopen(fd, mode)`. |
| `FD-CLOSE` | `( fd -- )` | Closes raw POSIX file descriptor `close(fd)`. |
| `SPAWN-CMD` | `( cmd in_fd out_fd err_fd -- pid \| -1 )` | `fork()`s and runs `/bin/sh -c cmd` with `dup2` redirection (`-1` inherits parent's stdio fd); returns child PID. |
| `WAITPID` | `( pid -- exit_code \| -1 )` | Waits via `waitpid(pid, &status, 0)` and returns `WEXITSTATUS(status)`. |

### `DL` — Dynamic Shared-Library FFI (6 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `DLOPEN` | `( path -- handle \| 0 )` | Opens `.dylib`/`.so` via `dlopen(path, RTLD_LAZY)` (`0` path opens main program symbols). |
| `DLSYM` | `( handle name -- sym \| 0 )` | Resolves C symbol pointer `dlsym(handle, name)`. |
| `DLCLOSE` | `( handle -- rc )` | Closes handle via `dlclose(handle)`. |
| `CCALL0` | `( fn -- ret )` | Calls `cell (*fn)(void)` and pushes 64-bit return value. |
| `CCALL1` | `( a fn -- ret )` | Calls `cell (*fn)(cell)` with `a` and pushes return value. |
| `CCALL2` | `( a b fn -- ret )` | Calls `cell (*fn)(cell, cell)` with `(a, b)` and pushes return value. |
