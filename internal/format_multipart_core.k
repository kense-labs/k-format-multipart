namespace format_multipart_core;

import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn find_header_body_split(part: const u8[:]) -> i64, i64 {
    let n = part.len;
    var i: i64 = 0;
    while i < n {
        if part[i] == 10 {
            if i >= 1 && i + 2 < n && part[i - 1] == 13 && part[i + 1] == 13 && part[i + 2] == 10 {
                return i - 1, i + 3;
            }
            if i + 1 < n && part[i + 1] == 10 {
                return i, i + 2;
            }
        }
        i += 1;
    }
    return -1, -1;
}

inline fn find_byte(s: const u8[:], start: i64, target: u8) -> i64 {
    var i = start;
    while i < s.len {
        if s[i] == target {
            return i;
        }
        i += 1;
    }
    return -1;
}

inline fn extract_quoted_param(hdr: const u8[:], pat: const u8[:]) -> i64, i64, bool {
    let p = find(hdr, pat);
    if p < 0 {
        return 0, 0, false;
    }
    let st = p + pat.len;
    let en = find_byte(hdr, st, 34);
    if en < 0 {
        return 0, 0, false;
    }
    return st, en, true;
}

inline fn find_boundary_marker(payload: const u8[:], boundary: const u8[:], start: i64) -> i64 {
    let blen = boundary.len;
    if blen <= 0 {
        return -1;
    }
    let need = blen + 2;
    let lim = payload.len - need;
    var i = start;
    while i <= lim {
        if payload[i] == 45 && payload[i + 1] == 45 {
            var j: i64 = 0;
            while j < blen && payload[i + 2 + j] == boundary[j] {
                j += 1;
            }
            if j == blen {
                return i;
            }
        }
        i += 1;
    }
    return -1;
}
