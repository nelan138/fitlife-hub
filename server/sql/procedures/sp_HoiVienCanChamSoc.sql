SET QUOTED_IDENTIFIER ON;
GO

-- Danh sách cho lễ tân gọi điện: ai sắp hết gói, ai lâu rồi không tới tập.
CREATE OR ALTER PROCEDURE sp_HoiVienCanChamSoc
  @MaCN INT,
  @SoNgayHetHan INT,          -- gói hết hạn trong bao nhiêu ngày tới
  @SoNgayVang INT             -- bao nhiêu ngày không tới thì tính là vắng lâu
AS
BEGIN
  -- (a) Gói của chi nhánh sắp hết hạn
  SELECT H.MaHV, DATEADD(MONTH, G.ThoiHan, C.NgayBatDau) AS NgayHetHan
  FROM HoaDon H
  JOIN ChiTietHD_GDV C ON C.MaHD = H.MaHD
  JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
  WHERE G.MaCN = @MaCN
    AND DATEADD(MONTH, G.ThoiHan, C.NgayBatDau)
        BETWEEN CAST(GETDATE() AS DATE) AND DATEADD(DAY, @SoNgayHetHan, CAST(GETDATE() AS DATE))
    -- Ai đã mua gói khác dùng được lâu hơn tức là đã gia hạn, bỏ ra
    AND NOT EXISTS (SELECT 1
                    FROM HoaDon H2
                    JOIN ChiTietHD_GDV C2 ON C2.MaHD = H2.MaHD
                    JOIN GoiDichVu G2 ON G2.MaGoi = C2.MaGoi
                    WHERE H2.MaHV = H.MaHV
                      AND DATEADD(MONTH, G2.ThoiHan, C2.NgayBatDau)
                          > DATEADD(MONTH, G.ThoiHan, C.NgayBatDau));

  -- (b) Lâu không tới, hoặc chưa tới lần nào
  SELECT H.MaHV, MAX(K.ThoiGianVao) AS LanVaoCuoi
  FROM HoaDon H
  LEFT JOIN CheckIn K ON K.MaHV = H.MaHV
  WHERE H.MaCN = @MaCN
  GROUP BY H.MaHV
  HAVING MAX(K.ThoiGianVao) IS NULL
      OR MAX(K.ThoiGianVao) < DATEADD(DAY, -@SoNgayVang, GETDATE());
END;
GO
