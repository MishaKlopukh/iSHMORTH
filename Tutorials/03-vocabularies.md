# Organizing Code with Vocabularies
> Isolated namespaces with VOCABULARY, ALSO, and DEFINITIONS

Group related words into their own vocabulary so names like `INIT` or `DOT` never collide across modules.

## Creating a Vocabulary

`VOCABULARY VEC` creates a namespace, and `ALSO VEC DEFINITIONS` directs new definitions into `VEC`:

```forth
VOCABULARY VEC
ALSO VEC DEFINITIONS

: LEN-SQ ( x y -- x^2+y^2 ) DUP * SWAP DUP * + ;
DOC" ( x y -- n ) Squared 2D vector length"

: DOT ( x1 y1 x2 y2 -- d ) ROT * -ROT * + ;
DOC" ( x1 y1 x2 y2 -- d ) 2D dot product"

ALSO FORTH DEFINITIONS
```

## Using `VEC` Temporarily

Push `VEC` onto the search order with `ALSO VEC`, run its words, and pop it with `PREVIOUS`:

```forth
ALSO VEC
3 4 LEN-SQ . CR
1 2 3 4 DOT . CR
PREVIOUS
```
