USE HealthcarePortfolio;
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetMemberClaimSummary
    @MemberId int,
    @StartDate date,
    @EndDate date
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @StartDate IS NULL OR @EndDate IS NULL OR @StartDate > @EndDate
        THROW 50001, 'A valid date range is required.', 1;

    SELECT m.MemberId, m.MemberNumber,
           CONCAT(m.FirstName, N' ', m.LastName) AS MemberName,
           COUNT(DISTINCT c.ClaimId) AS TotalClaims,
           SUM(COALESCE(d.BilledAmount,0)) AS TotalBilled,
           SUM(COALESCE(d.AllowedAmount,0)) AS TotalAllowed,
           SUM(COALESCE(d.PaidAmount,0)) AS TotalPaid,
           SUM(CASE WHEN c.ClaimStatus='Pending' THEN 1 ELSE 0 END) AS PendingClaims,
           SUM(CASE WHEN c.ClaimStatus='Rejected' THEN 1 ELSE 0 END) AS RejectedClaims
    FROM dbo.Members m
    LEFT JOIN dbo.Claims c
      ON c.MemberId=m.MemberId
     AND c.ClaimDate >= @StartDate
     AND c.ClaimDate < DATEADD(DAY,1,@EndDate)
    LEFT JOIN dbo.ClaimDetails d ON d.ClaimId=c.ClaimId
    WHERE m.MemberId=@MemberId
    GROUP BY m.MemberId,m.MemberNumber,m.FirstName,m.LastName;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetClaimsReport
    @StartDate date,
    @EndDate date,
    @ProviderId int = NULL,
    @ClaimStatus varchar(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @StartDate IS NULL OR @EndDate IS NULL OR @StartDate > @EndDate
        THROW 50002, 'Invalid report date range.', 1;

    SELECT c.ClaimId,c.ClaimNumber,c.ClaimDate,c.ClaimStatus,
           m.MemberNumber,CONCAT(m.FirstName,' ',m.LastName) AS MemberName,
           p.ProviderName,
           SUM(COALESCE(d.BilledAmount,0)) AS BilledAmount,
           SUM(COALESCE(d.AllowedAmount,0)) AS AllowedAmount,
           SUM(COALESCE(d.PaidAmount,0)) AS PaidAmount
    FROM dbo.Claims c
    JOIN dbo.Members m ON m.MemberId=c.MemberId
    JOIN dbo.Providers p ON p.ProviderId=c.ProviderId
    LEFT JOIN dbo.ClaimDetails d ON d.ClaimId=c.ClaimId
    WHERE c.ClaimDate >= @StartDate
      AND c.ClaimDate < DATEADD(DAY,1,@EndDate)
      AND (@ProviderId IS NULL OR c.ProviderId=@ProviderId)
      AND (@ClaimStatus IS NULL OR c.ClaimStatus=@ClaimStatus)
    GROUP BY c.ClaimId,c.ClaimNumber,c.ClaimDate,c.ClaimStatus,
             m.MemberNumber,m.FirstName,m.LastName,p.ProviderName
    ORDER BY c.ClaimDate DESC,c.ClaimId DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_UpdateClaimStatus
    @ClaimId bigint,
    @NewStatus varchar(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @NewStatus NOT IN ('Pending','Approved','Rejected','Paid')
        THROW 50003, 'Unsupported claim status.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE dbo.Claims
        SET ClaimStatus=@NewStatus
        WHERE ClaimId=@ClaimId;

        IF @@ROWCOUNT=0
            THROW 50004, 'Claim was not found.', 1;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
