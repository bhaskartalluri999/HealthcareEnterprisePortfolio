using Healthcare.Api.Data;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Healthcare.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public sealed class ReportsController(HealthcareDbContext db) : ControllerBase
{
    [HttpGet("claim-summary")]
    public async Task<IActionResult> ClaimSummary(
        [FromQuery] DateTime from, [FromQuery] DateTime to, CancellationToken ct)
    {
        if (from.Date > to.Date)
            return BadRequest(new { message = "The from date must not be after the to date." });

        var rows = await db.Claims.AsNoTracking()
            .Where(c => c.ClaimDate >= from.Date && c.ClaimDate < to.Date.AddDays(1))
            .GroupBy(c => c.ClaimStatus)
            .Select(g => new {
                Status = g.Key,
                ClaimCount = g.Count(),
                BilledAmount = g.SelectMany(c => c.Details).Sum(d => (decimal?)d.BilledAmount) ?? 0m,
                PaidAmount = g.SelectMany(c => c.Details).Sum(d => (decimal?)d.PaidAmount) ?? 0m
            }).OrderBy(x => x.Status).ToListAsync(ct);

        return Ok(new { From = from.Date, To = to.Date, Rows = rows });
    }
}
