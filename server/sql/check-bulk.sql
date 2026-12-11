/* =====================================================================
   FitLife Hub - KIỂM TRA DỮ LIỆU SAU KHI SINH (chạy sau sample-bulk.sql)
   Phần 1: số dòng từng bảng.
   Phần 2: mỗi câu đếm số dòng VI PHẠM một business rule -> tất cả phải bằng 0.
   Phần 3: vài số liệu phân bố để xem dữ liệu có hợp lý không.
   ===================================================================== */
SET NOCOUNT ON;

-- Tổng tiền từng hóa đơn (trước và sau giảm giá) cho quy tắc 8 và 18
SELECT h.MaHD, h.MaHV, h.NgayLap,
       ISNULL(g.Tong, 0) + ISNULL(s.Tong, 0) AS TongTien,
       ISNULL(g.Tong, 0) + ISNULL(s.Tong, 0) - h.GiamGia AS TongThanhToan
INTO #TongHD
FROM dbo.HoaDon h
OUTER APPLY (SELECT SUM(DonGia) AS Tong FROM dbo.ChiTietHD_GDV WHERE MaHD = h.MaHD) g
OUTER APPLY (SELECT SUM(SoLuong * DonGia) AS Tong FROM dbo.ChiTietHD_SP WHERE MaHD = h.MaHD) s;

/* ---------- Phần 1: số dòng ---------- */
SELECT t.name AS Bang, SUM(p.rows) AS SoDong
FROM sys.tables t JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
GROUP BY t.name
ORDER BY SoDong DESC;

/* ---------- Phần 2: kiểm tra vi phạm (đều phải = 0) ---------- */
DECLARE @KQ TABLE (STT int, QuyTac nvarchar(200), SoViPham int);

-- Khóa ngoại: SQL Server đã kiểm tra khi insert; ở đây kiểm tra lại các FK không bị tắt
INSERT @KQ SELECT 1, N'Khóa ngoại bị tắt hoặc chưa được tin cậy', COUNT(*)
FROM sys.foreign_keys WHERE is_disabled = 1 OR is_not_trusted = 1;

INSERT @KQ SELECT 2, N'Check-in khi hội viên không có gói còn hạn', COUNT(*)
FROM dbo.CheckIn ci
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.HoaDon h
    JOIN dbo.ChiTietHD_GDV ct ON ct.MaHD = h.MaHD
    JOIN dbo.GoiDichVu g ON g.MaGoi = ct.MaGoi
    WHERE h.MaHV = ci.MaHV
      AND CAST(ci.ThoiGianVao AS date) BETWEEN ct.NgayBatDau AND DATEADD(MONTH, g.ThoiHan, ct.NgayBatDau));

INSERT @KQ SELECT 3, N'Check-in ngoài giờ mở cửa của chi nhánh', COUNT(*)
FROM dbo.CheckIn ci JOIN dbo.ChiNhanh cn ON cn.MaCN = ci.MaCN
WHERE CAST(ci.ThoiGianVao AS time) < cn.GioMoCua
   OR CAST(ci.ThoiGianRa AS time) > cn.GioDongCua
   OR CAST(ci.ThoiGianRa AS date) <> CAST(ci.ThoiGianVao AS date);

INSERT @KQ SELECT 4, N'Hội viên có 2 lượt check-in chồng thời gian', COUNT(*)
FROM dbo.CheckIn a JOIN dbo.CheckIn b
  ON a.MaHV = b.MaHV AND a.ThoiGianVao < b.ThoiGianVao
 AND b.ThoiGianVao < ISNULL(a.ThoiGianRa, '99991231');

INSERT @KQ SELECT 5, N'Hóa đơn có dòng chi tiết khác loại LoaiHD', COUNT(*)
FROM dbo.HoaDon h
WHERE (h.LoaiHD = N'Gói dịch vụ' AND EXISTS (SELECT 1 FROM dbo.ChiTietHD_SP WHERE MaHD = h.MaHD))
   OR (h.LoaiHD = N'Sản phẩm' AND EXISTS (SELECT 1 FROM dbo.ChiTietHD_GDV WHERE MaHD = h.MaHD));

INSERT @KQ SELECT 6, N'Hóa đơn không có dòng chi tiết nào', COUNT(*)
FROM dbo.HoaDon h
WHERE NOT EXISTS (SELECT 1 FROM dbo.ChiTietHD_GDV WHERE MaHD = h.MaHD)
  AND NOT EXISTS (SELECT 1 FROM dbo.ChiTietHD_SP WHERE MaHD = h.MaHD);

INSERT @KQ SELECT 7, N'Nhân viên lập hóa đơn sai chức vụ hoặc không công tác tại chi nhánh vào ngày lập', COUNT(*)
FROM dbo.HoaDon h JOIN dbo.NhanVien nv ON nv.MaNV = h.MaNV
WHERE (h.LoaiHD = N'Gói dịch vụ' AND nv.ChucVu NOT IN (N'Lễ tân', N'Quản lý chi nhánh'))
   OR (h.LoaiHD = N'Sản phẩm' AND nv.ChucVu NOT IN (N'Nhân viên bán hàng', N'Quản lý chi nhánh'))
   OR NOT EXISTS (SELECT 1 FROM dbo.CongTac ct WHERE ct.MaNV = h.MaNV AND ct.MaCN = h.MaCN
                  AND CAST(h.NgayLap AS date) BETWEEN ct.NgayBatDau AND ISNULL(ct.NgayKetThuc, '99991231'));

INSERT @KQ SELECT 8, N'Giảm giá lớn hơn tổng tiền hóa đơn', COUNT(*)
FROM dbo.HoaDon h JOIN #TongHD t ON t.MaHD = h.MaHD
WHERE h.GiamGia > t.TongTien;

INSERT @KQ SELECT 9, N'Dòng gói: ngày bắt đầu trước ngày lập, gói không do chi nhánh lập bán, hoặc đơn giá khác giá gói', COUNT(*)
FROM dbo.ChiTietHD_GDV ct
JOIN dbo.HoaDon h ON h.MaHD = ct.MaHD
JOIN dbo.GoiDichVu g ON g.MaGoi = ct.MaGoi
WHERE ct.NgayBatDau < CAST(h.NgayLap AS date) OR g.MaCN <> h.MaCN OR ct.DonGia <> g.GiaTien;

INSERT @KQ SELECT 10, N'Sản phẩm bán không có trong kho của chi nhánh lập hóa đơn', COUNT(*)
FROM dbo.ChiTietHD_SP ct JOIN dbo.HoaDon h ON h.MaHD = ct.MaHD
WHERE NOT EXISTS (SELECT 1 FROM dbo.TonKho tk WHERE tk.MaCN = h.MaCN AND tk.MaSP = ct.MaSP);

INSERT @KQ SELECT 11, N'Lịch PT: người dạy không phải HLV, hoặc HLV không công tác tại chi nhánh vào ngày tập', COUNT(*)
FROM dbo.LichHenPT l JOIN dbo.NhanVien nv ON nv.MaNV = l.MaNV
WHERE nv.ChucVu <> N'HLV'
   OR NOT EXISTS (SELECT 1 FROM dbo.CongTac ct WHERE ct.MaNV = l.MaNV AND ct.MaCN = l.MaCN
                  AND CAST(l.NgayGioTap AS date) BETWEEN ct.NgayBatDau AND ISNULL(ct.NgayKetThuc, '99991231'));

INSERT @KQ SELECT 12, N'Lịch PT: gói không phải PT 1-1 hoặc hết hạn vào ngày tập', COUNT(*)
FROM dbo.LichHenPT l
JOIN dbo.ChiTietHD_GDV ct ON ct.MaHD = l.MaHD AND ct.MaGoi = l.MaGoi
JOIN dbo.GoiDichVu g ON g.MaGoi = ct.MaGoi
WHERE g.SoBuoiPT IS NULL
   OR CAST(l.NgayGioTap AS date) NOT BETWEEN ct.NgayBatDau AND DATEADD(MONTH, g.ThoiHan, ct.NgayBatDau);

INSERT @KQ SELECT 13, N'Lịch PT: số buổi Đã đặt + Đã hoàn thành vượt số buổi của gói', COUNT(*)
FROM (SELECT l.MaHD, l.MaGoi, COUNT(*) AS SoBuoi
      FROM dbo.LichHenPT l WHERE l.TrangThai <> N'Hủy'
      GROUP BY l.MaHD, l.MaGoi) x
JOIN dbo.GoiDichVu g ON g.MaGoi = x.MaGoi
WHERE x.SoBuoi > g.SoBuoiPT;

INSERT @KQ SELECT 14, N'Lịch PT: hội viên có 2 lịch chưa hủy cùng giờ', COUNT(*)
FROM (SELECT h.MaHV, l.NgayGioTap
      FROM dbo.LichHenPT l JOIN dbo.HoaDon h ON h.MaHD = l.MaHD
      WHERE l.TrangThai <> N'Hủy'
      GROUP BY h.MaHV, l.NgayGioTap HAVING COUNT(*) > 1) x;

INSERT @KQ SELECT 15, N'Lịch PT: buổi tập ra ngoài giờ mở cửa', COUNT(*)
FROM dbo.LichHenPT l JOIN dbo.ChiNhanh cn ON cn.MaCN = l.MaCN
WHERE CAST(l.NgayGioTap AS time) < cn.GioMoCua
   OR CAST(DATEADD(HOUR, 1, l.NgayGioTap) AS time) > cn.GioDongCua;

INSERT @KQ SELECT 16, N'Lịch PT: buổi Đã hoàn thành nằm ở tương lai', COUNT(*)
FROM dbo.LichHenPT l
WHERE l.TrangThai = N'Đã hoàn thành' AND l.NgayGioTap > GETDATE();

INSERT @KQ SELECT 17, N'Nhân viên có 2 lần công tác chồng thời gian', COUNT(*)
FROM dbo.CongTac a JOIN dbo.CongTac b
  ON a.MaNV = b.MaNV AND a.NgayBatDau < b.NgayBatDau
 AND b.NgayBatDau <= ISNULL(a.NgayKetThuc, '99991231');

INSERT @KQ SELECT 18, N'Hạng / tổng chi tiêu 12 tháng của hội viên không khớp hóa đơn', COUNT(*)
FROM dbo.HoiVien hv
OUTER APPLY (SELECT SUM(t.TongThanhToan) AS Tong
             FROM #TongHD t
             WHERE t.MaHV = hv.MaHV AND t.NgayLap >= DATEADD(MONTH, -12, CAST(GETDATE() AS date))) s
WHERE hv.TongChiTieu12T <> ISNULL(s.Tong, 0)
   OR ISNULL(hv.TenHang, '') <> ISNULL((SELECT TOP (1) TenHang FROM dbo.HangHoiVien
                                         WHERE NguongChiTieu <= hv.TongChiTieu12T
                                         ORDER BY NguongChiTieu DESC), '');

SELECT STT, QuyTac, SoViPham, CASE WHEN SoViPham = 0 THEN 'OK' ELSE 'LOI' END AS KetQua
FROM @KQ ORDER BY STT;

/* ---------- Phần 3: phân bố dữ liệu ---------- */
SELECT ISNULL(TenHang, N'(chưa có hạng)') AS Hang, COUNT(*) AS SoHoiVien
FROM dbo.HoiVien GROUP BY TenHang ORDER BY MIN(TongChiTieu12T);

SELECT TrangThai, COUNT(*) AS SoLich, COUNT(DiemDanhGia) AS CoDanhGia
FROM dbo.LichHenPT GROUP BY TrangThai;

SELECT CASE WHEN DATEPART(HOUR, ThoiGianVao) BETWEEN 17 AND 19 THEN N'17h-20h (cao điểm)'
            ELSE N'Giờ khác' END AS KhungGio,
       COUNT(*) AS SoLuot
FROM dbo.CheckIn
GROUP BY CASE WHEN DATEPART(HOUR, ThoiGianVao) BETWEEN 17 AND 19 THEN N'17h-20h (cao điểm)'
              ELSE N'Giờ khác' END;

SELECT FORMAT(ThoiGianVao, 'yyyy-MM') AS Thang, COUNT(*) AS SoLuotCheckIn
FROM dbo.CheckIn GROUP BY FORMAT(ThoiGianVao, 'yyyy-MM') ORDER BY Thang;
