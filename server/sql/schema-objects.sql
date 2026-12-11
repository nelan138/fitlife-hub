-- Shared functions, the invoice totals view and cross-table constraints.
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
IF OBJECT_ID(N'dbo.ClubNow', N'FN') IS NULL
    EXEC(N'CREATE FUNCTION dbo.ClubNow()
RETURNS datetime2(3)
AS
BEGIN
    RETURN CONVERT(datetime2(3), DATEADD(HOUR, 7, SYSUTCDATETIME()));
END;');
GO

CREATE OR ALTER FUNCTION dbo.CurrentBranch(@ActorId int)
RETURNS int
AS
BEGIN
    DECLARE @Today date = dbo.ClubNow();
    RETURN (SELECT TOP (1) MaCN FROM dbo.CongTac WHERE MaNV = @ActorId
        AND NgayBatDau <= @Today AND (NgayKetThuc IS NULL OR NgayKetThuc >= @Today)
        ORDER BY NgayBatDau DESC);
END;
GO
CREATE OR ALTER VIEW dbo.InvoiceTotals AS
    SELECT h.MaHD, s.Loai, s.TongTien, s.TongTien - h.GiamGia AS TongThanhToan
    FROM dbo.HoaDon h JOIN (
        SELECT MaHD, 'plan' AS Loai, SUM(DonGia) AS TongTien FROM dbo.ChiTietHD_GDV GROUP BY MaHD
        UNION ALL
        SELECT MaHD, 'retail', SUM(SoLuong * DonGia) FROM dbo.ChiTietHD_SP GROUP BY MaHD
    ) s ON s.MaHD = h.MaHD;
GO
CREATE OR ALTER TRIGGER dbo.CheckAssignmentDates ON dbo.CongTac AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i JOIN dbo.CongTac c WITH (UPDLOCK, HOLDLOCK)
        ON i.MaNV = c.MaNV AND (i.MaCN <> c.MaCN OR i.NgayBatDau <> c.NgayBatDau)
        AND c.NgayBatDau <= ISNULL(i.NgayKetThuc, '99991231')
        AND i.NgayBatDau <= ISNULL(c.NgayKetThuc, '99991231'))
        THROW 50001, 'Employment dates overlap an existing assignment.', 1;
END;
GO
CREATE OR ALTER TRIGGER dbo.CheckPublishedPlan ON dbo.GoiDichVu AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i JOIN dbo.DichVu d ON d.MaDV = i.MaDV
        WHERE (d.TenDV = N'PT 1-1' AND i.SoBuoiPT IS NULL)
           OR (d.TenDV <> N'PT 1-1' AND i.SoBuoiPT IS NOT NULL))
        THROW 50001, 'Only personal training packages can include PT sessions.', 1;
    IF EXISTS (SELECT 1 FROM inserted i JOIN deleted d ON d.MaGoi = i.MaGoi
        WHERE (i.ThoiHan <> d.ThoiHan OR ISNULL(i.SoBuoiPT, 0) <> ISNULL(d.SoBuoiPT, 0) OR i.MaDV <> d.MaDV OR i.MaCN <> d.MaCN)
        AND EXISTS (SELECT 1 FROM dbo.ChiTietHD_GDV WHERE MaGoi = i.MaGoi))
        THROW 50001, 'Purchased packages must retain their original duration, session count, service and branch.', 1;
END;
GO
CREATE OR ALTER TRIGGER dbo.ProtectIssuedInvoice ON dbo.HoaDon INSTEAD OF UPDATE, DELETE AS
BEGIN
    IF EXISTS (SELECT 1 FROM deleted) THROW 50409, 'An issued invoice is permanent.', 1;
END;
GO
CREATE OR ALTER TRIGGER dbo.ProtectSoldPlanLine ON dbo.ChiTietHD_GDV INSTEAD OF UPDATE, DELETE AS
BEGIN
    IF EXISTS (SELECT 1 FROM deleted) THROW 50409, 'An issued plan invoice is permanent.', 1;
END;
GO
CREATE OR ALTER TRIGGER dbo.ProtectSoldRetailLine ON dbo.ChiTietHD_SP INSTEAD OF UPDATE, DELETE AS
BEGIN
    IF EXISTS (SELECT 1 FROM deleted) THROW 50409, 'An issued retail invoice is permanent.', 1;
END;
GO
CREATE OR ALTER TRIGGER dbo.CheckPlanInvoice ON dbo.HoaDonGoiDichVu AFTER INSERT AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted i JOIN dbo.HoaDon h ON h.MaHD=i.MaHD JOIN dbo.NhanVien e ON e.MaNV=h.MaNV
        WHERE EXISTS (SELECT 1 FROM dbo.HoaDonSanPham WHERE MaHD=i.MaHD)
           OR e.ChucVu NOT IN (N'Lễ tân', N'Quản lý chi nhánh')
           OR NOT EXISTS (SELECT 1 FROM dbo.CongTac c WHERE c.MaNV=h.MaNV AND c.MaCN=h.MaCN
                AND CONVERT(date,h.NgayLap) BETWEEN c.NgayBatDau AND ISNULL(c.NgayKetThuc,'99991231')))
        THROW 50409, 'A plan invoice requires a reception employee or manager assigned to this branch.', 1;
END;
GO
CREATE OR ALTER TRIGGER dbo.CheckRetailInvoice ON dbo.HoaDonSanPham AFTER INSERT AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted i JOIN dbo.HoaDon h ON h.MaHD=i.MaHD JOIN dbo.NhanVien e ON e.MaNV=h.MaNV
        WHERE EXISTS (SELECT 1 FROM dbo.HoaDonGoiDichVu WHERE MaHD=i.MaHD)
           OR e.ChucVu NOT IN (N'Nhân viên bán hàng', N'Quản lý chi nhánh')
           OR NOT EXISTS (SELECT 1 FROM dbo.CongTac c WHERE c.MaNV=h.MaNV AND c.MaCN=h.MaCN
                AND CONVERT(date,h.NgayLap) BETWEEN c.NgayBatDau AND ISNULL(c.NgayKetThuc,'99991231')))
        THROW 50409, 'A retail invoice requires a salesperson or manager assigned to this branch.', 1;
END;
GO

-- PT plans can be used at any branch. A cancelled appointment releases its credit.
CREATE OR ALTER FUNCTION dbo.AvailableTrainingPlans (@MemberId int, @Day date)
RETURNS TABLE
AS RETURN (
    SELECT h.MaHD AS invoiceId, g.MaGoi AS planId, g.TenGoi AS name,
           DATEADD(month, g.ThoiHan, d.NgayBatDau) AS expires,
           g.SoBuoiPT - used.sessions AS remaining
    FROM dbo.HoaDon h
    JOIN dbo.ChiTietHD_GDV d ON d.MaHD = h.MaHD
    JOIN dbo.GoiDichVu g ON g.MaGoi = d.MaGoi
    CROSS APPLY (
        SELECT COUNT(*) AS sessions FROM dbo.LichHenPT l
        WHERE l.MaHD = d.MaHD AND l.MaGoi = d.MaGoi AND l.TrangThai <> N'Hủy'
    ) used
    WHERE h.MaHV = @MemberId AND g.SoBuoiPT > used.sessions
      AND @Day BETWEEN d.NgayBatDau AND DATEADD(month, g.ThoiHan, d.NgayBatDau)
);
GO
CREATE OR ALTER FUNCTION dbo.TrainingMemberId (@ActorId int, @Role varchar(20), @MemberId int)
RETURNS int
AS
BEGIN
    RETURN (SELECT MaHV FROM dbo.HoiVien WHERE MaHV = CASE
        WHEN @Role = 'member' AND @MemberId IS NULL THEN @ActorId
        WHEN @Role = 'reception' AND dbo.CurrentBranch(@ActorId) IS NOT NULL THEN @MemberId END);
END;
GO
-- Reuse the same calendar, assignment and overlap rules when displaying and reserving a slot.
CREATE OR ALTER FUNCTION dbo.AvailableTrainingSlots (
    @BranchId int, @Day date, @MemberId int, @Now datetime2, @TrainerId int
)
RETURNS TABLE
AS RETURN (
    SELECT n.MaNV AS trainerId, n.HoTen AS trainer, hours.hourOfDay AS slotHour
    FROM dbo.ChiNhanh b
    JOIN dbo.CongTac c ON c.MaCN = b.MaCN
    JOIN dbo.NhanVien n ON n.MaNV = c.MaNV
    CROSS JOIN (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),
                       (12),(13),(14),(15),(16),(17),(18),(19),(20),(21),(22)) hours(hourOfDay)
    CROSS APPLY (VALUES (DATEADD(hour, hours.hourOfDay, CONVERT(datetime2(0), @Day)))) s(starts)
    WHERE b.MaCN = @BranchId AND n.ChucVu = N'HLV' AND n.DangLamViec = 1
      AND (@TrainerId IS NULL OR n.MaNV = @TrainerId)
      AND c.NgayBatDau <= @Day AND (c.NgayKetThuc IS NULL OR c.NgayKetThuc >= @Day)
      AND s.starts > @Now AND CONVERT(time, s.starts) >= b.GioMoCua
      AND CONVERT(time, DATEADD(hour, 1, s.starts)) <= b.GioDongCua
      AND NOT EXISTS (
          SELECT 1 FROM dbo.LichHenPT l
          WHERE l.MaNV = n.MaNV AND l.TrangThai <> N'Hủy'
            AND l.NgayGioTap > DATEADD(hour, -1, s.starts) AND l.NgayGioTap < DATEADD(hour, 1, s.starts)
      )
      AND NOT EXISTS (
          SELECT 1 FROM dbo.LichHenPT l JOIN dbo.HoaDon h ON h.MaHD = l.MaHD
          WHERE h.MaHV = @MemberId AND l.TrangThai <> N'Hủy'
            AND l.NgayGioTap > DATEADD(hour, -1, s.starts) AND l.NgayGioTap < DATEADD(hour, 1, s.starts)
      )
);
GO

CREATE OR ALTER FUNCTION dbo.ReportingPeriod(@Anchor date, @Period varchar(8))
RETURNS TABLE AS RETURN (
    SELECT startDate,
           CASE @Period WHEN 'day' THEN DATEADD(day, 1, startDate)
                        WHEN 'month' THEN DATEADD(month, 1, startDate)
                        WHEN 'quarter' THEN DATEADD(quarter, 1, startDate)
                        WHEN 'year' THEN DATEADD(year, 1, startDate) END AS endExclusive
    FROM (VALUES (CASE @Period
        WHEN 'day' THEN @Anchor
        WHEN 'month' THEN DATEFROMPARTS(YEAR(@Anchor), MONTH(@Anchor), 1)
        WHEN 'quarter' THEN DATEFROMPARTS(YEAR(@Anchor), (DATEPART(quarter, @Anchor) - 1) * 3 + 1, 1)
        WHEN 'year' THEN DATEFROMPARTS(YEAR(@Anchor), 1, 1) END)) AS bounds(startDate)
);
GO
CREATE OR ALTER FUNCTION dbo.ReportingTrainerSessions(@MonthStart date)
RETURNS TABLE AS RETURN (
    SELECT l.MaNV, l.MaCN, l.DiemDanhGia,
           CAST(d.DonGia / NULLIF(g.SoBuoiPT, 0) * s.CommissionRate / 100 AS decimal(24,6)) AS commission
    FROM dbo.LichHenPT l
    JOIN dbo.ChiTietHD_GDV d ON d.MaHD = l.MaHD AND d.MaGoi = l.MaGoi
    JOIN dbo.GoiDichVu g ON g.MaGoi = d.MaGoi
    JOIN dbo.ClubSettings s ON s.SettingsId = 1
    WHERE l.TrangThai = N'Đã hoàn thành'
      AND l.NgayGioTap >= @MonthStart AND l.NgayGioTap < DATEADD(month, 1, @MonthStart)
);
GO
