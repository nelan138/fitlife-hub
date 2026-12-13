SET QUOTED_IDENTIFIER ON;
GO

-- Lịch sử ra vào và các buổi PT của một hội viên.
CREATE OR ALTER PROCEDURE sp_XemLichSuHoiVien
  @MaHV INT
AS
BEGIN
  SELECT MaCN, ThoiGianVao, ThoiGianRa
  FROM CheckIn
  WHERE MaHV = @MaHV
  ORDER BY ThoiGianVao DESC;

  SELECT L.MaLH, L.NgayGioTap, L.TrangThai, L.DiemDanhGia, L.MaNV, L.MaCN
  FROM LichHenPT L
  JOIN HoaDon H ON H.MaHD = L.MaHD
  WHERE H.MaHV = @MaHV
  ORDER BY L.NgayGioTap DESC;
END;
GO
