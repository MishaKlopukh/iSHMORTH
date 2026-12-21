#include "shm_bridge.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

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

    /* Put vocabulary-switching words in the VOCABULARY vocabulary instead of FORTH */
    vocab *saved_current = c->current;
    c->current           = NULL;
    vocab *vocab_voc     = shm_vocab(c, "VOCABULARY");
    c->current           = vocab_voc;

#define REG_VOCAB(name, sec_start, sec_end, docstr)                                                \
    do {                                                                                           \
        vocab *v = shm_vocab(c, (name));                                                           \
        if (vocab_voc && vocab_voc->head) {                                                        \
            vocab_voc->head->doc = (docstr);                                                       \
        }                                                                                          \
        shm_reg_range(c, v, (sec_start), (sec_end));                                               \
    } while (0)

    REG_VOCAB("CONIO", conio_start, conio_end, "( -- ) Console I/O words (., EMIT, CR, TYPE, .S)");
    REG_VOCAB("FILEIO", fileio_start, fileio_end, "( -- ) File I/O and stream primitives");
    REG_VOCAB("FLOAT", float_start, float_end, "( -- ) Floating-point arithmetic and math");
    REG_VOCAB("STRING", string_start, string_end, "( -- ) C-string literals and manipulation");
    REG_VOCAB("ARRAY", array_start, array_end, "( -- ) Dynamic arrays and buffers");
    REG_VOCAB("DEBUG", debug_start, debug_end, "( -- ) Inspection and debugging utilities");
    REG_VOCAB("BLOCK", block_start, block_end, "( -- ) Memory block allocation and operations");
    REG_VOCAB("THREADS", threads_start, threads_end, "( -- ) POSIX threading primitives");
    REG_VOCAB("ASYNC", async_start, async_end, "( -- ) Asynchronous task primitives");
    REG_VOCAB("DECOMP", decomp_start, decomp_end, "( -- ) Word decompilation utilities");
    REG_VOCAB("TIMER", time_start, time_end, "( -- ) Timers and sleep utilities");
    REG_VOCAB("RAND", rand_start, rand_end, "( -- ) Random number generation");
    REG_VOCAB("REGEX", regex_start, regex_end, "( -- ) POSIX regular expression matching");
    REG_VOCAB("NET", net_start, net_end, "( -- ) BSD socket networking primitives");
    REG_VOCAB("HTTP", http_start, http_end, "( -- ) Basic HTTP client primitives");

#undef REG_VOCAB

    c->current = saved_current;

    /* Include VOCABULARY, CONIO, and FILEIO in the default search order */
    if (vocab_voc && c->order_len > 0 && c->order_len < 16) {
        memmove(&c->order[1], &c->order[0], (size_t)c->order_len * sizeof(vocab *));
        c->order[0] = vocab_voc;
        c->order_len++;
    }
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

int shm_exec_capture(shm_ctx *c, cell xt, char **out_buf, size_t *out_len) {
    if (out_buf) *out_buf = NULL;
    if (out_len) *out_len = 0;
    if (!c) return ERR_SYNTAX;
    if (xt == 0) return OK;

    word *w = (word *)(intptr_t)xt;
    if (((uintptr_t)w % sizeof(cell)) != 0 ||
        (cell *)w < c->heap_base ||
        (cell *)((uint8_t *)w + sizeof(word)) > c->hp ||
        w->code == NULL) {
        c->err = ERR_SYNTAX;
        return ERR_SYNTAX;
    }

    c->err      = OK;
    c->err_line = 0;
    c->wb_len   = 0;

    char  *buf = NULL;
    size_t len = 0;
    FILE  *mem = open_memstream(&buf, &len);
    if (!mem) {
        shm_exec(c, w);
        return c->err;
    }

    FILE *prev_out = c->out;
    c->out         = mem;
    shm_exec(c, w);
    fflush(mem);
    c->out = prev_out;
    fclose(mem);

    if (out_buf) {
        *out_buf = buf;
    } else {
        free(buf);
    }
    if (out_len) *out_len = len;
    return c->err;
}
