# Chapter 10: System Architecture, VM Internals & the `shmucc` AOT Compiler
> Part IV: System Architecture & Internals — C11 VM design, indirect threading, compiled cell layouts, Mach-O/ELF linker sections, shmucc, and the SwiftUI host bridge

Parts I–III showed what Shmorth can *do*. Part IV opens the hood and examines *how every layer actually works* — from the 1,342-line OS-agnostic C11 virtual machine (`shmorth.c`) and the 457-line native Mach-O/ELF object-file compiler (`shmucc.c`) up through `CShmorthBridge`, `ShmorthKit`, and `@MainActor ShmorthSession`.

---

## 10.1 Layered System Architecture

```text
+-------------------------------------------------------------------------+
|                        iSHMORTH SwiftUI Application                     |
|  EditorWorkspaceView · Console · Book/StackLab · Docs · Inspector       |
|  Observable Stores: UIStore, DrawStore, MapStore, ChartStore, WebStore  |
|  26 Swift/iOS Bridges (UI, CANVAS, SQLITE, NET, DEVICE, OBJC, ...)      |
+-------------------------------------------------------------------------+
                                    |
                                    v
+-------------------------------------------------------------------------+
|                      ShmorthKit (Swift 6 Package)                       |
|  ShmorthVM · ShmorthWord · ShmorthVocab · ShmorthConfig · ShmorthError  |
|  SwiftPrimitiveBox + swiftPrimitiveTrampoline (closure -> C code_fn)    |
+-------------------------------------------------------------------------+
                                    |
                                    v
+-------------------------------------------------------------------------+
|                       CShmorthBridge (C11 Glue)                         |
|  shm_register_builtins() -> VOCABULARY namespace & search order         |
|  shm_eval_capture()      -> POSIX open_memstream() stdout capture       |
+-------------------------------------------------------------------------+
                                    |
                                    v
+-------------------------------------------------------------------------+
|                    Core Shmorth C11 VM (shmorth/src/)                   |
|  shmorth.h / shmorth.c (shm_core: zero global state, indirect-threaded) |
|  Optional Linker-Section C Modules (conio, fileio, float, string, ...)  |
|  shmucc AOT Compiler (.sth -> native Mach-O / ELF64 relocatable .o)     |
+-------------------------------------------------------------------------+
```

---

## 10.2 Core Data Types & Zero-Global-State `shm_ctx`

Every VM instance is completely self-contained inside a heap-allocated `struct shm_ctx` (`shmorth.h`). There are **zero mutable global variables** in `shmorth.c`, allowing multiple isolated VMs (such as the IDE session, Stack Lab's stepper VM, Headless Shortcut VMs, and `THREADS`/`ASYNC` worker VMs) to coexist safely in the same process.

### Unified 64-Bit Scalar Representation

```c
typedef int64_t  cell;   /* Signed 64-bit stack & heap unit */
typedef uint64_t ucell;  /* Unsigned 64-bit for logical shifts */
typedef double   real;   /* 64-bit IEEE-754 float (bit-cast via union into cell) */
```

Because `sizeof(cell) == sizeof(real) == sizeof(void *) == 8` on 64-bit architectures (arm64 and x86_64), integers, C pointers (`const char *`, `word *`, `FILE *`), and `FPUSH`/`FPOP` union-bit-cast `double`s share the single Data Stack without boxing or tagged-pointer bit loss.

### Complete `shm_ctx` Field Map

| Field Group | Fields in `struct shm_ctx` | Role |
| --- | --- | --- |
| **Configuration** | `shm_cfg cfg` | Sizes: `stk_len` (`1024`), `rstk_len` (`1024`), `heap_len` (`65536` cells = `512 KiB`), `str_len` (`256`), `str_cnt` (`8`) |
| **Data Stack** | `stk_base`, `stk`, `stk_top` | Upward-growing `cell *` stack; `stk` points one past TOS (`TOP()` is `c->stk[-1]`, `NOS()` is `c->stk[-2]`) |
| **Return Stack** | `rstk_base`, `rstk`, `rstk_top` | Upward-growing `word ***` stack storing saved instruction pointers (`c->ip`) and `DO`/`LOOP` `(limit, index)` pairs |
| **Dictionary Heap** | `heap_base`, `hp`, `heap_top` | Bump-allocated `cell *` arena (`HERE` = `c->hp`) holding runtime `struct word` headers, threaded bodies, variables, and `ALLOT` buffers |
| **Vocabularies** | `vocabs`, `current`, `order[16]`, `order_len` | Singly linked list of all `struct vocab`s (`FORTH` is always head at `c->vocabs`), active compilation target `current`, and 16-deep lookup array |
| **String Ring** | `char **strbuf`, `int str_idx` | Ring of `8` buffers (`256` bytes each) used by `shm_scan` and `ShmorthVM.push(string:)` for transient strings |
| **Inner Interpreter** | `word **ip`, `word *cur`, `cell base`, `int state` | Next threaded cell pointer `ip`, currently executing word `cur`, radix `base` (`10`), `state` (`0`=interpret, `1`=compile) |
| **Diagnostics** | `trace`, `walkback`, `wb[64]`, `wb_len`, `err`, `err_line` | Execution trace flag, 64-frame call stack recorder `wb`, `ERR_*` status code, and 1-based source line number computed on failure |
| **Lexer & I/O** | `tok[128]`, `const char *in`, `FILE *out` | Current whitespace-delimited token buffer (max 127 chars), NUL-terminated source cursor `in`, and output stream `out` (default `stdout`) |

---

## 10.3 Dictionary Layout & Indirect-Threaded Inner Interpreter

### `struct word` Layout (`48 bytes` = `6 cells` on 64-bit)

```c
struct word {
    word       *next;   /* Offset 0:  Next older word in vocabulary linked list */
    const char *name;   /* Offset 8:  Heap-duplicated ASCII/UTF-8 word name */
    const char *doc;    /* Offset 16: Optional docstring (DOC" ..." or C literal) */
    code_fn     code;   /* Offset 24: void (*code)(shm_ctx *c) C handler */
    cell       *body;   /* Offset 32: Threaded code or data field pointer */
    uint8_t     flags;  /* Offset 40: F_IMM(1) | F_HIDDEN(2) | F_USED(4) | F_COMPILED(8) */
};
```

When `alloc_word` allocates a word on the heap, it reserves `ceil(sizeof(word) / 8)` (`6`) cells at `c->hp`, advances `c->hp`, and sets `w->body = c->hp` so subsequent `shm_comma` calls lay cells consecutively right after the header!

Here is how the six runtime `code_fn` handlers interpret `w->body`:

| Word Kind | `w->code` | `w->body` Layout |
| --- | --- | --- |
| **C Primitive** (`DUP`, `+`) | `p_dup`, `p_add`, ... | `NULL` |
| **Swift Closure Primitive** | `swiftPrimitiveTrampoline` | Opaque pointer to retained `SwiftPrimitiveBox` |
| **Colon Definition** (`:` … `;`) | `shm_docol` | `NULL`-terminated array of `word *` (plus inline literal/branch operands) |
| **Variable** (`VARIABLE` / `2VARIABLE`) | `p_var` | `1` or `2` mutable `cell`s (`p_var` pushes `(cell)w->body`) |
| **Constant** (`CONSTANT` / `2CONSTANT`) | `p_const` / `p_2const` | `1` or `2` immutable `cell`s (`p_const` pushes `w->body[0]`) |
| **`CREATE` / `DOES>` Word** | `p_dodoes` | `body[0]` = `DOES>` `word **` IP (`0` if none); `body[1..]` = user data field (pushed onto stack!) |
| **Vocabulary Switcher** | `p_vocab_exec` | `body[0]` = `vocab *` (sets `c->order[0] = (vocab *)body[0]`) |

### `shm_exec` and `shm_docol`

Shmorth uses **indirect-threaded code** (actually C-function-pointer-threaded code via `w->code`):

1. `shm_exec(c, w)` sets `c->cur = w`, marks `w->flags |= F_USED`, logs `Trace: <name>` if `c->trace`, pushes `w` onto `c->wb[]` if `c->walkback`, calls `w->code(c)`, and pops `c->wb[]` if `!c->err`.
2. When `w` is a colon definition, `w->code` is `shm_docol`:
   - Saves caller's `c->ip` on the Return Stack (`RPUSH(c->ip)`).
   - Points `c->ip` at `(word **)w->body`.
   - Loops `while (!c->err && *c->ip) { word *op = *(c->ip++); shm_exec(c, op); }`.
   - When `*c->ip == NULL` (compiled by `;`) — or when `EXIT` redirects `c->ip` to a static `NULL` sentinel `&end_ip` — `shm_docol` pops the caller's `c->ip` from the Return Stack and returns!

---

## 10.4 Exact Compiled Cell Layouts of Control Structures

Immediate control-flow words use the **Data Stack at compile time** to pass forward-jump patch addresses (`orig`) and backward-jump target addresses (`dest`)! Notice that branch offsets in Shmorth are **relative cell offsets from the offset cell itself** (`c->ip += *c->ip`).

### `IF ... ELSE ... THEN`

Suppose we compile `: TEST DUP 0< IF NEGATE ELSE 1+ THEN ;`:

```text
Cell 0: &DUP
Cell 1: &(LIT)
Cell 2: 0
Cell 3: &<
Cell 4: &(0BRANCH)   <-- compiled by IF
Cell 5: +4           <-- patched by ELSE (jumps from Cell 5 to Cell 9 on false!)
Cell 6: &NEGATE
Cell 7: &(BRANCH)    <-- compiled by ELSE
Cell 8: +2           <-- patched by THEN (jumps from Cell 8 to Cell 10!)
Cell 9: &1+
Cell 10: NULL        <-- compiled by ;
```

### `BEGIN ... WHILE ... REPEAT`

Look at the classic Forth elegance of `WHILE` and `REPEAT` in `shmorth.c` (lines 832–840):
- `BEGIN` pushes `dest = c->hp`.
- `WHILE` literally calls **`p_if(c); p_swap(c);`** — emitting `(0BRANCH) <orig>` and swapping `dest` back on top of `orig`!
- `REPEAT` literally calls **`p_again(c); p_then(c);`** — emitting `(BRANCH) (dest - hp)` back to `BEGIN` and patching `WHILE`'s forward exit offset! Four lines of C implement general `while` loops!

### `DO` / `?DO` / `LOOP` / `+LOOP`

- `(XDO)` pops `start` and `limit` and pushes **both** onto the Return Stack (`rstk[-2] = limit`, `rstk[-1] = index`), so `I` simply reads `c->rstk[-1]` and `J` reads `c->rstk[-3]`!
- `(X?DO)` is followed by a forward jump offset cell; if `start == limit`, it skips the entire loop without touching the Return Stack.
- `LEAVE` sets `c->rstk[-1] = c->rstk[-2]` (`index = limit`), causing the next `(XLOOP)` or `(+XLOOP)` to fall straight out of the loop and clean up both Return Stack slots.

---

## 10.5 Zero-Boilerplate Linker-Section Module Registration

In most interpreters, adding a C primitive requires editing 3 files: writing the C function, adding an entry to a giant `primitives[]` table, and calling a module `init()` function.

Shmorth eliminates all registration boilerplate using custom **Mach-O and ELF linker data sections** (`shmorth.h` lines 135–167):

- Each C module defines `#define SECTION shm_<name>` before `#include "shmorth.h"`.
- `PRIM("NAME", fn, "doc", flags)` emits a `static const word _w_<LINE>` tagged with:
  - **Apple (Mach-O):** `__attribute__((used, section("__DATA,shm_<name>"), aligned(8)))`
  - **Linux (ELF):** `__attribute__((used, section("shm_<name>"), aligned(8)))`
- At link time, the OS linker packs every `word` descriptor from that section contiguously into an 8-byte-aligned array and synthesizes boundary symbols (`section$start$__DATA$shm_<name>` / `section$end$__DATA$shm_<name>` on Mach-O, `__start_shm_<name>` / `__stop_shm_<name>` on ELF).
- At VM startup, `SHM_SEC_BOUNDS` + `shm_reg_range(c, vocab, start, end)` iterates `[start, end)` and copies each descriptor onto the VM's heap dictionary!

---

## 10.6 The `shmucc` Ahead-of-Time Object Compiler (`shmucc.c`)

How do you bundle pure `.sth` libraries (like `shmorth/src/shmodules/json.sth`) directly into a single static C executable with zero filesystem dependencies at runtime?

`shmucc` (**Shm**orth **U**ltra-**C**ompact **C**ompiler) compiles `.sth` source directly into a native **64-bit relocatable object file (`.o`)** — *without invoking a C compiler or assembler*:

1. **Compile in a Sandbox VM:** `shmucc input.sth shm_json json.o` spins up a fresh `shm_new(NULL)` context, records `base_head = c->current->head`, and runs `shm_load(c, "input.sth")`.
2. **Serialize Threaded Bodies Symbolically:** Walking every new non-hidden word, `shmucc` serializes its threaded `w->body` into `.data` (`__DATA,__data`) as an array of **relocated C-string pointers to word names** (preserving inline `(LIT)`, branch offsets, and `(S")`/`(.")`/`(ABORT")` string literals in `__TEXT,__cstring` / `.rodata.str1.1`).
3. **Emit Native Mach-O `MH_OBJECT` or ELF64 `ET_REL`:** `shmucc` writes the binary Mach-O (`CPU_TYPE_ARM64` / `CPU_TYPE_X86_64`) or ELF64 (`EM_AARCH64` / `EM_X86_64`) headers, sections, symbol table (referencing `_shm_docol`), and 64-bit unsigned pointer relocations, marking each serialized `struct word` with **`F_COMPILED (8)`** inside `__DATA,shm_json`.
4. **Two-Pass Runtime Linking (`resolve_body`):** When `shm_reg_range` loads a section containing `F_COMPILED` words:
   - **Pass 1** links all word headers into the target vocabulary first (so helper words defined earlier in `json.sth` are visible to later words!).
   - **Pass 2** temporarily pushes the target vocabulary onto `c->order[0]` and calls `resolve_body`, translating every symbolic word-name string back into a live `word *` pointer on the VM heap!

---

## 10.7 The iSHMORTH Host Bridge (`CShmorthBridge` & `ShmorthKit`)

Two elegant mechanisms connect the C11 VM to Swift 6 and SwiftUI:

1. **Zero-Pipe Output Capture (`shm_eval_capture` in `shm_bridge.c`):**
   Instead of redirecting POSIX file descriptors (`dup2`), `shm_eval_capture` opens an in-memory `FILE *` via POSIX `open_memstream(&buf, &len)`, assigns `c->out = mem`, runs `shm_eval(c, src)`, restores `c->out`, and hands the UTF-8 buffer back to Swift!
2. **Closure-to-`code_fn` Trampoline (`swiftPrimitiveTrampoline` in `Shmorth.swift`):**
   A C function pointer (`void (*)(shm_ctx *)`) cannot capture Swift context directly. Wait — remember `c->cur` in `shm_exec`! Every time `shm_exec` runs *any* word `w`, it sets `c->cur = w` before calling `w->code(c)`!
   `ShmorthVM.define(...)` boxes the Swift closure `(ShmorthVM) throws -> Void` inside a reference-counted `SwiftPrimitiveBox` retained by `ShmorthVM.swiftPrimitives`, stores the `Unmanaged` pointer to that box in **`w->body`**, and sets `w->code = swiftPrimitiveTrampoline`. When executed, `swiftPrimitiveTrampoline` reads `ctx->pointee.cur->pointee.body`, unboxes the `SwiftPrimitiveBox`, runs the Swift closure, and translates any thrown `ShmorthError` directly into `ctx->pointee.err`!
3. **Why `system.c` and `dl.c` Are Excluded on iOS (`Package.swift`):**
   Apple's iOS sandbox forbids `fork()`/`execl()`/`system()` (`shm_system`) and arbitrary unsigned `dlopen()` (`shm_dl`). Excluding just those two files in `Package.swift` lets the entire rest of Shmorth compile cleanly as an App-Store-compliant Swift Package for iOS, iPadOS, and Mac Catalyst.
