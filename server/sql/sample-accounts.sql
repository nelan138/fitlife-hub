/* =====================================================================
   FitLife Hub - TÀI KHOẢN DEMO (chạy sau sample-bulk.sql)
   Mật khẩu chung của 6 tài khoản: FitLife@2026 (chỉ dùng trên máy cá nhân).
   Gắn email vào hồ sơ có sẵn ở chi nhánh đầu tiên; thêm 1 người Ban giám đốc.
   Chạy lại nhiều lần không lỗi.
   ===================================================================== */
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;

DECLARE @Hash varchar(255) = '$scrypt$n=16384,r=8,p=1$sTUeeM2YPTHFBTcsavgyqQ$VIGdNWJwk0CrvCdr46wVUyVVdpmNpIHaoCJFefy3x7Ufpg+MVyBCiXlGJmplTv98OAD3oLm2YsAW95ci6PQ1zQ';
DECLARE @MaCN int = (SELECT MIN(MaCN) FROM dbo.ChiNhanh);

BEGIN TRANSACTION;

IF NOT EXISTS (SELECT 1 FROM dbo.HoiVien WHERE Email = 'member@fitlife.test')
    UPDATE dbo.HoiVien SET Email = 'member@fitlife.test', MatKhauHash = @Hash
    WHERE MaHV = (SELECT TOP 1 h.MaHV
                  FROM dbo.LichHenPT l JOIN dbo.HoaDon h ON h.MaHD = l.MaHD
                  WHERE l.MaCN = @MaCN AND l.TrangThai = N'Đã đặt'
                  ORDER BY l.NgayGioTap, l.MaLH);

UPDATE nv SET Email = v.Email, MatKhauHash = @Hash
FROM (VALUES (N'HLV', 'trainer@fitlife.test'), (N'Lễ tân', 'reception@fitlife.test'),
             (N'Nhân viên bán hàng', 'sales@fitlife.test'), (N'Quản lý chi nhánh', 'manager@fitlife.test')) v(ChucVu, Email)
CROSS APPLY (SELECT TOP 1 n.MaNV
             FROM dbo.NhanVien n JOIN dbo.CongTac ct ON ct.MaNV = n.MaNV
             WHERE n.ChucVu = v.ChucVu AND ct.MaCN = @MaCN AND ct.NgayKetThuc IS NULL
             ORDER BY n.MaNV) chon
JOIN dbo.NhanVien nv ON nv.MaNV = chon.MaNV
WHERE NOT EXISTS (SELECT 1 FROM dbo.NhanVien WHERE Email = v.Email);

IF NOT EXISTS (SELECT 1 FROM dbo.NhanVien WHERE Email = 'executive@fitlife.test')
    INSERT dbo.NhanVien (HoTen, SDT, Email, MatKhauHash, LuongCoBan, ChucVu)
    VALUES (N'Nguyễn Minh Khoa', '0900000005', 'executive@fitlife.test', @Hash, 40000000, N'Ban giám đốc');

COMMIT;

SELECT 'member' AS VaiTro, MaHV AS Ma, HoTen, Email FROM dbo.HoiVien WHERE Email = 'member@fitlife.test'
UNION ALL
SELECT ChucVu, MaNV, HoTen, Email FROM dbo.NhanVien WHERE Email LIKE '%@fitlife.test';
