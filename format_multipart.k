namespace format_multipart;

import std;
import .internal.format_multipart_core;

struct FormPart {
    name:     u8[..31]  = "",
    filename: u8[..47]  = "",
    body:     u8[..127] = "",
}

inline fn multipart_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "missing_header_separator"; }
    if rc == 2 { return "missing_form_name"; }
    return "field_too_large";
}

inline fn read_part(raw: const u8[:], out: FormPart&) -> i64 {
    let h_end, b_start = format_multipart_core::find_header_body_split(raw);
    if h_end < 0 {
        out.name = "";
        out.filename = "";
        out.body = "";
        return 1;
    }
    let body_len = raw.len - b_start;
    if body_len > 127 {
        out.name = "";
        out.filename = "";
        out.body = "";
        return 3;
    }
    let hdr = raw[0..h_end];
    let ns, ne, ok_n = format_multipart_core::extract_quoted_param(hdr, "; name=\"");
    if !ok_n || ne <= ns {
        out.name = "";
        out.filename = "";
        out.body = "";
        return 2;
    }
    if ne - ns > 31 {
        out.name = "";
        out.filename = "";
        out.body = "";
        return 3;
    }
    let fs, fe, ok_f = format_multipart_core::extract_quoted_param(hdr, "filename=\"");
    out.name = hdr[ns..ne];
    if ok_f && fe - fs <= 47 {
        out.filename = hdr[fs..fe];
    } else {
        out.filename = "";
    }
    out.body = raw[b_start..raw.len];
    return 0;
}

inline fn extract_boundary(content_type: const u8[:], out: u8[..63]&) -> bool {
    out = "";
    let p = find(content_type, "boundary=");
    if p < 0 {
        return false;
    }
    var st = p + 9;
    if st >= content_type.len {
        return false;
    }
    if content_type[st] == 34 {
        st += 1;
        let en = format_multipart_core::find_byte(content_type, st, 34);
        if en <= st || en - st > 63 {
            return false;
        }
        out = content_type[st..en];
        return true;
    }
    var en = st;
    while en < content_type.len && content_type[en] != 59 && content_type[en] != 32 && content_type[en] != 13 && content_type[en] != 10 {
        en += 1;
    }
    if en <= st || en - st > 63 {
        return false;
    }
    out = content_type[st..en];
    return true;
}

inline fn count_parts(payload: const u8[:], boundary: const u8[:]) -> i64 {
    if boundary.len <= 0 {
        return 0;
    }
    var count: i64 = 0;
    var pos: i64 = 0;
    let mlen = boundary.len + 2;
    while pos < payload.len {
        let p = format_multipart_core::find_boundary_marker(payload, boundary, pos);
        if p < 0 {
            break;
        }
        let after = p + mlen;
        if after + 1 < payload.len && payload[after] == 45 && payload[after + 1] == 45 {
            break;
        }
        count += 1;
        pos = after;
    }
    return count;
}

inline fn next_part(payload: const u8[:], boundary: const u8[:], pos: i64&, out: FormPart&) -> i64 {
    if boundary.len <= 0 {
        return -1;
    }
    let mlen = boundary.len + 2;
    let p = format_multipart_core::find_boundary_marker(payload, boundary, pos);
    if p < 0 {
        pos = payload.len;
        return -1;
    }
    var start = p + mlen;
    if start + 1 < payload.len && payload[start] == 45 && payload[start + 1] == 45 {
        pos = start + 2;
        return -1;
    }
    if start + 1 < payload.len && payload[start] == 13 && payload[start + 1] == 10 {
        start += 2;
    } else if start < payload.len && payload[start] == 10 {
        start += 1;
    }
    let nxt = format_multipart_core::find_boundary_marker(payload, boundary, start);
    if nxt < 0 {
        pos = payload.len;
        return -1;
    }
    var end = nxt;
    if end >= start + 2 && payload[end - 2] == 13 && payload[end - 1] == 10 {
        end -= 2;
    } else if end >= start + 1 && payload[end - 1] == 10 {
        end -= 1;
    }
    pos = nxt;
    return read_part(payload[start..end], out);
}

inline fn write_part(part: FormPart, boundary: const u8[:], out: u8[..255]&) -> i64 {
    let has_fn = part.filename.len > 0;
    let extra = if has_fn { 14 + part.filename.len } else { 0 };
    let total = 2 + boundary.len + 41 + part.name.len + extra + 5 + part.body.len + 2;
    if total > 255 {
        out = "";
        return 3;
    }
    var s = str("--");
    s.append(boundary);
    s.append("\r\nContent-Disposition: form-data; name=\"");
    s.append(part.name[..]);
    s.append("\"");
    if has_fn {
        s.append("; filename=\"");
        s.append(part.filename[..]);
        s.append("\"");
    }
    s.append("\r\n\r\n");
    s.append(part.body[..]);
    s.append("\r\n");
    out = s[..];
    return 0;
}
