#include "shm_bridge.h"
#include <stdio.h>
#include <stdlib.h>

void shm_register_builtins(shm_ctx *c) {
    if (!c) return;

    SHM_SEC_BOUNDS(shm_conio, conio_start, conio_end);
    SHM_SEC_BOUNDS(shm_fileio, fileio_start, fileio_end);
    SHM_SEC_BOUNDS(shm_float, float_start, float_end);
    SHM_SEC_BOUNDS(shm_string, string_start, string_end);
    SHM_SEC_BOUNDS(shm_array, array_start, array_end);
    SHM_SEC_BOUNDS(shm_debug, debug_start, debug_end);
    SHM_SEC_BOUNDS(shm_block, block_start, block_end);
    SHM_SEC_BOUNDS(shm_threads, threads_start, threads_end);
    SHM_SEC_BOUNDS(shm_async, async_start, async_end);
    SHM_SEC_BOUNDS(shm_decomp, decomp_start, decomp_end);
    SHM_SEC_BOUNDS(shm_time, time_start, time_end);
    SHM_SEC_BOUNDS(shm_rand, rand_start, rand_end);
    SHM_SEC_BOUNDS(shm_regex, regex_start, regex_end);
    SHM_SEC_BOUNDS(shm_net, net_start, net_end);
    SHM_SEC_BOUNDS(shm_http, http_start, http_end);

    shm_reg_range(c, shm_vocab(c, "CONIO"), conio_start, conio_end);
    shm_reg_range(c, shm_vocab(c, "FILEIO"), fileio_start, fileio_end);
    shm_reg_range(c, shm_vocab(c, "FLOAT"), float_start, float_end);
    shm_reg_range(c, shm_vocab(c, "STRING"), string_start, string_end);
    shm_reg_range(c, shm_vocab(c, "ARRAY"), array_start, array_end);
    shm_reg_range(c, shm_vocab(c, "DEBUG"), debug_start, debug_end);
    shm_reg_range(c, shm_vocab(c, "BLOCK"), block_start, block_end);
    shm_reg_range(c, shm_vocab(c, "THREADS"), threads_start, threads_end);
    shm_reg_range(c, shm_vocab(c, "ASYNC"), async_start, async_end);
    shm_reg_range(c, shm_vocab(c, "DECOMP"), decomp_start, decomp_end);
    shm_reg_range(c, shm_vocab(c, "TIMER"), time_start, time_end);
    shm_reg_range(c, shm_vocab(c, "RAND"), rand_start, rand_end);
    shm_reg_range(c, shm_vocab(c, "REGEX"), regex_start, regex_end);
    shm_reg_range(c, shm_vocab(c, "NET"), net_start, net_end);
    shm_reg_range(c, shm_vocab(c, "HTTP"), http_start, http_end);

    /* Include CONIO and FILEIO in the default search order */
    shm_eval(c, "ALSO CONIO ALSO FILEIO");
}

int shm_eval_capture(shm_ctx *c, const char *src, char **out_buf, size_t *out_len) {
    if (out_buf) *out_buf = NULL;
    if (out_len) *out_len = 0;
    if (!c || !src) return ERR_SYNTAX;

    char  *buf = NULL;
    size_t len = 0;
    FILE  *mem = open_memstream(&buf, &len);
    if (!mem) {
        return shm_eval(c, src);
    }

    FILE *prev_out = c->out;
    c->out         = mem;
    int rc         = shm_eval(c, src);
    fflush(mem);
    c->out = prev_out;
    fclose(mem);

    if (out_buf) {
        *out_buf = buf;
    } else {
        free(buf);
    }
    if (out_len) *out_len = len;
    return rc;
}
