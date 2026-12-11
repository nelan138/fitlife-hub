SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE sp_XacNhanHoanThanhPT
  @MaLH INT,
  @MaNV INT
AS
BEGIN
  UPDATE LichHenPT
  SET TrangThai = N'Đã hoàn thành'
  WHERE MaLH = @MaLH
    AND MaNV = @MaNV
    AND TrangThai = N'Đã đặt'
    AND NgayGioTap <= GETDATE();
END;
GO
