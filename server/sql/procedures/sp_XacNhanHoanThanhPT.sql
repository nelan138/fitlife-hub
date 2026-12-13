SET QUOTED_IDENTIFIER ON;
GO

-- HLV xác nhận buổi PT đã dạy xong.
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
  IF @@ROWCOUNT = 0
    THROW 50000, N'Không xác nhận được buổi PT này.', 1;
END;
GO
