*** Settings ***
Documentation     Automated test suite for Tab 2 (Mock Image) covering Positive, Negative, and Edge cases.
Resource          ../resources/mock_image.resource
Test Setup        Open Mock Studio
Test Teardown     Close Mock Studio

*** Test Cases ***
Generate 600x600 Images Across All Formats
    [Tags]    mock-image    positive
    Switch To Tab    image
    Click    [data-testid="img-preset-600"]
    Fill Text    [data-testid="img-text-input"]    ทดสอบ 600x600
    FOR    ${fmt}    IN    png    jpeg    webp    svg
        Select Options By    [data-testid="img-format-select"]    value    ${fmt}
        ${path}=    Download Mock Image
        Verify Image File    ${path}    ${fmt}    600    600
        Remove File If Exists    ${path}
    END

Generate Exact Target File Size Images
    [Tags]    mock-image    positive
    Switch To Tab    image
    Click    [data-testid="img-preset-600"]
    Select Options By    [data-testid="img-style-select"]    value    pattern
    Enable Image Target Size    500    KB
    FOR    ${fmt}    IN    png    jpeg    webp
        Select Options By    [data-testid="img-format-select"]    value    ${fmt}
        ${path}=    Download Mock Image
        Verify Image File    ${path}    ${fmt}    600    600    512000
        Remove File If Exists    ${path}
    END

    Select Options By    [data-testid="img-format-select"]    value    svg
    Enable Image Target Size    200    KB
    ${svg_path}=    Download Mock Image
    Verify Image File    ${svg_path}    svg    600    600    204800
    Remove File If Exists    ${svg_path}

Reject Image Target Size Over 150 MB And Invalid Dimensions
    [Tags]    mock-image    negative
    Switch To Tab    image
    Enable Image Target Size    151    MB
    Click    [data-testid="btn-download-image"]
    Get Text    [data-testid="img-error"]    contains    150 MB

    Disable Image Target Size
    Fill Text    [data-testid="img-width-input"]    0
    Click    [data-testid="btn-download-image"]
    Get Text    [data-testid="img-error"]    contains    width

    Fill Text    [data-testid="img-width-input"]    9000
    Click    [data-testid="btn-download-image"]
    Get Text    [data-testid="img-error"]    contains    8192

    Click    [data-testid="img-preset-1920"]
    Select Options By    [data-testid="img-format-select"]    value    png
    Enable Image Target Size    0.1    KB
    Click    [data-testid="btn-download-image"]
    Get Text    [data-testid="img-error"]    contains    too small

Verify Image Boundaries 1x1 And 150 MB Limit
    [Tags]    mock-image    edge
    Switch To Tab    image
    Fill Text    [data-testid="img-width-input"]    1
    Fill Text    [data-testid="img-height-input"]    1
    Select Options By    [data-testid="img-format-select"]    value    png
    ${tiny}=    Download Mock Image
    Verify Image File    ${tiny}    png    1    1
    Remove File If Exists    ${tiny}

    Click    [data-testid="img-preset-256"]
    Enable Image Target Size    150.1    MB
    Click    [data-testid="btn-download-image"]
    Get Text    [data-testid="img-error"]    contains    150 MB

    Click    [data-testid="img-size-preset-150mb"]
    ${max_path}=    Download Mock Image
    Verify File Exact Size And Hex Header    ${max_path}    157286400    89504e47
    Remove File If Exists    ${max_path}
