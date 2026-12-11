CREATE OR ALTER PROCEDURE dbo.sp_StaffSalary @StaffId INT, @Salary INT
AS
BEGIN
  UPDATE NhanVien SET LuongCoBan=@Salary WHERE MaNV=@StaffId;
END;
GO
