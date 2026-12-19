*** Settings ***
Documentation     Automated test suite for Tab 1 (Mock Data) covering Positive, Negative, and Edge cases.
Resource          ../resources/mock_data.resource
Test Setup        Open Mock Studio
Test Teardown     Close Mock Studio

*** Test Cases ***
Removed Controls Are Not Rendered
    [Tags]    mock-data    positive
    Get Element Count    [data-testid="data-seed-input"]         ==    0
    Get Element Count    [data-testid="paragraph-count-mode"]    ==    0
    Get Element Count    [data-testid="paragraph-cut-mode"]      ==    0
    Wait For Elements State    [data-testid="paragraph-mode-note"]    visible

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
        Verify Char Length          ${para}       120    graphemes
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

Verify Range Paragraph Length With Visible Characters
    [Tags]    mock-data    positive
    Select Data Language    th
    Fill Text    [data-testid="data-count-input"]    3
    Select Options By    [data-testid="paragraph-length-mode"]    value    range
    Fill Text    [data-testid="paragraph-min-length"]    50
    Fill Text    [data-testid="paragraph-max-length"]    100
    Generate Mock Data
    FOR    ${i}    IN RANGE    3
        ${para}=    Get Record Field    ${i}    data-record-paragraph
        Verify Char Length In Range    ${para}    50    100    graphemes
    END

Export Valid JSON And CSV Files
    [Tags]    mock-data    positive
    Fill Text    [data-testid="data-count-input"]    2
    Generate Mock Data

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

Support Single Visible Thai Character
    [Tags]    mock-data    edge
    Select Data Language    th
    Fill Text    [data-testid="data-count-input"]    1
    Fill Text    [data-testid="paragraph-exact-length"]    1
    Generate Mock Data
    ${one}=    Get Record Field    0    data-record-paragraph
    Verify Char Length    ${one}    1    graphemes

Enforce Min Max Field Lengths For Full Name Email Address
    [Tags]    mock-data    positive
    Select Data Language    th
    Uncheck Checkbox    [data-testid="field-bva-edge-toggle"]
    Check Checkbox    [data-testid="fullname-length-enable"]
    Fill Text         [data-testid="fullname-min-length"]    15
    Fill Text         [data-testid="fullname-max-length"]    30
    Check Checkbox    [data-testid="email-length-enable"]
    Fill Text         [data-testid="email-min-length"]       15
    Fill Text         [data-testid="email-max-length"]       35
    Check Checkbox    [data-testid="address-length-enable"]
    Fill Text         [data-testid="address-min-length"]     40
    Fill Text         [data-testid="address-max-length"]     80
    Fill Text         [data-testid="data-count-input"]       4
    Generate Mock Data
    FOR    ${i}    IN RANGE    4
        ${name}=       Get Record Field    ${i}    data-record-name
        ${email}=      Get Record Field    ${i}    data-record-email
        ${address}=    Get Record Field    ${i}    data-record-address
        Verify Char Length In Range    ${name}       15    30    graphemes
        Verify Char Length In Range    ${email}      15    35    codeUnits
        Verify Matches Regex           ${email}      ^[a-z0-9]+([._-]?[a-z0-9]+)*@[a-z0-9-]+(\\.[a-z0-9-]+)+$
        Verify Char Length In Range    ${address}    40    80    graphemes
    END

Reject Invalid Field Length Controls
    [Tags]    mock-data    negative
    Check Checkbox    [data-testid="fullname-length-enable"]
    Fill Text         [data-testid="fullname-min-length"]    40
    Fill Text         [data-testid="fullname-max-length"]    10
    Generate Mock Data
    Get Text    [data-testid="data-error"]    contains    Full Name minimum length cannot be greater than maximum
    Uncheck Checkbox    [data-testid="fullname-length-enable"]

    Check Checkbox    [data-testid="email-length-enable"]
    Fill Text         [data-testid="email-min-length"]    5
    Fill Text         [data-testid="email-max-length"]    40
    Generate Mock Data
    Get Text    [data-testid="data-error"]    contains    between 6 and 254

Support Exact Min Equals Max Field Lengths
    [Tags]    mock-data    edge
    Select Data Language    en
    Uncheck Checkbox    [data-testid="field-bva-edge-toggle"]
    Check Checkbox    [data-testid="fullname-length-enable"]
    Fill Text         [data-testid="fullname-min-length"]    14
    Fill Text         [data-testid="fullname-max-length"]    14
    Check Checkbox    [data-testid="email-length-enable"]
    Fill Text         [data-testid="email-min-length"]       6
    Fill Text         [data-testid="email-max-length"]       6
    Check Checkbox    [data-testid="address-length-enable"]
    Fill Text         [data-testid="address-min-length"]     25
    Fill Text         [data-testid="address-max-length"]     25
    Fill Text         [data-testid="data-count-input"]       2
    Generate Mock Data
    ${name}=       Get Record Field    0    data-record-name
    ${email}=      Get Record Field    0    data-record-email
    ${address}=    Get Record Field    0    data-record-address
    Verify Char Length      ${name}       14    graphemes
    Verify Char Length      ${email}      6     codeUnits
    Verify Matches Regex    ${email}      ^[a-z0-9]@[a-z0-9]\\.[a-z]{2}$
    Verify Char Length      ${address}    25    graphemes

Generate BVA Out Of Range Edge Cases At Position 1 And 2
    [Tags]    mock-data    bva    positive
    Select Data Language    th
    Check Checkbox    [data-testid="fullname-length-enable"]
    Fill Text         [data-testid="fullname-min-length"]    6
    Fill Text         [data-testid="fullname-max-length"]    8
    Get Property      [data-testid="data-count-input"]    value    ==    5
    Generate Mock Data

    ${n0}=    Get Record Field    0    data-record-name
    ${n1}=    Get Record Field    1    data-record-name
    ${n2}=    Get Record Field    2    data-record-name
    ${n3}=    Get Record Field    3    data-record-name
    ${n4}=    Get Record Field    4    data-record-name
    Verify Char Length    ${n0}    5    graphemes
    Verify Char Length    ${n1}    9    graphemes
    Verify Char Length    ${n2}    6    graphemes
    Verify Char Length    ${n3}    7    graphemes
    Verify Char Length    ${n4}    8    graphemes
    Get Text    [data-testid="data-record-card-0"] [data-testid="data-record-bva-badge"]    contains    Min−1
    Get Text    [data-testid="data-record-card-1"] [data-testid="data-record-bva-badge"]    contains    Max+1

Verify Three Column Equal Size BVA Layout With Scrollbars And Independent Numbering
    [Tags]    mock-data    bva    positive
    Set Viewport Size    1920    1080
    Check Checkbox    [data-testid="fullname-length-enable"]
    Fill Text         [data-testid="fullname-min-length"]    20
    Fill Text         [data-testid="fullname-max-length"]    50
    Generate Mock Data
    Wait For Elements State    [data-testid="data-inrange-section"]    visible
    Wait For Elements State    [data-testid="data-bva-section"]        visible

    Get Text    [data-testid="data-inrange-section"] .record-index >> nth=0    ==    \#1
    Get Text    [data-testid="data-bva-section"] .record-index >> nth=0        ==    \#1

    ${layout}=    Evaluate JavaScript    body
    ...    () => {
    ...      const left = document.querySelector('[data-testid="panel-mock-data"] .config-card').getBoundingClientRect();
    ...      const mid = document.querySelector('[data-testid="data-inrange-section"]').getBoundingClientRect();
    ...      const right = document.querySelector('[data-testid="data-bva-section"]').getBoundingClientRect();
    ...      const midList = document.querySelector('[data-testid="data-inrange-section"] .records-list');
    ...      const rightList = document.querySelector('[data-testid="data-bva-section"] .records-list');
    ...      return {
    ...        widthDiff: Math.max(Math.abs(left.width - mid.width), Math.abs(mid.width - right.width)),
    ...        heightDiff: Math.max(Math.abs(left.height - mid.height), Math.abs(left.height - right.height)),
    ...        leftLtMid: left.x < mid.x,
    ...        midLtRight: mid.x < right.x,
    ...        midScrollOk: getComputedStyle(midList).overflowY === 'auto' && midList.scrollHeight > midList.clientHeight,
    ...        rightScrollOk: getComputedStyle(rightList).overflowY === 'auto' && rightList.scrollHeight > rightList.clientHeight,
    ...      };
    ...    }
    Should Be True    ${layout}[widthDiff] <= 1
    Should Be True    ${layout}[heightDiff] <= 1
    Should Be True    ${layout}[leftLtMid]
    Should Be True    ${layout}[midLtRight]
    Should Be True    ${layout}[midScrollOk]
    Should Be True    ${layout}[rightScrollOk]
