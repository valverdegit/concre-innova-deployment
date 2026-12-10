# Demo Deployment Runbook

## 1. GitHub repository settings

Create a GitHub environment named `demo` and restrict deployment to `main`.
Add these environment secrets:

```text
AZURE_CLIENT_ID
AZURE_TENANT_ID
AZURE_SUBSCRIPTION_ID
AZURE_SQL_CONNECTION_STRING
JWT_KEY
EMAIL_USERNAME
EMAIL_PASSWORD
```

Add these repository variables after provisioning:

```text
AZURE_RESOURCE_GROUP
AZURE_API_APP_NAME
AZURE_STATIC_WEB_APP_NAME
API_BASE_URL
```

`API_BASE_URL` must include `https://` and no trailing slash.

## 2. Configure Azure OIDC

The demo uses the `mi-github-concre-innova-demo` user-assigned managed identity.
Its federated credential uses GitHub immutable repository identifiers and the
`demo` environment:

```text
repo:valverdegit@157626638/concre-innova-deployment@1333435604:environment:demo
```

Grant only the permissions needed for the demo resource group.
Create `rg-concre-innova-demo` in `Central US` before assigning the identity;
the identity should have `Contributor` only on this resource group.

## 3. Provision resources

Run `Verify Azure OIDC` first. After it succeeds, run the `Provision demo
infrastructure` workflow manually. The workflow creates only the API and
frontend resources in `rg-concre-innova-demo`; it never provisions Azure SQL.
Record its outputs as the repository variables listed above.

## 4. Initialize the database

Initialize the existing empty `free-sql-db-6728341` database on
`hogrider.database.windows.net` using a reviewed full creation script or a
sanitized BACPAC. Remove personal information, password-reset records and
uploaded files before export.

The BACPAC is an initialization artifact and must not be committed to Git.
Future schema changes remain versioned in the API repository under
`Concre_Innova_API/Database/Scripts`.

For an incremental change, run `Apply demo database migration` before deploying
the API. Provide the reviewed API commit SHA and the migration file name. The
workflow accepts only dated SQL migration names and explicitly rejects cleanup
scripts. It reads the database connection only from the protected `demo`
environment secret and never prints it.

## 5. Deploy applications

Run `Deploy demo applications`. Keep the default immutable commit SHAs or enter
new reviewed SHAs from the two source repositories.

The workflow:

1. Builds and tests the API.
2. Publishes the API to App Service.
3. Runs an API smoke test.
4. Builds and tests React with the deployed API URL.
5. Publishes the frontend to Static Web Apps.
6. Runs a public web smoke test.

## 6. Validate

Complete `docs/demo-checklist.md` and record the URLs in the release notes.

## Correo con Gmail

`EMAIL_USERNAME` y `EMAIL_PASSWORD` del entorno `demo` corresponden a Gmail y su contraseña de aplicacion. El deploy verifica SMTP y aplica la configuracion en Azure. Ver [email.md](email.md).
