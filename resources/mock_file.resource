*** Settings ***
Resource    common.resource

*** Keywords ***
Enable File Target Size
    [Arguments]    ${value}    ${unit}
    Check Checkbox    [data-testid="file-enable-size"]
    Fill Text         [data-testid="file-size-value"]    ${value}
    Select Options By    [data-testid="file-size-unit"]    value    ${unit}

Disable File Target Size
    Uncheck Checkbox    [data-testid="file-enable-size"]

Download Mock File
    Set Browser Timeout    60s
    ${dl_promise}=    Promise To Wait For Download
    Click    [data-testid="btn-generate-file"]
    ${file_obj}=    Wait For    ${dl_promise}
    Set Browser Timeout    15s
    RETURN    ${file_obj.saveAs}
