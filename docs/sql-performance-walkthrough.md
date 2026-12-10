# SQL Server technical walkthrough

## Complex stored procedure
Run `dbo.usp_GetMemberClaimSummary` with:
```sql
EXEC dbo.usp_GetMemberClaimSummary
  @MemberId = 1,
  @StartDate = '2026-01-01',
  @EndDate = '2026-12-31';
```
Explain validation, multi-table joins, conditional aggregation, NULL handling, and date boundaries.

## Report dataset
```sql
EXEC dbo.usp_GetClaimsReport
  @StartDate='2026-01-01',
  @EndDate='2026-12-31',
  @ProviderId=NULL,
  @ClaimStatus=NULL;
```

## Performance tuning story
- Identify a non-SARGable date conversion and correlated scalar aggregate in the baseline query.
- Replace conversion with a half-open date range.
- Aggregate detail rows with a join and GROUP BY.
- Add targeted indexes with INCLUDE columns.
- Compare actual plan, logical reads, CPU and elapsed time.
- Discuss trade-offs: write overhead, storage, selectivity, statistics, parameter sensitivity.

Do not quote performance improvements until you have captured repeatable measurements locally.
