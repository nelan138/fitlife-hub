SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE sp_DieuChuyenNhanVien
  @MaNV INT,
  @MaCNMoi INT,
  @NgayChuyen DATE
AS
BEGIN
  SET XACT_ABORT ON;

  IF EXISTS (SELECT 1 FROM CongTac
             WHERE MaNV = @MaNV AND NgayKetThuc IS NULL AND MaCN = @MaCNMoi)
    THROW 50000, N'Chi nhánh mới trùng chi nhánh hiện tại.', 1;

  IF EXISTS (SELECT 1 FROM LichHenPT WHERE MaNV = @MaNV AND TrangThai = N'Đã đặt')
    THROW 50000, N'HLV còn lịch hẹn Đã đặt, chưa thể điều chuyển.', 1;

  BEGIN TRANSACTION;
  UPDATE CongTac
  SET NgayKetThuc = DATEADD(DAY, -1, @NgayChuyen)
  WHERE MaNV = @MaNV AND NgayKetThuc IS NULL;

  INSERT INTO CongTac (MaNV, MaCN, NgayBatDau)
  VALUES (@MaNV, @MaCNMoi, @NgayChuyen);
  COMMIT;
END;
GO
