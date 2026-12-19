*** Settings ***
Documentation     Automated test suite for Tab 1 (Mock Data) covering Positive, Negative, and Edge cases.
Resource          ../resources/mock_data.resource
Test Setup        Open Mock Studio
Test Teardown     Close Mock Studio

*** Test Cases ***
Generate Thai Personal Data With Valid Checksum
    [Tags]    mock-data    positive
    Select Data Language    th
    Fill Text    [data-testid="data-count-input"]    3
    Fill Text    [data-testid="paragraph-exact-length"]    120
    Generate Mock Data
    Get Text    [data-testid="data-status"]    contains    Generated 3 records
    FOR    ${i}    IN RANGE    3
        ${name}=       Get Record Field    ${i}    data-record-name
        ${phone}=      Get Record Field    ${i}    data-record-phone
        ${thai_id}=    Get Record Field    ${i}    data-record-thai-id
        ${address}=    Get Record Field    ${i}    data-record-address
        ${para}=       Get Record Field    ${i}    data-record-paragraph
        Verify Thai Text Present    ${name}
        Verify Matches Regex        ${phone}      ^0[689]\\d{8}$
        Verify Thai ID Valid        ${thai_id}
        Verify Matches Regex        ${address}    \\d{5}$
        Verify Char Length          ${para}       120    codeUnits
    END

Generate English And Mixed Records With Hyphens
    [Tags]    mock-data    positive
    Select Data Language    en
    Fill Text    [data-testid="data-count-input"]    2
    Check Checkbox    [data-testid="data-phone-hyphen-toggle"]
    Check Checkbox    [data-testid="data-id-hyphen-toggle"]
    Generate Mock Data
    ${en_name}=     Get Record Field    0    data-record-name
    ${en_phone}=    Get Record Field    0    data-record-phone
    ${en_id}=       Get Record Field    0    data-record-thai-id
    Verify Matches Regex    ${en_name}     ^[A-Za-z.\\s]+$
    Verify Matches Regex    ${en_phone}    ^0[689]\\d-\\d{3}-\\d{4}$
    Verify Matches Regex    ${en_id}       ^[1-8]-\\d{4}-\\d{5}-\\d{2}-\\d$
    Verify Thai ID Valid    ${en_id}

    Select Data Language    mixed
    Fill Text    [data-testid="data-count-input"]    2
    Generate Mock Data
    ${rec0}=    Get Record Field    0    data-record-name
    ${rec1}=    Get Record Field    1    data-record-name
    Verify Thai Text Present    ${rec0}
    Verify Matches Regex        ${rec1}    ^[A-Za-z.\\s]+$

Verify Range Paragraph Length With Word Safe Cut
    [Tags]    mock-data    positive
    Select Data Language    en
    Fill Text    [data-testid="data-count-input"]    3
    Select Options By    [data-testid="paragraph-length-mode"]    value    range
    Fill Text    [data-testid="paragraph-min-length"]    50
    Fill Text    [data-testid="paragraph-max-length"]    100
    Select Options By    [data-testid="paragraph-cut-mode"]    value    wordSafe
    Generate Mock Data
    FOR    ${i}    IN RANGE    3
        ${para}=    Get Record Field    ${i}    data-record-paragraph
        Verify Char Length In Range    ${para}    50    100    codeUnits
    END

Verify Deterministic Seed And Export JSON CSV
    [Tags]    mock-data    positive
    Fill Text    [data-testid="data-seed-input"]    rf-seed-77
    Fill Text    [data-testid="data-count-input"]    2
    Generate Mock Data
    ${first_id}=    Get Record Field    0    data-record-thai-id

    Select Data Language    en
    Generate Mock Data

    Select Data Language    th
    Fill Text    [data-testid="data-seed-input"]    rf-seed-77
    Generate Mock Data
    ${second_id}=    Get Record Field    0    data-record-thai-id
    Should Be Equal    ${first_id}    ${second_id}

    ${json_dl}=    Promise To Wait For Download
    Click    [data-testid="btn-export-json"]
    ${json_obj}=    Wait For    ${json_dl}
    Verify Json File Records    ${json_obj.saveAs}    2
    Remove File If Exists       ${json_obj.saveAs}

    ${csv_dl}=    Promise To Wait For Download
    Click    [data-testid="btn-export-csv"]
    ${csv_obj}=    Wait For    ${csv_dl}
    Verify Csv File Records    ${csv_obj.saveAs}    2
    Remove File If Exists      ${csv_obj.saveAs}

Reject Invalid Record Count And Paragraph Range
    [Tags]    mock-data    negative
    Fill Text    [data-testid="data-count-input"]    0
    Generate Mock Data
    Get Text    [data-testid="data-error"]    contains    between 1 and 1000

    Fill Text    [data-testid="data-count-input"]    1001
    Generate Mock Data
    Get Text    [data-testid="data-error"]    contains    between 1 and 1000

    Fill Text    [data-testid="data-count-input"]    1
    Select Options By    [data-testid="paragraph-length-mode"]    value    range
    Fill Text    [data-testid="paragraph-min-length"]    250
    Fill Text    [data-testid="paragraph-max-length"]    100
    Generate Mock Data
    Get Text    [data-testid="data-error"]    contains    cannot be greater than maximum

Support Single Character And Thai Combining Mark Ratio
    [Tags]    mock-data    edge
    Select Data Language    th
    Fill Text    [data-testid="data-count-input"]    1
    Fill Text    [data-testid="paragraph-exact-length"]    1
    Select Options By    [data-testid="paragraph-count-mode"]    value    codeUnits
    Generate Mock Data
    ${one}=    Get Record Field    0    data-record-paragraph
    Verify Char Length    ${one}    1    codeUnits

    Fill Text    [data-testid="paragraph-exact-length"]    300
    Generate Mock Data
    ${badge}=    Get Record Field    0    data-record-char-count
    Verify Displayed Char Count Ratio    ${badge}
