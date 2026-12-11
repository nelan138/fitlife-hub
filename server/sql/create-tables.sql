-- FitLife Hub - DDL tao 16 bang 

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

CREATE TABLE dbo.DichVu (
    MaDV int IDENTITY PRIMARY KEY,
    TenDV nvarchar(50) NOT NULL UNIQUE
);

CREATE TABLE dbo.GoiDichVu (
    MaGoi int IDENTITY PRIMARY KEY,
    TenGoi nvarchar(100) NOT NULL,
    ThoiHan tinyint NOT NULL CHECK (ThoiHan IN (3, 6, 12)),
    GiaTien decimal(12,0) NOT NULL CHECK (GiaTien > 0),
    SoBuoiPT tinyint CHECK (SoBuoiPT > 0),
    MaDV int NOT NULL REFERENCES dbo.DichVu,
    MaCN int NOT NULL REFERENCES dbo.ChiNhanh
);

CREATE TABLE dbo.HangHoiVien (
    TenHang nvarchar(20) PRIMARY KEY CHECK (TenHang IN ('Silver','Gold','Platinum')),
    NguongChiTieu decimal(12,0) NOT NULL UNIQUE CHECK (NguongChiTieu > 0)
);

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

CREATE TABLE dbo.NhanVien (
    MaNV int IDENTITY PRIMARY KEY,
    HoTen nvarchar(100) NOT NULL,
    SDT char(10) NOT NULL CHECK (LEN(SDT) = 10 AND SDT NOT LIKE '%[^0-9]%'),
    LuongCoBan decimal(12,0) NOT NULL CHECK (LuongCoBan > 0),
    ChucVu nvarchar(20) NOT NULL CONSTRAINT CK_NhanVien_ReportRole CHECK (ChucVu IN
        (N'HLV', N'Lễ tân', N'Nhân viên bán hàng', N'Quản lý chi nhánh'))
);

CREATE TABLE dbo.CongTac (
    MaNV int NOT NULL REFERENCES dbo.NhanVien,
    MaCN int NOT NULL REFERENCES dbo.ChiNhanh,
    NgayBatDau date NOT NULL,
    NgayKetThuc date,
    CHECK (NgayKetThuc >= NgayBatDau),
    CONSTRAINT PK_CongTac PRIMARY KEY (MaNV, MaCN, NgayBatDau)
);

CREATE TABLE dbo.SanPham (
    MaSP int IDENTITY PRIMARY KEY,
    TenSP nvarchar(100) NOT NULL,
    LoaiSP nvarchar(20) NOT NULL CHECK (LoaiSP IN (N'Thực phẩm bổ sung', N'Phụ kiện tập luyện')),
    GiaBan decimal(12,0) NOT NULL CHECK (GiaBan > 0)
);

CREATE TABLE dbo.TonKho (
    MaCN int NOT NULL REFERENCES dbo.ChiNhanh,
    MaSP int NOT NULL REFERENCES dbo.SanPham,
    SoLuongTon int NOT NULL DEFAULT 0 CHECK (SoLuongTon >= 0),
    PRIMARY KEY (MaCN, MaSP)
);

CREATE TABLE dbo.HoaDon (
    MaHD int IDENTITY PRIMARY KEY,
    NgayLap datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    GiamGia decimal(12,0) NOT NULL DEFAULT 0 CHECK (GiamGia >= 0),
    HinhThucTT nvarchar(10) NOT NULL CHECK (HinhThucTT IN (N'Tiền mặt', N'VNPay', N'Thẻ')),
    MaHV int NOT NULL REFERENCES dbo.HoiVien,
    MaNV int NOT NULL REFERENCES dbo.NhanVien,
    MaCN int NOT NULL REFERENCES dbo.ChiNhanh
);

CREATE TABLE dbo.HoaDonGoiDichVu (MaHD int PRIMARY KEY REFERENCES dbo.HoaDon);

CREATE TABLE dbo.HoaDonSanPham (MaHD int PRIMARY KEY REFERENCES dbo.HoaDon);

CREATE TABLE dbo.ChiTietHD_GDV (
    MaHD int NOT NULL REFERENCES dbo.HoaDonGoiDichVu,
    MaGoi int NOT NULL REFERENCES dbo.GoiDichVu,
    NgayBatDau date NOT NULL,
    DonGia decimal(12,0) NOT NULL CHECK (DonGia > 0),
    PRIMARY KEY (MaHD, MaGoi)
);

CREATE TABLE dbo.ChiTietHD_SP (
    MaHD int NOT NULL REFERENCES dbo.HoaDonSanPham,
    MaSP int NOT NULL REFERENCES dbo.SanPham,
    SoLuong smallint NOT NULL CHECK (SoLuong > 0),
    DonGia decimal(12,0) NOT NULL CHECK (DonGia > 0),
    PRIMARY KEY (MaHD, MaSP)
);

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

CREATE TABLE dbo.CheckIn (
    MaHV int NOT NULL REFERENCES dbo.HoiVien,
    MaCN int NOT NULL REFERENCES dbo.ChiNhanh,
    ThoiGianVao datetime2(0) NOT NULL,
    ThoiGianRa datetime2(0),
    CONSTRAINT CK_CheckIn_Exit CHECK (ThoiGianRa > ThoiGianVao),
    ThietBi varchar(10) NOT NULL,
    CONSTRAINT PK_CheckIn PRIMARY KEY (MaHV, MaCN, ThoiGianVao)
);
