SET QUOTED_IDENTIFIER ON;
GO

-- HLV thuộc chi nhánh nào vào một ngày.
CREATE OR ALTER PROCEDURE sp_XacDinhChiNhanhHLV
  @MaNV INT,
  @NgayDay DATE
AS
BEGIN
  SELECT MaCN
  FROM CongTac
  WHERE MaNV = @MaNV
    AND NgayBatDau <= @NgayDay
    AND (NgayKetThuc IS NULL OR NgayKetThuc >= @NgayDay);
END;
GO
