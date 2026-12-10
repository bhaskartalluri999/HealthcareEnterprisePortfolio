namespace Healthcare.Api.Contracts;

public sealed record CreateClaimRequest(
    string ClaimNumber,
    int MemberId,
    int ProviderId,
    DateTime ClaimDate,
    string ClaimStatus);
