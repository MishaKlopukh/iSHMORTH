# Custom Data Types (CREATE / DOES>)
> Build a 2D integer array constructor

`CREATE` allocates a named dictionary entry, and `DOES>` attaches shared runtime behavior to every instance produced by a defining word.

## Defining `ARRAY2D`

Here `ARRAY2D` stores the column count at cell 0 and allocates `rows * cols` cells of storage:

```forth
: ARRAY2D ( rows cols -- )
    CREATE
        DUP ,
        * CELLS ALLOT
    DOES> ( row col addr -- elem-addr )
        DUP @
        SWAP 1 CELLS + >R
        ROT * +
        CELLS R> + ;
```

## Using an Instance

Create a `3 x 4` grid, write `42` at `(1, 2)`, and read it back:

```forth
3 4 ARRAY2D grid
42 1 2 grid !
1 2 grid @ . CR
```
