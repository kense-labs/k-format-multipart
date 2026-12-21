import std;
import format_multipart from "..";

fn main() {
    var part = format_multipart::FormPart { .. };
    let raw = "Content-Disposition: form-data; name=\"upload\"; filename=\"a.txt\"\r\n\r\nhello";
    assert(format_multipart::read_part(raw, part) == 0);
    assert(part.name[..] == "upload" && part.filename[..] == "a.txt" && part.body[..] == "hello");

    let rc_m = format_multipart::read_part("Content-Disposition: form-data\n\nhi", part);
    assert(rc_m == 2 && format_multipart::multipart_diagnostic(rc_m) == "missing_form_name");

    // Missing separator, unclosed quote, oversized body/name & diagnostic
    assert(format_multipart::read_part("no-separator", part) == 1);
    assert(format_multipart::read_part("Content-Disposition: form-data; name=\"unclosed\n\nhi", part) == 2);
    assert(format_multipart::read_part("Content-Disposition: form-data; name=\"01234567890123456789012345678901\"\n\nhi", part) == 3);
    assert(format_multipart::read_part("Content-Disposition: form-data; name=\"a\"\n\n012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678", part) == 3);
    assert(format_multipart::multipart_diagnostic(3) == "field_too_large");

    // Boundary extraction
    var bnd: u8[..63] = "";
    assert(format_multipart::extract_boundary("multipart/form-data; boundary=----WebKit123", bnd));
    assert(bnd[..] == "----WebKit123");
    assert(format_multipart::extract_boundary("multipart/form-data; boundary=\"abc-99\"; charset=utf-8", bnd));
    assert(bnd[..] == "abc-99");
    assert(!format_multipart::extract_boundary("text/plain", bnd));

    // Multi-part counting & iteration
    let payload = "--B1\r\nContent-Disposition: form-data; name=\"a\"\r\n\r\n111\r\n--B1\r\nContent-Disposition: form-data; name=\"b\"; filename=\"f.bin\"\r\n\r\n222\r\n--B1--\r\n";
    assert(format_multipart::count_parts(payload, "B1") == 2);
    var pos: i64 = 0;
    assert(format_multipart::next_part(payload, "B1", pos, part) == 0);
    assert(part.name[..] == "a" && part.body[..] == "111");
    assert(format_multipart::next_part(payload, "B1", pos, part) == 0);
    assert(part.name[..] == "b" && part.filename[..] == "f.bin" && part.body[..] == "222");
    assert(format_multipart::next_part(payload, "B1", pos, part) == -1);

    // Write part round-trip
    var wire: u8[..255] = "";
    assert(format_multipart::write_part(part, "B1", wire) == 0);
    var rt = format_multipart::FormPart { .. };
    var rt_pos: i64 = 0;
    var full = str(wire[..]);
    full.append("--B1--\r\n");
    assert(format_multipart::next_part(full[..], "B1", rt_pos, rt) == 0);
    assert(rt.name[..] == "b" && rt.filename[..] == "f.bin" && rt.body[..] == "222");

    print("E2E OK");
}
