# Files & INCLUDE
> Write files and load other editor files

Files created or opened in the **Editor** live in `ShmorthWorkspace/` and can be loaded from the Console or another file using `INCLUDE`.

## Reading & Writing Files

Use `FILEIO` (`W/O`, `R/O`, `FOPEN`, `FPUTS`, `FGETS`, `FCLOSE`, `FDELETE`) together with `STRING` and `ARRAY`:

```forth
ALSO STRING ALSO ARRAY

S" demo.txt" W/O FOPEN CONSTANT outfp
S" hello shmorth" outfp FPUTS
outfp FCLOSE

128 ALLOC CONSTANT buf
S" demo.txt" R/O FOPEN CONSTANT infp
buf 128 infp FGETS IF
    buf TYPE CR
THEN
infp FCLOSE
buf FREE
S" demo.txt" FDELETE DROP

PREVIOUS PREVIOUS
```

## Loading Editor Files

If you have `math-demo.sth` in the Editor, you can load it directly from anywhere:

```forth
INCLUDE math-demo.sth
```
