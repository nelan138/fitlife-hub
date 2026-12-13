SET QUOTED_IDENTIFIER ON;
GO

-- Hủy buổi PT chưa tới giờ tập.
CREATE OR ALTER PROCEDURE sp_HuyLichPT
  @MaLH INT
AS
BEGIN
  UPDATE LichHenPT
  SET TrangThai = N'Hủy'
  WHERE MaLH = @MaLH
    AND TrangThai = N'Đã đặt'
    AND NgayGioTap > GETDATE();
  IF @@ROWCOUNT = 0
    THROW 50000, N'Không hủy được: lịch không ở trạng thái Đã đặt hoặc đã qua giờ tập.', 1;
END;
GO
