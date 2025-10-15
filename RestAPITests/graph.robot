*** Settings ***
Library    RequestsLibrary
Library    BuiltIn

*** Variables ***
${GRAPHQL_URL}    https://countries.trevorblades.com/
${HEADERS}        {"Content-Type":"application/json"}

*** Test Cases ***
GraphQL - List Countries In Asia And Loop
    [Documentation]    Query the Asia continent and iterate over its countries array.
    Create Session    gql    ${GRAPHQL_URL}    headers=${HEADERS}

    ${query}=    Catenate    SEPARATOR=\n
    ...    query ($code: ID!) {
    ...      continent(code: $code) {
    ...        name
    ...        countries {
    ...          code
     ${continent}=    Set Variable    ${json['data']['continent']}
    Should Be Equal As Strings    ${continent['name']}    Asia

    ${countries}=    Set Variable    ${continent['countries']}
    ${count}=    Get Length    ${countries}
    Should Be True    ${count} > 0

    FOR    ${country}    IN    @{countries}
        Log To Console    ${country['code']} - ${country['name']} (Capital: ${country['capital']})
        Should Contain    ${country}    code
        Should Contain    ${country}    name
    END
