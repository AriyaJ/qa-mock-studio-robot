*** Settings ***
Resource    common.resource

*** Keywords ***
Select Data Language
    [Arguments]    ${language}
    Select Options By    [data-testid="data-language-select"]    value    ${language}

Generate Mock Data
    Click    [data-testid="btn-generate-data"]

Get Record Field
    [Arguments]    ${index}    ${field_testid}
    ${text}=    Get Text    [data-testid="data-record-card-${index}"] [data-testid="${field_testid}"]
    RETURN    ${text}
