-- Cập nhật thủ tục cho máy đã có sẵn DB FitLifeHub. Máy dựng DB mới thì bỏ qua file này,
-- vì thư mục procedures/ đã có bản mới.
-- Chọn DB FitLifeHub rồi F5 cả file. Dữ liệu và index giữ nguyên.
-- Cuối file có vài câu chạy thử, kết quả đúng ghi ngay bên cạnh.
--
-- Thay đổi:
--   sp_CheckIn chỉ nhận lượt vào từ giờ mở cửa tới trước giờ đóng cửa.
--   sp_ThanhToan báo lỗi nếu mã hóa đơn không có.
--   sp_DieuChuyenNhanVien chỉ nhận ngày chuyển sau hôm nay, nên web gửi ngày mai.
--   sp_HoiVienCanChamSoc không đưa người đã gia hạn vào danh sách sắp hết hạn.
--   sp_TraCuuSanPham tìm được theo cả tên lẫn loại sản phẩm.
--   Thêm sp_CapNhatLuong của báo cáo. Web vẫn dùng sp_CapNhatLuongNhanVien.
USE FitLifeHub;
SET QUOTED_IDENTIFIER ON;
GO

-- Phần 1. Sáu thủ tục

-- Quét thẻ vào cửa: hội viên phải còn gói, chi nhánh phải đang mở cửa.
CREATE OR ALTER PROCEDURE sp_CheckIn
  @MaHV INT,
  @MaCN INT,
  @ThietBi VARCHAR(10)
AS
BEGIN
  -- Hết gói thì không cho vào
  DECLARE @CoQuyen BIT;
  EXEC sp_KiemTraQuyenHoiVien @MaHV, @CoQuyen OUTPUT;
  IF @CoQuyen = 0
    THROW 50000, N'Hội viên không có gói còn hạn.', 1;

  -- Nhận lượt từ giờ mở cửa tới trước giờ đóng cửa
  IF NOT EXISTS (SELECT 1 FROM ChiNhanh
                 WHERE MaCN = @MaCN
                   AND CAST(GETDATE() AS TIME) >= GioMoCua
                   AND CAST(GETDATE() AS TIME) < GioDongCua)
    THROW 50000, N'Chi nhánh đang đóng cửa.', 1;

  -- Ai còn lượt chưa check-out thì UX_CheckIn_ChuaRa chặn lệnh này, khỏi phải kiểm tra trước
  INSERT INTO CheckIn (MaHV, MaCN, ThoiGianVao, ThietBi)
  VALUES (@MaHV, @MaCN, GETDATE(), @ThietBi);
END;
GO

-- Thanh toán xong một hóa đơn thì cộng điểm, cộng chi tiêu 12 tháng và xét lại hạng.
CREATE OR ALTER PROCEDURE sp_ThanhToan
  @MaHD INT
AS
BEGIN
  DECLARE @MaHV INT, @TongThanhToan INT;

  -- Tổng tiền = các dòng gói + các dòng sản phẩm - giảm giá
  SELECT @MaHV = H.MaHV,
         @TongThanhToan =
             ISNULL((SELECT SUM(DonGia) FROM ChiTietHD_GDV WHERE MaHD = H.MaHD), 0)
           + ISNULL((SELECT SUM(SoLuong * DonGia) FROM ChiTietHD_SP WHERE MaHD = H.MaHD), 0)
           - H.GiamGia
  FROM HoaDon H
  WHERE H.MaHD = @MaHD;

  IF @MaHV IS NULL
    THROW 50000, N'Hóa đơn không tồn tại.', 1;

  IF @TongThanhToan < 0
    THROW 50000, N'Giảm giá vượt tổng tiền.', 1;

  -- Cứ 100.000 đồng được 1 điểm, phần lẻ bỏ đi (chia số nguyên)
  UPDATE HoiVien
  SET DiemLoyalty = DiemLoyalty + @TongThanhToan / 100000,
      TongChiTieu12T = TongChiTieu12T + @TongThanhToan
  WHERE MaHV = @MaHV;

  -- Lấy hạng cao nhất mà tổng chi tiêu đã đạt ngưỡng
  UPDATE HoiVien
  SET TenHang = (SELECT TOP 1 TenHang FROM HangHoiVien
                 WHERE NguongChiTieu <= HoiVien.TongChiTieu12T
                 ORDER BY NguongChiTieu DESC)
  WHERE MaHV = @MaHV;
END;
GO

-- Chuyển nhân viên sang chi nhánh khác: đóng dòng công tác đang mở, thêm dòng mới.
CREATE OR ALTER PROCEDURE sp_DieuChuyenNhanVien
  @MaNV INT,
  @MaCNMoi INT,
  @NgayChuyen DATE
AS
BEGIN
  SET XACT_ABORT ON;

  -- Chuyển về đúng chi nhánh đang làm thì vô nghĩa
  IF EXISTS (SELECT 1 FROM CongTac
             WHERE MaNV = @MaNV AND NgayKetThuc IS NULL AND MaCN = @MaCNMoi)
    THROW 50000, N'Chi nhánh mới trùng chi nhánh hiện tại.', 1;

  -- Chỉ nhận ngày từ mai trở đi, để hôm nay nhân viên vẫn thuộc chi nhánh cũ
  IF @NgayChuyen <= CAST(GETDATE() AS DATE)
    THROW 50000, N'Ngày chuyển phải sau hôm nay.', 1;

  -- HLV còn buổi đã đặt thì chưa chuyển được, kẻo lịch đó ghi sai chi nhánh
  IF EXISTS (SELECT 1 FROM LichHenPT WHERE MaNV = @MaNV AND TrangThai = N'Đã đặt')
    THROW 50000, N'HLV còn lịch hẹn Đã đặt, chưa thể điều chuyển.', 1;

  -- Dòng cũ kết thúc hôm trước ngày chuyển, dòng mới bắt đầu đúng ngày chuyển
  BEGIN TRANSACTION;
  UPDATE CongTac
  SET NgayKetThuc = DATEADD(DAY, -1, @NgayChuyen)
  WHERE MaNV = @MaNV AND NgayKetThuc IS NULL;

  INSERT INTO CongTac (MaNV, MaCN, NgayBatDau)
  VALUES (@MaNV, @MaCNMoi, @NgayChuyen);
  COMMIT;
END;
GO

-- Danh sách cho lễ tân gọi điện: ai sắp hết gói, ai lâu rồi không tới tập.
CREATE OR ALTER PROCEDURE sp_HoiVienCanChamSoc
  @MaCN INT,
  @SoNgayHetHan INT,          -- gói hết hạn trong bao nhiêu ngày tới
  @SoNgayVang INT             -- bao nhiêu ngày không tới thì tính là vắng lâu
AS
BEGIN
  -- (a) Gói của chi nhánh sắp hết hạn
  SELECT H.MaHV, DATEADD(MONTH, G.ThoiHan, C.NgayBatDau) AS NgayHetHan
  FROM HoaDon H
  JOIN ChiTietHD_GDV C ON C.MaHD = H.MaHD
  JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
  WHERE G.MaCN = @MaCN
    AND DATEADD(MONTH, G.ThoiHan, C.NgayBatDau)
        BETWEEN CAST(GETDATE() AS DATE) AND DATEADD(DAY, @SoNgayHetHan, CAST(GETDATE() AS DATE))
    -- Ai đã mua gói khác dùng được lâu hơn tức là đã gia hạn, bỏ ra
    AND NOT EXISTS (SELECT 1
                    FROM HoaDon H2
                    JOIN ChiTietHD_GDV C2 ON C2.MaHD = H2.MaHD
                    JOIN GoiDichVu G2 ON G2.MaGoi = C2.MaGoi
                    WHERE H2.MaHV = H.MaHV
                      AND DATEADD(MONTH, G2.ThoiHan, C2.NgayBatDau)
                          > DATEADD(MONTH, G.ThoiHan, C.NgayBatDau));

  -- (b) Lâu không tới, hoặc chưa tới lần nào
  SELECT H.MaHV, MAX(K.ThoiGianVao) AS LanVaoCuoi
  FROM HoaDon H
  LEFT JOIN CheckIn K ON K.MaHV = H.MaHV
  WHERE H.MaCN = @MaCN
  GROUP BY H.MaHV
  HAVING MAX(K.ThoiGianVao) IS NULL
      OR MAX(K.ThoiGianVao) < DATEADD(DAY, -@SoNgayVang, GETDATE());
END;
GO

-- Tìm sản phẩm còn trong kho của một chi nhánh, gõ tên hay loại đều được.
CREATE OR ALTER PROCEDURE sp_TraCuuSanPham
  @MaCN INT,
  @TuKhoa NVARCHAR(100)
AS
BEGIN
  SELECT S.MaSP, S.TenSP, S.LoaiSP, S.GiaBan, T.SoLuongTon
  FROM TonKho T
  JOIN SanPham S ON S.MaSP = T.MaSP
  WHERE T.MaCN = @MaCN
    AND (S.TenSP LIKE N'%' + @TuKhoa + N'%'
         OR S.LoaiSP LIKE N'%' + @TuKhoa + N'%')
  ORDER BY S.TenSP;
END;
GO

-- Sửa lương cơ bản. Lương âm hay bằng 0 thì CHECK của bảng NhanVien tự chặn
CREATE OR ALTER PROCEDURE sp_CapNhatLuong
  @MaNV INT,
  @LuongCoBan INT
AS
BEGIN
  UPDATE NhanVien
  SET LuongCoBan = @LuongCoBan
  WHERE MaNV = @MaNV;
  IF @@ROWCOUNT = 0
    THROW 50000, N'Không có nhân viên này.', 1;
END;
GO

-- Thủ tục mới cần cấp quyền cho login web. Thủ tục cũ thì CREATE OR ALTER giữ nguyên quyền đã cấp
IF USER_ID('fitlife_app') IS NOT NULL
  GRANT EXECUTE ON dbo.sp_CapNhatLuong TO fitlife_app;
GO

-- Phần 2. Chạy thử, không sửa dữ liệu

-- 1. Thủ tục đã là bản mới chưa? Cả 4 dòng phải có DaCapNhat = 1
SELECT 'sp_CheckIn' AS ThuTuc,
       CASE WHEN OBJECT_DEFINITION(OBJECT_ID('sp_CheckIn')) LIKE N'%< GioDongCua%' THEN 1 ELSE 0 END AS DaCapNhat
UNION ALL SELECT 'sp_ThanhToan',
       CASE WHEN OBJECT_DEFINITION(OBJECT_ID('sp_ThanhToan')) LIKE N'%không tồn tại%' THEN 1 ELSE 0 END
UNION ALL SELECT 'sp_DieuChuyenNhanVien',
       CASE WHEN OBJECT_DEFINITION(OBJECT_ID('sp_DieuChuyenNhanVien')) LIKE N'%sau hôm nay%' THEN 1 ELSE 0 END
UNION ALL SELECT 'sp_HoiVienCanChamSoc',
       CASE WHEN OBJECT_DEFINITION(OBJECT_ID('sp_HoiVienCanChamSoc')) LIKE N'%NOT EXISTS%' THEN 1 ELSE 0 END;
GO

-- 2. Thử các luật mới. Mỗi câu đều dừng vì lỗi trước khi ghi gì, tab Messages in ra lỗi đó.
--    Thấy dòng "SAI: không báo lỗi" là thủ tục chưa phải bản mới
BEGIN TRY EXEC sp_ThanhToan @MaHD = -1; PRINT N'SAI: không báo lỗi'; END TRY
BEGIN CATCH PRINT N'sp_ThanhToan -> ' + ERROR_MESSAGE(); END CATCH;      -- Hóa đơn không tồn tại.

DECLARE @HLV INT = (SELECT TOP 1 MaNV FROM CongTac WHERE NgayKetThuc IS NULL
                    AND MaNV IN (SELECT MaNV FROM NhanVien WHERE ChucVu = N'HLV')),
        @CN INT;
SET @CN = (SELECT TOP 1 MaCN FROM ChiNhanh
           WHERE MaCN <> (SELECT MaCN FROM CongTac WHERE MaNV = @HLV AND NgayKetThuc IS NULL));
BEGIN TRY EXEC sp_DieuChuyenNhanVien @MaNV = @HLV, @MaCNMoi = @CN, @NgayChuyen = '2000-01-01';
          PRINT N'SAI: không báo lỗi'; END TRY
BEGIN CATCH PRINT N'sp_DieuChuyenNhanVien (ngày đã qua) -> ' + ERROR_MESSAGE(); END CATCH;   -- Ngày chuyển phải sau hôm nay.

DECLARE @Hom DATE = CAST(GETDATE() AS DATE);
BEGIN TRY EXEC sp_DieuChuyenNhanVien @MaNV = @HLV, @MaCNMoi = @CN, @NgayChuyen = @Hom;
          PRINT N'SAI: không báo lỗi'; END TRY
BEGIN CATCH PRINT N'sp_DieuChuyenNhanVien (hôm nay)    -> ' + ERROR_MESSAGE(); END CATCH;   -- Ngày chuyển phải sau hôm nay.
-- Cũng vì luật này mà nút Transfer của web (app/pages/staff/[id].vue) phải gửi ngày mai

BEGIN TRY EXEC sp_CapNhatLuong @MaNV = -1, @LuongCoBan = 1000000; PRINT N'SAI: không báo lỗi'; END TRY
BEGIN CATCH PRINT N'sp_CapNhatLuong -> ' + ERROR_MESSAGE(); END CATCH;   -- Không có nhân viên này.
GO

-- 3. sp_HoiVienCanChamSoc phải ra 2 bảng kết quả, phần (a) và (b), không lỗi
DECLARE @MaCN INT = (SELECT MIN(MaCN) FROM ChiNhanh);
EXEC sp_HoiVienCanChamSoc @MaCN = @MaCN, @SoNgayHetHan = 30, @SoNgayVang = 30;
GO

-- 4. Login web (user fitlife_app) có chạy được 5 thủ tục vừa đổi không? Cả 5 dòng phải ra 1.
--    Bình thường đều là 1. Dòng nào ra 0 thì chạy GRANT EXECUTE ON dbo.<tên thủ tục> TO fitlife_app;
IF USER_ID('fitlife_app') IS NULL
  PRINT N'Chưa có user fitlife_app trong DB này.';
ELSE
BEGIN
  EXECUTE AS USER = 'fitlife_app';
  SELECT T.Ten AS ThuTuc, HAS_PERMS_BY_NAME('dbo.' + T.Ten, 'OBJECT', 'EXECUTE') AS CoQuyen
  FROM (VALUES ('sp_CheckIn'),('sp_ThanhToan'),('sp_DieuChuyenNhanVien'),
               ('sp_HoiVienCanChamSoc'),('sp_TraCuuSanPham')) AS T(Ten);
  REVERT;
END;
GO
