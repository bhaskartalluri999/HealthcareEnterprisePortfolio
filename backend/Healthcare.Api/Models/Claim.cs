namespace Healthcare.Api.Models;

public sealed class Claim
{
    public long ClaimId { get; set; }
    public string ClaimNumber { get; set; } = "";
    public int MemberId { get; set; }
    public int ProviderId { get; set; }
    public DateTime ClaimDate { get; set; }
    public string ClaimStatus { get; set; } = "";
    public Member? Member { get; set; }
    public List<ClaimDetail> Details { get; set; } = [];
}
