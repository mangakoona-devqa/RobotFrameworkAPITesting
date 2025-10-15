*** Settings ***
Library    RequestsLibrary

*** Variables ***
${BASE_URL}    https://countries.trevorblades.com/

*** Test Cases ***
GraphQL Query Example
    [Documentation]    Run a GraphQL query to fetch country details and print the response
    Create Session    countries    ${BASE_URL}    headers={"Content-Type":"application/json"}

    ${query}=    Catenate    SEPARATOR=\n
    ...    query GetCountry {
    ...      country(code: "IN") {
    ...        name
    ...        capital
    ...        currency
    ...      }
    ...    }

    ${payload}=    Create Dictionary    query=${query}
    ${resp}=    Post On Session    countries    /    json=${payload}

    # Print full response to console
    Log To Console    ========= GraphQL Response =========
    Log To Console    ${resp.json()}
    Log To Console    ===================================

    # Assertions
    Should Be Equal As Integers    ${resp.status_code}    200
    Should Be Equal As Strings     ${resp.json()['data']['country']['name']}    India
---
*** Settings ***
Library    RequestsLibrary
Library    Collections
Library    BuiltIn

*** Variables ***
${GRAPHQL_URL}    https://graphqlzero.almansi.me/api
${HEADERS}        {"Content-Type":"application/json"}

*** Test Cases ***
GraphQL Query Example :: Fetch country (sanity)
    [Documentation]    Small passing GraphQL query example (uses a public countries GraphQL API).
    Create Session    countries    https://countries.trevorblades.com    headers=${HEADERS}
    ${query}=    Catenate    SEPARATOR=\n
    ...    query {
    ...      country(code: "IN") {
    ...        name
    ...        capital
    ...        currency
    ...      }
    ...    }
    ${body}=    Create Dictionary    query=${query}
    ${resp}=    Post On Session    countries    /    json=${body}
    Should Be Equal As Integers    ${resp.status_code}    200
    ${json}=    Set Variable    ${resp.json()}
    Log To Console    ======== GraphQL Response ========
    Log To Console    ${json}
    Log To Console    ================================
    Should Contain    ${json}    data
    Should Contain    ${json['data']}    country
    Should Be Equal As Strings    ${json['data']['country']['name']}    India

---
*** Settings ***
Library    RequestsLibrary
Library    BuiltIn

*** Variables ***
${GRAPHQL_URL}    https://graphqlzero.almansi.me/api
${HEADERS}        {"Content-Type":"application/json"}

*** Test Cases ***
GraphQL - Create Post And Validate
    [Documentation]    Create a post with a GraphQL mutation and validate returned fields.
    Create Session    gql    ${GRAPHQL_URL}    headers=${HEADERS}

    ${mutation}=    Catenate    SEPARATOR=\n
    ...    mutation ($input: CreatePostInput!) {
    ...      createPost(input: $input) {
    ...        id
    ...        title
    ...        body
    ...        user {
    ...          id
    ...        }
    ...      }
    ...    }

    ${post_payload}=    Create Dictionary    title=GraphQL Demo Title    body=GraphQL Demo Body    userId=1
    ${vars}=            Create Dictionary    input=${post_payload}
    ${body}=            Create Dictionary    query=${mutation}    variables=${vars}

    ${resp}=    Post On Session    gql    /    json=${body}
    Log To Console    ======== GraphQL Mutation Response ========
    Log To Console    status: ${resp.status_code}
    Log To Console    ${resp.json()}
    Log To Console    =====================================

    Should Be Equal As Integers    ${resp.status_code}    200
    ${json}=    Set Variable    ${resp.json()}

    # If GraphQL returned errors, fail with helpful debug
    Run Keyword If    ${json.get('errors')}    Fail    GraphQL returned errors: ${json['errors']}

    Should Contain    ${json}    data
    Should Contain    ${json['data']}    createPost
    ${created}=    Set Variable    ${json['data']['createPost']}

    Should Contain    ${created}    id
    Should Not Be Empty    ${created['id']}
    Should Be Equal As Strings    ${created['title']}    GraphQL Demo Title
    Should Be Equal As Strings    ${created['body']}     GraphQL Demo Body

GraphQL - Query Posts And Iterate
    [Documentation]    Query a small page of posts and iterate using correct FOR...END syntax.
    Create Session    gql    ${GRAPHQL_URL}    headers=${HEADERS}

    ${query}=    Catenate    SEPARATOR=\n
    ...    query ($options: PageQueryOptions) {
    ...      posts(options: $options) {
    ...        data {
    ...          id
    ...          title
    ...        }
    ...      }
    ...    }

    ${vars}=    Create Dictionary    options=${EMPTY}
    # pass pagination options (page=1, limit=2)
    ${page_opts}=    Create Dictionary    paginate=${EMPTY}
    Set To Dictionary    ${page_opts['paginate']}    page    1
    Set To Dictionary    ${page_opts['paginate']}    limit   2
    Set To Dictionary    ${vars}    options    ${page_opts}

    ${body}=    Create Dictionary    query=${query}    variables=${vars}
    ${resp}=    Post On Session    gql    /    json=${body}
    Should Be Equal As Integers    ${resp.status_code}    200
    ${json}=    Set Variable    ${resp.json()}

    # navigate to posts array: json['data']['posts']['data']
    Should Contain    ${json}    data
    Should Contain    ${json['data']}    posts
    ${posts}=    Set Variable    ${json['data']['posts']['data']}
    Length Should Be Greater Than    ${posts}    0

    FOR    ${post}    IN    @{posts}
        Log To Console    Post id=${post['id']} title="${post['title']}"
        Should Contain    ${post}    id
        Should Contain    ${post}    title
    END
