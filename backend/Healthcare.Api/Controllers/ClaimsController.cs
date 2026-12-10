using Healthcare.Api.Contracts;
using Healthcare.Api.Data;
using Healthcare.Api.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Healthcare.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public sealed class ClaimsController(HealthcareDbContext db) : ControllerBase
{
    [HttpGet]
    public async Task<IActionResult> Get(
        [FromQuery] int? memberId,
        [FromQuery] DateTime? from,
        [FromQuery] DateTime? to,
        CancellationToken ct)
    {
        if (from.HasValue && to.HasValue && from > to)
            return BadRequest(new { message = "'from' must be earlier than or equal to 'to'." });

        var query = db.Claims.AsNoTracking().AsQueryable();
        if (memberId.HasValue) query = query.Where(c => c.MemberId == memberId.Value);
        if (from.HasValue) query = query.Where(c => c.ClaimDate >= from.Value.Date);
        if (to.HasValue) query = query.Where(c => c.ClaimDate < to.Value.Date.AddDays(1));

        var results = await query.OrderByDescending(c => c.ClaimDate)
            .Select(c => new
            {
                c.ClaimId, c.ClaimNumber, c.MemberId, c.ProviderId,
                c.ClaimDate, c.ClaimStatus,
                BilledAmount = c.Details.Sum(d => (decimal?)d.BilledAmount) ?? 0m,
                PaidAmount = c.Details.Sum(d => (decimal?)d.PaidAmount) ?? 0m
            }).Take(500).ToListAsync(ct);
        return Ok(results);
    }

    [HttpGet("{claimId:long}")]
    public async Task<IActionResult> GetById(long claimId, CancellationToken ct)
    {
        var claim = await db.Claims.AsNoTracking()
            .Where(c => c.ClaimId == claimId)
            .Select(c => new
            {
                c.ClaimId, c.ClaimNumber, c.MemberId, c.ProviderId,
                c.ClaimDate, c.ClaimStatus,
                Details = c.Details.Select(d => new {
                    d.ProcedureCode, d.BilledAmount, d.AllowedAmount, d.PaidAmount
                })
            }).SingleOrDefaultAsync(ct);

        return claim is null ? NotFound() : Ok(claim);
    }

    [HttpPost]
    public async Task<IActionResult> Create(CreateClaimRequest request, CancellationToken ct)
    {
        if (string.IsNullOrWhiteSpace(request.ClaimNumber))
            return BadRequest(new { message = "Claim number is required." });
        if (!new[] { "Pending", "Approved", "Rejected", "Paid" }.Contains(request.ClaimStatus))
            return BadRequest(new { message = "Invalid claim status." });

        var memberExists = await db.Members.AnyAsync(m => m.MemberId == request.MemberId, ct);
        if (!memberExists) return BadRequest(new { message = "Member does not exist." });

        var claim = new Claim {
            ClaimNumber = request.ClaimNumber.Trim(),
            MemberId = request.MemberId,
            ProviderId = request.ProviderId,
            ClaimDate = request.ClaimDate.Date,
            ClaimStatus = request.ClaimStatus
        };
        db.Claims.Add(claim);
        try { await db.SaveChangesAsync(ct); }
        catch (DbUpdateException) {
            return Conflict(new { message = "Claim could not be saved; verify unique claim number and provider." });
        }
        return CreatedAtAction(nameof(GetById), new { claimId = claim.ClaimId }, claim);
    }
}
