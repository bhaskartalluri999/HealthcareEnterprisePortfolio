# Architecture and design

```text
React + TypeScript
      |
      | HTTPS / JSON
      v
ASP.NET Core Web API
      |
      | EF Core / parameterized SQL
      v
SQL Server 2022
  |             |
  |             +--> SSIS ingestion workflow (CSV/Excel -> staging -> core tables)
  |
  +--> Stored procedures / indexes
                 |
                 v
             SSRS RDL reports

Azure DevOps pipeline: restore -> build -> test -> publish artifact
```

## Design decisions
- API controllers validate request boundaries and use async EF Core queries.
- SQL constraints protect referential integrity and allowed status values.
- Date filters use half-open ranges to remain SARGable.
- Indexes are aligned to the sample reporting predicates and join keys.
- SSIS rejects invalid rows to a separate error path and records batch outcomes.
- The React UI uses semantic structure and keyboard-accessible native controls.

## Security hardening before production
This demo intentionally omits identity provider integration and production secrets. A production
implementation must add Entra ID/OIDC authentication, role-based authorization, managed identity,
Key Vault, TLS, secret rotation, audit retention, data classification, threat modeling, backups,
disaster recovery, vulnerability scanning, and privacy/security review.
