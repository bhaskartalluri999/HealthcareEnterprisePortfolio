namespace Healthcare.Api.Models;

public sealed class ClaimDetail
{
    public long ClaimDetailId { get; set; }
    public long ClaimId { get; set; }
    public string ProcedureCode { get; set; } = "";
    public decimal BilledAmount { get; set; }
    public decimal AllowedAmount { get; set; }
    public decimal PaidAmount { get; set; }
}
