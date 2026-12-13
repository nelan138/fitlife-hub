SET QUOTED_IDENTIFIER ON;
GO

-- Chuyển nhân viên sang chi nhánh khác: đóng dòng công tác đang mở, thêm dòng mới.
CREATE OR ALTER PROCEDURE sp_DieuChuyenNhanVien
  @MaNV INT,
  @MaCNMoi INT,
  @NgayChuyen DATE
AS
BEGIN
  SET XACT_ABORT ON;

  -- Chuyển về đúng chi nhánh đang làm thì vô nghĩa
  IF EXISTS (SELECT 1 FROM CongTac
             WHERE MaNV = @MaNV AND NgayKetThuc IS NULL AND MaCN = @MaCNMoi)
    THROW 50000, N'Chi nhánh mới trùng chi nhánh hiện tại.', 1;

  -- Chỉ nhận ngày từ mai trở đi, để hôm nay nhân viên vẫn thuộc chi nhánh cũ
  IF @NgayChuyen <= CAST(GETDATE() AS DATE)
    THROW 50000, N'Ngày chuyển phải sau hôm nay.', 1;

  -- HLV còn buổi đã đặt thì chưa chuyển được, kẻo lịch đó ghi sai chi nhánh
  IF EXISTS (SELECT 1 FROM LichHenPT WHERE MaNV = @MaNV AND TrangThai = N'Đã đặt')
    THROW 50000, N'HLV còn lịch hẹn Đã đặt, chưa thể điều chuyển.', 1;

  -- Dòng cũ kết thúc hôm trước ngày chuyển, dòng mới bắt đầu đúng ngày chuyển
  BEGIN TRANSACTION;
  UPDATE CongTac
  SET NgayKetThuc = DATEADD(DAY, -1, @NgayChuyen)
  WHERE MaNV = @MaNV AND NgayKetThuc IS NULL;

  INSERT INTO CongTac (MaNV, MaCN, NgayBatDau)
  VALUES (@MaNV, @MaCNMoi, @NgayChuyen);
  COMMIT;
END;
GO
