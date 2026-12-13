-- Web dùng: thêm hoặc sửa nhân viên.
CREATE OR ALTER PROCEDURE dbo.sp_LuuNhanVien @MaNV INT = NULL, @HoTen NVARCHAR(100), @SDT CHAR(10),
  @Email VARCHAR(100), @MatKhauHash VARCHAR(255) = NULL, @ChucVu NVARCHAR(20) = NULL, @MaCN INT = NULL, @LuongCoBan INT = NULL
AS
BEGIN
  SET NOCOUNT ON;
  IF @MaNV IS NOT NULL AND NOT EXISTS(SELECT 1 FROM NhanVien WHERE MaNV=@MaNV)
    THROW 50000, 'Employee not found.', 1;
  IF EXISTS (SELECT 1 FROM NhanVien WHERE SDT=@SDT AND (@MaNV IS NULL OR MaNV<>@MaNV))
    THROW 50000, 'Employee phone already in use.', 1;
  IF @Email IS NOT NULL AND (EXISTS (SELECT 1 FROM NhanVien WHERE Email=@Email AND (@MaNV IS NULL OR MaNV<>@MaNV))
      OR EXISTS (SELECT 1 FROM HoiVien WHERE Email=@Email AND MatKhauHash IS NOT NULL))
    THROW 50000, 'Account email already in use.', 1;
  IF @MaNV IS NULL
  BEGIN
    INSERT NhanVien(HoTen, SDT, Email, MatKhauHash, LuongCoBan, ChucVu) VALUES(@HoTen,@SDT,@Email,@MatKhauHash,@LuongCoBan,@ChucVu);
    SET @MaNV=CONVERT(int,SCOPE_IDENTITY());
    INSERT CongTac(MaNV,MaCN,NgayBatDau) VALUES(@MaNV,@MaCN,CAST(GETDATE() AS date));
  END
  ELSE
  BEGIN
    IF @Email IS NULL AND EXISTS (SELECT 1 FROM NhanVien WHERE MaNV=@MaNV AND MatKhauHash IS NOT NULL)
      THROW 50000, 'An account email is required.', 1;
    IF @Email IS NOT NULL AND @MatKhauHash IS NULL AND EXISTS (SELECT 1 FROM NhanVien WHERE MaNV=@MaNV AND MatKhauHash IS NULL)
      THROW 50000, 'A password is required to enable sign-in.', 1;
    UPDATE NhanVien SET HoTen=@HoTen,SDT=@SDT,Email=@Email,MatKhauHash=COALESCE(@MatKhauHash,MatKhauHash) WHERE MaNV=@MaNV;
  END;
  SELECT @MaNV AS id;
END;
GO
