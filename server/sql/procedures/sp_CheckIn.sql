SET QUOTED_IDENTIFIER ON;
GO

-- Quét thẻ vào cửa: hội viên phải còn gói, chi nhánh phải đang mở cửa.
CREATE OR ALTER PROCEDURE sp_CheckIn
  @MaHV INT,
  @MaCN INT,
  @ThietBi VARCHAR(10)
AS
BEGIN
  -- Hết gói thì không cho vào
  DECLARE @CoQuyen BIT;
  EXEC sp_KiemTraQuyenHoiVien @MaHV, @CoQuyen OUTPUT;
  IF @CoQuyen = 0
    THROW 50000, N'Hội viên không có gói còn hạn.', 1;

  -- Nhận lượt từ giờ mở cửa tới trước giờ đóng cửa
  IF NOT EXISTS (SELECT 1 FROM ChiNhanh
                 WHERE MaCN = @MaCN
                   AND CAST(GETDATE() AS TIME) >= GioMoCua
                   AND CAST(GETDATE() AS TIME) < GioDongCua)
    THROW 50000, N'Chi nhánh đang đóng cửa.', 1;

  -- Ai còn lượt chưa check-out thì UX_CheckIn_ChuaRa chặn lệnh này, khỏi phải kiểm tra trước
  INSERT INTO CheckIn (MaHV, MaCN, ThoiGianVao, ThietBi)
  VALUES (@MaHV, @MaCN, GETDATE(), @ThietBi);
END;
GO
