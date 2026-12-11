-- Website features that extend the report's physical tables.
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

-- The website has an executive account in addition to the four branch job titles.
IF OBJECT_ID('dbo.CK_NhanVien_ReportRole', 'C') IS NOT NULL
BEGIN
    ALTER TABLE dbo.NhanVien DROP CONSTRAINT CK_NhanVien_ReportRole;
    ALTER TABLE dbo.NhanVien ADD CONSTRAINT CK_NhanVien_WebRole CHECK
        (ChucVu IN (N'HLV', N'Lễ tân', N'Nhân viên bán hàng', N'Quản lý chi nhánh', N'Ban giám đốc'));
END;

IF COL_LENGTH('dbo.NhanVien', 'DangLamViec') IS NULL
    ALTER TABLE dbo.NhanVien ADD DangLamViec bit NOT NULL CONSTRAINT DF_NhanVien_DangLamViec DEFAULT 1;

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

IF OBJECT_ID('dbo.ClubSettings', 'U') IS NULL
    CREATE TABLE dbo.ClubSettings (
        SettingsId tinyint PRIMARY KEY CHECK (SettingsId = 1),
        CommissionRate decimal(5,2) NOT NULL CHECK (CommissionRate BETWEEN 0 AND 100)
    );

IF NOT EXISTS (SELECT 1 FROM dbo.ClubSettings WHERE SettingsId = 1)
    INSERT dbo.ClubSettings (SettingsId, CommissionRate) VALUES (1, 10);

IF OBJECT_ID('dbo.EmployeeHireRequest', 'U') IS NULL
    CREATE TABLE dbo.EmployeeHireRequest (
        ExecutiveId int NOT NULL REFERENCES dbo.NhanVien,
        RequestId uniqueidentifier NOT NULL,
        EmployeeId int NOT NULL UNIQUE REFERENCES dbo.NhanVien,
        PRIMARY KEY (ExecutiveId, RequestId)
    );
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.NhanVien') AND name = 'IX_NhanVien_Phone')
    CREATE INDEX IX_NhanVien_Phone ON dbo.NhanVien(SDT);

-- The window advances once per local club day, including days missed while offline.
IF OBJECT_ID(N'dbo.ClubLoyaltyWindow', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.ClubLoyaltyWindow (
        Id tinyint NOT NULL PRIMARY KEY CHECK (Id = 1),
        IncludedFrom date NULL
    );
    INSERT dbo.ClubLoyaltyWindow (Id) VALUES (1);
END;
IF OBJECT_ID(N'dbo.StockMovement', 'U') IS NULL
    CREATE TABLE dbo.StockMovement (
        RequestId uniqueidentifier PRIMARY KEY,
        MaNV int NOT NULL REFERENCES dbo.NhanVien(MaNV),
        MaCN int NOT NULL REFERENCES dbo.ChiNhanh(MaCN),
        MaSP int NOT NULL REFERENCES dbo.SanPham(MaSP),
        Kind varchar(10) NOT NULL CHECK (Kind IN ('receive', 'adjust')),
        Delta int NOT NULL CHECK (Delta <> 0),
        Result int NOT NULL CHECK (Result >= 0),
        RecordedAt datetime2(0) NOT NULL
    );

IF OBJECT_ID('dbo.LocalDemoSeeds','U') IS NULL
    CREATE TABLE dbo.LocalDemoSeeds (Name varchar(50) PRIMARY KEY);

-- Price at this branch, and the client reference for a retried checkout.
IF COL_LENGTH('dbo.TonKho','GiaBan') IS NULL
BEGIN
    ALTER TABLE dbo.TonKho ADD GiaBan decimal(12,0) NULL;
    EXEC(N'UPDATE k SET GiaBan=p.GiaBan FROM dbo.TonKho k JOIN dbo.SanPham p ON p.MaSP=k.MaSP;
        ALTER TABLE dbo.TonKho ALTER COLUMN GiaBan decimal(12,0) NOT NULL;
        ALTER TABLE dbo.TonKho ADD CONSTRAINT CK_TonKho_GiaBan CHECK (GiaBan > 0);');
END;

IF COL_LENGTH('dbo.HoaDon','MaYeuCau') IS NULL
    ALTER TABLE dbo.HoaDon ADD MaYeuCau uniqueidentifier NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.HoaDon') AND name='UX_HoaDon_Request')
    CREATE UNIQUE INDEX UX_HoaDon_Request ON dbo.HoaDon(MaYeuCau) WHERE MaYeuCau IS NOT NULL;

-- Existing installations may already have these catalog keys under SQL Server-generated names.
IF NOT EXISTS (SELECT 1 FROM sys.indexes i WHERE i.object_id=OBJECT_ID('dbo.SanPham') AND i.is_unique=1
    AND INDEX_COL('dbo.SanPham',i.index_id,1)='TenSP' AND INDEX_COL('dbo.SanPham',i.index_id,2) IS NULL)
    CREATE UNIQUE INDEX UX_SanPham_TenSP ON dbo.SanPham(TenSP);

IF NOT EXISTS (SELECT 1 FROM sys.indexes i WHERE i.object_id=OBJECT_ID('dbo.GoiDichVu') AND i.is_unique=1
    AND INDEX_COL('dbo.GoiDichVu',i.index_id,1)='MaCN' AND INDEX_COL('dbo.GoiDichVu',i.index_id,2)='TenGoi'
    AND INDEX_COL('dbo.GoiDichVu',i.index_id,3) IS NULL)
    CREATE UNIQUE INDEX UX_GoiDichVu_BranchName ON dbo.GoiDichVu(MaCN,TenGoi);

COMMIT;
GO
