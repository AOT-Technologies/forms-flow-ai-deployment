# Changelog for forms-flow-ai-Deployment

Mark  items as `Added`, `Changed`, `Fixed`, `Removed`, `Untested Features`, `Upcoming Features`, `Known Issues`

## 7.3.1 - 2026-11-20

Security release. Images are tagged `v7.3.1`. See the [formsflow.ai 7.3.1 changelog](https://github.com/AOT-Technologies/forms-flow-ai/blob/release/7.3.1/CHANGELOG.md) for the application fixes.

`Modified`

* Updated the `docker-compose.yml` and `docker-compose-arm64.yml` images to `v7.3.1`: `keycloak-customizations`, `forms-flow-web`, `forms-flow-bpm`, `forms-flow-webapi`, `forms-flow-documents-api` and `forms-flow-data-layer`
* `docker-compose-arm64.yml` uses `formsflow/forms-flow-documents-api:v7.3.1` instead of the separate `-arm64` tag; all 7.3.1 images are published for amd64 and arm64
* Updated the micro-frontend URLs in the compose files and `sample.env` to `v7.3.1`
* Pinned the bundled Redis to `redis:7.2.17-alpine` (BSD-3-Clause) in all compose files. The unpinned `redis:alpine` now resolves to Redis 8.x, which is licensed under AGPL, RSAL or SSPL

`Fixed`

* Removed the default `WEBSOCKET_ENCRYPT_KEY` from the compose files, `sample.env` and `docs/forms-flow-ai-properties.md`; Docker Compose now refuses to start without it
* Removed the default `REDASH_COOKIE_SECRET` and `REDASH_SECRET_KEY` from `sample.env`; `analytics-docker-compose.yml` now refuses to start without them
* `install.bash` and `install.bat` generate random values for `WEBSOCKET_ENCRYPT_KEY`, `REDASH_COOKIE_SECRET` and `REDASH_SECRET_KEY` instead of writing the old public defaults. Values from an earlier installation's `.env` are reused, except the old defaults
* `install.bash` now writes `WEBSOCKET_ENCRYPT_KEY` to `.env`, so later `docker compose` commands work

*Upgrade notes:*

* Set `WEBSOCKET_ENCRYPT_KEY` in `.env` before `docker compose up`, using a unique random value (e.g. `openssl rand -hex 32`). forms-flow-bpm and forms-flow-web read the same variable. Deployments that used the old default `giert989jkwrgb@DR55` must set a new value
* If analytics is used, set your own `REDASH_COOKIE_SECRET` and `REDASH_SECRET_KEY`. Deployments that used `redash-selfhosted` should rotate both; rotating `REDASH_COOKIE_SECRET` signs out all users, and data source credentials must be re-entered after rotating `REDASH_SECRET_KEY`
* The bundled Redis is only used as a cache and has no volume, so no data migration is needed
* forms-flow-documents starts a Chromium browser for each PDF export; give the container at least 1 GiB of memory where a memory limit is set

`Known Issues`

* `formsflow/forms-flow-forms` is unchanged in this release and stays on `v7.3.0`
* No enterprise (`-ee`) images are published for 7.3.1, so `docker-compose-ee.yml` keeps its `v7.3.0` images; it gets the `WEBSOCKET_ENCRYPT_KEY` and Redis changes above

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
