-- Web dùng: thêm hoặc sửa hồ sơ hội viên.
CREATE OR ALTER PROCEDURE dbo.sp_LuuHoiVien
  @MaHV INT,
  @HoTen NVARCHAR(100),
  @SDT CHAR(10),
  @CCCD CHAR(12),
  @GioiTinh NVARCHAR(5),
  @NgaySinh DATE,
  @Email VARCHAR(100),
  @MatKhauHash VARCHAR(255)
AS
BEGIN
  SET NOCOUNT ON;

  DECLARE @NgayDangKy DATE = CAST(GETDATE() AS DATE), @CoTaiKhoan BIT = 0;

  IF @MaHV IS NOT NULL
  BEGIN
    SELECT @NgayDangKy = NgayDangKy, @CoTaiKhoan = CASE WHEN MatKhauHash IS NULL THEN 0 ELSE 1 END
    FROM dbo.HoiVien WITH (UPDLOCK, HOLDLOCK)
    WHERE MaHV = @MaHV;
    IF @@ROWCOUNT = 0 RETURN;
  END;

  IF @NgaySinh >= @NgayDangKy
    THROW 50000, 'Date of birth must precede registration.', 1;

  IF @CoTaiKhoan = 1 AND @MatKhauHash IS NOT NULL
    THROW 50000, 'Sign-in is already enabled.', 1;

  IF @Email IS NULL AND (@CoTaiKhoan = 1 OR @MatKhauHash IS NOT NULL)
    THROW 50000, 'A sign-in email is required.', 1;

  IF EXISTS (SELECT 1 FROM dbo.HoiVien WITH (UPDLOCK, HOLDLOCK)
             WHERE Email = @Email AND (@MaHV IS NULL OR MaHV <> @MaHV))
    THROW 50000, 'Email already in use.', 1;

  IF (@CoTaiKhoan = 1 OR @MatKhauHash IS NOT NULL) AND EXISTS
    (SELECT 1 FROM dbo.NhanVien WITH (HOLDLOCK) WHERE Email = @Email AND MatKhauHash IS NOT NULL)
    THROW 50000, 'Email already in use.', 1;

  IF @MaHV IS NULL
  BEGIN
    INSERT dbo.HoiVien (HoTen, SDT, CCCD, GioiTinh, NgaySinh, Email, MatKhauHash)
    VALUES (@HoTen, @SDT, @CCCD, @GioiTinh, @NgaySinh, @Email, @MatKhauHash);
    SET @MaHV = CONVERT(INT, SCOPE_IDENTITY());
  END
  ELSE
    UPDATE dbo.HoiVien SET HoTen = @HoTen, SDT = @SDT, CCCD = @CCCD, GioiTinh = @GioiTinh,
                           NgaySinh = @NgaySinh, Email = @Email, MatKhauHash = COALESCE(@MatKhauHash, MatKhauHash)
    WHERE MaHV = @MaHV;

  EXEC dbo.sp_HoSoHoiVien @MaHV;
END;
GO
