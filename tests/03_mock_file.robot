*** Settings ***
Documentation     Automated test suite for Tab 3 (Mock File) covering PDF, Excel, Word — Positive, Negative, and Edge cases.
Resource          ../resources/mock_file.resource
Test Setup        Open Mock Studio
Test Teardown     Close Mock Studio

*** Test Cases ***
Generate Thai PDF With Exact Pages And Target Size
    [Tags]    mock-file    positive
    Switch To Tab    file
    Select Options By    [data-testid="file-type-select"]    value    pdf
    Select Options By    [data-testid="file-language-select"]    value    th
    Fill Text    [data-testid="file-name-input"]    rf-thai-doc
    Fill Text    [data-testid="file-pages-input"]    3
    Enable File Target Size    500    KB
    ${path}=    Download Mock File
    Verify Pdf File    ${path}    3    512000    require_thai_text=${True}
    Remove File If Exists    ${path}

Generate Word Docx With Exact Page Breaks And Target Size
    [Tags]    mock-file    positive
    Switch To Tab    file
    Select Options By    [data-testid="file-type-select"]    value    docx
    Select Options By    [data-testid="file-language-select"]    value    mixed
    Fill Text    [data-testid="file-name-input"]    rf-word-4p
    Fill Text    [data-testid="file-pages-input"]    4
    Enable File Target Size    500    KB
    ${path}=    Download Mock File
    Verify Docx File    ${path}    4    512000
    Remove File If Exists    ${path}

Generate Excel Xlsx Preserving Leading Zeros And Thai ID At Exact Size
    [Tags]    mock-file    positive
    Switch To Tab    file
    Select Options By    [data-testid="file-type-select"]    value    xlsx
    Select Options By    [data-testid="file-language-select"]    value    th
    Fill Text    [data-testid="file-name-input"]    rf-users
    Fill Text    [data-testid="file-sheets-input"]    2
    Fill Text    [data-testid="file-rows-input"]    15
    Enable File Target Size    500    KB
    ${path}=    Download Mock File
    Verify Excel File    ${path}    2    15    512000
    Remove File If Exists    ${path}

Reject File Over 150 MB And Invalid Structure Inputs
    [Tags]    mock-file    negative
    Switch To Tab    file
    Select Options By    [data-testid="file-type-select"]    value    pdf
    Enable File Target Size    151    MB
    Click    [data-testid="btn-generate-file"]
    Get Text    [data-testid="file-error"]    contains    150 MB

    Disable File Target Size
    Fill Text    [data-testid="file-pages-input"]    0
    Click    [data-testid="btn-generate-file"]
    Get Text    [data-testid="file-error"]    contains    between 1 and 200

    Fill Text    [data-testid="file-pages-input"]    201
    Click    [data-testid="btn-generate-file"]
    Get Text    [data-testid="file-error"]    contains    between 1 and 200

    Fill Text    [data-testid="file-pages-input"]    10
    Enable File Target Size    1    KB
    Click    [data-testid="btn-generate-file"]
    Get Text    [data-testid="file-error"]    contains    too small

    Select Options By    [data-testid="file-type-select"]    value    xlsx
    Disable File Target Size
    Fill Text    [data-testid="file-sheets-input"]    21
    Click    [data-testid="btn-generate-file"]
    Get Text    [data-testid="file-error"]    contains    between 1 and 20

Verify Single Unit Boundaries And 150 MB Max PDF
    [Tags]    mock-file    edge
    Switch To Tab    file
    Select Options By    [data-testid="file-type-select"]    value    pdf
    Fill Text    [data-testid="file-pages-input"]    1
    Disable File Target Size
    ${pdf1}=    Download Mock File
    Verify Pdf File    ${pdf1}    1
    Remove File If Exists    ${pdf1}

    Select Options By    [data-testid="file-type-select"]    value    docx
    Fill Text    [data-testid="file-pages-input"]    1
    ${docx1}=    Download Mock File
    Verify Docx File    ${docx1}    1
    Remove File If Exists    ${docx1}

    Select Options By    [data-testid="file-type-select"]    value    xlsx
    Fill Text    [data-testid="file-sheets-input"]    1
    Fill Text    [data-testid="file-rows-input"]    1
    ${xlsx1}=    Download Mock File
    Verify Excel File    ${xlsx1}    1    1
    Remove File If Exists    ${xlsx1}

    Select Options By    [data-testid="file-type-select"]    value    pdf
    Fill Text    [data-testid="file-pages-input"]    1
    Enable File Target Size    150.1    MB
    Click    [data-testid="btn-generate-file"]
    Get Text    [data-testid="file-error"]    contains    150 MB

    Click    [data-testid="file-size-preset-150mb"]
    ${max_pdf}=    Download Mock File
    Verify File Exact Size And Hex Header    ${max_pdf}    157286400    255044462d    %%EOF
    Remove File If Exists    ${max_pdf}

Document Specification Updates Live And Filters Selected Format
    [Tags]    mock-file    positive
    Switch To Tab    file
    Select Options By    [data-testid="file-type-select"]    value    pdf
    Wait For Elements State    [data-testid="spec-card-pdf"]     visible
    Get Element Count          [data-testid="spec-card-xlsx"]    ==    0
    Get Element Count          [data-testid="spec-card-docx"]    ==    0
    Fill Text    [data-testid="file-name-input"]    rf-live
    Fill Text    [data-testid="file-pages-input"]   7
    Get Text     [data-testid="spec-filename"]      ==    rf-live.pdf
    Get Text     [data-testid="spec-structure"]     contains    7 page(s)

    Select Options By    [data-testid="file-type-select"]    value    xlsx
    Wait For Elements State    [data-testid="spec-card-xlsx"]    visible
    Get Element Count          [data-testid="spec-card-pdf"]     ==    0
    Get Element Count          [data-testid="spec-card-docx"]    ==    0
    Fill Text    [data-testid="file-sheets-input"]    3
    Fill Text    [data-testid="file-rows-input"]      10
    Get Text     [data-testid="spec-filename"]        ==    rf-live.xlsx
    Get Text     [data-testid="spec-structure"]       contains    3 sheet(s) × 10 row(s)

    Select Options By    [data-testid="file-type-select"]    value    docx
    Wait For Elements State    [data-testid="spec-card-docx"]    visible
    Get Element Count          [data-testid="spec-card-pdf"]     ==    0
    Get Element Count          [data-testid="spec-card-xlsx"]    ==    0
    Get Text     [data-testid="spec-filename"]        ==    rf-live.docx
