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
    out = FormPart { .. };
    let h_end, b_start = format_multipart_core::find_header_body_split(raw);
    if h_end < 0 {
        return 1;
    }
    let hdr = format_multipart_core::_k_sub(raw[..], 0, h_end);
    let body = format_multipart_core::_k_sub(raw[..], b_start, raw.len);
    if body.len > 127 {
        return 3;
    }
    let ns, ne, ok_n = format_multipart_core::extract_quoted_param(hdr, "; name=\"");
    if !ok_n || ne <= ns {
        return 2;
    }
    if ne - ns > 31 {
        return 3;
    }
    var fname: u8[..47] = "";
    let fs, fe, ok_f = format_multipart_core::extract_quoted_param(hdr, "filename=\"");
    if ok_f && fe - fs <= 47 {
        fname = format_multipart_core::_k_sub(hdr[..], fs, fe);
    }
    out = FormPart { name: format_multipart_core::_k_sub(hdr[..], ns, ne), filename: fname[..], body: body };
    return 0;
}
