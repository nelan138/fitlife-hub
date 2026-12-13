SET QUOTED_IDENTIFIER ON;
GO

-- Số buổi dạy và điểm trung bình của từng HLV ở một chi nhánh.
CREATE OR ALTER PROCEDURE sp_HieuSuatHLV
  @MaCN INT,
  @TuNgay DATE,
  @DenNgay DATE
AS
BEGIN
  SELECT L.MaNV, N.HoTen,
         COUNT(*) AS SoBuoiDay,
         AVG(L.DiemDanhGia * 1.0) AS DiemTrungBinh
  FROM LichHenPT L
  JOIN NhanVien N ON N.MaNV = L.MaNV
  WHERE L.MaCN = @MaCN
    AND L.TrangThai = N'Đã hoàn thành'
    AND CAST(L.NgayGioTap AS DATE) BETWEEN @TuNgay AND @DenNgay
  GROUP BY L.MaNV, N.HoTen
  ORDER BY SoBuoiDay DESC;
END;
GO
