-- Web dùng: sửa lương cơ bản của nhân viên.
CREATE OR ALTER PROCEDURE dbo.sp_CapNhatLuongNhanVien @MaNV INT, @LuongCoBan INT
AS
BEGIN
  UPDATE NhanVien SET LuongCoBan=@LuongCoBan WHERE MaNV=@MaNV;
END;
GO
