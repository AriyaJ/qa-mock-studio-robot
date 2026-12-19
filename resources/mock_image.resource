*** Settings ***
Resource    common.resource

*** Keywords ***
Enable Image Target Size
    [Arguments]    ${value}    ${unit}
    Check Checkbox    [data-testid="img-enable-size"]
    Fill Text         [data-testid="img-size-value"]    ${value}
    Select Options By    [data-testid="img-size-unit"]    value    ${unit}

Disable Image Target Size
    Uncheck Checkbox    [data-testid="img-enable-size"]

Download Mock Image
    Set Browser Timeout    60s
    ${dl_promise}=    Promise To Wait For Download
    Click    [data-testid="btn-download-image"]
    ${file_obj}=    Wait For    ${dl_promise}
    Set Browser Timeout    15s
    RETURN    ${file_obj.saveAs}
