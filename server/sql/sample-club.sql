-- Relative dates keep a fresh installation usable. Restarting preserves all edits and sales.
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF EXISTS (SELECT 1 FROM dbo.LocalDemoSeeds WITH (UPDLOCK, HOLDLOCK) WHERE Name = 'club-v1')
BEGIN
    COMMIT;
    RETURN;
END;

DECLARE @today date = dbo.ClubNow(), @start date = DATEADD(YEAR,-2,dbo.ClubNow());
DECLARE @branches TABLE (n int, branch nvarchar(100), address nvarchar(200), employee nvarchar(100));
INSERT @branches VALUES
    (1, N'Thảo Điền', N'24 Xuân Thủy, Thảo Điền, Hồ Chí Minh', N'Lê Ngọc Linh'),
    (2, N'Bến Thành', N'68 Lê Lai, Bến Thành, Hồ Chí Minh', N'Nguyễn Thu Hà'),
    (3, N'Phú Mỹ Hưng', N'12 Nguyễn Đức Cảnh, Hồ Chí Minh', N'Trần Minh Anh'),
    (4, N'Bình Thạnh', N'36 Điện Biên Phủ, Hồ Chí Minh', N'Lê Thanh Trúc'),
    (5, N'Hoàn Kiếm', N'18 Hai Bà Trưng, Hoàn Kiếm, Hà Nội', N'Vũ Gia Huy'),
    (6, N'Tây Hồ', N'10 Tô Ngọc Vân, Tây Hồ, Hà Nội', N'Đỗ Lan Chi'),
    (7, N'Cầu Giấy', N'45 Trần Thái Tông, Cầu Giấy, Hà Nội', N'Phạm Quốc Bảo'),
    (8, N'Hải Châu', N'22 Bạch Đằng, Hải Châu, Đà Nẵng', N'Ngô Thảo Vy'),
    (9, N'Sơn Trà', N'8 Võ Văn Kiệt, Sơn Trà, Đà Nẵng', N'Lý Hữu An'),
    (10,N'Ninh Kiều', N'42 Hòa Bình, Ninh Kiều, Cần Thơ', N'Phan Kim Ngân'),
    (11,N'Nha Trang', N'16 Trần Phú, Nha Trang', N'Đinh Anh Thư'),
    (12,N'Ngô Quyền', N'27 Lạch Tray, Ngô Quyền, Hải Phòng', N'Hoàng Đức Minh');
INSERT dbo.ChiNhanh (TenCN,DiaChi,SDT,GioMoCua,GioDongCua,SucChua)
SELECT branch,address,CONCAT('02873000',RIGHT('0'+CONVERT(varchar(2),n),2)), '05:00','22:00', 65+n*5 FROM @branches;

INSERT dbo.DichVu (TenDV) VALUES (N'Gym'),(N'Yoga'),(N'GroupX'),(N'PT 1-1'),(N'Spa'),(N'Sauna');
INSERT dbo.HangHoiVien (TenHang,NguongChiTieu)
SELECT v.tier,v.amount FROM (VALUES ('Silver',2500000),('Gold',5000000),('Platinum',10000000)) v(tier,amount)
WHERE NOT EXISTS (SELECT 1 FROM dbo.HangHoiVien WHERE TenHang = v.tier);

INSERT dbo.GoiDichVu (TenGoi,ThoiHan,GiaTien,SoBuoiPT,MaDV,MaCN)
SELECT CONCAT(s.TenDV, N' · ', t.months, N' months'), t.months, (p.price+b.n*10000)*t.months,
    CASE WHEN s.TenDV = N'PT 1-1' THEN t.months*4 END, s.MaDV, c.MaCN
FROM @branches b JOIN dbo.ChiNhanh c ON c.TenCN = b.branch
CROSS JOIN (VALUES (N'Gym',450000),(N'Yoga',500000),(N'GroupX',400000),(N'PT 1-1',1200000),(N'Spa',600000),(N'Sauna',300000)) p(service,price)
JOIN dbo.DichVu s ON s.TenDV = p.service CROSS JOIN (VALUES (3),(6),(12)) t(months);

INSERT dbo.SanPham (TenSP,LoaiSP,GiaBan) VALUES
    (N'Steel water bottle',N'Phụ kiện tập luyện',180000),(N'Resistance band',N'Phụ kiện tập luyện',95000),
    (N'Whey protein · Vanilla',N'Thực phẩm bổ sung',760000),(N'Training towel',N'Phụ kiện tập luyện',80000),
    (N'Electrolyte mix',N'Thực phẩm bổ sung',120000);
INSERT dbo.TonKho (MaCN,MaSP,SoLuongTon,GiaBan)
SELECT c.MaCN,p.MaSP,8 + b.n + p.MaSP%19, p.GiaBan + (b.n-1)*1000
FROM @branches b JOIN dbo.ChiNhanh c ON c.TenCN=b.branch CROSS JOIN dbo.SanPham p;

DECLARE @main int = (SELECT MaCN FROM dbo.ChiNhanh WHERE TenCN=N'Thảo Điền'),
    @second int = (SELECT MaCN FROM dbo.ChiNhanh WHERE TenCN=N'Bến Thành');
INSERT dbo.CongTac (MaNV,MaCN,NgayBatDau)
SELECT MaNV,@main,@start FROM dbo.TaiKhoan WHERE MaNV IS NOT NULL AND Email LIKE '%@fitlife.test';
INSERT dbo.NhanVien (HoTen,SDT,LuongCoBan,ChucVu)
SELECT employee,CONCAT('09182000',RIGHT('0'+CONVERT(varchar(2),n),2)),12500000,N'Lễ tân' FROM @branches WHERE n > 1;
INSERT dbo.CongTac (MaNV,MaCN,NgayBatDau)
SELECT e.MaNV,c.MaCN,@start FROM @branches b JOIN dbo.ChiNhanh c ON c.TenCN=b.branch
JOIN dbo.NhanVien e ON e.SDT=CONCAT('09182000',RIGHT('0'+CONVERT(varchar(2),b.n),2)) WHERE b.n > 1;
INSERT dbo.NhanVien (HoTen,SDT,LuongCoBan,ChucVu) VALUES (N'Trần Hải An','0920000001',14500000,N'HLV'),(N'Lê Thùy Dương','0920000002',15500000,N'HLV');
INSERT dbo.CongTac (MaNV,MaCN,NgayBatDau) SELECT MaNV,CASE SDT WHEN '0920000001' THEN @main ELSE @second END,@start FROM dbo.NhanVien WHERE SDT IN ('0920000001','0920000002');

DECLARE @member int = (SELECT MaHV FROM dbo.TaiKhoan WHERE Email='member@fitlife.test'),
    @trainer int = (SELECT MaNV FROM dbo.TaiKhoan WHERE Email='trainer@fitlife.test'),
    @desk int = (SELECT MaNV FROM dbo.TaiKhoan WHERE Email='reception@fitlife.test'),
    @sales int = (SELECT MaNV FROM dbo.TaiKhoan WHERE Email='sales@fitlife.test');
UPDATE dbo.HoiVien SET NgayDangKy=DATEADD(YEAR,-1,@today) WHERE MaHV=@member AND NgayDangKy=@today;
INSERT dbo.HoiVien (HoTen,SDT,CCCD,GioiTinh,NgaySinh,NgayDangKy)
VALUES (N'Nguyễn Mai Anh','0936000001','079000001234',N'Nữ','19950608',DATEADD(YEAR,-1,@today)),
       (N'Phạm Quốc Huy','0936000002','079000001235',N'Nam','19930917',DATEADD(YEAR,-1,@today));
DECLARE @expiring int=(SELECT MaHV FROM dbo.HoiVien WHERE SDT='0936000001'),
    @other int=(SELECT MaHV FROM dbo.HoiVien WHERE SDT='0936000002'),
    @pt int=(SELECT MaGoi FROM dbo.GoiDichVu WHERE MaCN=@main AND TenGoi=N'PT 1-1 · 3 months'),
    @gym int=(SELECT MaGoi FROM dbo.GoiDichVu WHERE MaCN=@main AND TenGoi=N'Gym · 3 months'),
    @invoice int, @product int=(SELECT MaSP FROM dbo.SanPham WHERE TenSP=N'Steel water bottle');

INSERT dbo.HoaDon (NgayLap,HinhThucTT,MaHV,MaNV,MaCN) VALUES (DATEADD(DAY,-18,@today),N'Thẻ',@member,@desk,@main);
SET @invoice=SCOPE_IDENTITY();
INSERT dbo.HoaDonGoiDichVu VALUES (@invoice);
INSERT dbo.ChiTietHD_GDV SELECT @invoice,MaGoi,DATEADD(DAY,-18,@today),GiaTien FROM dbo.GoiDichVu WHERE MaGoi=@pt;
INSERT dbo.LichHenPT (NgayGioTap,TrangThai,DiemDanhGia,MaHD,MaGoi,MaNV,MaCN)
SELECT DATEADD(HOUR,h,CAST(DATEADD(DAY,d,@today) AS datetime2)),s,r,@invoice,@pt,@trainer,@main FROM (VALUES
    (-8,17,N'Đã hoàn thành',5),(-2,10,N'Đã hoàn thành',NULL),(-1,15,N'Đã đặt',NULL),(1,10,N'Đã đặt',NULL)
) sample(d,h,s,r);
INSERT dbo.CheckIn (MaHV,MaCN,ThoiGianVao,ThoiGianRa,ThietBi)
SELECT @member,@main,DATEADD(HOUR,h,CAST(DATEADD(DAY,d,@today) AS datetime2)),
       DATEADD(MINUTE,85,DATEADD(HOUR,h,CAST(DATEADD(DAY,d,@today) AS datetime2))),'G01'
FROM (VALUES (-8,16),(-2,9)) v(d,h);

DECLARE @expStart date=DATEADD(MONTH,-3,DATEADD(DAY,6,@today));
INSERT dbo.HoaDon (NgayLap,HinhThucTT,MaHV,MaNV,MaCN) VALUES (@expStart,N'Tiền mặt',@expiring,@desk,@main);
SET @invoice=SCOPE_IDENTITY();
INSERT dbo.HoaDonGoiDichVu VALUES (@invoice);
INSERT dbo.ChiTietHD_GDV SELECT @invoice,MaGoi,@expStart,GiaTien FROM dbo.GoiDichVu WHERE MaGoi=@gym;
INSERT dbo.CheckIn (MaHV,MaCN,ThoiGianVao,ThoiGianRa,ThietBi)
VALUES (@expiring,@main,DATEADD(HOUR,9,CAST(@expStart AS datetime2)),DATEADD(HOUR,10,CAST(@expStart AS datetime2)),'G01');

INSERT dbo.HoaDon (NgayLap,HinhThucTT,MaHV,MaNV,MaCN) VALUES (DATEADD(DAY,-1,@today),N'VNPay',@member,@sales,@main);
SET @invoice=SCOPE_IDENTITY();
INSERT dbo.HoaDonSanPham VALUES (@invoice);
INSERT dbo.ChiTietHD_SP SELECT @invoice,@product,2,GiaBan FROM dbo.TonKho WHERE MaCN=@main AND MaSP=@product;
UPDATE dbo.TonKho SET SoLuongTon=SoLuongTon-2 WHERE MaCN=@main AND MaSP=@product;

DECLARE @examples TABLE (MaHD int, MaCN int, purchased date);
INSERT dbo.HoaDon (NgayLap,HinhThucTT,MaHV,MaNV,MaCN)
OUTPUT inserted.MaHD,inserted.MaCN,CONVERT(date,inserted.NgayLap) INTO @examples
SELECT DATEADD(DAY,-(b.n % 5),@today),N'Thẻ',@other,e.MaNV,c.MaCN FROM @branches b
JOIN dbo.ChiNhanh c ON c.TenCN=b.branch JOIN dbo.CongTac a ON a.MaCN=c.MaCN
JOIN dbo.NhanVien e ON e.MaNV=a.MaNV AND e.ChucVu=N'Lễ tân' WHERE b.n BETWEEN 2 AND 8;
INSERT dbo.HoaDonGoiDichVu SELECT MaHD FROM @examples;
INSERT dbo.ChiTietHD_GDV SELECT e.MaHD,g.MaGoi,e.purchased,g.GiaTien FROM @examples e
JOIN dbo.GoiDichVu g ON g.MaCN=e.MaCN AND g.TenGoi=N'Yoga · 3 months';

EXEC dbo.RefreshClubLoyalty @Rebuild=1;
INSERT dbo.LocalDemoSeeds VALUES ('club-v1');
COMMIT;
GO
