# Healthcare Enterprise Portfolio (Demo)

A runnable portfolio demonstrating SQL Server, ASP.NET Core Web API, React + TypeScript,
SSRS report definitions, an SSIS package template, accessibility practices, and Azure DevOps CI.

> **Important:** This is a newly created demonstration project. Do not represent it as prior
> client production work. Use synthetic data only. It is not a HIPAA-certified system and does
> not contain real patient/member information.

## Stack
- SQL Server 2022
- ASP.NET Core Web API (.NET 8)
- Entity Framework Core 8
- React + TypeScript + Vite
- SSRS `.rdl` report definitions
- SSIS `.dtsx` package starter/template
- Azure DevOps YAML

## Quick start (Windows / Visual Studio 2022)

### 1. Start SQL Server
Install SQL Server 2022 Developer Edition and SQL Server Management Studio (SSMS), or use Docker:

```powershell
docker compose up -d sql
```

Docker SQL Server credentials are in `docker-compose.yml`. Change them before using outside
a local development machine.

### 2. Create the database
Open `database/01-create-database.sql` in SSMS and execute it, then execute:
- `database/02-schema-and-seed.sql`
- `database/03-performance-and-indexes.sql`
- `database/04-stored-procedures.sql`

The scripts create synthetic members, providers, claims, claim details, payments, and ETL audit tables.

### 3. Configure and run the API
Update `backend/Healthcare.Api/appsettings.Development.json` if your SQL Server connection differs.

```powershell
cd backend
dotnet restore HealthcarePortfolio.sln
dotnet run --project Healthcare.Api
```

Swagger: `https://localhost:7xxx/swagger` (use the URL printed by `dotnet run`).

### 4. Run the React app
In another terminal:

```powershell
cd frontend
npm install
npm run dev
```

Open the Vite URL printed in the terminal. The UI includes keyboard-operable controls,
semantic landmarks, visible focus styles, and accessible form labels.

### 5. SSRS
Open `ssrs/ClaimsSummary.rdl` and `ssrs/ProviderPerformance.rdl` in SQL Server Report Builder
or an SSDT report project. Deploy to an SSRS report server after configuring the shared/data
source connection. The RDL files are templates and may need a data-source path adjustment.

### 6. SSIS
Open `ssis/ClaimsImport.dtsx` in Visual Studio with the SQL Server Integration Services Projects
extension installed. The package is a starter package with package parameters and control-flow
documentation. Configure connection managers and complete provider-specific component metadata
in SSDT before execution; SSIS packages are designer/runtime-version-sensitive.

## Repository map
```text
database/       SQL database build, seed, indexes, stored procedures, tuning lab
backend/        ASP.NET Core Web API and EF Core data access
frontend/       React + TypeScript accessible dashboard
ssrs/           SSRS RDL report templates and deployment notes
ssis/           SSIS package starter and ETL design notes
devops/         Azure DevOps CI pipeline
docs/           architecture, testing, performance, contribution walkthrough
```

## API endpoints
- `GET /api/health`
- `GET /api/members?search=`
- `GET /api/claims?memberId=&from=&to=`
- `GET /api/claims/{claimId}`
- `POST /api/claims`
- `GET /api/reports/claim-summary?from=&to=`

Swagger is enabled in Development.

## Test data
All names, IDs, claims, and financial amounts are fictional and generated for this demo.
Do not load PHI or production data into this repository.

## Accessibility validation
Manual checks are documented in `docs/accessibility-test-plan.md`. Automated tools such as axe
can be run locally, but this repository does not claim that a JAWS audit, axe scan, Section 508
conformance assessment, or formal certification has already been performed. Run and record
those checks in your target environment before making a conformance claim.

## SQL performance demonstration
See `database/performance-lab/` and `docs/sql-performance-walkthrough.md`. Capture actual execution
plans and `STATISTICS IO/TIME` output on your own SQL Server instance; performance results depend
on hardware, data volume, compatibility level, and cache state. No fabricated benchmark numbers
are included.

## SSRS / SSIS notes
SSRS and SSIS require Microsoft tooling and a compatible server/runtime. RDL is an actual report
definition file. The DTSX is a starter template; inspect and finalize connection managers and
data-flow metadata in SSDT before presenting it as an executed package.

## License
For portfolio/demo and learning use. Review dependencies and your organization's policies before
commercial or production use.
