namespace format_multipart_core;

import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn find_header_body_split(part: const u8[:]) -> i64, i64 {
    let p1 = find(part, "\r\n\r\n");
    if p1 >= 0 {
        return p1, p1 + 4;
    }
    let p2 = find(part, "\n\n");
    if p2 >= 0 {
        return p2, p2 + 2;
    }
    return -1, -1;
}

inline fn extract_quoted_param(hdr: const u8[:], pat: const u8[:]) -> i64, i64, bool {
    let p = find(hdr, pat);
    if p < 0 {
        return 0, 0, false;
    }
    let st = p + pat.len;
    let rel = find(_k_sub(hdr[..], st, hdr.len), "\"");
    if rel < 0 {
        return 0, 0, false;
    }
    return st, st + rel, true;
}
