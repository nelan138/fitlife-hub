SET QUOTED_IDENTIFIER ON;
GO

-- Quét thẻ ra: điền giờ ra cho lượt đang mở của hội viên.
CREATE OR ALTER PROCEDURE sp_CheckOut
  @MaHV INT
AS
BEGIN
  UPDATE CheckIn
  SET ThoiGianRa = GETDATE()
  WHERE MaHV = @MaHV AND ThoiGianRa IS NULL;
  IF @@ROWCOUNT = 0
    THROW 50000, N'Hội viên chưa check-in.', 1;
END;
GO
