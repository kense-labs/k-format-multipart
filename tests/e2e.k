import std;
import format_multipart from "..";

fn main() {
    var part = format_multipart::FormPart { .. };
    let raw = "Content-Disposition: form-data; name=\"upload\"; filename=\"a.txt\"\r\n\r\nhello";
    assert(format_multipart::read_part(raw, part) == 0);
    assert(part.name[..] == "upload" && part.filename[..] == "a.txt" && part.body[..] == "hello");

    let rc_m = format_multipart::read_part("Content-Disposition: form-data\n\nhi", part);
    assert(rc_m == 2 && format_multipart::multipart_diagnostic(rc_m) == "missing_form_name");
    print("E2E OK");
}
