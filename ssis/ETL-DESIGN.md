# SSIS ETL package implementation guide

The included `ClaimsImport.dtsx` is a package starter/template, not a fully configured,
executed production ETL package. SSIS package XML contains version-specific component metadata
that is best generated and validated by SSDT for the installed SSIS extension/runtime.

## Build the executable data flow in SSDT
1. Install Visual Studio 2022 and the **SQL Server Integration Services Projects** extension.
2. Create/open an Integration Services project and add `ClaimsImport.dtsx`.
3. Add project connection managers:
   - Flat File Connection Manager: `claims.csv` (header row enabled).
   - OLE DB Connection Manager: `HealthcarePortfolio`.
4. Add Execute SQL Task: insert `dbo.EtlBatchLog` row; capture `SCOPE_IDENTITY()` in `User::BatchId`.
5. Add Data Flow Task:
   - Flat File Source.
   - Data Conversion for dates/decimal columns.
   - Conditional Split for required fields and valid claim status.
   - Lookup against `dbo.Members` using MemberNumber.
   - OLE DB Destination to staging table (create a staging table before execution).
   - Redirect error outputs to a rejected-row destination.
6. Add OnError event handler to write `System::ErrorDescription`, source row and batch ID
   into `dbo.EtlErrorLog`.
7. On success update `dbo.EtlBatchLog` with row counts, completion time and `Succeeded`.
8. On failure update batch status to `Failed`, retain error details, and configure package
   transaction/logging policy.
9. Execute with a small synthetic CSV; verify accepted and rejected row counts.

Example CSV columns:
`ClaimNumber,MemberNumber,ProviderNpi,ClaimDate,ClaimStatus,ProcedureCode,BilledAmount,AllowedAmount,PaidAmount`

Use parameterized SQL and least-privilege credentials. Never put production credentials in the package.
