USE HealthcarePortfolio;
GO

-- Baseline query: non-SARGable predicate prevents an efficient seek on ClaimDate.
-- Capture Actual Execution Plan and STATISTICS IO/TIME before and after on a larger dataset.
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT c.ClaimId, c.ClaimNumber, c.ClaimDate, c.ClaimStatus, m.MemberNumber,
       m.FirstName, m.LastName, p.ProviderName,
       (SELECT SUM(cd.BilledAmount) FROM dbo.ClaimDetails cd WHERE cd.ClaimId = c.ClaimId) AS BilledAmount
FROM dbo.Claims c
JOIN dbo.Members m ON m.MemberId = c.MemberId
JOIN dbo.Providers p ON p.ProviderId = c.ProviderId
WHERE CONVERT(varchar(10), c.ClaimDate, 120) BETWEEN '2026-01-01' AND '2026-12-31';
GO

-- Indexes support date-range filtering, member lookups, joins, and included report columns.
CREATE INDEX IX_Claims_ClaimDate
ON dbo.Claims(ClaimDate)
INCLUDE(MemberId, ProviderId, ClaimNumber, ClaimStatus);

CREATE INDEX IX_Claims_MemberId_ClaimDate
ON dbo.Claims(MemberId, ClaimDate DESC)
INCLUDE(ClaimNumber, ProviderId, ClaimStatus);

CREATE INDEX IX_ClaimDetails_ClaimId
ON dbo.ClaimDetails(ClaimId)
INCLUDE(BilledAmount, AllowedAmount, PaidAmount, ProcedureCode);

CREATE INDEX IX_Payments_ClaimId_PaymentDate
ON dbo.Payments(ClaimId, PaymentDate)
INCLUDE(PaymentAmount, PaymentStatus);
GO

-- Optimized SARGable equivalent.
SELECT c.ClaimId, c.ClaimNumber, c.ClaimDate, c.ClaimStatus, m.MemberNumber,
       m.FirstName, m.LastName, p.ProviderName,
       SUM(cd.BilledAmount) AS BilledAmount
FROM dbo.Claims c
JOIN dbo.Members m ON m.MemberId = c.MemberId
JOIN dbo.Providers p ON p.ProviderId = c.ProviderId
LEFT JOIN dbo.ClaimDetails cd ON cd.ClaimId = c.ClaimId
WHERE c.ClaimDate >= '2026-01-01'
  AND c.ClaimDate <  '2027-01-01'
GROUP BY c.ClaimId,c.ClaimNumber,c.ClaimDate,c.ClaimStatus,m.MemberNumber,
         m.FirstName,m.LastName,p.ProviderName;
GO
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
