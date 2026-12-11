SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE sp_CheckIn
  @MaHV INT,
  @MaCN INT,
  @ThietBi VARCHAR(10)
AS
BEGIN
  DECLARE @CoQuyen BIT;
  EXEC sp_KiemTraQuyenHoiVien @MaHV, @CoQuyen OUTPUT;
  IF @CoQuyen = 0
    THROW 50000, N'Hội viên không có gói còn hạn.', 1;

  IF NOT EXISTS (SELECT 1 FROM ChiNhanh
                 WHERE MaCN = @MaCN
                   AND CAST(GETDATE() AS TIME) BETWEEN GioMoCua AND GioDongCua)
    THROW 50000, N'Chi nhánh đang đóng cửa.', 1;

  -- Hội viên chưa check-out thì unique index trên CheckIn(MaHV) WHERE ThoiGianRa IS NULL sẽ chặn
  INSERT INTO CheckIn (MaHV, MaCN, ThoiGianVao, ThietBi)
  VALUES (@MaHV, @MaCN, GETDATE(), @ThietBi);
END;
GO
