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
}
