using Healthcare.Api.Data;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Healthcare.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public sealed class MembersController(HealthcareDbContext db) : ControllerBase
{
    [HttpGet]
    public async Task<IActionResult> Get([FromQuery] string? search, CancellationToken ct)
    {
        var query = db.Members.AsNoTracking().Where(m => m.IsActive);
        if (!string.IsNullOrWhiteSpace(search))
            query = query.Where(m => m.MemberNumber.Contains(search) ||
                                     m.FirstName.Contains(search) ||
                                     m.LastName.Contains(search));

        var members = await query.OrderBy(m => m.LastName).ThenBy(m => m.FirstName)
            .Select(m => new { m.MemberId, m.MemberNumber, m.FirstName, m.LastName })
            .Take(100).ToListAsync(ct);
        return Ok(members);
    }
}
