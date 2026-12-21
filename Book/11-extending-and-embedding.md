# Chapter 11: Extending & Embedding Shmorth (C11, Swift & Shmorth Modules)
> Part IV: System Architecture & Internals — Complete C11 API, primitive macros, ShmorthKit Swift 6 API, and step-by-step extension guides

Shmorth was designed from day one to be embedded in host applications and extended in three ways: pure `.sth` modules (interpreted or AOT-compiled via `shmucc`), C11 primitive modules, and Swift 6 closures via `ShmorthKit`. This chapter provides the complete low-level C and Swift API reference alongside step-by-step extension recipes.

---

## 11.1 Complete `shmorth.h` Public C11 API Reference

### VM Lifecycle & Evaluation

| C Signature | Description |
| --- | --- |
| `shm_ctx *shm_new(const shm_cfg *cfg)` | Allocates a new VM context, initializes stacks/heap/string-ring (any `0` field in `*cfg` uses defaults; `cfg == NULL` uses all defaults), creates root vocabulary `FORTH`, and registers `shm_core`. Returns `NULL` on OOM. |
| `void shm_free(shm_ctx *c)` | Frees data stack, return stack, dictionary heap, string ring buffers, and `c`. (Safe to pass `NULL`.) |
| `int shm_eval(shm_ctx *c, const char *src)` | Evaluates NUL-terminated source string `src`. Saves and restores `c->in` (re-entrant for nested `EVALUATE` / `INCLUDE`). Computes `c->err_line` (1-based) and prints `Walkback:` to `stderr` on error if `c->walkback` is non-zero. Returns `OK` (`0`) or an `ERR_*` code. |
| `int shm_load(shm_ctx *c, const char *path)` | Reads entire file at `path` into memory and evaluates it with `shm_eval`. Returns `ERR_FILE` (`10`) if `fopen` fails or `ERR_HEAP_OVER` (`5`) on `malloc` failure. |

### Stack Access Functions

| C Signature | Description |
| --- | --- |
| `void shm_push(shm_ctx *c, cell v)` | Bounds-checked push onto Data Stack (sets `c->err = ERR_STACK_OVER` if full). |
| `cell shm_pop(shm_ctx *c)` | Pops and returns top `cell` (**caller must ensure stack depth ≥ 1**). |
| `void shm_push_real(shm_ctx *c, real v)` | Union-bit-casts IEEE-754 `double` `v` into `cell` and pushes with bounds check. |
| `real shm_pop_real(shm_ctx *c)` | Pops top `cell` and union-bit-casts back to `double`. |

### Dictionary, Vocabulary, Execution & Lexer Helpers

| C Signature | Description |
| --- | --- |
| `vocab *shm_vocab(shm_ctx *c, const char *name)` | Case-insensitively finds an existing vocabulary or creates and appends a new one to `c->vocabs`. If `c->current != NULL` and `name` is not `"FORTH"`, also defines a vocabulary-switching word `name` in `c->current`. |
| `void shm_reg(shm_ctx *c, vocab *v, const word *tbl)` | Registers a `WORD_END`-terminated array of `word` descriptors into `v` (or `c->current` if `v == NULL`). |
| `void shm_reg_range(shm_ctx *c, vocab *v, const word *start, const word *end)` | Registers `[start, end)` linker-section words into `v`, running two-pass `resolve_body` linking for any entries flagged `F_COMPILED`. |
| `word *shm_find(shm_ctx *c, const char *name)` | Scans `c->order[0 .. order_len-1]` in priority order for the first non-`F_HIDDEN` word matching `name` (case-insensitive). Returns `NULL` if undefined. |
| `void shm_exec(shm_ctx *c, word *w)` | Executes word `w` through the inner interpreter (updating `c->cur`, `F_USED`, `TRACE`, and `WALKBACK`). |
| `void shm_docol(shm_ctx *c)` | Inner-interpreter `code_fn` handler for threaded colon definitions. |
| `void shm_comma(shm_ctx *c, cell v)` | Appends cell `v` at `c->hp` (`ERR_HEAP_OVER` if full). |
| `int shm_next_tok(shm_ctx *c)` | Skips whitespace in `c->in` and copies next token (up to 127 bytes) into `c->tok`. Returns `1` on token, `0` on EOF. |
| `const char *shm_scan(shm_ctx *c, char delim)` | Skips a single leading `' '` if present, scans `c->in` up to `delim` (decoding `\` escapes when `delim == '"'`), writes into the next `strbuf` ring slot, consumes `delim`, and returns the NUL-terminated buffer. |

---

## 11.2 C Primitive & Stack Macros (`shmorth.h`)

Inside any `void fn(shm_ctx *c)` primitive implementation, use these macros:

| Macro | Expansion / Semantics |
| --- | --- |
| `#define SECTION <sec>` | Define **before** `#include "shmorth.h"` to place `PRIM`/`WORD` descriptors in linker section `<sec>` (default: `shm_core`). |
| `PRIM(name, fn, doc, flags)` | Forward-declares `static void fn(shm_ctx *c)`, emits `WORD(name, fn, doc, flags)` into `SECTION`, and opens `static void fn(shm_ctx *c)`. |
| `WORD(name, fn, doc, flags);` | Emits a `static const word` descriptor in `SECTION` bound to existing `fn` (used for aliases like `SIN` → `p_fsin`). |
| `SHM_SEC_BOUNDS(sec, s, e)` | Declares linker boundary pointers `s` and `e` for `[s, e)` section registration. |
| `WORD_ENTRY(name, fn, doc, flags)` / `WORD_END` | Struct initializers for manual `const word tbl[]` arrays passed to `shm_reg`. |
| `NEED(n)` | If `(c->stk - c->stk_base) < n`, sets `c->err = ERR_STACK_UNDER` and executes `return;`. |
| `ROOM(n)` | If `(c->stk_top - c->stk) < n`, sets `c->err = ERR_STACK_OVER` and executes `return;`. |
| `PUSH(v)` | `ROOM(1); *(c->stk++) = (cell)(v);` |
| `POP()` | `(*(--c->stk))` — **always call `NEED(...)` before `POP()`!** |
| `TOP()` / `NOS()` | Lvalue references to `c->stk[-1]` (top of stack) and `c->stk[-2]` (next on stack). |
| `RPUSH(v)` / `RPOP()` | Return-stack push (`ERR_RSTACK_OVER` check + `return;`) and pop. |
| `FPUSH(v)` / `FPOP()` | Union-bit-cast `real` (`double`) push and pop. |
| `BOOL(x)` | Evaluates to `TRUE` (`-1`) if `x` is non-zero, `FALSE` (`0`) otherwise. |

---

## 11.3 `CShmorthBridge` & `ShmorthKit` Swift 6 API Reference

### `CShmorthBridge` (`shm_bridge.h`)

- `void shm_register_builtins(shm_ctx *c)`: Creates `VOCABULARY` namespace, registers all 15 iOS-compatible C modules (`CONIO`, `FILEIO`, `FLOAT`, `STRING`, `ARRAY`, `DEBUG`, `BLOCK`, `THREADS`, `ASYNC`, `DECOMP`, `TIMER`, `RAND`, `REGEX`, `NET`, `HTTP`) with docstrings on their switching words, and configures initial search order `FILEIO CONIO VOCABULARY FORTH`.
- `int shm_eval_capture(shm_ctx *c, const char *src, char **out_buf, size_t *out_len)`: Evaluates `src` while capturing all `c->out` writes into `*out_buf` (caller `free`s `*out_buf`).
- `int shm_exec_capture(shm_ctx *c, cell xt, char **out_buf, size_t *out_len)`: Validates that `xt` is 8-byte aligned within `[c->heap_base, c->hp)` with non-NULL `code` (`xt == 0` is a safe no-op returning `OK`), executes `(word *)xt`, and captures all `c->out` writes into `*out_buf`.

### `ShmorthKit` (`ShmorthKit/Shmorth.swift`)

- **`ShmorthConfig`**: `stackLength` (`1024`), `returnStackLength` (`1024`), `heapLength` (`65536`), `stringLength` (`256`), `stringCount` (`8`).
- **`ShmorthError`**: `.stackOverflow` (`1`), `.stackUnderflow` (`2`), `.returnStackOverflow` (`3`), `.returnStackUnderflow` (`4`), `.heapOverflow` (`5`), `.undefinedWord` (`6`), `.divisionByZero` (`7`), `.compileOnly` (`8`), `.syntax` (`9`), `.file` (`10`), `.initializationFailed`, `.unknown(Int32)`.
- **`ShmorthWord`**: `.raw`, `.name`, `.doc`, `.flags`, `.isImmediate`, `.isHidden`.
- **`ShmorthVocab`**: `.raw`, `.name`, `.words(includeHidden: Bool = false) -> [ShmorthWord]`.
- **`ShmorthVM`**:
  - **Init:** `init(config: ShmorthConfig? = nil, registerBuiltins: Bool = true) throws`
  - **Eval / Files:** `eval(_ source: String) throws`, `evalCapturingOutput(_ source: String) throws -> String`, `load(path: String) throws`, `load(url: URL) throws`
  - **Stack & Strings:** `stackDepth: Int`, `returnStackDepth: Int`, `stack: [Int64]`, `peek() -> Int64?`, `push(_ value: Int64) throws`, `pop() throws -> Int64`, `push(real value: Double) throws`, `popReal() throws -> Double`, `push(string value: String) throws`, `popString() throws -> String`
  - **State & Diagnostics:** `isCompiling: Bool`, `base: Int64`, `trace: Bool`, `walkback: Bool`, `currentToken: String`, `lastError: ShmorthError?`, `clearError()`, `resetState()`, `walkbackNames() -> [String]`
  - **Dictionary, XT Execution & Primitives:** `vocabularies: [ShmorthVocab]`, `searchOrder: [ShmorthVocab]`, `vocab(named: String) -> ShmorthVocab?`, `find(_ name: String) -> ShmorthWord?`, `register(words: [word], in: ShmorthVocab?)`, `define(_ name: String, doc: String?, immediate: Bool, in: ShmorthVocab?, body: @escaping (ShmorthVM) throws -> Void) -> ShmorthWord?`, `execute(_ word: ShmorthWord) throws`, `execute(xt: Int64) throws`, `executeCapturingOutput(xt: Int64) throws -> String`, `wordName(forXT: Int64) -> String?`, `comma(_ value: Int64) throws`, `nextToken() -> String?`, `scan(until: Character) -> String`

---

## 11.4 Step-by-Step Guide: Adding a New Swift / iOS Bridge to iSHMORTH

Suppose you want to expose `UIScreen.main.brightness` as a new **`BRIGHTNESS`** vocabulary in iSHMORTH:

```swift
import Shmorth
import UIKit

@MainActor
func registerBrightnessPrimitives(on vm: ShmorthVM) {
    // 1. Register switching word inside VOCABULARY namespace so FORTH stays clean
    let saved = vm.rawContext.pointee.current
    vm.rawContext.pointee.current = nil
    let vocabVoc = vm.vocab(named: "VOCABULARY")
    vm.rawContext.pointee.current = vocabVoc?.raw ?? saved
    let brOpt = vm.vocab(named: "BRIGHTNESS")
    if let head = vocabVoc?.raw.pointee.head, head.pointee.doc == nil {
        head.pointee.doc = UnsafePointer(strdup("( -- ) Screen brightness controls"))
    }
    vm.rawContext.pointee.current = saved
    guard let br = brOpt else { return }

    // 2. Define typed primitives with stack-effect docstrings!
    vm.define("GET", doc: "( -- f ) Current screen brightness 0.0..1.0", in: br) { vm in
        let val = MainActor.assumeIsolated { Double(UIScreen.main.brightness) }
        try vm.push(real: val)
    }

    vm.define("SET", doc: "( f -- ) Set screen brightness 0.0..1.0", in: br) { vm in
        let val = try vm.popReal()
        MainActor.assumeIsolated {
            UIScreen.main.brightness = CGFloat(max(0.0, min(1.0, val)))
        }
    }
}
```

Call `registerBrightnessPrimitives(on: newVM)` inside `ShmorthSession.createVM()`, and your new vocabulary immediately gets:
- Full **Dictionary** search & visual stack-effect diagrams,
- Live **Editor syntax highlighting** & **Autocomplete pills**, and
- Helpful `Hint: Found in [BRIGHTNESS]. Try: ALSO BRIGHTNESS` diagnostics!

---

## 11.5 Step-by-Step Guide: Compiling a `.sth` Module AOT with `shmucc`

To compile a pure Shmorth module `shmorth/src/shmodules/stats.sth` into a native Mach-O/ELF `.o` file linked into the CLI binary:

1. Write `shmorth/src/shmodules/stats.sth` using core words (note that `shmucc` evaluates in a core `shm_new(NULL)` context, so stick to `shm_core` primitives inside AOT `.sth` modules just like `json.sth`!):
   ```forth
   : CLAMP ( x lo hi -- x' ) ROT MIN MAX ;
   DOC" ( x lo hi -- x' ) Clamp integer to [lo, hi]"
   ```
2. Add `src/shmodules/stats.sth` to `SHM_SRC` in `shmorth/Makefile` (which invokes `./build/shmucc src/shmodules/stats.sth shm_stats build/shmodules/stats.o`).
3. Declare and register `shm_stats` in `shmain.c` (and `shm_bridge.c` if desired):
   ```c
   SHM_SEC_BOUNDS(shm_stats, stats_start, stats_end);
   shm_reg_range(c, shm_vocab(c, "STATS"), stats_start, stats_end);
   ```
