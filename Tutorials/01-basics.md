# First Steps in the REPL
> RPN arithmetic, stack inspection, and defining words

Shmorth uses **Reverse Polish Notation (RPN)**: push values onto the data stack, then apply words that consume and produce stack items.

## Stack Arithmetic

Try basic arithmetic and inspect the stack with `.S`:

```forth
2 3 + . CR
10 20 30 .S CR
+ * . CR
```

## Defining & Documenting Words

Use `: ... ;` to define new words and `DOC"` to attach a Forth-style docstring that appears in `HELP` and the **Dictionary** viewer:

```forth
: HYPOT-SQ ( a b -- a^2+b^2 )
    DUP * SWAP DUP * + ;
DOC" ( a b -- a^2+b^2 ) Sum of squares"

3 4 HYPOT-SQ . CR
```

## Floating-Point Math

Switch in the `FLOAT` vocabulary with `ALSO FLOAT` to compute the square root:

```forth
ALSO FLOAT
3 4 HYPOT-SQ S>F FSQRT F. CR
PREVIOUS
```
