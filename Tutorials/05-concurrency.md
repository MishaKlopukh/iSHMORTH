# Threads & Async Futures
> Parallel execution with THREADS and ASYNC

Each thread or future runs an execution token (`xt`) on isolated stacks and returns the top of its data stack when joined or awaited.

## Background Threads (`THREADS`)

```forth
: SUM-100 ( -- sum )
    0 101 1 DO I + LOOP ;

ALSO THREADS
' SUM-100 SPAWN CONSTANT t1
' SUM-100 SPAWN CONSTANT t2
t1 JOIN . CR
t2 JOIN . CR
PREVIOUS
```

## Futures (`ASYNC` / `AWAIT`)

Dispatch a word asynchronously and collect its result with `AWAIT`:

```forth
: COMPUTE ( -- n ) 6 7 * ;

ALSO ASYNC
' COMPUTE ASYNC CONSTANT fut
fut AWAIT . CR
PREVIOUS
```
