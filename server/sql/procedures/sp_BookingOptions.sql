CREATE OR ALTER PROCEDURE dbo.sp_BookingOptions @MemberId INT, @Day DATE, @BranchId INT
AS
BEGIN
  SET NOCOUNT ON;

    SELECT h.MaHD AS invoiceId, g.MaGoi AS planId, g.TenGoi AS name,
           CONVERT(char(10), DATEADD(month, g.ThoiHan, d.NgayBatDau),23) AS expires,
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
;
  SELECT DISTINCT n.MaNV AS id,n.HoTen AS name FROM NhanVien n JOIN CongTac a ON a.MaNV=n.MaNV
  WHERE n.ChucVu=N'HLV' AND a.MaCN=@BranchId AND a.NgayBatDau<=@Day AND (a.NgayKetThuc IS NULL OR a.NgayKetThuc>=@Day)
  ORDER BY name,id;
END;
GO
