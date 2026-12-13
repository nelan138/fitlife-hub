SET QUOTED_IDENTIFIER ON;
GO

-- Hoa hồng PT trong tháng của từng HLV, tách theo chi nhánh dạy.
CREATE OR ALTER PROCEDURE sp_TinhHoaHongThang
  @Thang INT,
  @Nam INT,
  @TyLe INT                   -- phần trăm hoa hồng, ví dụ 10
AS
BEGIN
  SELECT L.MaNV, L.MaCN,
         COUNT(*) AS SoBuoi,
         SUM(C.DonGia * @TyLe / 100 / G.SoBuoiPT) AS HoaHong
  FROM LichHenPT L
  JOIN ChiTietHD_GDV C ON C.MaHD = L.MaHD AND C.MaGoi = L.MaGoi
  JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
  WHERE L.TrangThai = N'Đã hoàn thành'
    AND L.NgayGioTap >= DATEFROMPARTS(@Nam, @Thang, 1)
    AND L.NgayGioTap < DATEADD(MONTH, 1, DATEFROMPARTS(@Nam, @Thang, 1))
  GROUP BY L.MaNV, L.MaCN
  ORDER BY L.MaNV, L.MaCN;
END;
GO
