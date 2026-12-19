*** Settings ***
Documentation     Verify clean tab separation, UI language switcher (TH/EN), Light/Dark theme, and state persistence.
Resource          ../resources/common.resource
Test Setup        Open Mock Studio
Test Teardown     Close Mock Studio

*** Test Cases ***
Tab Panels Are Isolated And Preserve User State
    [Tags]    navigation    edge
    Wait For Elements State    [data-testid="panel-mock-data"]     visible
    Wait For Elements State    [data-testid="panel-mock-image"]    hidden
    Wait For Elements State    [data-testid="panel-mock-file"]     hidden

    Fill Text    [data-testid="data-count-input"]    7
    Switch To Tab    image
    Wait For Elements State    [data-testid="panel-mock-data"]    hidden
    Fill Text    [data-testid="img-width-input"]    800

    Switch To Tab    file
    Wait For Elements State    [data-testid="panel-mock-image"]    hidden
    Fill Text    [data-testid="file-name-input"]    rf-persisted

    Switch To Tab    data
    Get Property    [data-testid="data-count-input"]    value    ==    7
    Switch To Tab    image
    Get Property    [data-testid="img-width-input"]    value    ==    800
    Switch To Tab    file
    Get Property    [data-testid="file-name-input"]    value    ==    rf-persisted

Switch UI Language Between EN And Thai Across All Tabs
    [Tags]    navigation    i18n    positive
    Get Text    [data-testid="tab-mock-data"]    contains    Mock Data
    Click       [data-testid="ui-lang-th"]
    Get Text    [data-testid="tab-mock-data"]     contains    ข้อมูลจำลอง
    Get Text    [data-testid="tab-mock-image"]    contains    สร้างรูปภาพ
    Get Text    [data-testid="tab-mock-file"]     contains    สร้างเอกสาร
    Get Text    [data-testid="data-heading"]      contains    สร้างข้อมูลส่วนบุคคล

    Switch To Tab    image
    Get Text    [data-testid="image-heading"]    contains    สร้างรูปภาพจำลอง

    Switch To Tab    file
    Get Text    [data-testid="file-heading"]     contains    สร้างเอกสารจำลอง

    Reload
    Get Text    [data-testid="tab-mock-data"]    contains    ข้อมูลจำลอง
    Click       [data-testid="ui-lang-en"]
    Get Text    [data-testid="tab-mock-data"]    contains    Mock Data

Toggle Light And Dark Theme And Persist Across Reload
    [Tags]    navigation    theme    positive
    Get Attribute    html    data-theme    ==    light
    Click    [data-testid="theme-toggle"]
    Get Attribute    html    data-theme    ==    dark

    Reload
    Get Attribute    html    data-theme    ==    dark

    Click    [data-testid="theme-toggle"]
    Get Attribute    html    data-theme    ==    light
