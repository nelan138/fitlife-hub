SET QUOTED_IDENTIFIER ON;
GO

-- Hội viên chấm điểm HLV sau buổi tập, mỗi buổi chấm một lần.
CREATE OR ALTER PROCEDURE sp_DanhGiaHLV
  @MaLH INT,
  @Diem TINYINT
AS
BEGIN
  UPDATE LichHenPT
  SET DiemDanhGia = @Diem
  WHERE MaLH = @MaLH
    AND TrangThai = N'Đã hoàn thành'
    AND DiemDanhGia IS NULL;
  IF @@ROWCOUNT = 0
    THROW 50000, N'Chỉ đánh giá được buổi đã hoàn thành và chưa đánh giá.', 1;
END;
GO
