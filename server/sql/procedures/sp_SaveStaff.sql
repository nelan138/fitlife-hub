CREATE OR ALTER PROCEDURE dbo.sp_SaveStaff @StaffId INT = NULL, @Name NVARCHAR(100), @Phone CHAR(10),
  @Email VARCHAR(100), @Hash VARCHAR(255) = NULL, @Job NVARCHAR(20) = NULL, @BranchId INT = NULL, @Salary INT = NULL
AS
BEGIN
  SET NOCOUNT ON;
  IF @StaffId IS NOT NULL AND NOT EXISTS(SELECT 1 FROM NhanVien WHERE MaNV=@StaffId)
    THROW 50000, 'Employee not found.', 1;
  IF EXISTS (SELECT 1 FROM NhanVien WHERE SDT=@Phone AND (@StaffId IS NULL OR MaNV<>@StaffId))
    THROW 50000, 'Employee phone already in use.', 1;
  IF @Email IS NOT NULL AND (EXISTS (SELECT 1 FROM NhanVien WHERE Email=@Email AND (@StaffId IS NULL OR MaNV<>@StaffId))
      OR EXISTS (SELECT 1 FROM HoiVien WHERE Email=@Email AND MatKhauHash IS NOT NULL))
    THROW 50000, 'Account email already in use.', 1;
  IF @StaffId IS NULL
  BEGIN
    INSERT NhanVien(HoTen, SDT, Email, MatKhauHash, LuongCoBan, ChucVu) VALUES(@Name,@Phone,@Email,@Hash,@Salary,@Job);
    SET @StaffId=CONVERT(int,SCOPE_IDENTITY());
    INSERT CongTac(MaNV,MaCN,NgayBatDau) VALUES(@StaffId,@BranchId,CAST(GETDATE() AS date));
  END
  ELSE
  BEGIN
    IF @Email IS NULL AND EXISTS (SELECT 1 FROM NhanVien WHERE MaNV=@StaffId AND MatKhauHash IS NOT NULL)
      THROW 50000, 'An account email is required.', 1;
    IF @Email IS NOT NULL AND @Hash IS NULL AND EXISTS (SELECT 1 FROM NhanVien WHERE MaNV=@StaffId AND MatKhauHash IS NULL)
      THROW 50000, 'A password is required to enable sign-in.', 1;
    UPDATE NhanVien SET HoTen=@Name,SDT=@Phone,Email=@Email,MatKhauHash=COALESCE(@Hash,MatKhauHash) WHERE MaNV=@StaffId;
  END;
  SELECT @StaffId AS id;
END;
GO
