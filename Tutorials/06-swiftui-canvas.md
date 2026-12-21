# Building UIs with SwiftUI (UI)
> Interactive labels, buttons, toggles, sliders, and stacks

The `UI` vocabulary wraps SwiftUI controls as shmorth primitives. Buttons, toggles, sliders, and interactive controls take **execution tokens (`xt`)**—obtained via `' WORD` (at top level), `['] WORD` (inside `: ... ;`), or `:NONAME ... ;` (inline anonymous callbacks; pass `0` for none).

## Interactive Counter Canvas

```forth
ALSO STRING ALSO UI
CREATE buf 64 ALLOT

CLEAR
S" Counter" TITLE
S" Interactive Counter" HEADER DROP

VARIABLE count 0 count !
S" Count: 0" TEXT CONSTANT lbl

: REFRESH ( -- )
    count @ S" Count: %lld" buf STRFORM
    lbl SWAP SET-TEXT ;

HSTACK
    S" +1"    :NONAME 1 count +! REFRESH ; BUTTON DROP
    S" Reset" :NONAME 0 count !  REFRESH ; BUTTON DROP
END
SHOW
```
