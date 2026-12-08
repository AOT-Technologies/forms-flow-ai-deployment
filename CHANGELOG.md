# Changelog for forms-flow-ai-Deployment

Mark  items as `Added`, `Changed`, `Fixed`, `Removed`, `Untested Features`, `Upcoming Features`, `Known Issues`

## Unreleased - Enterprise Edition

Security hardening of the Keycloak setup. It needs the images of the matching formsflow.ai release: with older
images, webapi looks for a `forms-flow-webapi` client that their realm does not have.

`Added`

* `scripts/init-secrets.sh` and `scripts/init-secrets.ps1` generate one secret per Keycloak client into
  `docker-compose/.env`. They fill only empty values, so they are safe to run again. The installers call them.
* New variables: `KEYCLOAK_WEBAPI_CLIENT_SECRET`, `KEYCLOAK_GATEWAY_CLIENT_SECRET`, `KEYCLOAK_MCP_CLIENT_SECRET`,
  `KEYCLOAK_ADMIN_CLIENT_SECRET`, `KEYCLOAK_TENANT_BPM_CLIENT_SECRET`, `KEYCLOAK_WEBAPI_CLIENT_ID`,
  `FORMSFLOW_WEB_URL`, `FORMSFLOW_BPM_URL`, `FORMSFLOW_ANALYTICS_URL`.
* Keycloak does not start with a missing or published client secret, or with a public URL that is missing or
  still a placeholder.
* A CI check fails when a published client secret is added to a file again.
* `WEBSOCKET_ENCRYPT_KEY` is generated per installation too (both editions). It encrypts the access token that
  goes in the BPM socket URL; with the published default, anyone who read a logged URL could recover the token.
  `init-secrets` replaces a published value, the installers keep the key of an earlier run, and
  `forms-flow-bpm` does not start when it is missing. It is no longer passed to the browser
  (`REACT_APP_WEBSOCKET_ENCRYPT_KEY` is removed): the web app does not use it.

`Changed`

* No client secret has a default any more. Keycloak and the services refuse to start when one is missing.
  `docker compose` passes a missing one on empty and does not stop, so `docker compose down` always works.
* webapi logs in as `forms-flow-webapi` and MCP as `forms-flow-mcp`; `forms-flow-bpm` is used by Camunda only.
* Keycloak takes the redirect URIs of the login clients from `FORMSFLOW_WEB_URL`, `FORMSFLOW_BPM_URL` and
  `FORMSFLOW_ANALYTICS_URL`. Open the web app at the address in `FORMSFLOW_WEB_URL`: a login that starts from
  another address, for example `localhost` in place of the IP address, is refused.
* The installers keep the client secrets of an earlier run when they recreate `.env`.
* Keycloak image upgraded to 26.7.2. The admin user is passed as `KC_BOOTSTRAP_ADMIN_USERNAME` and
  `KC_BOOTSTRAP_ADMIN_PASSWORD`; the names in `.env` are unchanged.
* `docker-compose/.env` is ignored by git.

`Known Issues`

* Community Edition is not hardened yet. Its Keycloak image still ships one shared client with a published
  secret, so the installer keeps that setup for it and prints a warning.
* Keycloak keeps its data inside its container: the `DB_*` variables of the Keycloak service are not read by
  Keycloak 26. Users and realm changes are lost whenever the container is created again, for example on an
  upgrade. This was already so before this release.
* An installation whose Keycloak data must survive needs the migration in the formsflow.ai repository:
  `forms-flow-idm/migration/SECURE_REALM.md`.

## 8.2.0 - 10-5-2026 - Enterprise Edition

`Added`

* Added new environment variables for AI Configuration in WebAPI (`AI_FORM_GENERATION_LIMIT_TRIAL`, `AI_FORM_GENERATION_LIMIT_PAID`, `AI_BUILDER_QUOTA_TIMEZONE`).
* Added the `forms-flow-mcp` service component and its associated environment variables.

`Changed`

* Updated image versions to Enterprise Edition **v8.2.0**.

`Removed`

* Removed the `data-analysis` component and its associated services and environment variables.

## 8.1.0 - 26-2-2026 - Enterprise Edition

`Added`

* Added environment variables for external URLs
  * `URL_UPGRADE` for license upgrade
  * `URL_CONTACT_SALES` to contact sales
  * `URL_TERMS_AND_CONDITIONS` for terms and conditions
  * `URL_PRIVACY_POLICY` for privacy policy

`Changed`

* Updated image versions to Enterprise Edition to **v8.1.0** and opensource Edition to **v8.1.0-alpha**

## 8.0.0 - 2025-12-05 - Enterprise Edition

`Added`

* Added automatic system architecture detection (amd64 / arm64) in both shell and batch installation scripts.
* Added a unified Docker Compose file by merging multiple compose files into a single consolidated configuration.
* Added Enterprise Edition installation flow with authentication prompts for pulling private Docker images.
* Added automated main host IP detection during the installation process.
* Added enhanced script variables to dynamically manage image names and tags.
* Added Docker login support for EE private repositories in installation scripts.
* Added updated Sonar GitHub Action configuration for improved code quality checks.

`Changed`

* Updated image versions to Enterprise Edition release **v8.0.0**, and updated `forms-flow-forms` to **v7.3.0**.
* Modified installation flow to support both Enterprise Edition and Open Source Edition with conditional branching.
* Enhanced user messaging, validation, and error handling across both Windows and Linux installation scripts.
* Improved uninstall script to ensure complete cleanup with no unexpected terminations.
* Updated environment variable handling and unified docker-compose structure for improved maintainability.

`Fixed`

* Fixed incorrect image tag selection issues for ARM64 platform during installation.
* Fixed discrepancies caused by multiple compose file references by centralizing to one unified compose setup.
* Fixed container startup and dependency sequencing issues within the EE Docker Compose flow.

`Removed`

* Removed legacy individual docker-compose files after consolidation into a single unified file.
* Removed deprecated installation logic and unused code paths from previous versions.

`Known Issues`

* Some optional external components may still lack multi-architecture (ARM64) image support, depending on upstream availability.

`Upcoming Features`

* Planned support for automated multi-tenant Enterprise Edition deployments using the updated installation pipeline.
* Future enhancement to auto-fetch and sync image versions from a remote manifest to reduce manual version management.


## 7.3.0 - 2025-10-14

`Added` 

* Added new env `REACT_APP_ENABLE_COMPACT_FORM_VIEW` for `forms-flow-web` and `ENABLE_COMPACT_FORM_VIEW` for `forms-flow-documents-api`

`Modified`

* Updated default value for `USER_NAME_DISPLAY_CLAIM` with 'preferred_username` value in bpm and webapi


## 7.1.0 - 2025-07-01

`Added` 

* Added a refined Windows installation script with improved execution flow and proper component installation order.
* Added new componant named Forms-Flow-Data-Layer.
* Updated the keycloak image to 26.1.2.

`Modified`

* Updated commands to fetch Docker and Docker Compose versions using the latest script format.
* Refined environment variables in both docker-compose.yml and .env files.
* Updated the list of working Docker versions, modified the script to reflect these changes, and added an S3 URL for   fetching Docker version details.  

`Removed`

* Removed all unwanted README.md files and refined the Repository


## 7.0.0 - 2025-01-10

`Added` 

* Redis container added for lightweight Redis service using the official Redis Alpine image
* Added new IP fetching script for mac and windows users for smooth usage
* Added Multi-arch image for BPM.
* Updated the keycloak image to 25.0.4.
* Added keycloak customization as a container to fetch Realm, themes and other customizations as image.

`Modified`

* Updated shell script for finding the correct docker compose file and install the application
* Updated the scripts to check for the docker-compose file been used in the system("docker-compose"/"docker compose")
* Updated the env's in the docker-compose file and env file.
* Updated the Working docker versions 

`Upcoming Features`

* We will be adding the verfied and tested versions of docker into a json file or yml file and check the condition from it.
* Service call concept insted of IP usage will be implemented.

## 6.0.0 - 2024-4-8

`Added`

*  Added a new variable `KEYCLOAK_WEB_CLIENTID` for `forms-flow-bpm` 
*  Added `shell script` for starting keycloak.
*  Added an option for the users to run `data-analysis-api` as an optional feature.

`Modified`

*  Updated the keycloak image to 23.0.7.
*  Updated the `docker-compose` file for the keycloak 23 changes.
*  Modified the environment variables.

## 5.3.0 - 2023-11-24

`Added`

*  Added `Data-analysis-api` service into docker-compose file.
*  Added IP confirmation check to confirm the user IP.
*  Added `Docker engine` versions that are tested and working fine.
*  Added `docker-compose` file for Enterprise edition.

`Modified`

*  Updated batch script by adding tested docker-versions
*  Updated shell script for better understanding.
*  Modified the environment variables.

`Upcoming Features`

* An update will be introduced to provide users with the option to run the data analysis API, making it an optional feature.
* An update in the script to enable a quick installation process specifically tailored for enterprise edition users.

## 5.2.0 - 2023-07-07

`Added`

*  Added `Label-Name` for images to easily uninstall images using label name.
*  Added a checkpoint for webapi to check whether it runs in the browser.
*  Added `DB-port` for keycloak.
*  Added `Documents-api` container as a new feature in quick installation.


`Modified`

*  Updated web-api port from `5000` to `5001`
*  Updated Redash image 
*  Updated the docker-compose by including networks for all containers.
*  Updated the `ENV` variables for Web


`Removed`

*  Removed the `config.js` file since it is directly taken through image.


## 5.1.1 - 2023-05-18


`Added`

* `docker-compose` Seperate Docker-compose file has added for windows, and Mac.
*  Added IP confirmation to avoid IP issues.
*  Added CI/CD pipeline.


`Modified`

*  Reduced script size
*  Fixed versions for databases
