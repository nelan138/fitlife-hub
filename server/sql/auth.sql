SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

IF OBJECT_ID('dbo.HangHoiVien', 'U') IS NULL
    CREATE TABLE dbo.HangHoiVien (
        TenHang nvarchar(20) PRIMARY KEY CHECK (TenHang IN ('Silver','Gold','Platinum')),
        NguongChiTieu decimal(12,0) NOT NULL UNIQUE CHECK (NguongChiTieu > 0)
    );

IF OBJECT_ID('dbo.HoiVien', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.HoiVien (
        MaHV int IDENTITY PRIMARY KEY,
        HoTen nvarchar(100) NOT NULL,
        SDT char(10) NOT NULL UNIQUE CHECK (LEN(SDT) = 10 AND SDT NOT LIKE '%[^0-9]%'),
        Email varchar(100) NULL,
        CCCD char(12) NOT NULL UNIQUE CHECK (LEN(CCCD) = 12 AND CCCD NOT LIKE '%[^0-9]%'),
        GioiTinh nvarchar(5) NOT NULL CHECK (GioiTinh IN (N'Nam', N'Nữ', N'Khác')),
        NgaySinh date NOT NULL CHECK (NgaySinh <= CAST(GETDATE() AS date)),
        NgayDangKy date NOT NULL DEFAULT CAST(GETDATE() AS date),
        TenHang nvarchar(20) REFERENCES dbo.HangHoiVien(TenHang),
        TongChiTieu12T decimal(14,0) NOT NULL DEFAULT 0 CHECK (TongChiTieu12T >= 0),
        DiemLoyalty int NOT NULL DEFAULT 0 CHECK (DiemLoyalty >= 0),
        CHECK (NgaySinh < NgayDangKy)
    );
    CREATE UNIQUE INDEX UX_HoiVien_Email ON dbo.HoiVien(Email) WHERE Email IS NOT NULL;
END;

IF OBJECT_ID('dbo.NhanVien', 'U') IS NULL
    CREATE TABLE dbo.NhanVien (
        MaNV int IDENTITY PRIMARY KEY,
        HoTen nvarchar(100) NOT NULL,
        SDT char(10) NOT NULL CHECK (LEN(SDT) = 10 AND SDT NOT LIKE '%[^0-9]%'),
        LuongCoBan decimal(12,0) NOT NULL CHECK (LuongCoBan > 0),
        ChucVu nvarchar(20) NOT NULL CHECK (ChucVu IN
            (N'HLV', N'Lễ tân', N'Nhân viên bán hàng', N'Quản lý chi nhánh', N'Ban giám đốc'))
    );

IF OBJECT_ID('dbo.TaiKhoan', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.TaiKhoan (
        Email varchar(100) COLLATE Latin1_General_100_CI_AS PRIMARY KEY,
        PasswordHash varchar(512) NOT NULL,
        MaHV int REFERENCES dbo.HoiVien(MaHV),
        MaNV int REFERENCES dbo.NhanVien(MaNV),
        CHECK ((MaHV IS NULL AND MaNV IS NOT NULL) OR (MaHV IS NOT NULL AND MaNV IS NULL))
    );
    CREATE UNIQUE INDEX UX_TaiKhoan_MaHV ON dbo.TaiKhoan(MaHV) WHERE MaHV IS NOT NULL;
    CREATE UNIQUE INDEX UX_TaiKhoan_MaNV ON dbo.TaiKhoan(MaNV) WHERE MaNV IS NOT NULL;
END;

COMMIT;
GO
CREATE OR ALTER PROCEDURE dbo.GetLoginAccount @Email varchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT a.PasswordHash, COALESCE(a.MaHV, a.MaNV) AS ProfileId,
           COALESCE(m.HoTen, e.HoTen) AS DisplayName,
           CASE WHEN a.MaHV IS NOT NULL THEN 'member' ELSE
               CASE e.ChucVu
                   WHEN N'Lễ tân' THEN 'reception'
                   WHEN N'HLV' THEN 'trainer'
                   WHEN N'Nhân viên bán hàng' THEN 'sales'
                   WHEN N'Quản lý chi nhánh' THEN 'manager'
                   WHEN N'Ban giám đốc' THEN 'executive'
               END
           END AS AccountRole
    FROM dbo.TaiKhoan a
    LEFT JOIN dbo.HoiVien m ON m.MaHV = a.MaHV
    LEFT JOIN dbo.NhanVien e ON e.MaNV = a.MaNV
    WHERE a.Email = @Email;
END;
GO
GRANT EXECUTE ON dbo.GetLoginAccount TO fitlife_app;
