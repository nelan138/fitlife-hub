-- Physical design: docs/context/incomplete_project_rp.md, section 3.3.2.
-- Invoice foreign keys use the INT type of the referenced member, employee and branch keys.
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

IF OBJECT_ID('dbo.ChiNhanh', 'U') IS NULL
    CREATE TABLE dbo.ChiNhanh (
        MaCN int IDENTITY PRIMARY KEY,
        TenCN nvarchar(100) NOT NULL,
        DiaChi nvarchar(200) NOT NULL,
        SDT char(10) NOT NULL UNIQUE CHECK (LEN(SDT) = 10 AND SDT NOT LIKE '%[^0-9]%'),
        GioMoCua time(0) NOT NULL,
        GioDongCua time(0) NOT NULL,
        SucChua smallint NOT NULL CHECK (SucChua > 0),
        CHECK (GioMoCua < GioDongCua)
    );

IF OBJECT_ID('dbo.DichVu', 'U') IS NULL
    CREATE TABLE dbo.DichVu (
        MaDV int IDENTITY PRIMARY KEY,
        TenDV nvarchar(50) NOT NULL UNIQUE
    );

IF OBJECT_ID('dbo.GoiDichVu', 'U') IS NULL
    CREATE TABLE dbo.GoiDichVu (
        MaGoi int IDENTITY PRIMARY KEY,
        TenGoi nvarchar(100) NOT NULL,
        ThoiHan tinyint NOT NULL CHECK (ThoiHan IN (3, 6, 12)),
        GiaTien decimal(12,0) NOT NULL CHECK (GiaTien > 0),
        SoBuoiPT tinyint CHECK (SoBuoiPT > 0),
        MaDV int NOT NULL REFERENCES dbo.DichVu,
        MaCN int NOT NULL REFERENCES dbo.ChiNhanh
    );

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
        ChucVu nvarchar(20) NOT NULL CONSTRAINT CK_NhanVien_ReportRole CHECK (ChucVu IN
            (N'HLV', N'Lễ tân', N'Nhân viên bán hàng', N'Quản lý chi nhánh'))
    );

IF OBJECT_ID('dbo.CongTac', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.CongTac (
        MaNV int NOT NULL REFERENCES dbo.NhanVien,
        MaCN int NOT NULL REFERENCES dbo.ChiNhanh,
        NgayBatDau date NOT NULL,
        NgayKetThuc date,
        CHECK (NgayKetThuc >= NgayBatDau),
        CONSTRAINT PK_CongTac PRIMARY KEY (MaNV, MaCN, NgayBatDau)
    );
    CREATE UNIQUE INDEX UX_CongTac_Open ON dbo.CongTac(MaNV) WHERE NgayKetThuc IS NULL;
    CREATE INDEX IX_CongTac_Branch ON dbo.CongTac(MaCN, MaNV, NgayBatDau) INCLUDE (NgayKetThuc);
END;

IF OBJECT_ID('dbo.SanPham', 'U') IS NULL
    CREATE TABLE dbo.SanPham (
        MaSP int IDENTITY PRIMARY KEY,
        TenSP nvarchar(100) NOT NULL,
        LoaiSP nvarchar(20) NOT NULL CHECK (LoaiSP IN (N'Thực phẩm bổ sung', N'Phụ kiện tập luyện')),
        GiaBan decimal(12,0) NOT NULL CHECK (GiaBan > 0)
    );

IF OBJECT_ID('dbo.TonKho', 'U') IS NULL
    CREATE TABLE dbo.TonKho (
        MaCN int NOT NULL REFERENCES dbo.ChiNhanh,
        MaSP int NOT NULL REFERENCES dbo.SanPham,
        SoLuongTon int NOT NULL DEFAULT 0 CHECK (SoLuongTon >= 0),
        PRIMARY KEY (MaCN, MaSP)
    );

IF OBJECT_ID('dbo.HoaDon', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.HoaDon (
        MaHD int IDENTITY PRIMARY KEY,
        NgayLap datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
        GiamGia decimal(12,0) NOT NULL DEFAULT 0 CHECK (GiamGia >= 0),
        HinhThucTT nvarchar(10) NOT NULL CHECK (HinhThucTT IN (N'Tiền mặt', N'VNPay', N'Thẻ')),
        MaHV int NOT NULL REFERENCES dbo.HoiVien,
        MaNV int NOT NULL REFERENCES dbo.NhanVien,
        MaCN int NOT NULL REFERENCES dbo.ChiNhanh
    );
    CREATE INDEX IX_HoaDon_Member ON dbo.HoaDon(MaHV, NgayLap) INCLUDE (MaCN, GiamGia);
    CREATE INDEX IX_HoaDon_Branch ON dbo.HoaDon(MaCN, NgayLap) INCLUDE (MaHV, GiamGia);
END;

IF OBJECT_ID('dbo.HoaDonGoiDichVu', 'U') IS NULL
    CREATE TABLE dbo.HoaDonGoiDichVu (MaHD int PRIMARY KEY REFERENCES dbo.HoaDon);

IF OBJECT_ID('dbo.HoaDonSanPham', 'U') IS NULL
    CREATE TABLE dbo.HoaDonSanPham (MaHD int PRIMARY KEY REFERENCES dbo.HoaDon);

IF OBJECT_ID('dbo.ChiTietHD_GDV', 'U') IS NULL
    CREATE TABLE dbo.ChiTietHD_GDV (
        MaHD int NOT NULL REFERENCES dbo.HoaDonGoiDichVu,
        MaGoi int NOT NULL REFERENCES dbo.GoiDichVu,
        NgayBatDau date NOT NULL,
        DonGia decimal(12,0) NOT NULL CHECK (DonGia > 0),
        PRIMARY KEY (MaHD, MaGoi)
    );

IF OBJECT_ID('dbo.ChiTietHD_SP', 'U') IS NULL
    CREATE TABLE dbo.ChiTietHD_SP (
        MaHD int NOT NULL REFERENCES dbo.HoaDonSanPham,
        MaSP int NOT NULL REFERENCES dbo.SanPham,
        SoLuong smallint NOT NULL CHECK (SoLuong > 0),
        DonGia decimal(12,0) NOT NULL CHECK (DonGia > 0),
        PRIMARY KEY (MaHD, MaSP)
    );

IF OBJECT_ID('dbo.LichHenPT', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.LichHenPT (
        MaLH int IDENTITY PRIMARY KEY,
        NgayGioTap datetime2(0) NOT NULL CHECK (DATEPART(MINUTE, NgayGioTap) = 0 AND DATEPART(SECOND, NgayGioTap) = 0),
        TrangThai nvarchar(20) NOT NULL DEFAULT N'Đã đặt' CHECK (TrangThai IN (N'Đã đặt', N'Đã hoàn thành', N'Hủy')),
        DiemDanhGia tinyint CHECK (DiemDanhGia BETWEEN 1 AND 5),
        MaHD int NOT NULL,
        MaGoi int NOT NULL,
        MaNV int NOT NULL REFERENCES dbo.NhanVien,
        MaCN int NOT NULL REFERENCES dbo.ChiNhanh,
        FOREIGN KEY (MaHD, MaGoi) REFERENCES dbo.ChiTietHD_GDV,
        CHECK (DiemDanhGia IS NULL OR TrangThai = N'Đã hoàn thành')
    );
    CREATE UNIQUE INDEX UX_LichHenPT_TrainerSlot ON dbo.LichHenPT(MaNV, NgayGioTap) WHERE TrangThai <> N'Hủy';
    CREATE INDEX IX_LichHenPT_Plan ON dbo.LichHenPT(MaHD, MaGoi, NgayGioTap) INCLUDE (TrangThai, MaNV, MaCN);
    CREATE INDEX IX_LichHenPT_Branch ON dbo.LichHenPT(MaCN, NgayGioTap) INCLUDE (TrangThai, DiemDanhGia, MaNV);
END;

IF OBJECT_ID('dbo.CheckIn', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.CheckIn (
        MaHV int NOT NULL REFERENCES dbo.HoiVien,
        MaCN int NOT NULL REFERENCES dbo.ChiNhanh,
        ThoiGianVao datetime2(0) NOT NULL,
        ThoiGianRa datetime2(0),
        CONSTRAINT CK_CheckIn_Exit CHECK (ThoiGianRa > ThoiGianVao),
        ThietBi varchar(10) NOT NULL,
        CONSTRAINT PK_CheckIn PRIMARY KEY (MaHV, MaCN, ThoiGianVao)
    );
    CREATE UNIQUE INDEX UX_CheckIn_Open ON dbo.CheckIn(MaHV) WHERE ThoiGianRa IS NULL;
    CREATE INDEX IX_CheckIn_Branch ON dbo.CheckIn(MaCN, ThoiGianVao) INCLUDE (MaHV, ThoiGianRa);
END;

COMMIT;
GO
