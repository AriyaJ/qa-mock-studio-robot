*** Settings ***
Documentation     Verify clean tab separation and state preservation when switching between all 3 modules.
Resource          ../resources/common.resource
Test Setup        Open Mock Studio
Test Teardown     Close Mock Studio

*** Test Cases ***
Tab Panels Are Isolated And Preserve User State
    [Tags]    navigation    edge
    Wait For Elements State    [data-testid="panel-mock-data"]     visible
    Wait For Elements State    [data-testid="panel-mock-image"]    hidden
    Wait For Elements State    [data-testid="panel-mock-file"]     hidden

    Fill Text    [data-testid="data-seed-input"]    rf-persist-seed
    Switch To Tab    image
    Wait For Elements State    [data-testid="panel-mock-data"]    hidden
    Fill Text    [data-testid="img-width-input"]    800

    Switch To Tab    file
    Wait For Elements State    [data-testid="panel-mock-image"]    hidden
    Fill Text    [data-testid="file-name-input"]    rf-persisted

    Switch To Tab    data
    Get Property    [data-testid="data-seed-input"]    value    ==    rf-persist-seed
    Switch To Tab    image
    Get Property    [data-testid="img-width-input"]    value    ==    800
    Switch To Tab    file
    Get Property    [data-testid="file-name-input"]    value    ==    rf-persisted
