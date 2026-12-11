/* =====================================================================
   FitLife Hub - SINH DỮ LIỆU LỚN (tự code bằng T-SQL)
   ---------------------------------------------------------------------
   Mục đích: đủ dữ liệu (>= 70.000 dòng/bảng) để minh họa index ở 3.3.4/ch.4.
   Chạy trên DB 14 bảng vừa tạo bằng create-tables.sql (còn trống hóa đơn).
   Nếu chưa có chi nhánh thì tự tạo dữ liệu nền: 12 chi nhánh, 6 dịch vụ,
   216 gói, 3 hạng. Chỉ chạy được 1 lần: đã có hóa đơn thì bỏ qua.

   Số dòng dự kiến (12 tháng gần nhất tính tới hôm qua):
     HoiVien 20.000 | HoaDon 80.000 (40.000 gói + 40.000 sản phẩm)
     ChiTietHD_GDV ~70.000 | ChiTietHD_SP ~70.000
     LichHenPT ~75.000 | CheckIn ~150.000
   Dữ liệu "ngẫu nhiên" tính từ số thứ tự dòng (phép chia lấy dư),
   nên chạy lại trên DB mới luôn ra đúng cùng một bộ dữ liệu.
   ===================================================================== */
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET XACT_ABORT ON;   -- lỗi ở bất kỳ câu nào thì hủy cả transaction

IF EXISTS (SELECT 1 FROM dbo.HoaDon)
BEGIN
    PRINT N'DB đã có hóa đơn, bỏ qua.';
    RETURN;
END;

BEGIN TRANSACTION;

DECLARE @HomNay date = CAST(GETDATE() AS date);
DECLARE @TuNgay date = DATEADD(DAY, -365, @HomNay);       -- đầu khoảng 12 tháng (check-in)
DECLARE @TuNgayHD date = DATEADD(DAY, -90, @TuNgay);      -- hóa đơn từ 15 tháng trước, để đầu năm đã có gói còn hạn
DECLARE @NgayVaoLam date = DATEADD(YEAR, -2, @HomNay);     -- nhân viên mới vào làm từ 2 năm trước
DECLARE @NgayChuyen date = DATEADD(DAY, 180, @TuNgay);     -- ngày điều chuyển một số HLV
DECLARE @SoHV int = 20000, @SoHDGoi int = 40000, @SoHDSP int = 40000;

/* ---------- 0. Bảng số 1..N để sinh nhiều dòng một lúc ---------- */
CREATE TABLE #So (n int PRIMARY KEY);
INSERT #So (n)
SELECT TOP (200000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL))
FROM sys.all_columns a CROSS JOIN sys.all_columns b;

-- Dữ liệu nền (cùng giá trị với sample-club.sql cũ của web)
IF NOT EXISTS (SELECT 1 FROM dbo.ChiNhanh)
BEGIN
    INSERT dbo.ChiNhanh (TenCN, DiaChi, SDT, GioMoCua, GioDongCua, SucChua)
    SELECT v.TenCN, v.DiaChi, CONCAT('02873000', RIGHT('0' + CAST(v.n AS varchar(2)), 2)), '05:00', '22:00', 65 + v.n * 5
    FROM (VALUES (1, N'Thảo Điền', N'24 Xuân Thủy, Thảo Điền, Hồ Chí Minh'),
                 (2, N'Bến Thành', N'68 Lê Lai, Bến Thành, Hồ Chí Minh'),
                 (3, N'Phú Mỹ Hưng', N'12 Nguyễn Đức Cảnh, Hồ Chí Minh'),
                 (4, N'Bình Thạnh', N'36 Điện Biên Phủ, Hồ Chí Minh'),
                 (5, N'Hoàn Kiếm', N'18 Hai Bà Trưng, Hoàn Kiếm, Hà Nội'),
                 (6, N'Tây Hồ', N'10 Tô Ngọc Vân, Tây Hồ, Hà Nội'),
                 (7, N'Cầu Giấy', N'45 Trần Thái Tông, Cầu Giấy, Hà Nội'),
                 (8, N'Hải Châu', N'22 Bạch Đằng, Hải Châu, Đà Nẵng'),
                 (9, N'Sơn Trà', N'8 Võ Văn Kiệt, Sơn Trà, Đà Nẵng'),
                 (10, N'Ninh Kiều', N'42 Hòa Bình, Ninh Kiều, Cần Thơ'),
                 (11, N'Nha Trang', N'16 Trần Phú, Nha Trang'),
                 (12, N'Ngô Quyền', N'27 Lạch Tray, Ngô Quyền, Hải Phòng')) v(n, TenCN, DiaChi)
    ORDER BY v.n;

    INSERT dbo.DichVu (TenDV) VALUES (N'Gym'), (N'Yoga'), (N'GroupX'), (N'PT 1-1'), (N'Spa'), (N'Sauna');

    INSERT dbo.HangHoiVien (TenHang, NguongChiTieu)
    VALUES (N'Silver', 2500000), (N'Gold', 5000000), (N'Platinum', 10000000);

    INSERT dbo.GoiDichVu (TenGoi, ThoiHan, GiaTien, SoBuoiPT, MaDV, MaCN)
    SELECT CONCAT(d.TenDV, N' · ', t.Thang, N' tháng'), t.Thang, (p.Gia + c.MaCN * 10000) * t.Thang,
           CASE WHEN d.TenDV = N'PT 1-1' THEN t.Thang * 4 END, d.MaDV, c.MaCN
    FROM dbo.ChiNhanh c
    CROSS JOIN (VALUES (N'Gym', 450000), (N'Yoga', 500000), (N'GroupX', 400000),
                       (N'PT 1-1', 1200000), (N'Spa', 600000), (N'Sauna', 300000)) p(TenDV, Gia)
    JOIN dbo.DichVu d ON d.TenDV = p.TenDV
    CROSS JOIN (VALUES (3), (6), (12)) t(Thang);
END;

-- Danh sách 12 chi nhánh, đánh số 1..12 (CN = số thứ tự chi nhánh)
CREATE TABLE #CN (CN int PRIMARY KEY, MaCN int NOT NULL);
INSERT #CN SELECT ROW_NUMBER() OVER (ORDER BY MaCN), MaCN FROM dbo.ChiNhanh;
DECLARE @SoCN int = (SELECT COUNT(*) FROM #CN);

-- Họ, tên lót, tên để ghép họ tên
CREATE TABLE #Ho (i int PRIMARY KEY, Ho nvarchar(20));
INSERT #Ho VALUES (0,N'Nguyễn'),(1,N'Trần'),(2,N'Lê'),(3,N'Phạm'),(4,N'Hoàng'),
                  (5,N'Huỳnh'),(6,N'Phan'),(7,N'Vũ'),(8,N'Võ'),(9,N'Đặng'),(10,N'Bùi'),(11,N'Đỗ');
CREATE TABLE #Lot (i int PRIMARY KEY, Lot nvarchar(20));
INSERT #Lot VALUES (0,N'Văn'),(1,N'Thị'),(2,N'Minh'),(3,N'Ngọc'),(4,N'Quốc'),(5,N'Thanh'),(6,N'Gia'),(7,N'Hoàng');
CREATE TABLE #Ten (i int PRIMARY KEY, Ten nvarchar(20));
INSERT #Ten VALUES (0,N'An'),(1,N'Bình'),(2,N'Châu'),(3,N'Dũng'),(4,N'Giang'),(5,N'Hà'),(6,N'Hải'),
                   (7,N'Hiếu'),(8,N'Hùng'),(9,N'Khang'),(10,N'Lan'),(11,N'Linh'),(12,N'Long'),(13,N'Mai'),
                   (14,N'Nam'),(15,N'Ngân'),(16,N'Nhân'),(17,N'Phúc'),(18,N'Quân'),(19,N'Tâm'),
                   (20,N'Thảo'),(21,N'Trang'),(22,N'Tuấn'),(23,N'Vy');

/* ---------- 1. Nhân viên và công tác ----------
   Mỗi chi nhánh: 10 HLV, 3 Lễ tân, 2 Nhân viên bán hàng, 1 Quản lý = 16 người.
   HLV số 10 của mỗi chi nhánh được điều chuyển sang chi nhánh kế tiếp vào @NgayChuyen. */
CREATE TABLE #NV (MaNV int PRIMARY KEY, CN int, STT int, ChucVu nvarchar(20));
DECLARE @MaNV0 int = (SELECT ISNULL(MAX(MaNV), 0) FROM dbo.NhanVien);

INSERT #NV (MaNV, CN, STT, ChucVu)
SELECT @MaNV0 + (c.CN - 1) * 16 + v.STT, c.CN, v.STT,
       CASE WHEN v.STT <= 10 THEN N'HLV'
            WHEN v.STT <= 13 THEN N'Lễ tân'
            WHEN v.STT <= 15 THEN N'Nhân viên bán hàng'
            ELSE N'Quản lý chi nhánh' END
FROM #CN c CROSS JOIN (SELECT n AS STT FROM #So WHERE n <= 16) v;

SET IDENTITY_INSERT dbo.NhanVien ON;
INSERT dbo.NhanVien (MaNV, HoTen, SDT, LuongCoBan, ChucVu)
SELECT nv.MaNV,
       CONCAT(h.Ho, N' ', l.Lot, N' ', t.Ten),
       CONCAT('08', RIGHT('00000000' + CAST(nv.MaNV AS varchar(10)), 8)),
       CASE nv.ChucVu WHEN N'HLV' THEN 15000000 WHEN N'Quản lý chi nhánh' THEN 25000000 ELSE 9000000 END
           + (nv.MaNV % 5) * 500000,
       nv.ChucVu
FROM #NV nv
JOIN #Ho h ON h.i = nv.MaNV % 12
JOIN #Lot l ON l.i = nv.MaNV % 8
JOIN #Ten t ON t.i = (nv.MaNV * 7) % 24;
SET IDENTITY_INSERT dbo.NhanVien OFF;

-- Lần công tác đầu tiên (HLV số 10 kết thúc ngay trước ngày điều chuyển)
INSERT dbo.CongTac (MaNV, MaCN, NgayBatDau, NgayKetThuc)
SELECT nv.MaNV, c.MaCN, @NgayVaoLam,
       CASE WHEN nv.STT = 10 THEN DATEADD(DAY, -1, @NgayChuyen) END
FROM #NV nv JOIN #CN c ON c.CN = nv.CN;

-- Lần công tác thứ hai của HLV được điều chuyển: sang chi nhánh kế tiếp
INSERT dbo.CongTac (MaNV, MaCN, NgayBatDau, NgayKetThuc)
SELECT nv.MaNV, c.MaCN, @NgayChuyen, NULL
FROM #NV nv JOIN #CN c ON c.CN = nv.CN % @SoCN + 1
WHERE nv.STT = 10;

/* ---------- 2. Hội viên ----------
   Đều đăng ký trước hóa đơn đầu tiên (1-3 năm trước), nên mọi hóa đơn đều sau ngày đăng ký.
   Mỗi hội viên có một chi nhánh "nhà" = (MaHV % 12) + 1, nơi mua gói và tập chủ yếu. */
DECLARE @MaHV0 int = (SELECT ISNULL(MAX(MaHV), 0) FROM dbo.HoiVien);

SET IDENTITY_INSERT dbo.HoiVien ON;
INSERT dbo.HoiVien (MaHV, HoTen, SDT, Email, CCCD, GioiTinh, NgaySinh, NgayDangKy)
SELECT @MaHV0 + s.n,
       CONCAT(h.Ho, N' ', l.Lot, N' ', t.Ten),
       CONCAT('07', RIGHT('00000000' + CAST(s.n AS varchar(10)), 8)),
       CASE WHEN s.n % 10 < 7 THEN CONCAT('hv', s.n, '@example.com') END,   -- 70% có email
       CONCAT('080', RIGHT('000000000' + CAST(s.n AS varchar(10)), 9)),
       CASE s.n % 3 WHEN 0 THEN N'Nam' WHEN 1 THEN N'Nữ' ELSE N'Khác' END,
       DATEADD(DAY, -(s.n * 37) % 9000, DATEADD(YEAR, -18, @TuNgayHD)),      -- 18 đến ~42 tuổi
       DATEADD(DAY, -1 - (s.n * 13) % 730, @TuNgayHD)
FROM #So s
JOIN #Ho h ON h.i = s.n % 12
JOIN #Lot l ON l.i = (s.n / 12) % 8
JOIN #Ten t ON t.i = (s.n / 96) % 24
WHERE s.n <= @SoHV;
SET IDENTITY_INSERT dbo.HoiVien OFF;

/* ---------- 3. Sản phẩm và tồn kho ----------
   40 sản phẩm mới; mỗi chi nhánh có đủ 40 sản phẩm. Giá tại chi nhánh = giá chung. */
DECLARE @MaSP0 int = (SELECT ISNULL(MAX(MaSP), 0) FROM dbo.SanPham);
CREATE TABLE #SPMau (i int PRIMARY KEY, Ten nvarchar(60), Loai nvarchar(20), Gia int);
INSERT #SPMau VALUES
 (0,N'Whey Protein',N'Thực phẩm bổ sung',850000),(1,N'BCAA',N'Thực phẩm bổ sung',450000),
 (2,N'Creatine',N'Thực phẩm bổ sung',390000),(3,N'Pre-workout',N'Thực phẩm bổ sung',520000),
 (4,N'Thanh protein',N'Thực phẩm bổ sung',45000),(5,N'Nước điện giải',N'Thực phẩm bổ sung',25000),
 (6,N'Găng tay tập',N'Phụ kiện tập luyện',180000),(7,N'Dây kháng lực',N'Phụ kiện tập luyện',120000),
 (8,N'Thảm Yoga',N'Phụ kiện tập luyện',350000),(9,N'Bình nước',N'Phụ kiện tập luyện',90000);
CREATE TABLE #SP (MaSP int PRIMARY KEY, STT int);

SET IDENTITY_INSERT dbo.SanPham ON;
INSERT dbo.SanPham (MaSP, TenSP, LoaiSP, GiaBan)
SELECT @MaSP0 + s.n, CONCAT(m.Ten, N' loại ', (s.n - 1) / 10 + 1), m.Loai,
       m.Gia + ((s.n - 1) / 10) * 10000
FROM #So s JOIN #SPMau m ON m.i = (s.n - 1) % 10
WHERE s.n <= 40;
SET IDENTITY_INSERT dbo.SanPham OFF;
INSERT #SP SELECT @MaSP0 + n, n FROM #So WHERE n <= 40;

-- Tồn kho tạm đặt 0, cập nhật lại ở bước 5 sau khi đã bán
INSERT dbo.TonKho (MaCN, MaSP, SoLuongTon)
SELECT c.MaCN, sp.MaSP, 0
FROM #CN c CROSS JOIN #SP sp;

/* ---------- 4. Hóa đơn gói dịch vụ ----------
   40.000 hóa đơn, rải đều 455 ngày (15 tháng); 3/4 hóa đơn có 2 gói, còn lại 1 gói.
   20.000 hóa đơn đầu: mỗi hội viên đúng 1 hóa đơn. 20.000 hóa đơn sau: chỉ 5.000 hội viên
   "chăm" mua thêm (để có đủ các mức: chưa hạng, Silver, Gold, Platinum).
   Thời hạn gói: 60% 3 tháng, 30% 6 tháng, 10% 12 tháng.
   Hóa đơn lập tại chi nhánh nhà của hội viên, bởi 1 trong 3 Lễ tân của chi nhánh. */
DECLARE @MaHD0 int = (SELECT ISNULL(MAX(MaHD), 0) FROM dbo.HoaDon);
CREATE TABLE #HD (MaHD int PRIMARY KEY, n int, MaHV int, CN int, NgayLap datetime2(0), MaNV int);

INSERT #HD (MaHD, n, MaHV, CN, NgayLap, MaNV)
SELECT @MaHD0 + s.n, s.n, x.MaHV, x.CN,
       DATEADD(MINUTE, (s.n * 7) % 60,
         DATEADD(HOUR, 6 + (s.n * 11) % 15,                                  -- 06h..20h
           CAST(DATEADD(DAY, (s.n * 97) % 455, @TuNgayHD) AS datetime2(0)))),
       nv.MaNV
FROM #So s
CROSS APPLY (SELECT @MaHV0 + 1 + CASE WHEN s.n <= @SoHV THEN (s.n * 7919) % @SoHV
                                      ELSE (s.n * 7919) % 5000 END AS MaHV) hv
CROSS APPLY (SELECT hv.MaHV AS MaHV, hv.MaHV % @SoCN + 1 AS CN) x
JOIN #NV nv ON nv.CN = x.CN AND nv.STT = 11 + s.n % 3                       -- Lễ tân STT 11..13
WHERE s.n <= @SoHDGoi;

SET IDENTITY_INSERT dbo.HoaDon ON;
INSERT dbo.HoaDon (MaHD, NgayLap, GiamGia, HinhThucTT, MaHV, MaNV, MaCN, LoaiHD)
SELECT h.MaHD, h.NgayLap,
       CASE WHEN h.n % 10 = 0 THEN 100000 ELSE 0 END,                        -- 10% hóa đơn được giảm 100k
       CASE h.n % 3 WHEN 0 THEN N'Tiền mặt' WHEN 1 THEN N'VNPay' ELSE N'Thẻ' END,
       h.MaHV, h.MaNV, c.MaCN, N'Gói dịch vụ'
FROM #HD h JOIN #CN c ON c.CN = h.CN;
SET IDENTITY_INSERT dbo.HoaDon OFF;

-- Các gói của từng chi nhánh, đánh số theo dịch vụ (0..5) và thời hạn (0..2)
CREATE TABLE #Goi (CN int, DV int, TH int, MaGoi int, PRIMARY KEY (CN, DV, TH));
INSERT #Goi
SELECT c.CN, d.STT, CASE g.ThoiHan WHEN 3 THEN 0 WHEN 6 THEN 1 ELSE 2 END, g.MaGoi
FROM dbo.GoiDichVu g
JOIN #CN c ON c.MaCN = g.MaCN
JOIN (SELECT MaDV, ROW_NUMBER() OVER (ORDER BY MaDV) - 1 AS STT FROM dbo.DichVu) d ON d.MaDV = g.MaDV;

-- Dòng 1: dịch vụ n%6; dòng 2 (nếu có): dịch vụ khác dòng 1
INSERT dbo.ChiTietHD_GDV (MaHD, MaGoi, NgayBatDau, DonGia)
SELECT h.MaHD, g.MaGoi, CAST(h.NgayLap AS date), gd.GiaTien
FROM #HD h
CROSS JOIN (VALUES (1), (2)) dong(k)
JOIN #Goi g ON g.CN = h.CN
           AND g.DV = CASE dong.k WHEN 1 THEN h.n % 6 ELSE (h.n + 1 + h.n % 5) % 6 END
           AND g.TH = CASE WHEN (h.n / 6 + dong.k) % 10 < 6 THEN 0          -- 3 tháng
                           WHEN (h.n / 6 + dong.k) % 10 < 9 THEN 1          -- 6 tháng
                           ELSE 2 END                                       -- 12 tháng
JOIN dbo.GoiDichVu gd ON gd.MaGoi = g.MaGoi
WHERE dong.k = 1 OR h.n % 4 <> 0;

/* ---------- 5. Hóa đơn sản phẩm ----------
   40.000 hóa đơn, do 1 trong 2 Nhân viên bán hàng của chi nhánh nhà lập; 3/4 có 2 sản phẩm. */
DECLARE @MaHD1 int = @MaHD0 + @SoHDGoi;
CREATE TABLE #HDSP (MaHD int PRIMARY KEY, n int, MaHV int, CN int, NgayLap datetime2(0), MaNV int);

INSERT #HDSP (MaHD, n, MaHV, CN, NgayLap, MaNV)
SELECT @MaHD1 + s.n, s.n, x.MaHV, x.CN,
       DATEADD(MINUTE, (s.n * 13) % 60,
         DATEADD(HOUR, 6 + (s.n * 5) % 15,
           CAST(DATEADD(DAY, (s.n * 89) % 455, @TuNgayHD) AS datetime2(0)))),
       nv.MaNV
FROM #So s
CROSS APPLY (SELECT @MaHV0 + 1 + (s.n * 6007) % @SoHV AS MaHV) hv
CROSS APPLY (SELECT hv.MaHV AS MaHV, hv.MaHV % @SoCN + 1 AS CN) x
JOIN #NV nv ON nv.CN = x.CN AND nv.STT = 14 + s.n % 2                       -- NV bán hàng STT 14..15
WHERE s.n <= @SoHDSP;

SET IDENTITY_INSERT dbo.HoaDon ON;
INSERT dbo.HoaDon (MaHD, NgayLap, GiamGia, HinhThucTT, MaHV, MaNV, MaCN, LoaiHD)
SELECT h.MaHD, h.NgayLap, 0,
       CASE h.n % 3 WHEN 0 THEN N'Tiền mặt' WHEN 1 THEN N'VNPay' ELSE N'Thẻ' END,
       h.MaHV, h.MaNV, c.MaCN, N'Sản phẩm'
FROM #HDSP h JOIN #CN c ON c.CN = h.CN;
SET IDENTITY_INSERT dbo.HoaDon OFF;

-- Dòng 1: sản phẩm n%40; dòng 2: sản phẩm cách 17 vị trí (luôn khác dòng 1)
INSERT dbo.ChiTietHD_SP (MaHD, MaSP, SoLuong, DonGia)
SELECT h.MaHD, sp.MaSP, 1 + (h.n + dong.k) % 3, p.GiaBan
FROM #HDSP h
CROSS JOIN (VALUES (1), (2)) dong(k)
JOIN #SP sp ON sp.STT = 1 + (h.n + (dong.k - 1) * 17) % 40
JOIN dbo.SanPham p ON p.MaSP = sp.MaSP
WHERE dong.k = 1 OR h.n % 4 <> 0;

-- Tồn kho còn lại sau khi bán: 20..79 (không âm)
UPDATE tk SET SoLuongTon = 20 + (tk.MaSP * 7 + tk.MaCN * 3) % 60
FROM dbo.TonKho tk JOIN #SP sp ON sp.MaSP = tk.MaSP;

/* ---------- 6. Lịch hẹn PT ----------
   Mỗi dòng gói PT có 2..11 buổi, mỗi tuần 1 buổi, bắt đầu 2 ngày sau ngày mua.
   HLV: 1 trong các HLV đang công tác tại chi nhánh nhà vào ngày tập.
   Buổi đã qua: Đã hoàn thành (có thể có điểm) hoặc Hủy; buổi sắp tới: Đã đặt. */
CREATE TABLE #PT (STT int IDENTITY PRIMARY KEY, MaHD int, MaGoi int, MaHV int, CN int,
                  NgayBatDau date, HetHan date, SoBuoi int);
INSERT #PT (MaHD, MaGoi, MaHV, CN, NgayBatDau, HetHan, SoBuoi)
SELECT ct.MaHD, ct.MaGoi, h.MaHV, h.CN, ct.NgayBatDau,
       DATEADD(MONTH, g.ThoiHan, ct.NgayBatDau), g.SoBuoiPT
FROM dbo.ChiTietHD_GDV ct
JOIN #HD h ON h.MaHD = ct.MaHD
JOIN dbo.GoiDichVu g ON g.MaGoi = ct.MaGoi
WHERE g.SoBuoiPT IS NOT NULL
ORDER BY ct.MaHD, ct.MaGoi;

CREATE TABLE #LH (MaHD int, MaGoi int, MaHV int, MaCN int, MaNV int,
                  NgayGioTap datetime2(0), TrangThai nvarchar(20), DiemDanhGia tinyint);
INSERT #LH (MaHD, MaGoi, MaHV, MaCN, MaNV, NgayGioTap, TrangThai, DiemDanhGia)
SELECT p.MaHD, p.MaGoi, p.MaHV, c.MaCN, hlv.MaNV, b.NgayGioTap,
       CASE WHEN b.NgayGioTap > GETDATE() THEN N'Đã đặt'
            WHEN (p.STT + b.k) % 12 = 0 THEN N'Hủy'
            ELSE N'Đã hoàn thành' END,
       CASE WHEN b.NgayGioTap <= GETDATE() AND (p.STT + b.k) % 12 <> 0 AND (p.STT + b.k) % 3 <> 0
            THEN 3 + (p.STT + b.k) % 3 END                                  -- điểm 3..5
FROM #PT p
JOIN #CN c ON c.CN = p.CN
JOIN #So k ON k.n <= 2 + p.STT % 10 AND k.n <= p.SoBuoi
CROSS APPLY (SELECT k.n AS k,
       DATEADD(HOUR, 6 + (p.STT * 3 + k.n) % 15,                            -- 06h..20h, xong trước 22h
         CAST(DATEADD(DAY, 2 + (k.n - 1) * 7, p.NgayBatDau) AS datetime2(0))) AS NgayGioTap) b
CROSS APPLY (
    SELECT ct.MaNV
    FROM dbo.CongTac ct JOIN #NV nv ON nv.MaNV = ct.MaNV
    WHERE ct.MaCN = c.MaCN AND nv.ChucVu = N'HLV'
      AND CAST(b.NgayGioTap AS date) BETWEEN ct.NgayBatDau AND ISNULL(ct.NgayKetThuc, '99991231')
    ORDER BY ct.MaNV
    OFFSET (p.STT + k.n) % 9 ROWS FETCH NEXT 1 ROWS ONLY                    -- luôn có ít nhất 9 HLV
) hlv
WHERE CAST(b.NgayGioTap AS date) < p.HetHan;

-- Trùng giờ (cùng HLV hoặc cùng hội viên): giữ 1 lịch, các lịch còn lại chuyển thành Hủy
WITH TrungHLV AS (
    SELECT TrangThai, DiemDanhGia,
           ROW_NUMBER() OVER (PARTITION BY MaNV, NgayGioTap ORDER BY MaHD, MaGoi) AS r
    FROM #LH WHERE TrangThai <> N'Hủy')
UPDATE TrungHLV SET TrangThai = N'Hủy', DiemDanhGia = NULL WHERE r > 1;

WITH TrungHV AS (
    SELECT TrangThai, DiemDanhGia,
           ROW_NUMBER() OVER (PARTITION BY MaHV, NgayGioTap ORDER BY MaHD, MaGoi) AS r
    FROM #LH WHERE TrangThai <> N'Hủy')
UPDATE TrungHV SET TrangThai = N'Hủy', DiemDanhGia = NULL WHERE r > 1;

INSERT dbo.LichHenPT (NgayGioTap, TrangThai, DiemDanhGia, MaHD, MaGoi, MaNV, MaCN)
SELECT NgayGioTap, TrangThai, DiemDanhGia, MaHD, MaGoi, MaNV, MaCN
FROM #LH ORDER BY NgayGioTap;

/* ---------- 7. Check-in ----------
   Mỗi dòng gói (mọi dịch vụ) sinh 1..4 lượt vào trong thời gian gói còn hạn,
   chỉ lấy trong 12 tháng gần nhất và trước hôm nay.
   40% lượt vào giờ cao điểm 17h-20h; 1/5 lượt tập ở chi nhánh khác chi nhánh nhà.
   Mỗi hội viên tối đa 1 lượt/ngày nên không bị chồng lượt. Mọi lượt đều đã quét ra. */
CREATE TABLE #CI (MaHV int, MaCN int, ThoiGianVao datetime2(0), ThoiGianRa datetime2(0), ThietBi varchar(10));

WITH DongGoi AS (
    SELECT ROW_NUMBER() OVER (ORDER BY ct.MaHD, ct.MaGoi) AS STT,
           h.MaHV, h.CN, x.TuNgay AS NgayBatDau,
           DATEDIFF(DAY, x.TuNgay,
                    CASE WHEN DATEADD(MONTH, g.ThoiHan, ct.NgayBatDau) < @HomNay
                         THEN DATEADD(MONTH, g.ThoiHan, ct.NgayBatDau) ELSE @HomNay END) AS SoNgay
    FROM dbo.ChiTietHD_GDV ct
    JOIN #HD h ON h.MaHD = ct.MaHD
    JOIN dbo.GoiDichVu g ON g.MaGoi = ct.MaGoi
    CROSS APPLY (SELECT CASE WHEN ct.NgayBatDau < @TuNgay THEN @TuNgay ELSE ct.NgayBatDau END AS TuNgay) x
),
LuotVao AS (
    SELECT d.MaHV,
           CASE WHEN (d.STT + k.n) % 5 = 0 THEN (d.CN + k.n) % @SoCN + 1 ELSE d.CN END AS CN,
           DATEADD(MINUTE, (d.STT * 7 + k.n * 13) % 60,
             DATEADD(HOUR, CASE WHEN (d.STT + k.n) % 5 < 2 THEN 17 + (d.STT + k.n) % 3  -- vào 17h..19h59
                                ELSE 5 + (d.STT * 3 + k.n) % 15 END,                     -- 05h..19h
               CAST(DATEADD(DAY, (d.STT * 31 + k.n * 17) % d.SoNgay, d.NgayBatDau) AS datetime2(0)))) AS Vao,
           60 + (d.STT + k.n * 11) % 60 AS SoPhut,                                       -- tập 60..119 phút
           k.n AS k, d.STT
    FROM DongGoi d
    JOIN #So k ON k.n <= 1 + d.STT % 4
    WHERE d.SoNgay > 0
),
MoiNgayMotLuot AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY MaHV, CAST(Vao AS date) ORDER BY STT, k) AS r
    FROM LuotVao
)
INSERT #CI (MaHV, MaCN, ThoiGianVao, ThoiGianRa, ThietBi)
SELECT m.MaHV, c.MaCN, m.Vao, DATEADD(MINUTE, m.SoPhut, m.Vao),
       CONCAT('CQ0', 1 + (m.STT + m.k) % 4)
FROM MoiNgayMotLuot m JOIN #CN c ON c.CN = m.CN
WHERE m.r = 1;

INSERT dbo.CheckIn (MaHV, MaCN, ThoiGianVao, ThoiGianRa, ThietBi)
SELECT MaHV, MaCN, ThoiGianVao, ThoiGianRa, ThietBi FROM #CI ORDER BY ThoiGianVao;

/* ---------- 8. Điểm Loyalty, tổng chi tiêu 12 tháng, hạng ----------
   Điểm của mỗi hóa đơn = phần nguyên của tổng thanh toán / 100.000 (như sp_ThanhToan). */
UPDATE hv SET DiemLoyalty = d.Diem
FROM dbo.HoiVien hv
JOIN (SELECT h.MaHV, SUM((ISNULL(g.Tong, 0) + ISNULL(s.Tong, 0) - h.GiamGia) / 100000) AS Diem
      FROM dbo.HoaDon h
      OUTER APPLY (SELECT SUM(DonGia) AS Tong FROM dbo.ChiTietHD_GDV WHERE MaHD = h.MaHD) g
      OUTER APPLY (SELECT SUM(SoLuong * DonGia) AS Tong FROM dbo.ChiTietHD_SP WHERE MaHD = h.MaHD) s
      GROUP BY h.MaHV) d ON d.MaHV = hv.MaHV;
COMMIT;

EXEC dbo.sp_CapNhatChiTieuVaHang;

-- Số dòng các bảng chính
SELECT 'HoiVien' AS Bang, COUNT(*) AS SoDong FROM dbo.HoiVien
UNION ALL SELECT 'NhanVien', COUNT(*) FROM dbo.NhanVien
UNION ALL SELECT 'CongTac', COUNT(*) FROM dbo.CongTac
UNION ALL SELECT 'HoaDon', COUNT(*) FROM dbo.HoaDon
UNION ALL SELECT 'ChiTietHD_GDV', COUNT(*) FROM dbo.ChiTietHD_GDV
UNION ALL SELECT 'ChiTietHD_SP', COUNT(*) FROM dbo.ChiTietHD_SP
UNION ALL SELECT 'LichHenPT', COUNT(*) FROM dbo.LichHenPT
UNION ALL SELECT 'CheckIn', COUNT(*) FROM dbo.CheckIn;
