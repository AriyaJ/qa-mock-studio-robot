*** Settings ***
Library    Browser    enable_playwright_debug=disabled
Library    ../libraries/FileVerifier.py

*** Variables ***
${BASE_URL}        http://127.0.0.1:4173
${HEADLESS}        ${True}
${BROWSER}         chromium

*** Keywords ***
Open Mock Studio
    New Browser    browser=${BROWSER}    headless=${HEADLESS}
    New Context    acceptDownloads=${True}    viewport={'width': 1440, 'height': 900}
    New Page       ${BASE_URL}
    Wait For Elements State    [data-testid="panel-mock-data"]    visible    timeout=15s

Close Mock Studio
    Close Browser

Switch To Tab
    [Arguments]    ${tab_name}
    Click    [data-testid="tab-mock-${tab_name}"]
    Wait For Elements State    [data-testid="panel-mock-${tab_name}"]    visible    timeout=10s
