namespace Healthcare.Api.Models;

public sealed class Member
{
    public int MemberId { get; set; }
    public string MemberNumber { get; set; } = "";
    public string FirstName { get; set; } = "";
    public string LastName { get; set; } = "";
    public DateTime? DateOfBirth { get; set; }
    public bool IsActive { get; set; }
}
