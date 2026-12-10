using Healthcare.Api.Models;
using Microsoft.EntityFrameworkCore;

namespace Healthcare.Api.Data;

public sealed class HealthcareDbContext(DbContextOptions<HealthcareDbContext> options)
    : DbContext(options)
{
    public DbSet<Member> Members => Set<Member>();
    public DbSet<Claim> Claims => Set<Claim>();
    public DbSet<ClaimDetail> ClaimDetails => Set<ClaimDetail>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Member>(e =>
        {
            e.ToTable("Members", "dbo");
            e.HasKey(x => x.MemberId);
            e.Property(x => x.MemberNumber).HasMaxLength(20).IsUnicode(false);
            e.Property(x => x.FirstName).HasMaxLength(80);
            e.Property(x => x.LastName).HasMaxLength(80);
            e.Property(x => x.DateOfBirth).HasColumnType("date");
        });

        modelBuilder.Entity<Claim>(e =>
        {
            e.ToTable("Claims", "dbo");
            e.HasKey(x => x.ClaimId);
            e.Property(x => x.ClaimNumber).HasMaxLength(30).IsUnicode(false);
            e.Property(x => x.ClaimStatus).HasMaxLength(20).IsUnicode(false);
            e.Property(x => x.ClaimDate).HasColumnType("date");
            e.HasOne(x => x.Member).WithMany().HasForeignKey(x => x.MemberId);
            e.HasMany(x => x.Details).WithOne().HasForeignKey(x => x.ClaimId);
        });

        modelBuilder.Entity<ClaimDetail>(e =>
        {
            e.ToTable("ClaimDetails", "dbo");
            e.HasKey(x => x.ClaimDetailId);
            e.Property(x => x.ProcedureCode).HasMaxLength(12).IsUnicode(false);
            e.Property(x => x.BilledAmount).HasColumnType("decimal(12,2)");
            e.Property(x => x.AllowedAmount).HasColumnType("decimal(12,2)");
            e.Property(x => x.PaidAmount).HasColumnType("decimal(12,2)");
        });
    }
}
