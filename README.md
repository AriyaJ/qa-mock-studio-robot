# QA Mock Studio — Robot Framework Automation Suite

Keyword-driven automated end-to-end test suite in **Robot Framework** using **Browser Library (Playwright engine)** and a custom Python verification library (`libraries/FileVerifier.py`) powered by **Pillow**, **pypdf**, **openpyxl**, and **python-docx**.

## Test Suites

Every tab covers **Positive**, **Negative**, and **Edge / Boundary** scenarios with Robot tags (`positive`, `negative`, `edge`, `mock-data`, `mock-image`, `mock-file`):

- `tests/01_mock_data.robot`: Thai / English / Mixed personal data, Mod 11 Thai ID checksum, exact & range character lengths (`codeUnits` vs `graphemes`), deterministic seed, JSON/CSV export verification, invalid input errors, 1-char edge case.
- `tests/02_mock_image.robot`: `600×600` PNG / JPEG / WebP / SVG verified by Pillow / XML parser, exact target sizes (`500 KB`, `200 KB`), presets, `151 MB` & `150.1 MB` rejection, `1×1 px` & `150 MB` boundary verification.
- `tests/03_mock_file.robot`: PDF page count + Thai text extraction via `pypdf`, Word `.docx` page breaks via `python-docx`, Excel `.xlsx` sheet/row counts + leading-zero phone & 13-digit Thai ID preserved as Text via `openpyxl`, `151 MB` rejection, `150 MB` boundary PDF verification.
- `tests/04_navigation_edge.robot`: Tab isolation and state persistence across all 3 tabs.

## Local Execution

```bash
python -m venv .venv
.venv\Scripts\activate      # Windows (or source .venv/bin/activate on macOS/Linux)
pip install -r requirements.txt
rfbrowser init chromium

# Against local preview server (default http://127.0.0.1:4173)
robot --outputdir results tests/

# Against deployed Vercel URL
robot --outputdir results --variable BASE_URL:https://your-app.vercel.app tests/
```

Open `results/report.html` and `results/log.html` to view detailed HTML test reports.
