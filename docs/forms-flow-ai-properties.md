This page elaborates all the properies that is required for the installation.

NOTE: The variable name given inside docker-compose is the one that we use in our .env file and the one in docker  is used in openshift environment.

Variable name (Docker-compose) | Variable name (Docker) | Descreption | Default value |
--- | --- | --- | --- 
`KEYCLOAK_JDBC_DB`|`DB_DATABASE`|keycloak database name used on installation to create the database|`keycloak`
`KEYCLOAK_JDBC_USER`|`DB_USER `|keycloak database postgres user used on installation to create the database|`postgres`
`KEYCLOAK_JDBC_PASSWORD`|`DB_PASSWORD `|keycloak database postgres password used on installation to create the database|`changeit`
`KEYCLOAK_ADMIN_USER`|`KEYCLOAK_USER `|keycloak admin user name|`admin`
`KEYCLOAK_ADMIN_PASSWORD`|`KEYCLOAK_PASSWORD `|keycloak admin password|`changeme`
`KEYCLOAK_URL`:triangular_flag_on_post:| |URL to your Keycloak server|`http://{your-ip-address}:8080`
`KEYCLOAK_URL_REALM`| |The Keycloak realm to use|`forms-flow-ai`
`KEYCLOAK_BPM_CLIENT_ID`|`KEYCLOAK_CLIENTID `|Your Keycloak Client ID within the realm|`forms-flow-bpm`
`CAMUNDA_JDBC_URL`| |Postgres JDBC DB Connection URL used on installation to create the database|`jdbc:postgresql://forms-flow-bpm-db:5432/formsflow-bpm`
`CAMUNDA_JDBC_DRIVER`| |Postgres JDBC Database Driver|`org.postgresql.Driver`
`CAMUNDA_POSTGRES_USER`| |Postgres Database Username used on installation to create the database|`admin`
`CAMUNDA_POSTGRES_PASSWORD`| |Postgres Database Password used on installation to create the database|`changeme`
`CAMUNDA_JDBC_DB_NAME`| |Postgres Database Name used on installation to create the database|`formsflow-bpm`
`FORMSFLOW_API_URL`:triangular_flag_on_post:|`REACT_APP_WEB_BASE_URL`|formsflow.ai Rest API URI|`http://{your-ip-address}:5001`
`FORMIO_DEFAULT_PROJECT_URL`:triangular_flag_on_post:|` FORMIO_URL`|The URL of the forms-flow-forms server|`http://{your-ip-address}:3001`
`FORMIO_ROOT_EMAIL`|`ROOT_EMAIL `|forms-flow-forms admin login|`admin@example.com`
`FORMIO_ROOT_PASSWORD`|`ROOT_PASSWORD `|forms-flow-forms admin password|`changeme`
`WEBSOCKET_SECURITY_ORIGIN` :triangular_flag_on_post:| |Camunda task event streaming, for multiple origins you can separate them using a comma| `http://{your-ip-address}:3000`
`WEBSOCKET_MESSAGE_TYPE`| |Camunda task event streaming. Message type|`TASK_EVENT`
`WEBSOCKET_ENCRYPT_KEY`:triangular_flag_on_post:|`REACT_APP_WEBSOCKET_ENCRYPT_KEY `|Camunda task event streaming. AES encryption of token. Required from v8.4.0: forms-flow-web, forms-flow-bpm and forms-flow-process-gateway have no built-in value. The install scripts generate a random key|`must be set`
`MULTI_TENANCY_ENABLED`|`enableMultiTenancy `|Multi tenancy enabled flag for the environment|`true/false`
`FORMSFLOW_ADMIN_URL`|` formsFlowinUrAdml`|Only needed if multi tenancy is enabled|`http://{your-ip-address}:5001/`
`APP_SECURITY_ORIGIN`| |CORS setup, for multiple origins you can separate them using a comma| `*`
`CAMUNDA_APP_ROOT_LOG_FLAG`| |Log level setting|`error`
`DATA_BUFFER_SIZE`|` maxInMemorySize`|Configure a limit on the number of bytes that can be buffered for webclient|`2  (In MB)`
`IDENTITY_PROVIDER_MAX_RESULT_SIZE`|` maxResultSize`|Maximum result size for Keycloak user queries|`250`
`BPM_CLIENT_CONN_TIMEOUT`|`connectionTimeout `|Webclient Connection timeout in milli seconds|`5000`
`INSIGHT_API_URL`:triangular_flag_on_post: | | The forms-flow-analytics Api base end-point| <http://{your-ip-address}:7001>
`INSIGHT_API_KEY` :triangular_flag_on_post: | | The forms-flow-analytics admin API key| `Get the api key from forms-flow-analytics (REDASH) by following the 'Get the Redash API Key' steps from [here](../forms-flow-analytics/README.md#get-the-redash-api-key)`
`FORMSFLOW_API_DB_USER`|` POSTGRES_USER`|formsflow database postgres user used on installation to create the database|`postgres`
`FORMSFLOW_API_DB_PASSWORD`|`POSTGRES_PASSWORD `|formsflow database postgres password used on installation to create the database|`changeme`
`FORMSFLOW_API_DB_NAME`|`POSTGRES_DB `|formsflow database name used on installation to create the database|`FORMSFLOW_API_DB`
`FORMSFLOW_API_DB_URL`|`DATABASE_URL `|JDBC DB Connection URL for formsflow|`postgresql://postgres:changeme@forms-flow-webapi-db:5432/webapi`
`KEYCLOAK_BPM_CLIENT_SECRET`|`KEYCLOAK_CLIENTSECRET `|Client Secret of Camunda client in realm|`e4bdbd25-1467-4f7f-b993-bc4b1944c943` <br><br>`To generate a new keycloak client seceret by yourself follow the steps from` [here](../forms-flow-idm/keycloak/README.md#getting-the-client-secret)
`KEYCLOAK_WEB_CLIENT_ID`|` REACT_APP_KEYCLOAK_CLIENT`|Client ID for formsflow to register with Keycloak|`forms-flow-web`
`BPM_API_URL`:triangular_flag_on_post:|`REACT_APP_BPM_URL`|BPM Rest API URL. Enterprise Edition (v8.3.0+): forms-flow-process-gateway URL. Community Edition: Camunda Rest API URL|EE: `http://{your-ip-address}:8500` <br> CE: `http://{your-ip-address}:8000/camunda`
`BPM_API_URL_PREFIX`|`REACT_APP_BPM_API_PREFIX`|BPM REST API path prefix (leading slash) appended to `BPM_API_URL` by forms-flow-web and forms-flow-webapi|`/api/v1`
`FORMSFLOW_API_CORS_ORIGINS`| |formsflow.ai Rest API allowed origins, for allowing multiple origins you can separate host address using a comma seperated string or use * to allow all origins| `*`
`FORMIO_DB_USERNAME`|`MONGO_INITDB_ROOT_USERNAME `|Mongo Root Username. Used on installation to create the database.Choose your own|`admin`
`FORMIO_DB_PASSWORD`|` MONGO_INITDB_ROOT_PASSWORD`|Mongo Root Password|`changeme`
`FORMIO_DB_NAME`|`MONGO_INITDB_DATABASE `|Mongo Database  Name used on installation to create the database.Choose your own|`formio`
`FORMIO_JWT_SECRET`|`REACT_APP_FORMIO_JWT_SECRET `|forms-flow-forms jwt secret|`--- change me now ---`
`NODE_ENV`| |Define project level configuration|`development`
`KEYCLOAK_WEB_CLIENTID`| |Your Keycloak Client ID within the realm| `forms-flow-web`
`APPLICATION_NAME`|`REACT_APP_APPLICATION_NAME `|Application name is used to provide clients application name||
`WEB_BASE_CUSTOM_URL`|`REACT_APP_WEB_BASE_CUSTOM_URL `|Clients can use WEB_BASE_CUSTOM_URL env variable to provide their custom URL||
`USER_ACCESS_PERMISSIONS`|` REACT_APP_USER_ACCESS_PERMISSIONS`|JSON formatted permissions to enable / disable few access on user login.| `{"accessAllowApplications":false,"accessAllowSubmissions":false}`
`CLIENT_ROLE`|` REACT_APP_CLIENT_ROLE`|The role name used for client users| `formsflow-client`
`CLIENT_ROLE_ID`:triangular_flag_on_post:|`REACT_APP_CLIENT_ID `|forms-flow-forms client role Id|`must get the client role Id value from Prerequisites step 1 above.`)
`REVIEWER_ROLE`|`REACT_APP_STAFF_REVIEWER_ROLE `|The role name used for reviewer users|`formsflow-reviewer`
`REVIEWER_ROLE_ID`:triangular_flag_on_post:|`REACT_APP_STAFF_REVIEWER_ID `|forms-flow-forms reviewer role Id|`must get the reviewer role Id value from Prerequisites step 1 above..`
`DESIGNER_ROLE`|`REACT_APP_STAFF_DESIGNER_ROLE `|The role name used for designer users|`formsflow-designer`
`DESIGNER_ROLE_ID`:triangular_flag_on_post:|` REACT_APP_STAFF_DESIGNER_ID`|forms-flow-forms administrator role Id|`must get the administrator role Id value from Prerequisites step 1 above..`
`ANONYMOUS_ID`|`REACT_APP_ANONYMOUS_ID `|forms-flow-forms anonymous role Id|`must get the anonymous role Id value from Prerequisites step 1 above..`
`USER_RESOURCE_ID`:triangular_flag_on_post:|`  REACT_APP_USER_RESOURCE_FORM_ID`|User forms form-Id|`must get the value from the step 1 above..`
`PROCESS_GATEWAY_HOST_PORT`| |Host port published for forms-flow-process-gateway (Enterprise Edition)|`8500`
`FORMSFLOW_PROCESS_GATEWAY_WORKERS`| |Number of uvicorn workers for forms-flow-process-gateway|`1`
`PROCESS_GATEWAY_WEB_URL`:triangular_flag_on_post:|`FORMS_FLOW_WEB_URL`|forms-flow-web URL allowed by the process gateway CORS allow-list|`http://{your-ip-address}:3000`
`PROCESS_GATEWAY_CAMUNDA_BASE_URL`|`CAMUNDA_BASE_URL`|Camunda base URL reached by the process gateway inside the docker network|`http://forms-flow-bpm:8080/camunda`
`PROCESS_GATEWAY_CAMUNDA_URL_PREFIX`|`CAMUNDA_URL_PREFIX`|Camunda REST path prefix used by the process gateway|`/engine-rest-ext/v1`
`PROCESS_GATEWAY_LOG_LEVEL`|`LOG_LEVEL`|Log level for the process gateway|`INFO`
`PROCESS_GATEWAY_FORWARDED_ALLOW_IPS`|`FORWARDED_ALLOW_IPS`|Trusted proxy IPs for forwarded headers in the process gateway|`*`
`MCP_GRAPHQL_API_URL`|`GRAPHQL_API_URL`|forms-flow-data-layer GraphQL endpoint used by the MCP `analyze_submissions` tool|`http://forms-flow-data-layer:8000/queries`
`MCP_FORMSFLOW_PUBLIC_BASE_URL`|`FORMSFLOW_PUBLIC_BASE_URL`|Public formsflow web URL used by the MCP `analyze_submissions` tool and the form preview links. Falls back to `WEBSOCKET_SECURITY_ORIGIN` when unset|`http://{your-ip-address}:3000`
`MCP_OIDC_BASE_URL`|`MCP_OIDC_BASE_URL`|Public URL of the MCP server, no path suffix (v8.4.0 removed `/mcp-protocol`). Keycloak redirect URI is `{MCP_OIDC_BASE_URL}/oauth/callback`|`http://localhost:5050`
`MCP_TOKEN_AUDIENCE`|`MCP_TOKEN_AUDIENCE`|Keycloak clients whose tokens may call role-gated MCP tools, comma-separated. Unset accepts any client in the realm|`forms-flow-bpm,forms-flow-web` (install scripts)
`MCP_ENV`|`MCP_ENV`|`production` makes the MCP server refuse to start while secrets hold sample defaults or `MCP_TOKEN_AUDIENCE` is unset|`development`
`MCP_RATE_LIMIT_PER_MINUTE`|`MCP_RATE_LIMIT_PER_MINUTE`|MCP requests a minute per caller (then `429`)|`30`
`MCP_CORS_ALLOWED_ORIGINS`|`MCP_CORS_ALLOWED_ORIGINS`|Allowed CORS origins for the MCP server, comma-separated|`*`
`ENABLE_FORM_GOVERNANCE`|`REACT_APP_ENABLE_FORM_GOVERNANCE`|Makes Form Governance (governed content) available (Enterprise Edition, v8.4.0+). Off when unset|`false` (`true` for the Enterprise Edition install)
`SUBMISSION_AI_ASSISTANT_ENABLED`|`REACT_APP_SUBMISSION_AI_ASSISTANT_ENABLED`|Shows the AI submission assistant in the web app (Enterprise Edition, v8.4.0+)|`false`
`AI_ASSISTANT_URL`|`REACT_APP_AI_ASSISTANT_URL`|URL the browser uses to reach forms-flow-ai-assistant|`http://{your-ip-address}:5007`
`AI_PRIVACY_NOTICE_LEN`|`REACT_APP_AI_PRIVACY_NOTICE_LEN`|Longest AI privacy notice an organization can write (characters)|`300`
`CHATBOT_URL`|`REACT_APP_CHATBOT_URL`|Base URL of the AI builder (create or edit forms and workflows with AI): forms-flow-webapi's `/conversations` API|`http://{your-ip-address}:5001/conversations`
`OPENAI_API_KEY`:triangular_flag_on_post:|`OPENAI_API_KEY`|OpenAI API key for forms-flow-ai-assistant and for the AI builder in forms-flow-webapi. Required to turn either on|
`AI_ASSISTANT_DB_USER` / `AI_ASSISTANT_DB_PASSWORD` / `AI_ASSISTANT_DB_NAME`|`DATABASE_USERNAME` / `DATABASE_PASSWORD` / `DATABASE_NAME`|forms-flow-ai-assistant database (`pgvector/pgvector:pg16`, its own container)|`postgres` / `changeme` / `aiassistant`
`AI_ASSISTANT_S3_BUCKET` / `AI_ASSISTANT_S3_REGION`|`AI_ASSISTANT_S3_BUCKET` / `AI_ASSISTANT_S3_REGION`|Private S3 bucket for the assistant's context documents. Access is by the host's AWS role|`ai-assistant` / `us-east-1`
`ASSETS_S3_BUCKET`|`ASSETS_S3_BUCKET`|S3 bucket for App Branding logos. Logo upload is off without it and `ASSETS_S3_PUBLIC_BASE_URL`|
`ASSETS_S3_REGION`|`ASSETS_S3_REGION`|Region of the assets bucket|`us-east-1`
`ASSETS_S3_ENDPOINT_URL`|`ASSETS_S3_ENDPOINT_URL`|Only for S3-compatible stores (not AWS)|
`ASSETS_S3_PUBLIC_BASE_URL`|`ASSETS_S3_PUBLIC_BASE_URL`|Base URL browsers use to load assets (for example a CloudFront URL)|
`LOG_FORMAT`|`LOG_FORMAT`|Structured log format for the API, documents, BPM, process gateway, data layer, MCP and AI assistant: `json`, `console` or `auto`|`json`
`ENVIRONMENT`|`ENVIRONMENT`|Environment name written in every log line: `development`, `qa`, `trial` or `production`|`production`
`OFFLINE_ENABLED`|`REACT_APP_OFFLINE_ENABLED` / `OFFLINE_ENABLED`|Allows offline form submission on this installation (Enterprise Edition, v8.4.0+). Needs the `offline-queue` profile and `OFFLINE_EDGE_URL`. See the Offline Submission section of `sample.env` for every offline variable|`false`
`OFFLINE_EDGE_URL`|`REACT_APP_OFFLINE_EDGE_URL`|Address devices send offline forms to (the offline edge, `forms-flow-edge-ee`)|`http://localhost:8443`
`CAMUNDA_BPM_HISTORY_LEVEL`|`CAMUNDA_BPM_HISTORY_LEVEL`|Camunda history level. Use `audit` or `full` with the offline queue|`none`
`REDASH_IMAGE` / `REDASH_TAG`| |Analytics (Redash) image. Enterprise Edition: `formsflow/redash-ee` / `v8.4.0`|`formsflow/redash` / `24.04.0`
