# Building UIs with SwiftUI (UI)
> Interactive labels, buttons, toggles, sliders, and stacks

The `UI` vocabulary wraps SwiftUI controls as shmorth primitives. Buttons, toggles, and sliders evaluate shmorth code strings when interacted with.

## Interactive Counter Canvas

```forth
ALSO STRING ALSO UI
CLEAR
S" Counter" TITLE
S" Interactive Counter" HEADER DROP

VARIABLE count 0 count !
S" 0" TEXT CONSTANT lbl

: REFRESH ( -- )
    count @ . ;

HSTACK
    S" +1" S" 1 count +! REFRESH" BUTTON DROP
    S" Reset" S" 0 count ! REFRESH" BUTTON DROP
END
SHOW
```
