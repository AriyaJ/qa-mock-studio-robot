"""Custom Robot Framework library to verify mock personal data, images, PDF, Excel, and Word files."""

from __future__ import annotations

import csv
import json
import os
import re
import unicodedata
import zipfile
from xml.etree import ElementTree as ET

from docx import Document
from openpyxl import load_workbook
from PIL import Image
from pypdf import PdfReader
from robot.api.deco import keyword, library


@library(scope="GLOBAL", auto_keywords=False)
class FileVerifier:
    """Binary and semantic verification keywords for QA Mock Studio outputs."""

    @staticmethod
    def _is_valid_thai_id(thai_id: str) -> bool:
        clean = str(thai_id).replace("-", "").strip()
        if not re.fullmatch(r"[1-8]\d{12}", clean):
            return False
        total = sum(int(clean[i]) * (13 - i) for i in range(12))
        expected = (11 - (total % 11)) % 10
        return int(clean[12]) == expected

    @keyword("Verify Thai ID Valid")
    def verify_thai_id_valid(self, thai_id: str) -> None:
        if not self._is_valid_thai_id(thai_id):
            raise AssertionError(f"Invalid Thai National ID (Mod 11 failed): {thai_id!r}")

    @keyword("Verify Matches Regex")
    def verify_matches_regex(self, text: str, pattern: str) -> None:
        if not re.search(pattern, str(text)):
            raise AssertionError(f"Value {text!r} does not match regex {pattern!r}")

    @keyword("Verify Thai Text Present")
    def verify_thai_text_present(self, text: str) -> None:
        if not re.search(r"[\u0E00-\u0E7F]", str(text)):
            raise AssertionError(f"Expected Thai characters in {text!r}, but found none.")

    @staticmethod
    def _count_visible_graphemes(text: str) -> int:
        """Approximate V8 Intl.Segmenter('th', granularity='grapheme') cluster count."""
        count = 0
        for i, ch in enumerate(text):
            cat = unicodedata.category(ch)
            if cat in ("Mn", "Mc"):
                continue
            if i > 0 and ch == "\u0e33":
                # Thai Sara Am combines with the preceding consonant/tone cluster in UAX #29
                continue
            count += 1
        return count

    @keyword("Verify Char Length")
    def verify_char_length(self, text: str, expected_len: int, mode: str = "graphemes") -> None:
        expected = int(expected_len)
        if mode == "codeUnits":
            actual = len(text.encode("utf-16-le")) // 2
        elif mode == "graphemes":
            actual = self._count_visible_graphemes(text)
        else:
            raise ValueError(f"Unsupported count mode: {mode}")
        if actual != expected:
            raise AssertionError(
                f"Expected length {expected} ({mode}), got {actual} for text {text[:60]!r}..."
            )

    @keyword("Verify Char Length In Range")
    def verify_char_length_in_range(
        self, text: str, min_len: int, max_len: int, mode: str = "graphemes"
    ) -> None:
        min_v, max_v = int(min_len), int(max_len)
        if mode == "codeUnits":
            actual = len(text.encode("utf-16-le")) // 2
        else:
            actual = self._count_visible_graphemes(text)
        if not (min_v <= actual <= max_v):
            raise AssertionError(
                f"Expected length in [{min_v}, {max_v}] ({mode}), got {actual}."
            )

    @keyword("Verify Displayed Char Count Ratio")
    def verify_thai_code_units_ge_graphemes(self, badge_text: str) -> None:
        m = re.search(r"Code Units:\s*(\d+)\s*\|\s*Graphemes:\s*(\d+)", badge_text)
        if not m:
            raise AssertionError(f"Cannot parse char count badge: {badge_text!r}")
        cu, gr = int(m.group(1)), int(m.group(2))
        if cu < gr:
            raise AssertionError(f"Expected Code Units ({cu}) >= Graphemes ({gr})")

    @keyword("Verify Image File")
    def verify_image_file(
        self,
        file_path: str,
        expected_format: str,
        expected_width: int,
        expected_height: int,
        expected_bytes: int | None = None,
    ) -> int:
        if not os.path.exists(file_path):
            raise AssertionError(f"Downloaded image does not exist: {file_path}")
        actual_size = os.path.getsize(file_path)
        if expected_bytes is not None and str(expected_bytes).lower() != "none":
            exp = int(expected_bytes)
            if actual_size != exp:
                raise AssertionError(
                    f"Expected image size {exp} bytes, got {actual_size} bytes ({file_path})."
                )

        exp_w, exp_h = int(expected_width), int(expected_height)
        fmt = expected_format.lower()

        if fmt == "svg":
            with open(file_path, "r", encoding="utf-8") as fh:
                content = fh.read()
            root = ET.fromstring(content)
            w = int(root.attrib["width"])
            h = int(root.attrib["height"])
            if (w, h) != (exp_w, exp_h):
                raise AssertionError(f"Expected SVG {exp_w}x{exp_h}, got {w}x{h}")
            return actual_size

        with Image.open(file_path) as img:
            img.verify()
        with Image.open(file_path) as img:
            actual_fmt = (img.format or "").lower()
            expected_pil = "jpeg" if fmt in ("jpg", "jpeg") else fmt
            if actual_fmt != expected_pil:
                raise AssertionError(f"Expected image format {expected_pil}, got {actual_fmt}")
            if img.size != (exp_w, exp_h):
                raise AssertionError(f"Expected image size {exp_w}x{exp_h}, got {img.size[0]}x{img.size[1]}")
        return actual_size

    @keyword("Verify File Exact Size And Hex Header")
    def verify_file_exact_size_and_hex_header(
        self, file_path: str, expected_bytes: int, expected_hex_header: str, expected_tail: str = ""
    ) -> None:
        exp = int(expected_bytes)
        actual = os.path.getsize(file_path)
        if actual != exp:
            raise AssertionError(f"Expected {exp} bytes, got {actual} bytes.")
        expected_head_bytes = bytes.fromhex(expected_hex_header)
        with open(file_path, "rb") as fh:
            head = fh.read(len(expected_head_bytes))
            if head != expected_head_bytes:
                raise AssertionError(
                    f"Header mismatch: expected {expected_head_bytes!r}, got {head!r}"
                )
            if expected_tail:
                seek_pos = max(0, actual - 64)
                fh.seek(seek_pos)
                tail = fh.read(64)
                if expected_tail.encode("ascii") not in tail:
                    raise AssertionError(f"Tail missing {expected_tail!r}, got {tail!r}")

    @keyword("Verify Pdf File")
    def verify_pdf_file(
        self,
        file_path: str,
        expected_pages: int,
        expected_bytes: int | None = None,
        require_thai_text: bool = False,
    ) -> int:
        actual_size = os.path.getsize(file_path)
        if expected_bytes is not None and str(expected_bytes).lower() != "none":
            exp = int(expected_bytes)
            if actual_size != exp:
                raise AssertionError(f"Expected PDF size {exp} bytes, got {actual_size} bytes.")

        reader = PdfReader(file_path)
        actual_pages = len(reader.pages)
        exp_pages = int(expected_pages)
        if actual_pages != exp_pages:
            raise AssertionError(f"Expected {exp_pages} PDF page(s), got {actual_pages}.")

        if require_thai_text:
            first_text = reader.pages[0].extract_text() or ""
            if not re.search(r"[\u0E00-\u0E7F]", first_text):
                raise AssertionError(
                    f"Expected Thai text inside PDF page 1, extracted: {first_text[:120]!r}"
                )
            # Verify Sarabun GSUB combining glyphs are mapped in CIDFontType2 /W with width 0
            resources = reader.pages[0].get("/Resources")
            if resources is None:
                raise AssertionError("PDF page 1 is missing /Resources.")
            fonts = resources.get_object().get("/Font")
            if fonts is None:
                raise AssertionError("PDF page 1 is missing /Font dictionary.")
            cid_font = None
            for font_ref in fonts.get_object().values():
                font_obj = font_ref.get_object()
                descendants = font_obj.get("/DescendantFonts")
                if descendants:
                    candidate = descendants.get_object()[0].get_object()
                    if candidate.get("/Subtype") == "/CIDFontType2":
                        cid_font = candidate
                        break
            if cid_font is None:
                raise AssertionError("PDF page 1 is missing CIDFontType2 descendant font.")
            w_arr = cid_font.get("/W")
            if w_arr is None:
                raise AssertionError("PDF CIDFontType2 is missing /W widths array.")
            w_obj = w_arr.get_object()
            start_gid = int(w_obj[0])
            widths_list = list(w_obj[1].get_object()) if hasattr(w_obj[1], "get_object") else list(w_obj[1])
            if start_gid != 0 or len(widths_list) != 777:
                raise AssertionError(
                    f"Expected /W starting at 0 with 777 entries, got start={start_gid}, len={len(widths_list)}"
                )
            for gid in (736, 739, 750, 761, 762):
                width_val = float(widths_list[gid])
                if width_val != 0.0:
                    raise AssertionError(
                        f"Expected Thai GSUB combining glyph {gid} width 0, got {width_val}"
                    )
        return actual_size

    @keyword("Verify Excel File")
    def verify_excel_file(
        self,
        file_path: str,
        expected_sheets: int,
        expected_rows: int,
        expected_bytes: int | None = None,
    ) -> int:
        actual_size = os.path.getsize(file_path)
        if expected_bytes is not None and str(expected_bytes).lower() != "none":
            exp = int(expected_bytes)
            if actual_size != exp:
                raise AssertionError(f"Expected XLSX size {exp} bytes, got {actual_size} bytes.")

        with open(file_path, "rb") as fh:
            wb = load_workbook(fh)
        exp_sheets = int(expected_sheets)
        exp_rows = int(expected_rows)
        if len(wb.sheetnames) != exp_sheets:
            raise AssertionError(f"Expected {exp_sheets} sheet(s), got {len(wb.sheetnames)}.")

        for name in wb.sheetnames:
            ws = wb[name]
            if ws.max_row != exp_rows + 1:
                raise AssertionError(
                    f"Sheet {name!r}: expected {exp_rows + 1} rows (incl header), got {ws.max_row}."
                )
            for r in range(2, exp_rows + 2):
                phone = ws.cell(row=r, column=3).value
                thai_id = ws.cell(row=r, column=4).value
                if not isinstance(phone, str) or not re.fullmatch(r"0[689]\d{8}", phone):
                    raise AssertionError(
                        f"Sheet {name!r} row {r}: phone not preserved as Text with leading 0: {phone!r}"
                    )
                if not isinstance(thai_id, str) or not self._is_valid_thai_id(thai_id):
                    raise AssertionError(
                        f"Sheet {name!r} row {r}: invalid Thai ID string: {thai_id!r}"
                    )
        wb.close()
        return actual_size

    @keyword("Verify Docx File")
    def verify_docx_file(
        self,
        file_path: str,
        expected_pages: int,
        expected_bytes: int | None = None,
    ) -> int:
        actual_size = os.path.getsize(file_path)
        if expected_bytes is not None and str(expected_bytes).lower() != "none":
            exp = int(expected_bytes)
            if actual_size != exp:
                raise AssertionError(f"Expected DOCX size {exp} bytes, got {actual_size} bytes.")

        doc = Document(file_path)
        if len(doc.paragraphs) == 0:
            raise AssertionError("DOCX contains zero paragraphs.")

        with zipfile.ZipFile(file_path, "r") as zf:
            xml_text = zf.read("word/document.xml").decode("utf-8")
        page_breaks = len(re.findall(r'w:type="page"', xml_text))
        exp_breaks = int(expected_pages) - 1
        if page_breaks != exp_breaks:
            raise AssertionError(
                f"Expected {exp_breaks} explicit page break(s) for {expected_pages} pages, got {page_breaks}."
            )
        return actual_size

    @keyword("Verify Json File Records")
    def verify_json_file_records(self, file_path: str, expected_count: int) -> None:
        with open(file_path, "r", encoding="utf-8") as fh:
            data = json.load(fh)
        exp = int(expected_count)
        if not isinstance(data, list) or len(data) != exp:
            raise AssertionError(f"Expected {exp} JSON records, got {type(data).__name__} len={len(data) if isinstance(data, list) else 'N/A'}")
        for rec in data:
            self.verify_thai_id_valid(rec["thaiId"])

    @keyword("Verify Csv File Records")
    def verify_csv_file_records(self, file_path: str, expected_count: int) -> None:
        with open(file_path, "rb") as fh:
            raw = fh.read()
        if not raw.startswith(b"\xef\xbb\xbf"):
            raise AssertionError("CSV export is missing UTF-8 BOM.")
        text = raw.decode("utf-8-sig")
        rows = list(csv.reader(text.splitlines()))
        exp = int(expected_count)
        if len(rows) != exp + 1:
            raise AssertionError(f"Expected {exp + 1} CSV lines (incl header), got {len(rows)}.")

    @keyword("Remove File If Exists")
    def remove_file_if_exists(self, file_path: str) -> None:
        if file_path and os.path.exists(file_path):
            os.remove(file_path)
