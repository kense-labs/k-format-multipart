import std;
import format_multipart from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for crlf in 2 {
        for has_sep in 2 {
            for name_mode in 3 {
                for has_fn in 2 {
                    var s = str("Content-Disposition: form-data");
                    if name_mode == 1 {
                        s.append("; name=\"f1\"");
                    } else if name_mode == 2 {
                        s.append("; name=\"\"");
                    }
                    if has_fn == 1 {
                        s.append("; filename=\"x.bin\"");
                    }
                    if has_sep == 1 {
                        s.append(if crlf == 1 { "\r\n\r\n" } else { "\n\n" });
                    }
                    s.append("DATA");
                    let expected = has_sep == 1 && name_mode == 1;
                    var p = format_multipart::FormPart { .. };
                    let rc = format_multipart::read_part(s[..], p);
                    let actual = rc == 0;
                    let post = if expected {
                        p.name[..] == "f1" && p.body[..] == "DATA"
                    } else {
                        p.name[..] == "" && rc != 0
                    };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }

    var bnd: u8[..63] = "";
    let ok_b1 = format_multipart::extract_boundary("multipart/form-data; boundary=XYZ", bnd);
    law(idx, true, ok_b1, bnd[..] == "XYZ");
    idx += 1;

    let payload = "--XYZ\r\nContent-Disposition: form-data; name=\"k1\"\r\n\r\nv1\r\n--XYZ\r\nContent-Disposition: form-data; name=\"k2\"; filename=\"a.txt\"\r\n\r\nv2\r\n--XYZ--\r\n";
    let cnt = format_multipart::count_parts(payload, "XYZ");
    var pos: i64 = 0;
    var p1 = format_multipart::FormPart { .. };
    var p2 = format_multipart::FormPart { .. };
    let rc1 = format_multipart::next_part(payload, "XYZ", pos, p1);
    let rc2 = format_multipart::next_part(payload, "XYZ", pos, p2);
    let rc3 = format_multipart::next_part(payload, "XYZ", pos, p2);
    law(idx, true, rc1 == 0 && rc2 == 0, cnt == 2 && p1.name[..] == "k1" && p1.body[..] == "v1" && p2.filename[..] == "a.txt" && rc3 == -1);
    idx += 1;

    var wire: u8[..255] = "";
    let rcw = format_multipart::write_part(p2, "XYZ", wire);
    law(idx, true, rcw == 0, wire.len > 0);
}
