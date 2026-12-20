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
    print("E2E OK");
}
