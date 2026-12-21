#ifndef SHM_BRIDGE_H
#define SHM_BRIDGE_H

#include "shmorth.h"
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * Registers all built-in iOS-compatible shmorth module vocabularies
 * (CONIO, FILEIO, FLOAT, STRING, ARRAY, DEBUG, BLOCK, THREADS, ASYNC,
 * DECOMP, TIMER, RAND, REGEX, NET, HTTP) and adds CONIO and FILEIO to
 * the default search order, matching shmain.c.
 */
void shm_register_builtins(shm_ctx *c);

/**
 * Evaluates `src` while capturing all output written to `c->out` into a
 * heap-allocated NUL-terminated buffer returned via `*out_buf` (with length
 * `*out_len`). The caller must `free(*out_buf)` when non-NULL.
 *
 * Returns the shmorth eval status code (`OK` == 0 on success).
 */
int shm_eval_capture(shm_ctx *c, const char *src, char **out_buf, size_t *out_len);

/**
 * Validates and executes an execution token `xt` (`word *` allocated in `c`'s
 * dictionary heap; `0` is treated as a no-op) while capturing all output
 * written to `c->out` into `*out_buf` (with length `*out_len`).
 * The caller must `free(*out_buf)` when non-NULL.
 *
 * Returns the shmorth eval status code (`OK` == 0 on success).
 */
int shm_exec_capture(shm_ctx *c, cell xt, char **out_buf, size_t *out_len);

#ifdef __cplusplus
}
#endif

#endif /* SHM_BRIDGE_H */
