SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE sp_HoiVienCanChamSoc
  @MaCN INT,
  @SoNgayHetHan INT,          -- gói hết hạn trong N ngày tới
  @SoNgayVang INT             -- chưa check-in quá N ngày
AS
BEGIN
  -- (a) Hội viên có gói của chi nhánh sắp hết hạn
  SELECT H.MaHV, DATEADD(MONTH, G.ThoiHan, C.NgayBatDau) AS NgayHetHan
  FROM HoaDon H
  JOIN ChiTietHD_GDV C ON C.MaHD = H.MaHD
  JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
  WHERE G.MaCN = @MaCN
    AND DATEADD(MONTH, G.ThoiHan, C.NgayBatDau)
        BETWEEN CAST(GETDATE() AS DATE) AND DATEADD(DAY, @SoNgayHetHan, CAST(GETDATE() AS DATE));

  -- (b) Hội viên của chi nhánh lâu chưa check-in
  SELECT H.MaHV, MAX(K.ThoiGianVao) AS LanVaoCuoi
  FROM HoaDon H
  LEFT JOIN CheckIn K ON K.MaHV = H.MaHV
  WHERE H.MaCN = @MaCN
  GROUP BY H.MaHV
  HAVING MAX(K.ThoiGianVao) IS NULL
      OR MAX(K.ThoiGianVao) < DATEADD(DAY, -@SoNgayVang, GETDATE());
END;
GO
