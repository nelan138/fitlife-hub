SET QUOTED_IDENTIFIER ON;
GO

-- Hoa hồng một HLV trong tháng theo chi nhánh, kèm lịch sử công tác.
CREATE OR ALTER PROCEDURE sp_XemHoaHongVaCongTac
  @MaNV INT,
  @Thang INT,
  @Nam INT,
  @TyLe INT
AS
BEGIN
  SELECT L.MaCN,
         COUNT(*) AS SoBuoi,
         SUM(C.DonGia * @TyLe / 100 / G.SoBuoiPT) AS HoaHong
  FROM LichHenPT L
  JOIN ChiTietHD_GDV C ON C.MaHD = L.MaHD AND C.MaGoi = L.MaGoi
  JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
  WHERE L.MaNV = @MaNV
    AND L.TrangThai = N'Đã hoàn thành'
    AND L.NgayGioTap >= DATEFROMPARTS(@Nam, @Thang, 1)
    AND L.NgayGioTap < DATEADD(MONTH, 1, DATEFROMPARTS(@Nam, @Thang, 1))
  GROUP BY L.MaCN;

  SELECT CT.MaCN, CN.TenCN, CT.NgayBatDau, CT.NgayKetThuc
  FROM CongTac CT
  JOIN ChiNhanh CN ON CN.MaCN = CT.MaCN
  WHERE CT.MaNV = @MaNV
  ORDER BY CT.NgayBatDau;
END;
GO
