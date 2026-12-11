SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE sp_TinhHoaHongThang
  @Thang INT,
  @Nam INT,
  @TyLe INT                   -- X% (số nguyên, ví dụ 10)
AS
BEGIN
  SELECT L.MaNV, L.MaCN,
         COUNT(*) AS SoBuoi,
         SUM(C.DonGia * @TyLe / 100 / G.SoBuoiPT) AS HoaHong
  FROM LichHenPT L
  JOIN ChiTietHD_GDV C ON C.MaHD = L.MaHD AND C.MaGoi = L.MaGoi
  JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
  WHERE L.TrangThai = N'Đã hoàn thành'
    AND MONTH(L.NgayGioTap) = @Thang
    AND YEAR(L.NgayGioTap) = @Nam
  GROUP BY L.MaNV, L.MaCN
  ORDER BY L.MaNV, L.MaCN;
END;
GO
