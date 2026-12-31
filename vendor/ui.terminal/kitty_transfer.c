/* Vendored stub for the local Kitty graphics transfer FFI.
 *
 * The upstream `ui.terminal` package reads local Kitty graphics payloads through POSIX
 * file/temp-file/shared-memory helpers. Prompt's Phase 1 uses `PaneState.feed(...)` instead of
 * `PaneState.feed_local(...)`, so these functions are never called from the app entry point.
 * The stub keeps the package link-compatible while avoiding platform headers in the external
 * package sandbox.
 */

typedef unsigned long long u64;
typedef int i32;
typedef unsigned char u8;

i32 blood_ui_terminal_kt_file_take(
    const u8 *path_ptr,
    u64 path_len,
    u64 offset,
    u64 req_size,
    u64 max_bytes,
    u64 *out_token,
    u64 *out_len
) {
    (void)path_ptr; (void)path_len; (void)offset; (void)req_size; (void)max_bytes;
    if (out_token != 0) { *out_token = 0u; }
    if (out_len != 0) { *out_len = 0u; }
    return 1;
}

i32 blood_ui_terminal_kt_temp_take(
    const u8 *dir_ptr,
    u64 dir_len,
    const u8 *rel_ptr,
    u64 rel_len,
    u64 offset,
    u64 req_size,
    u64 max_bytes,
    u64 *out_token,
    u64 *out_len
) {
    (void)dir_ptr; (void)dir_len; (void)rel_ptr; (void)rel_len;
    (void)offset; (void)req_size; (void)max_bytes;
    if (out_token != 0) { *out_token = 0u; }
    if (out_len != 0) { *out_len = 0u; }
    return 1;
}

i32 blood_ui_terminal_kt_shm_take(
    const u8 *name_ptr,
    u64 name_len,
    u64 offset,
    u64 req_size,
    u64 max_bytes,
    u64 *out_token,
    u64 *out_len
) {
    (void)name_ptr; (void)name_len; (void)offset; (void)req_size; (void)max_bytes;
    if (out_token != 0) { *out_token = 0u; }
    if (out_len != 0) { *out_len = 0u; }
    return 1;
}

i32 blood_ui_terminal_kt_copy(u64 token, u8 *dst, u64 dst_len) {
    (void)token; (void)dst; (void)dst_len;
    return 1;
}

void blood_ui_terminal_kt_free(u64 token) {
    (void)token;
}
