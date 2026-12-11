-- FitLife Hub - SQL các truy vấn mục 3.3.3 (bản viết đơn giản)
-- Dựa trên báo cáo chính (3.2 + 3.3.2): mã là INT tự tăng (IDENTITY),
-- TrangThai/ChucVu/HinhThucTT/LoaiSP lưu dạng chữ.
-- Mỗi khối CREATE PROCEDURE ứng với một bảng "Truy vấn" trong 3.3.3.

-- Bắt buộc ON khi tạo thủ tục, vì các bảng có filtered index (SSMS mặc định đã ON)
SET QUOTED_IDENTIFIER ON;
GO


/* =====================================================================
   3.3.3.1 Kịch bản: Check-in tại cửa quay giờ cao điểm
   ===================================================================== */

-- Truy vấn: Kiểm tra hội viên có gói còn hạn
CREATE OR ALTER PROCEDURE sp_KiemTraQuyenHoiVien
  @MaHV INT,
  @CoQuyen BIT OUTPUT
AS
BEGIN
  SET @CoQuyen = 0;
  IF EXISTS (SELECT 1
             FROM HoaDon H
             JOIN ChiTietHD_GDV C ON C.MaHD = H.MaHD
             JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
             WHERE H.MaHV = @MaHV
               AND C.NgayBatDau <= CAST(GETDATE() AS DATE)
               AND DATEADD(MONTH, G.ThoiHan, C.NgayBatDau) >= CAST(GETDATE() AS DATE))
    SET @CoQuyen = 1;
END;
GO

-- Truy vấn: Ghi nhận lượt check-in
CREATE OR ALTER PROCEDURE sp_CheckIn
  @MaHV INT,
  @MaCN INT,
  @ThietBi VARCHAR(10)
AS
BEGIN
  DECLARE @CoQuyen BIT;
  EXEC sp_KiemTraQuyenHoiVien @MaHV, @CoQuyen OUTPUT;
  IF @CoQuyen = 0
    THROW 50000, N'Hội viên không có gói còn hạn.', 1;

  IF NOT EXISTS (SELECT 1 FROM ChiNhanh
                 WHERE MaCN = @MaCN
                   AND CAST(GETDATE() AS TIME) BETWEEN GioMoCua AND GioDongCua)
    THROW 50000, N'Chi nhánh đang đóng cửa.', 1;

  -- Hội viên chưa check-out thì unique index trên CheckIn(MaHV) WHERE ThoiGianRa IS NULL sẽ chặn
  INSERT INTO CheckIn (MaHV, MaCN, ThoiGianVao, ThietBi)
  VALUES (@MaHV, @MaCN, GETDATE(), @ThietBi);
END;
GO

-- Truy vấn: Check-out (cập nhật thời gian ra)
CREATE OR ALTER PROCEDURE sp_CheckOut
  @MaHV INT
AS
BEGIN
  UPDATE CheckIn
  SET ThoiGianRa = GETDATE()
  WHERE MaHV = @MaHV AND ThoiGianRa IS NULL;
END;
GO

-- Truy vấn: Tự đóng lượt quên check-out khi chi nhánh đóng cửa (job chạy sau giờ đóng cửa)
CREATE OR ALTER PROCEDURE sp_TuDongDongCheckIn
AS
BEGIN
  UPDATE K
  SET ThoiGianRa = CAST(CAST(K.ThoiGianVao AS DATE) AS DATETIME) + CAST(C.GioDongCua AS DATETIME)
  FROM CheckIn K
  JOIN ChiNhanh C ON C.MaCN = K.MaCN
  WHERE K.ThoiGianRa IS NULL;
END;
GO


/* =====================================================================
   3.3.3.2 Kịch bản: Đặt lịch PT 1-1 và đánh giá HLV
   ===================================================================== */

-- Truy vấn: Xem lịch trống của HLV (các giờ tròn trong giờ mở cửa mà HLV chưa có lịch)
CREATE OR ALTER PROCEDURE sp_XemLichTrongHLV
  @MaNV INT,
  @Ngay DATE
AS
BEGIN
  SELECT K.Gio AS GioTrong
  FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),
               (12),(13),(14),(15),(16),(17),(18),(19),(20),(21),(22),(23)) AS K(Gio)
  JOIN CongTac CT ON CT.MaNV = @MaNV
                 AND CT.NgayBatDau <= @Ngay
                 AND (CT.NgayKetThuc IS NULL OR CT.NgayKetThuc >= @Ngay)
  JOIN ChiNhanh C ON C.MaCN = CT.MaCN
  WHERE K.Gio >= DATEPART(HOUR, C.GioMoCua)
    AND K.Gio < DATEPART(HOUR, C.GioDongCua)
    AND NOT EXISTS (SELECT 1 FROM LichHenPT L
                    WHERE L.MaNV = @MaNV
                      AND L.TrangThai <> N'Hủy'
                      AND CAST(L.NgayGioTap AS DATE) = @Ngay
                      AND DATEPART(HOUR, L.NgayGioTap) = K.Gio)
  ORDER BY K.Gio;
END;
GO

-- Truy vấn: Đặt lịch PT (chống overbooking)
-- Hai hội viên đặt cùng HLV cùng giờ: unique index LichHenPT(MaNV, NgayGioTap) WHERE TrangThai <> N'Hủy' chặn người thứ hai.
CREATE OR ALTER PROCEDURE sp_DatLichPT
  @MaHD INT,
  @MaGoi INT,
  @MaNV INT,
  @MaCN INT,
  @NgayGioTap DATETIME2(0)
AS
BEGIN
  DECLARE @SoBuoiPT INT, @DaDung INT;

  IF @NgayGioTap <= GETDATE()
    THROW 50000, N'Giờ tập phải ở tương lai.', 1;

  -- HLV đang công tác tại chi nhánh vào ngày tập
  IF NOT EXISTS (SELECT 1
                 FROM NhanVien N
                 JOIN CongTac CT ON CT.MaNV = N.MaNV
                 WHERE N.MaNV = @MaNV AND N.ChucVu = N'HLV'
                   AND CT.MaCN = @MaCN
                   AND CT.NgayBatDau <= CAST(@NgayGioTap AS DATE)
                   AND (CT.NgayKetThuc IS NULL OR CT.NgayKetThuc >= CAST(@NgayGioTap AS DATE)))
    THROW 50000, N'HLV không công tác tại chi nhánh vào ngày tập.', 1;

  -- Buổi tập 60 phút nằm trong giờ mở cửa
  IF NOT EXISTS (SELECT 1 FROM ChiNhanh
                 WHERE MaCN = @MaCN
                   AND CAST(@NgayGioTap AS TIME) >= GioMoCua
                   AND CAST(DATEADD(HOUR, 1, @NgayGioTap) AS TIME) <= GioDongCua)
    THROW 50000, N'Giờ tập ngoài giờ mở cửa.', 1;

  -- Gói PT còn hạn vào ngày tập
  SELECT @SoBuoiPT = G.SoBuoiPT
  FROM ChiTietHD_GDV C
  JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
  WHERE C.MaHD = @MaHD AND C.MaGoi = @MaGoi
    AND G.SoBuoiPT IS NOT NULL
    AND C.NgayBatDau <= CAST(@NgayGioTap AS DATE)
    AND DATEADD(MONTH, G.ThoiHan, C.NgayBatDau) >= CAST(@NgayGioTap AS DATE);
  IF @SoBuoiPT IS NULL
    THROW 50000, N'Gói PT không hợp lệ hoặc đã hết hạn.', 1;

  -- Còn buổi PT
  SELECT @DaDung = COUNT(*)
  FROM LichHenPT
  WHERE MaHD = @MaHD AND MaGoi = @MaGoi AND TrangThai <> N'Hủy';
  IF @DaDung >= @SoBuoiPT
    THROW 50000, N'Gói đã dùng hết số buổi PT.', 1;

  INSERT INTO LichHenPT (NgayGioTap, TrangThai, MaHD, MaGoi, MaNV, MaCN)
  VALUES (@NgayGioTap, N'Đã đặt', @MaHD, @MaGoi, @MaNV, @MaCN);
END;
GO

-- Truy vấn: Hủy lịch PT và trả buổi lại cho gói
-- (lịch Hủy không được đếm khi đặt lịch, nên buổi tự trả lại cho gói)
CREATE OR ALTER PROCEDURE sp_HuyLichPT
  @MaLH INT
AS
BEGIN
  UPDATE LichHenPT
  SET TrangThai = N'Hủy'
  WHERE MaLH = @MaLH
    AND TrangThai = N'Đã đặt'
    AND NgayGioTap > GETDATE();
END;
GO

-- Truy vấn: HLV xác nhận hoàn thành buổi PT
CREATE OR ALTER PROCEDURE sp_XacNhanHoanThanhPT
  @MaLH INT,
  @MaNV INT
AS
BEGIN
  UPDATE LichHenPT
  SET TrangThai = N'Đã hoàn thành'
  WHERE MaLH = @MaLH
    AND MaNV = @MaNV
    AND TrangThai = N'Đã đặt'
    AND NgayGioTap <= GETDATE();
END;
GO

-- Truy vấn: Gửi đánh giá HLV
CREATE OR ALTER PROCEDURE sp_DanhGiaHLV
  @MaLH INT,
  @Diem TINYINT
AS
BEGIN
  UPDATE LichHenPT
  SET DiemDanhGia = @Diem
  WHERE MaLH = @MaLH
    AND TrangThai = N'Đã hoàn thành'
    AND DiemDanhGia IS NULL;
END;
GO


/* =====================================================================
   3.3.3.3 Kịch bản: Mua gói, thanh toán, tích điểm và xét hạng
   ===================================================================== */

-- Truy vấn: Lập hóa đơn (trả về MaHD vừa tạo)
CREATE OR ALTER PROCEDURE sp_LapHoaDon
  @MaHV INT,
  @MaNV INT,
  @MaCN INT,
  @LoaiHD NVARCHAR(15),       -- N'Gói dịch vụ' hoặc N'Sản phẩm'
  @GiamGia INT,
  @HinhThucTT NVARCHAR(10)
AS
BEGIN
  SET XACT_ABORT ON;
  DECLARE @MaHD INT;

  -- Hóa đơn gói: Lễ tân hoặc Quản lý; hóa đơn sản phẩm: NV bán hàng hoặc Quản lý.
  -- Nhân viên phải đang công tác tại chi nhánh lập hóa đơn.
  IF NOT EXISTS (SELECT 1
                 FROM NhanVien N
                 JOIN CongTac CT ON CT.MaNV = N.MaNV
                 WHERE N.MaNV = @MaNV
                   AND CT.MaCN = @MaCN
                   AND CT.NgayBatDau <= CAST(GETDATE() AS DATE)
                   AND (CT.NgayKetThuc IS NULL OR CT.NgayKetThuc >= CAST(GETDATE() AS DATE))
                   AND ((@LoaiHD = N'Gói dịch vụ' AND N.ChucVu IN (N'Lễ tân', N'Quản lý chi nhánh'))
                     OR (@LoaiHD = N'Sản phẩm' AND N.ChucVu IN (N'Nhân viên bán hàng', N'Quản lý chi nhánh'))))
    THROW 50000, N'Nhân viên không được lập loại hóa đơn này tại chi nhánh.', 1;

  INSERT INTO HoaDon (GiamGia, HinhThucTT, MaHV, MaNV, MaCN, LoaiHD)
  VALUES (@GiamGia, @HinhThucTT, @MaHV, @MaNV, @MaCN, @LoaiHD);
  SET @MaHD = SCOPE_IDENTITY();

  SELECT @MaHD AS MaHD;
END;
GO

-- Truy vấn: Thêm đăng ký gói vào hóa đơn (giá lấy từ GiaTien của gói lúc mua)
CREATE OR ALTER PROCEDURE sp_ThemGoiVaoHoaDon
  @MaHD INT,
  @MaGoi INT,
  @NgayBatDau DATE
AS
BEGIN
  INSERT INTO ChiTietHD_GDV (MaHD, MaGoi, NgayBatDau, DonGia)
  SELECT H.MaHD, G.MaGoi, @NgayBatDau, G.GiaTien
  FROM HoaDon H
  JOIN GoiDichVu G ON G.MaCN = H.MaCN
  WHERE H.MaHD = @MaHD
    AND H.LoaiHD = N'Gói dịch vụ'
    AND G.MaGoi = @MaGoi
    AND @NgayBatDau >= CAST(H.NgayLap AS DATE);
END;
GO

-- Truy vấn: Thêm chi tiết sản phẩm vào hóa đơn (chỉ thêm khi kho chi nhánh đủ hàng)
CREATE OR ALTER PROCEDURE sp_ThemSanPhamVaoHoaDon
  @MaHD INT,
  @MaSP INT,
  @SoLuong SMALLINT
AS
BEGIN
  INSERT INTO ChiTietHD_SP (MaHD, MaSP, SoLuong, DonGia)
  SELECT H.MaHD, S.MaSP, @SoLuong, S.GiaBan
  FROM HoaDon H
  JOIN TonKho T ON T.MaCN = H.MaCN
  JOIN SanPham S ON S.MaSP = T.MaSP
  WHERE H.MaHD = @MaHD
    AND H.LoaiHD = N'Sản phẩm'
    AND T.MaSP = @MaSP
    AND T.SoLuongTon >= @SoLuong;
END;
GO

-- Truy vấn: Thanh toán (cộng điểm Loyalty, cộng dồn tổng chi tiêu 12 tháng, xét lại hạng)
CREATE OR ALTER PROCEDURE sp_ThanhToan
  @MaHD INT
AS
BEGIN
  DECLARE @MaHV INT, @TongThanhToan INT;

  SELECT @MaHV = H.MaHV,
         @TongThanhToan =
             ISNULL((SELECT SUM(DonGia) FROM ChiTietHD_GDV WHERE MaHD = H.MaHD), 0)
           + ISNULL((SELECT SUM(SoLuong * DonGia) FROM ChiTietHD_SP WHERE MaHD = H.MaHD), 0)
           - H.GiamGia
  FROM HoaDon H
  WHERE H.MaHD = @MaHD;

  IF @TongThanhToan < 0
    THROW 50000, N'Giảm giá vượt tổng tiền.', 1;

  -- DiemThuong = phần nguyên của TongThanhToan / 100.000
  UPDATE HoiVien
  SET DiemLoyalty = DiemLoyalty + @TongThanhToan / 100000,
      TongChiTieu12T = TongChiTieu12T + @TongThanhToan
  WHERE MaHV = @MaHV;

  UPDATE HoiVien
  SET TenHang = (SELECT TOP 1 TenHang FROM HangHoiVien
                 WHERE NguongChiTieu <= HoiVien.TongChiTieu12T
                 ORDER BY NguongChiTieu DESC)
  WHERE MaHV = @MaHV;
END;
GO

-- Truy vấn: Trừ hóa đơn quá 12 tháng khỏi tổng chi tiêu và xét hạ hạng (job hằng đêm)
-- Mỗi đêm trừ các hóa đơn lập đúng ngày vừa ra khỏi cửa sổ 12 tháng.
CREATE OR ALTER PROCEDURE sp_TruHoaDonQuaHan
AS
BEGIN
  DECLARE @NgayRaKhoi DATE = DATEADD(DAY, -1, DATEADD(MONTH, -12, CAST(GETDATE() AS DATE)));

  UPDATE HV
  SET TongChiTieu12T = HV.TongChiTieu12T - X.SoTien
  FROM HoiVien HV
  JOIN (SELECT H.MaHV, SUM(T.SoTien) AS SoTien
        FROM (SELECT MaHD, DonGia AS SoTien FROM ChiTietHD_GDV
              UNION ALL
              SELECT MaHD, SoLuong * DonGia FROM ChiTietHD_SP
              UNION ALL
              SELECT MaHD, -GiamGia FROM HoaDon) T
        JOIN HoaDon H ON H.MaHD = T.MaHD
        WHERE CAST(H.NgayLap AS DATE) = @NgayRaKhoi
        GROUP BY H.MaHV) X ON X.MaHV = HV.MaHV;

  UPDATE HoiVien
  SET TenHang = (SELECT TOP 1 TenHang FROM HangHoiVien
                 WHERE NguongChiTieu <= HoiVien.TongChiTieu12T
                 ORDER BY NguongChiTieu DESC)
  WHERE MaHV IN (SELECT MaHV FROM HoaDon WHERE CAST(NgayLap AS DATE) = @NgayRaKhoi);
END;
GO


/* =====================================================================
   3.3.3.4 Kịch bản: Bán lẻ và quản lý tồn kho
   ===================================================================== */

-- Truy vấn: Tra cứu sản phẩm và tồn kho tại chi nhánh
CREATE OR ALTER PROCEDURE sp_TraCuuSanPham
  @MaCN INT,
  @TuKhoa NVARCHAR(100)
AS
BEGIN
  SELECT S.MaSP, S.TenSP, S.LoaiSP, S.GiaBan, T.SoLuongTon
  FROM TonKho T
  JOIN SanPham S ON S.MaSP = T.MaSP
  WHERE T.MaCN = @MaCN
    AND S.TenSP LIKE N'%' + @TuKhoa + N'%'
  ORDER BY S.TenSP;
END;
GO

-- Truy vấn: Giảm tồn kho khi bán
CREATE OR ALTER PROCEDURE sp_GiamTonKho
  @MaCN INT,
  @MaSP INT,
  @SoLuong SMALLINT
AS
BEGIN
  UPDATE TonKho
  SET SoLuongTon = SoLuongTon - @SoLuong
  WHERE MaCN = @MaCN
    AND MaSP = @MaSP
    AND SoLuongTon >= @SoLuong;
END;
GO

-- Truy vấn: Nhập hàng hoặc điều chỉnh tồn kho
-- @SoLuongThem > 0: nhập hàng; < 0: điều chỉnh giảm (CHECK SoLuongTon >= 0 chặn tồn âm)
CREATE OR ALTER PROCEDURE sp_NhapHangDieuChinhTon
  @MaCN INT,
  @MaSP INT,
  @SoLuongThem INT
AS
BEGIN
  IF EXISTS (SELECT 1 FROM TonKho WHERE MaCN = @MaCN AND MaSP = @MaSP)
    UPDATE TonKho
    SET SoLuongTon = SoLuongTon + @SoLuongThem
    WHERE MaCN = @MaCN AND MaSP = @MaSP;
  ELSE
    INSERT INTO TonKho (MaCN, MaSP, SoLuongTon)
    VALUES (@MaCN, @MaSP, @SoLuongThem);
END;
GO

-- Truy vấn: Báo cáo tồn kho theo chi nhánh (hàng sắp hết lên đầu)
CREATE OR ALTER PROCEDURE sp_BaoCaoTonKho
  @MaCN INT
AS
BEGIN
  SELECT S.MaSP, S.TenSP, S.LoaiSP, T.SoLuongTon
  FROM TonKho T
  JOIN SanPham S ON S.MaSP = T.MaSP
  WHERE T.MaCN = @MaCN
  ORDER BY T.SoLuongTon;
END;
GO


/* =====================================================================
   3.3.3.5 Kịch bản: Báo cáo doanh thu và tỷ lệ lấp đầy
   ===================================================================== */

-- Truy vấn: Doanh thu chi nhánh theo ngày/tháng/quý/năm (truyền khoảng ngày của kỳ cần xem)
CREATE OR ALTER PROCEDURE sp_DoanhThuChiNhanh
  @MaCN INT,
  @TuNgay DATE,
  @DenNgay DATE
AS
BEGIN
  -- Mỗi dòng chi tiết là tiền cộng vào, GiamGia của hóa đơn là tiền trừ ra
  SELECT SUM(T.SoTien) AS DoanhThu
  FROM (SELECT MaHD, DonGia AS SoTien FROM ChiTietHD_GDV
        UNION ALL
        SELECT MaHD, SoLuong * DonGia FROM ChiTietHD_SP
        UNION ALL
        SELECT MaHD, -GiamGia FROM HoaDon) T
  JOIN HoaDon H ON H.MaHD = T.MaHD
  WHERE H.MaCN = @MaCN
    AND CAST(H.NgayLap AS DATE) BETWEEN @TuNgay AND @DenNgay;
END;
GO

-- Truy vấn: Doanh thu toàn hệ thống và so sánh giữa các chi nhánh
CREATE OR ALTER PROCEDURE sp_DoanhThuHeThong
  @TuNgay DATE,
  @DenNgay DATE
AS
BEGIN
  SELECT C.MaCN, C.TenCN, SUM(T.SoTien) AS DoanhThu
  FROM (SELECT MaHD, DonGia AS SoTien FROM ChiTietHD_GDV
        UNION ALL
        SELECT MaHD, SoLuong * DonGia FROM ChiTietHD_SP
        UNION ALL
        SELECT MaHD, -GiamGia FROM HoaDon) T
  JOIN HoaDon H ON H.MaHD = T.MaHD
  JOIN ChiNhanh C ON C.MaCN = H.MaCN
  WHERE CAST(H.NgayLap AS DATE) BETWEEN @TuNgay AND @DenNgay
  GROUP BY C.MaCN, C.TenCN
  ORDER BY DoanhThu DESC;
END;
GO

-- Truy vấn: Tỷ lệ lấp đầy phòng tập theo khung giờ và chi nhánh
-- Hội viên có mặt trong khung giờ Gio..Gio+1 nếu vào trước Gio+1 và chưa ra trước Gio.
CREATE OR ALTER PROCEDURE sp_TyLeLapDay
  @MaCN INT,
  @Ngay DATE
AS
BEGIN
  SELECT K.Gio AS KhungGio,
         COUNT(CI.MaHV) AS SoHoiVien,
         COUNT(CI.MaHV) * 100.0 / C.SucChua AS TyLeLapDay
  FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),
               (12),(13),(14),(15),(16),(17),(18),(19),(20),(21),(22),(23)) AS K(Gio)
  JOIN ChiNhanh C ON C.MaCN = @MaCN
  LEFT JOIN CheckIn CI ON CI.MaCN = @MaCN
                      AND CAST(CI.ThoiGianVao AS DATE) = @Ngay
                      AND DATEPART(HOUR, CI.ThoiGianVao) <= K.Gio
                      AND (CI.ThoiGianRa IS NULL OR DATEPART(HOUR, CI.ThoiGianRa) >= K.Gio)
  WHERE K.Gio >= DATEPART(HOUR, C.GioMoCua)
    AND K.Gio < DATEPART(HOUR, C.GioDongCua)
  GROUP BY K.Gio, C.SucChua
  ORDER BY K.Gio;
END;
GO

-- Truy vấn: Gói dịch vụ có doanh thu cao nhất trong 6 tháng gần nhất (gom theo tên gói)
CREATE OR ALTER PROCEDURE sp_GoiDoanhThuCaoNhat
AS
BEGIN
  SELECT TOP 5 G.TenGoi, SUM(C.DonGia) AS DoanhThu
  FROM ChiTietHD_GDV C
  JOIN HoaDon H ON H.MaHD = C.MaHD
  JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
  WHERE H.NgayLap >= DATEADD(MONTH, -6, GETDATE())
  GROUP BY G.TenGoi
  ORDER BY DoanhThu DESC;
END;
GO

-- Truy vấn: Gói tập và sản phẩm bán chạy nhất tại chi nhánh
CREATE OR ALTER PROCEDURE sp_BanChayChiNhanh
  @MaCN INT,
  @TuNgay DATE,
  @DenNgay DATE
AS
BEGIN
  SELECT TOP 5 G.MaGoi, G.TenGoi, COUNT(*) AS SoLuongBan
  FROM HoaDon H
  JOIN ChiTietHD_GDV C ON C.MaHD = H.MaHD
  JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
  WHERE H.MaCN = @MaCN
    AND CAST(H.NgayLap AS DATE) BETWEEN @TuNgay AND @DenNgay
  GROUP BY G.MaGoi, G.TenGoi
  ORDER BY SoLuongBan DESC;

  SELECT TOP 5 S.MaSP, S.TenSP, SUM(D.SoLuong) AS SoLuongBan
  FROM HoaDon H
  JOIN ChiTietHD_SP D ON D.MaHD = H.MaHD
  JOIN SanPham S ON S.MaSP = D.MaSP
  WHERE H.MaCN = @MaCN
    AND CAST(H.NgayLap AS DATE) BETWEEN @TuNgay AND @DenNgay
  GROUP BY S.MaSP, S.TenSP
  ORDER BY SoLuongBan DESC;
END;
GO


/* =====================================================================
   3.3.3.6 Kịch bản: Điều chuyển nhân sự và tính hoa hồng PT
   ===================================================================== */

-- Truy vấn: Điều chuyển nhân viên (đóng quá trình công tác cũ, mở quá trình mới)
CREATE OR ALTER PROCEDURE sp_DieuChuyenNhanVien
  @MaNV INT,
  @MaCNMoi INT,
  @NgayChuyen DATE
AS
BEGIN
  SET XACT_ABORT ON;

  IF EXISTS (SELECT 1 FROM CongTac
             WHERE MaNV = @MaNV AND NgayKetThuc IS NULL AND MaCN = @MaCNMoi)
    THROW 50000, N'Chi nhánh mới trùng chi nhánh hiện tại.', 1;

  IF EXISTS (SELECT 1 FROM LichHenPT WHERE MaNV = @MaNV AND TrangThai = N'Đã đặt')
    THROW 50000, N'HLV còn lịch hẹn Đã đặt, chưa thể điều chuyển.', 1;

  BEGIN TRANSACTION;
  UPDATE CongTac
  SET NgayKetThuc = DATEADD(DAY, -1, @NgayChuyen)
  WHERE MaNV = @MaNV AND NgayKetThuc IS NULL;

  INSERT INTO CongTac (MaNV, MaCN, NgayBatDau)
  VALUES (@MaNV, @MaCNMoi, @NgayChuyen);
  COMMIT;
END;
GO

-- Truy vấn: Xác định chi nhánh của HLV tại một ngày dạy
CREATE OR ALTER PROCEDURE sp_XacDinhChiNhanhHLV
  @MaNV INT,
  @NgayDay DATE
AS
BEGIN
  SELECT MaCN
  FROM CongTac
  WHERE MaNV = @MaNV
    AND NgayBatDau <= @NgayDay
    AND (NgayKetThuc IS NULL OR NgayKetThuc >= @NgayDay);
END;
GO

-- Truy vấn: Tính hoa hồng PT theo tháng
-- HoaHongBuoi = DonGia * X% / SoBuoiPT (nhân trước, chia sau để chia số nguyên ít bị làm tròn), ghi cho MaCN của từng buổi (LichHenPT.MaCN)
CREATE OR ALTER PROCEDURE sp_TinhHoaHongThang
  @Thang INT,
  @Nam INT,
  @TyLe INT                   -- X% (số nguyên, ví dụ 10)
AS
BEGIN
  SELECT L.MaNV, L.MaCN,
         COUNT(*) AS SoBuoi,
         SUM(C.DonGia * @TyLe / 100 / G.SoBuoiPT) AS HoaHong
  FROM LichHenPT L
  JOIN ChiTietHD_GDV C ON C.MaHD = L.MaHD AND C.MaGoi = L.MaGoi
  JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
  WHERE L.TrangThai = N'Đã hoàn thành'
    AND MONTH(L.NgayGioTap) = @Thang
    AND YEAR(L.NgayGioTap) = @Nam
  GROUP BY L.MaNV, L.MaCN
  ORDER BY L.MaNV, L.MaCN;
END;
GO

-- Truy vấn: Xem hoa hồng và lịch sử công tác theo HLV và chi nhánh
CREATE OR ALTER PROCEDURE sp_XemHoaHongVaCongTac
  @MaNV INT,
  @Thang INT,
  @Nam INT,
  @TyLe INT
AS
BEGIN
  SELECT L.MaCN,
         COUNT(*) AS SoBuoi,
         SUM(C.DonGia * @TyLe / 100 / G.SoBuoiPT) AS HoaHong
  FROM LichHenPT L
  JOIN ChiTietHD_GDV C ON C.MaHD = L.MaHD AND C.MaGoi = L.MaGoi
  JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
  WHERE L.MaNV = @MaNV
    AND L.TrangThai = N'Đã hoàn thành'
    AND MONTH(L.NgayGioTap) = @Thang
    AND YEAR(L.NgayGioTap) = @Nam
  GROUP BY L.MaCN;

  SELECT CT.MaCN, CN.TenCN, CT.NgayBatDau, CT.NgayKetThuc
  FROM CongTac CT
  JOIN ChiNhanh CN ON CN.MaCN = CT.MaCN
  WHERE CT.MaNV = @MaNV
  ORDER BY CT.NgayBatDau;
END;
GO


/* =====================================================================
   3.3.3.7 Kịch bản: Tra cứu và chăm sóc hội viên
   ===================================================================== */

-- Truy vấn: Tra cứu hội viên theo mã, số điện thoại, CCCD (truyền một trong ba, hai cái còn lại NULL)
CREATE OR ALTER PROCEDURE sp_TraCuuHoiVien
  @MaHV INT = NULL,
  @SDT CHAR(10) = NULL,
  @CCCD CHAR(12) = NULL
AS
BEGIN
  SELECT MaHV, HoTen, SDT, CCCD, TenHang, DiemLoyalty, TongChiTieu12T
  FROM HoiVien
  WHERE MaHV = @MaHV OR SDT = @SDT OR CCCD = @CCCD;
END;
GO

-- Truy vấn: Xem lịch sử tập luyện và lịch hẹn PT của một hội viên
CREATE OR ALTER PROCEDURE sp_XemLichSuHoiVien
  @MaHV INT
AS
BEGIN
  SELECT MaCN, ThoiGianVao, ThoiGianRa
  FROM CheckIn
  WHERE MaHV = @MaHV
  ORDER BY ThoiGianVao DESC;

  SELECT L.MaLH, L.NgayGioTap, L.TrangThai, L.DiemDanhGia, L.MaNV, L.MaCN
  FROM LichHenPT L
  JOIN HoaDon H ON H.MaHD = L.MaHD
  WHERE H.MaHV = @MaHV
  ORDER BY L.NgayGioTap DESC;
END;
GO

-- Truy vấn: Thống kê hội viên sắp hết hạn gói hoặc lâu chưa quay lại
CREATE OR ALTER PROCEDURE sp_HoiVienCanChamSoc
  @MaCN INT,
  @SoNgayHetHan INT,          -- gói hết hạn trong N ngày tới
  @SoNgayVang INT             -- chưa check-in quá N ngày
AS
BEGIN
  -- (a) Hội viên có gói của chi nhánh sắp hết hạn
  SELECT H.MaHV, DATEADD(MONTH, G.ThoiHan, C.NgayBatDau) AS NgayHetHan
  FROM HoaDon H
  JOIN ChiTietHD_GDV C ON C.MaHD = H.MaHD
  JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
  WHERE G.MaCN = @MaCN
    AND DATEADD(MONTH, G.ThoiHan, C.NgayBatDau)
        BETWEEN CAST(GETDATE() AS DATE) AND DATEADD(DAY, @SoNgayHetHan, CAST(GETDATE() AS DATE));

  -- (b) Hội viên của chi nhánh lâu chưa check-in
  SELECT H.MaHV, MAX(K.ThoiGianVao) AS LanVaoCuoi
  FROM HoaDon H
  LEFT JOIN CheckIn K ON K.MaHV = H.MaHV
  WHERE H.MaCN = @MaCN
  GROUP BY H.MaHV
  HAVING MAX(K.ThoiGianVao) IS NULL
      OR MAX(K.ThoiGianVao) < DATEADD(DAY, -@SoNgayVang, GETDATE());
END;
GO

-- Truy vấn: Tỷ lệ phân bổ hạng hội viên
CREATE OR ALTER PROCEDURE sp_TyLePhanBoHang
AS
BEGIN
  SELECT ISNULL(TenHang, N'Chưa có hạng') AS Hang,
         COUNT(*) AS SoHoiVien,
         COUNT(*) * 100.0 / (SELECT COUNT(*) FROM HoiVien) AS TyLe
  FROM HoiVien
  GROUP BY TenHang
  ORDER BY SoHoiVien DESC;
END;
GO

-- Truy vấn: Xem hiệu suất làm việc của HLV (số buổi dạy, điểm đánh giá)
CREATE OR ALTER PROCEDURE sp_HieuSuatHLV
  @MaCN INT,
  @TuNgay DATE,
  @DenNgay DATE
AS
BEGIN
  SELECT L.MaNV, N.HoTen,
         COUNT(*) AS SoBuoiDay,
         AVG(L.DiemDanhGia * 1.0) AS DiemTrungBinh
  FROM LichHenPT L
  JOIN NhanVien N ON N.MaNV = L.MaNV
  WHERE L.MaCN = @MaCN
    AND L.TrangThai = N'Đã hoàn thành'
    AND CAST(L.NgayGioTap AS DATE) BETWEEN @TuNgay AND @DenNgay
  GROUP BY L.MaNV, N.HoTen
  ORDER BY SoBuoiDay DESC;
END;
GO

-- Truy vấn: Xem danh sách hội viên check-in trong ngày theo khung giờ
CREATE OR ALTER PROCEDURE sp_CheckInTrongNgay
  @MaCN INT,
  @Ngay DATE
AS
BEGIN
  SELECT DATEPART(HOUR, C.ThoiGianVao) AS KhungGio,
         C.MaHV, H.HoTen, C.ThoiGianVao, C.ThoiGianRa
  FROM CheckIn C
  JOIN HoiVien H ON H.MaHV = C.MaHV
  WHERE C.MaCN = @MaCN
    AND CAST(C.ThoiGianVao AS DATE) = @Ngay
  ORDER BY KhungGio, C.ThoiGianVao;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_TraCuuDangNhap
  @Email VARCHAR(100)
AS
BEGIN
  SET NOCOUNT ON;

  SELECT MaHV AS profileId, HoTen AS name, 'member' AS role, MatKhauHash AS passwordHash
  FROM dbo.HoiVien
  WHERE Email = @Email AND MatKhauHash IS NOT NULL
  UNION ALL
  SELECT MaNV, HoTen,
         CASE ChucVu
           WHEN N'Lễ tân' THEN 'reception'
           WHEN N'HLV' THEN 'trainer'
           WHEN N'Nhân viên bán hàng' THEN 'sales'
           WHEN N'Quản lý chi nhánh' THEN 'manager'
           WHEN N'Ban giám đốc' THEN 'executive'
         END,
         MatKhauHash
  FROM dbo.NhanVien
  WHERE Email = @Email AND MatKhauHash IS NOT NULL;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_HoSoHoiVien
  @MaHV INT
AS
BEGIN
  SET NOCOUNT ON;

  SELECT MaHV, HoTen, SDT, CCCD, TenHang, DiemLoyalty, TongChiTieu12T,
         Email, GioiTinh, CONVERT(CHAR(10), NgaySinh, 23) AS NgaySinh,
         CONVERT(CHAR(10), NgayDangKy, 23) AS NgayDangKy,
         CAST(CASE WHEN MatKhauHash IS NULL THEN 0 ELSE 1 END AS BIT) AS CoTaiKhoan
  FROM dbo.HoiVien
  WHERE MaHV = @MaHV;
END;
GO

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

CREATE OR ALTER PROCEDURE dbo.sp_DanhSachChiNhanh @MaNV INT = NULL
AS
BEGIN
  SET NOCOUNT ON;
  SELECT MaCN AS id, TenCN AS name, CONVERT(char(5), GioMoCua,108) AS opens, CONVERT(char(5), GioDongCua,108) AS closes
  FROM ChiNhanh b WHERE @MaNV IS NULL OR EXISTS (
    SELECT 1 FROM CongTac a WHERE a.MaNV=@MaNV AND a.MaCN=b.MaCN AND a.NgayBatDau<=CAST(GETDATE() AS date)
      AND (a.NgayKetThuc IS NULL OR a.NgayKetThuc>=CAST(GETDATE() AS date)))
  ORDER BY TenCN, MaCN;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuGoiVaHLVDatLich @MaHV INT, @Ngay DATE, @MaCN INT
AS
BEGIN
  SET NOCOUNT ON;

    SELECT h.MaHD AS invoiceId, g.MaGoi AS planId, g.TenGoi AS name,
           CONVERT(char(10), DATEADD(month, g.ThoiHan, d.NgayBatDau),23) AS expires,
           g.SoBuoiPT - used.sessions AS remaining
    FROM dbo.HoaDon h
    JOIN dbo.ChiTietHD_GDV d ON d.MaHD = h.MaHD
    JOIN dbo.GoiDichVu g ON g.MaGoi = d.MaGoi
    CROSS APPLY (
        SELECT COUNT(*) AS sessions FROM dbo.LichHenPT l
        WHERE l.MaHD = d.MaHD AND l.MaGoi = d.MaGoi AND l.TrangThai <> N'Hủy'
    ) used
    WHERE h.MaHV = @MaHV AND g.SoBuoiPT > used.sessions
      AND @Ngay BETWEEN d.NgayBatDau AND DATEADD(month, g.ThoiHan, d.NgayBatDau)
;
  SELECT DISTINCT n.MaNV AS id,n.HoTen AS name FROM NhanVien n JOIN CongTac a ON a.MaNV=n.MaNV
  WHERE n.ChucVu=N'HLV' AND a.MaCN=@MaCN AND a.NgayBatDau<=@Ngay AND (a.NgayKetThuc IS NULL OR a.NgayKetThuc>=@Ngay)
  ORDER BY name,id;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_XemLichHenSapToi @MaNguoiDung int, @VaiTro varchar(20), @MaHV int = NULL, @ThoiDiem datetime2 = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaHoiVien int = CASE WHEN @VaiTro = 'member' THEN @MaNguoiDung ELSE @MaHV END, @HienTai datetime2 = COALESCE(@ThoiDiem, GETDATE());
    IF @MaHoiVien IS NULL THROW 50202, 'Choose a member available to this account.', 1;
    SELECT l.MaLH AS id, CONVERT(char(16), l.NgayGioTap, 120) AS starts, n.HoTen AS trainer, b.TenCN AS branch
    FROM dbo.LichHenPT l JOIN dbo.HoaDon h ON h.MaHD = l.MaHD
    JOIN dbo.NhanVien n ON n.MaNV = l.MaNV JOIN dbo.ChiNhanh b ON b.MaCN = l.MaCN
    WHERE h.MaHV = @MaHoiVien AND l.TrangThai = N'Đã đặt' AND l.NgayGioTap > @HienTai
      AND (@VaiTro = 'member' OR EXISTS (SELECT 1 FROM CongTac a WHERE a.MaCN=l.MaCN AND a.MaNV=@MaNguoiDung AND a.NgayBatDau<=CAST(GETDATE() AS date) AND (a.NgayKetThuc IS NULL OR a.NgayKetThuc>=CAST(GETDATE() AS date))))
    ORDER BY l.NgayGioTap, l.MaLH;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_TongQuanHoiVien @MaNguoiDung int, @VaiTro varchar(20)
AS
BEGIN
    SET NOCOUNT ON;
    IF @VaiTro <> 'member' THROW 50224, 'A member account is required.', 1;
    DECLARE @HienTai datetime2 = GETDATE();
    SELECT MaHV AS id, HoTen AS name, Email AS email, SDT AS phone,
           CCCD AS nationalId, GioiTinh AS gender, CONVERT(char(10), NgaySinh, 23) AS birthDate,
           TenHang AS tier, DiemLoyalty AS points, TongChiTieu12T AS spend, CONVERT(char(10), NgayDangKy, 23) AS joined
    FROM dbo.HoiVien WHERE MaHV = @MaNguoiDung;

    SELECT g.TenGoi AS name, CONVERT(char(10), DATEADD(month, g.ThoiHan, d.NgayBatDau), 23) AS expires
    FROM dbo.HoaDon h JOIN dbo.ChiTietHD_GDV d ON d.MaHD = h.MaHD
    JOIN dbo.GoiDichVu g ON g.MaGoi = d.MaGoi
    WHERE h.MaHV = @MaNguoiDung AND CONVERT(date, @HienTai) BETWEEN d.NgayBatDau AND DATEADD(month, g.ThoiHan, d.NgayBatDau)
    ORDER BY expires, g.MaGoi;

    EXEC dbo.sp_XemLichHenSapToi @MaNguoiDung, @VaiTro, @ThoiDiem = @HienTai;

    SELECT TOP (50) l.MaLH AS id, CONVERT(char(16), l.NgayGioTap, 120) AS starts,
           n.HoTen AS trainer, c.TenCN AS branch, l.TrangThai AS status, l.DiemDanhGia AS rating
    FROM dbo.LichHenPT l JOIN dbo.HoaDon h ON h.MaHD = l.MaHD
    JOIN dbo.NhanVien n ON n.MaNV = l.MaNV JOIN dbo.ChiNhanh c ON c.MaCN = l.MaCN
    WHERE h.MaHV = @MaNguoiDung AND (l.NgayGioTap <= @HienTai OR l.TrangThai <> N'Đã đặt')
    ORDER BY l.NgayGioTap DESC, l.MaLH DESC;

    SELECT TOP (50) c.MaCN AS branchId, c.TenCN AS branch, CONVERT(char(23), CONVERT(datetime2(3), v.ThoiGianVao), 121) AS entered,
           CONVERT(char(23), CONVERT(datetime2(3), v.ThoiGianRa), 121) AS exited
    FROM dbo.CheckIn v JOIN dbo.ChiNhanh c ON c.MaCN = v.MaCN
    WHERE v.MaHV = @MaNguoiDung
    ORDER BY v.ThoiGianVao DESC, c.MaCN;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_XemLichDayHLV @MaNguoiDung int, @VaiTro varchar(20), @Ngay date = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @VaiTro <> 'trainer' THROW 50211, 'A trainer account is required.', 1;
    DECLARE @HienTai datetime2 = GETDATE();
    SELECT l.MaLH AS id, CONVERT(char(16), l.NgayGioTap, 120) AS starts, m.HoTen AS member, b.TenCN AS branch,
           l.TrangThai AS status, CAST(CASE WHEN l.TrangThai = N'Đã đặt' AND l.NgayGioTap <= @HienTai
                                          THEN 1 ELSE 0 END AS bit) AS canComplete
    FROM dbo.LichHenPT l JOIN dbo.HoaDon h ON h.MaHD = l.MaHD
    JOIN dbo.HoiVien m ON m.MaHV = h.MaHV JOIN dbo.ChiNhanh b ON b.MaCN = l.MaCN
    WHERE l.MaNV = @MaNguoiDung AND ((@Ngay IS NULL AND l.TrangThai = N'Đã đặt')
          OR (@Ngay IS NOT NULL AND CONVERT(date, l.NgayGioTap) = @Ngay))
    ORDER BY l.NgayGioTap, l.MaLH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_XemGoiDichVuChiNhanh @MaCN INT, @MaHV INT = NULL
AS
BEGIN
  SET NOCOUNT ON;
  SELECT g.MaGoi AS id, g.TenGoi AS name, s.TenDV AS category, g.GiaTien AS price,
         g.ThoiHan AS months, g.SoBuoiPT AS sessions,
         CONVERT(char(10), DATEADD(day, 1, renewal.expires), 23) AS renewFrom
  FROM GoiDichVu g JOIN DichVu s ON s.MaDV = g.MaDV
  OUTER APPLY (
    SELECT DATEADD(month, g.ThoiHan, MAX(d.NgayBatDau)) AS expires
    FROM ChiTietHD_GDV d JOIN HoaDon h ON h.MaHD = d.MaHD
    WHERE d.MaGoi = g.MaGoi AND h.MaHV = @MaHV
      AND DATEADD(month, g.ThoiHan, d.NgayBatDau) >= CAST(GETDATE() AS date)
  ) renewal
  WHERE g.MaCN = @MaCN
  ORDER BY g.TenGoi, g.MaGoi;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_DanhMucSanPham
AS
BEGIN
  SET NOCOUNT ON;
  SELECT MaSP AS id, TenSP AS name, LoaiSP AS category, GiaBan AS price
  FROM SanPham ORDER BY TenSP, MaSP;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_TraCuuHoaDon
  @MaNguoiDung INT, @VaiTro VARCHAR(20), @MaHD INT = NULL,
  @LoaiHD NVARCHAR(15) = NULL, @TuKhoa NVARCHAR(100) = N'', @Trang INT = 1
AS
BEGIN
  SET NOCOUNT ON;
  SELECT h.MaHD AS id INTO #visible
  FROM HoaDon h JOIN HoiVien m ON m.MaHV = h.MaHV JOIN NhanVien n ON n.MaNV = h.MaNV
  WHERE (@MaHD IS NULL OR h.MaHD = @MaHD)
    AND (@LoaiHD IS NULL OR h.LoaiHD = @LoaiHD)
    AND (@TuKhoa = N'' OR h.MaHD = TRY_CONVERT(int, @TuKhoa) OR CHARINDEX(@TuKhoa, m.HoTen) > 0 OR CHARINDEX(@TuKhoa, n.HoTen) > 0)
    AND ((@VaiTro = 'member' AND h.MaHV = @MaNguoiDung) OR
        ((@VaiTro = 'manager' OR (@VaiTro IN ('reception','sales') AND h.MaNV = @MaNguoiDung))
          AND EXISTS (SELECT 1 FROM CongTac a WHERE a.MaNV = @MaNguoiDung AND a.MaCN = h.MaCN
            AND CAST(GETDATE() AS date) BETWEEN a.NgayBatDau AND ISNULL(a.NgayKetThuc,'99991231'))))
  ORDER BY h.NgayLap DESC, h.MaHD DESC
  OFFSET (CAST(@Trang AS bigint) - 1) * 20 ROWS FETCH NEXT 21 ROWS ONLY;

  SELECT v.id, h.MaHV AS memberId, m.HoTen AS memberName, n.HoTen AS staffName, b.TenCN AS branch,
         CONVERT(char(19), h.NgayLap, 120) AS issued, h.HinhThucTT AS payment, h.GiamGia AS discount,
         CASE h.LoaiHD WHEN N'Gói dịch vụ' THEN 'plan' ELSE 'retail' END AS kind,
         sums.subtotal, sums.subtotal - h.GiamGia AS total, (sums.subtotal - h.GiamGia) / 100000 AS points
  FROM #visible v JOIN HoaDon h ON h.MaHD = v.id JOIN HoiVien m ON m.MaHV = h.MaHV
  JOIN NhanVien n ON n.MaNV = h.MaNV JOIN ChiNhanh b ON b.MaCN = h.MaCN
  CROSS APPLY (SELECT ISNULL((SELECT SUM(DonGia) FROM ChiTietHD_GDV WHERE MaHD = v.id),0)
    + ISNULL((SELECT SUM(SoLuong * DonGia) FROM ChiTietHD_SP WHERE MaHD = v.id),0) AS subtotal) sums
  ORDER BY h.NgayLap DESC, v.id DESC;

  IF @MaHD IS NOT NULL
    SELECT g.MaGoi AS id, g.TenGoi AS name, 1 AS quantity, d.DonGia AS price, d.DonGia AS amount,
           CONVERT(char(10), d.NgayBatDau, 23) AS starts, CONVERT(char(10),DATEADD(month,g.ThoiHan,d.NgayBatDau),23) AS expires
    FROM #visible v JOIN ChiTietHD_GDV d ON d.MaHD = v.id JOIN GoiDichVu g ON g.MaGoi = d.MaGoi
    UNION ALL
    SELECT p.MaSP,p.TenSP,d.SoLuong,d.DonGia,d.SoLuong*d.DonGia,NULL,NULL
    FROM #visible v JOIN ChiTietHD_SP d ON d.MaHD = v.id JOIN SanPham p ON p.MaSP = d.MaSP ORDER BY id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_XemDanhMuc @VaiTro varchar(20)
AS
BEGIN
    SET NOCOUNT ON;
    IF @VaiTro NOT IN ('member','executive') THROW 50403, 'Catalog access is unavailable for this role.', 1;
    SELECT MaCN AS id, TenCN AS name, DiaChi AS address, SDT AS phone,
        CONVERT(char(5),GioMoCua,108) AS opens, CONVERT(char(5),GioDongCua,108) AS closes,
        SucChua AS capacity FROM dbo.ChiNhanh ORDER BY TenCN;
    SELECT MaDV AS id, TenDV AS name FROM dbo.DichVu ORDER BY TenDV;
    SELECT g.MaGoi AS id, g.TenGoi AS name, g.MaCN AS branchId, g.MaDV AS serviceId,
        g.ThoiHan AS months, g.GiaTien AS price, g.SoBuoiPT AS sessions,
        CONVERT(bit,CASE WHEN EXISTS (SELECT 1 FROM dbo.ChiTietHD_GDV WHERE MaGoi=g.MaGoi) THEN 1 ELSE 0 END) AS purchased
    FROM dbo.GoiDichVu g ORDER BY g.MaCN, g.MaDV, g.ThoiHan, g.TenGoi;
    IF @VaiTro <> 'executive' RETURN;
    EXEC dbo.sp_DanhMucSanPham;
    SELECT TenHang AS name, NguongChiTieu AS threshold FROM dbo.HangHoiVien ORDER BY NguongChiTieu;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_LuuChiNhanh
    @MaCN int, @TenCN nvarchar(100), @DiaChi nvarchar(200), @SDT char(10),
    @GioMoCua time(0), @GioDongCua time(0), @SucChua smallint, @MaCNMau int
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF @GioMoCua >= @GioDongCua THROW 50000, 'Closing time must be later than opening time.', 1;
    BEGIN TRANSACTION;
    IF EXISTS (SELECT 1 FROM dbo.ChiNhanh WITH (UPDLOCK,HOLDLOCK) WHERE DiaChi=@DiaChi AND (@MaCN IS NULL OR MaCN<>@MaCN))
        THROW 50000, 'Branch address already exists.', 1;
    IF @MaCN IS NULL
    BEGIN
        IF EXISTS (SELECT 1 FROM dbo.ChiNhanh) AND NOT EXISTS (SELECT 1 FROM dbo.GoiDichVu WHERE MaCN=@MaCNMau)
            THROW 50000, 'Choose an existing branch to copy its opening catalog.', 1;
        INSERT dbo.ChiNhanh (TenCN,DiaChi,SDT,GioMoCua,GioDongCua,SucChua) VALUES (@TenCN,@DiaChi,@SDT,@GioMoCua,@GioDongCua,@SucChua);
        SET @MaCN=SCOPE_IDENTITY();
        INSERT dbo.GoiDichVu (TenGoi,ThoiHan,GiaTien,SoBuoiPT,MaDV,MaCN)
            SELECT TenGoi,ThoiHan,GiaTien,SoBuoiPT,MaDV,@MaCN FROM dbo.GoiDichVu WHERE MaCN=@MaCNMau;
    END
    ELSE
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.ChiNhanh WITH (UPDLOCK,HOLDLOCK) WHERE MaCN=@MaCN) THROW 50000, 'Branch not found.', 1;
        IF EXISTS (SELECT 1 FROM dbo.LichHenPT WHERE MaCN=@MaCN AND TrangThai=N'Đã đặt' AND NgayGioTap >= GETDATE()
            AND (CONVERT(time,NgayGioTap)<@GioMoCua OR CONVERT(time,DATEADD(HOUR,1,NgayGioTap))>@GioDongCua))
            THROW 50000, 'A booked PT session falls outside those hours.', 1;
        IF EXISTS (SELECT 1 FROM dbo.CheckIn WHERE MaCN=@MaCN AND ThoiGianRa IS NULL
            AND (CONVERT(time,ThoiGianVao)<@GioMoCua OR CONVERT(time,ThoiGianVao)>=@GioDongCua))
            THROW 50000, 'An open visit falls outside those hours.', 1;
        UPDATE dbo.ChiNhanh SET TenCN=@TenCN,DiaChi=@DiaChi,SDT=@SDT,GioMoCua=@GioMoCua,GioDongCua=@GioDongCua,SucChua=@SucChua WHERE MaCN=@MaCN;
    END;
    COMMIT;
    SELECT @MaCN AS id;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_LuuDichVu @MaDV int, @TenDV nvarchar(50)
AS
BEGIN
    SET NOCOUNT ON;
    IF @MaDV IS NULL INSERT dbo.DichVu (TenDV) VALUES (@TenDV);
    ELSE
    BEGIN
        IF EXISTS (SELECT 1 FROM dbo.DichVu WHERE MaDV=@MaDV AND TenDV=N'PT 1-1') AND @TenDV<>N'PT 1-1'
            THROW 50000, 'PT 1-1 identifies personal training packages and retains its name.', 1;
        UPDATE dbo.DichVu SET TenDV=@TenDV WHERE MaDV=@MaDV;
        IF @@ROWCOUNT=0 THROW 50000, 'Service not found.', 1;
    END;
    SELECT ISNULL(@MaDV,CONVERT(int,SCOPE_IDENTITY())) AS id;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_LuuGoiDichVu @MaGoi int, @TenGoi nvarchar(100),
    @MaCN int, @MaDV int, @ThoiHan tinyint, @GiaTien int, @SoBuoiPT tinyint
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM DichVu WHERE MaDV=@MaDV
        AND ((TenDV=N'PT 1-1' AND @SoBuoiPT IS NOT NULL) OR (TenDV<>N'PT 1-1' AND @SoBuoiPT IS NULL)))
        THROW 50000, 'Session allowance must match the service.', 1;
    IF EXISTS (SELECT 1 FROM ChiTietHD_GDV WHERE MaGoi=@MaGoi)
        AND EXISTS (SELECT 1 FROM GoiDichVu WHERE MaGoi=@MaGoi
          AND (MaCN<>@MaCN OR MaDV<>@MaDV OR ThoiHan<>@ThoiHan OR ISNULL(SoBuoiPT,0)<>ISNULL(@SoBuoiPT,0)))
        THROW 50000, 'Purchased plan terms are fixed.', 1;
    IF @MaGoi IS NULL
        INSERT dbo.GoiDichVu (TenGoi,MaCN,MaDV,ThoiHan,GiaTien,SoBuoiPT) VALUES (@TenGoi,@MaCN,@MaDV,@ThoiHan,@GiaTien,@SoBuoiPT);
    ELSE
    BEGIN
        UPDATE dbo.GoiDichVu SET TenGoi=@TenGoi,MaCN=@MaCN,MaDV=@MaDV,ThoiHan=@ThoiHan,GiaTien=@GiaTien,SoBuoiPT=@SoBuoiPT WHERE MaGoi=@MaGoi;
        IF @@ROWCOUNT=0 THROW 50000, 'Plan not found.', 1;
    END;
    SELECT ISNULL(@MaGoi,CONVERT(int,SCOPE_IDENTITY())) AS id;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_LuuSanPham @MaSP int, @TenSP nvarchar(100),
    @LoaiSP nvarchar(20), @GiaBan int
AS
BEGIN
    SET NOCOUNT ON;
    IF @MaSP IS NULL
        INSERT dbo.SanPham (TenSP,LoaiSP,GiaBan) VALUES (@TenSP,@LoaiSP,@GiaBan);
    ELSE
    BEGIN
        UPDATE dbo.SanPham SET TenSP=@TenSP,LoaiSP=@LoaiSP,GiaBan=@GiaBan WHERE MaSP=@MaSP;
        IF @@ROWCOUNT=0 THROW 50000, 'Product not found.', 1;
    END;
    SELECT ISNULL(@MaSP,CONVERT(int,SCOPE_IDENTITY())) AS id;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_LuuHangHoiVien @TenHang nvarchar(20), @NguongChiTieu int
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    DECLARE @KetQuaKhoa int;
    EXEC @KetQuaKhoa=sys.sp_getapplock @Resource='FitLife.LoyaltyWindow',@LockMode='Exclusive',@LockOwner='Transaction';
    IF @KetQuaKhoa<0 THROW 50000, 'Loyalty totals are busy. Please retry.', 1;
    UPDATE dbo.HangHoiVien SET NguongChiTieu=@NguongChiTieu WHERE TenHang=@TenHang;
    IF @@ROWCOUNT=0 INSERT dbo.HangHoiVien (TenHang,NguongChiTieu) VALUES (@TenHang,@NguongChiTieu);
    IF EXISTS (SELECT 1 FROM dbo.HangHoiVien a CROSS JOIN dbo.HangHoiVien b
        WHERE ((a.TenHang='Silver' AND b.TenHang='Gold') OR (a.TenHang IN ('Silver','Gold') AND b.TenHang='Platinum'))
        AND a.NguongChiTieu >= b.NguongChiTieu) THROW 50000, 'Thresholds must increase from Silver to Gold to Platinum.', 1;
    UPDATE m SET TenHang=(SELECT TOP (1) TenHang FROM dbo.HangHoiVien WHERE NguongChiTieu <= m.TongChiTieu12T ORDER BY NguongChiTieu DESC)
    FROM dbo.HoiVien m;
    COMMIT;
    SELECT @TenHang AS name;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_TraCuuNhanVien @MaNguoiDung INT, @VaiTro VARCHAR(20), @MaNV INT = NULL, @Thang DATE = NULL
AS
BEGIN
  SET NOCOUNT ON;
  DECLARE @HomNay DATE = CAST(GETDATE() AS DATE);
  SELECT a.MaCN INTO #branches FROM CongTac a WHERE a.MaNV=@MaNguoiDung
    AND @HomNay BETWEEN a.NgayBatDau AND ISNULL(a.NgayKetThuc,'99991231');

  SELECT n.MaNV AS id, n.HoTen AS name, n.ChucVu AS jobTitle, n.SDT AS phone, a.MaCN AS branchId,
         b.TenCN AS branch, n.Email AS email,
         CASE WHEN @MaNV IS NOT NULL AND (@VaiTro='executive' OR n.MaNV=@MaNguoiDung) THEN n.LuongCoBan END AS salary,
         CAST(CASE WHEN n.MatKhauHash IS NULL AND EXISTS (SELECT 1 FROM CongTac c WHERE c.MaNV=n.MaNV)
               AND NOT EXISTS (SELECT 1 FROM CongTac c WHERE c.MaNV=n.MaNV AND (c.NgayKetThuc IS NULL OR c.NgayKetThuc>@HomNay))
              THEN 0 ELSE 1 END AS bit) AS active
  INTO #staff
  FROM NhanVien n OUTER APPLY (
    SELECT TOP (1) c.MaCN FROM CongTac c WHERE c.MaNV=n.MaNV
      AND @HomNay BETWEEN c.NgayBatDau AND ISNULL(c.NgayKetThuc,'99991231')
    ORDER BY c.NgayBatDau DESC,c.MaCN
  ) a LEFT JOIN ChiNhanh b ON b.MaCN=a.MaCN
  WHERE (@MaNV IS NULL OR n.MaNV=@MaNV) AND (@VaiTro='executive' OR
        (@VaiTro='manager' AND EXISTS(SELECT 1 FROM #branches WHERE MaCN=a.MaCN)) OR (@MaNV=@MaNguoiDung AND n.MaNV=@MaNguoiDung));
  SELECT * FROM #staff ORDER BY name,id;
  IF @MaNV IS NULL OR NOT EXISTS (SELECT 1 FROM #staff) RETURN;

  SELECT b.MaCN AS branchId,b.TenCN AS branch,CONVERT(char(10),a.NgayBatDau,23) AS starts,
         CONVERT(char(10),a.NgayKetThuc,23) AS ends FROM CongTac a JOIN ChiNhanh b ON a.MaCN=b.MaCN
  WHERE a.MaNV=@MaNV AND (@VaiTro<>'manager' OR a.MaCN IN (SELECT MaCN FROM #branches)) ORDER BY starts DESC;
  SELECT l.MaCN, l.NgayGioTap, l.DiemDanhGia INTO #sessions
  FROM LichHenPT l WHERE l.MaNV=@MaNV AND l.TrangThai=N'Đã hoàn thành'
    AND (@VaiTro<>'manager' OR l.MaCN IN (SELECT MaCN FROM #branches));
  SELECT COUNT(*) AS sessions, COUNT(DiemDanhGia) AS reviews, AVG(CAST(DiemDanhGia AS float)) AS rating FROM #sessions;
  SELECT b.MaCN AS branchId,b.TenCN AS branch,COUNT(*) AS sessions,COUNT(s.DiemDanhGia) AS reviews,
         AVG(CAST(s.DiemDanhGia AS float)) AS rating FROM #sessions s JOIN ChiNhanh b ON b.MaCN=s.MaCN
  WHERE YEAR(s.NgayGioTap)=YEAR(@Thang) AND MONTH(s.NgayGioTap)=MONTH(@Thang)
  GROUP BY b.MaCN,b.TenCN ORDER BY b.TenCN,b.MaCN;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_LuuNhanVien @MaNV INT = NULL, @HoTen NVARCHAR(100), @SDT CHAR(10),
  @Email VARCHAR(100), @MatKhauHash VARCHAR(255) = NULL, @ChucVu NVARCHAR(20) = NULL, @MaCN INT = NULL, @LuongCoBan INT = NULL
AS
BEGIN
  SET NOCOUNT ON;
  IF @MaNV IS NOT NULL AND NOT EXISTS(SELECT 1 FROM NhanVien WHERE MaNV=@MaNV)
    THROW 50000, 'Employee not found.', 1;
  IF EXISTS (SELECT 1 FROM NhanVien WHERE SDT=@SDT AND (@MaNV IS NULL OR MaNV<>@MaNV))
    THROW 50000, 'Employee phone already in use.', 1;
  IF @Email IS NOT NULL AND (EXISTS (SELECT 1 FROM NhanVien WHERE Email=@Email AND (@MaNV IS NULL OR MaNV<>@MaNV))
      OR EXISTS (SELECT 1 FROM HoiVien WHERE Email=@Email AND MatKhauHash IS NOT NULL))
    THROW 50000, 'Account email already in use.', 1;
  IF @MaNV IS NULL
  BEGIN
    INSERT NhanVien(HoTen, SDT, Email, MatKhauHash, LuongCoBan, ChucVu) VALUES(@HoTen,@SDT,@Email,@MatKhauHash,@LuongCoBan,@ChucVu);
    SET @MaNV=CONVERT(int,SCOPE_IDENTITY());
    INSERT CongTac(MaNV,MaCN,NgayBatDau) VALUES(@MaNV,@MaCN,CAST(GETDATE() AS date));
  END
  ELSE
  BEGIN
    IF @Email IS NULL AND EXISTS (SELECT 1 FROM NhanVien WHERE MaNV=@MaNV AND MatKhauHash IS NOT NULL)
      THROW 50000, 'An account email is required.', 1;
    IF @Email IS NOT NULL AND @MatKhauHash IS NULL AND EXISTS (SELECT 1 FROM NhanVien WHERE MaNV=@MaNV AND MatKhauHash IS NULL)
      THROW 50000, 'A password is required to enable sign-in.', 1;
    UPDATE NhanVien SET HoTen=@HoTen,SDT=@SDT,Email=@Email,MatKhauHash=COALESCE(@MatKhauHash,MatKhauHash) WHERE MaNV=@MaNV;
  END;
  SELECT @MaNV AS id;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_CapNhatLuongNhanVien @MaNV INT, @LuongCoBan INT
AS
BEGIN
  UPDATE NhanVien SET LuongCoBan=@LuongCoBan WHERE MaNV=@MaNV;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_ChoNhanVienThoiViec @MaNV INT
AS
BEGIN
  SET NOCOUNT ON;
  DECLARE @HomNay DATE=CAST(GETDATE() AS date);
  IF NOT EXISTS (SELECT 1 FROM NhanVien WHERE MaNV=@MaNV) THROW 50000, 'Employee not found.', 1;
  IF EXISTS (SELECT 1 FROM LichHenPT WHERE MaNV=@MaNV AND TrangThai=N'Đã đặt')
    THROW 50000, 'Resolve outstanding PT bookings first.', 1;
  IF EXISTS (SELECT 1 FROM CongTac WHERE MaNV=@MaNV AND NgayBatDau>@HomNay)
    THROW 50000, 'Resolve future assignments first.', 1;
  IF EXISTS (SELECT 1 FROM CongTac WHERE MaNV=@MaNV)
  BEGIN
    UPDATE CongTac SET NgayKetThuc=@HomNay WHERE MaNV=@MaNV AND (NgayKetThuc IS NULL OR NgayKetThuc>@HomNay);
    UPDATE NhanVien SET MatKhauHash=NULL WHERE MaNV=@MaNV;
  END
  ELSE DELETE NhanVien WHERE MaNV=@MaNV;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_KiemTraTaiKhoanNhanVien @MaNV INT
AS
BEGIN
  SET NOCOUNT ON;
  SELECT MaNV FROM NhanVien WHERE MaNV=@MaNV AND MatKhauHash IS NOT NULL;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_XemDanhGiaBuoiTap @MaNV INT, @Ngay DATE
AS
BEGIN
  SET NOCOUNT ON;
  SELECT MaLH, DiemDanhGia FROM dbo.LichHenPT
  WHERE MaNV = @MaNV AND CAST(NgayGioTap AS date) = @Ngay AND DiemDanhGia IS NOT NULL;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_DongLuotTapQuaGio @MaCN INT
AS
BEGIN
  SET NOCOUNT ON;
  DECLARE @HienTai DATETIME2(0) = SYSDATETIME();
  UPDATE k SET ThoiGianRa = t.GioRa
  FROM dbo.CheckIn k JOIN dbo.ChiNhanh c ON c.MaCN = k.MaCN
  CROSS APPLY (SELECT DATEADD(second, DATEDIFF(second, CAST('00:00' AS time), c.GioDongCua),
                              CAST(CAST(k.ThoiGianVao AS date) AS datetime2(0))) AS GioDong) d
  CROSS APPLY (SELECT CASE WHEN d.GioDong <= k.ThoiGianVao THEN DATEADD(second, 1, k.ThoiGianVao) ELSE d.GioDong END AS GioRa) t
  WHERE k.MaCN = @MaCN AND k.ThoiGianRa IS NULL AND t.GioRa <= @HienTai;
  SELECT @@ROWCOUNT AS updated;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_CapNhatChiTieuVaHang
AS
BEGIN
  SET NOCOUNT ON;
  DECLARE @HomNay DATE = CAST(GETDATE() AS date);
  WITH HoaDonTrongKy AS (
    SELECT h.MaHV, CAST(ISNULL(g.Tong, 0) + ISNULL(s.Tong, 0) - h.GiamGia AS bigint) AS ThanhTien
    FROM dbo.HoaDon h
    OUTER APPLY (SELECT SUM(CAST(d.DonGia AS bigint)) AS Tong FROM dbo.ChiTietHD_GDV d WHERE d.MaHD = h.MaHD) g
    OUTER APPLY (SELECT SUM(CAST(d.SoLuong AS bigint) * d.DonGia) AS Tong FROM dbo.ChiTietHD_SP d WHERE d.MaHD = h.MaHD) s
    WHERE h.NgayLap >= DATEADD(month, -12, @HomNay) AND h.NgayLap < DATEADD(day, 1, @HomNay)
  ), ChiTieu AS (
    SELECT MaHV, SUM(ThanhTien) AS Tong FROM HoaDonTrongKy GROUP BY MaHV
  )
  UPDATE hv SET TongChiTieu12T = ISNULL(ct.Tong, 0), TenHang = hang.TenHang
  FROM dbo.HoiVien hv LEFT JOIN ChiTieu ct ON ct.MaHV = hv.MaHV
  OUTER APPLY (SELECT TOP (1) TenHang FROM dbo.HangHoiVien WHERE NguongChiTieu <= ISNULL(ct.Tong, 0)
               ORDER BY NguongChiTieu DESC) hang
  WHERE hv.TongChiTieu12T <> ISNULL(ct.Tong, 0) OR hv.TenHang <> hang.TenHang
     OR (hv.TenHang IS NULL AND hang.TenHang IS NOT NULL) OR (hv.TenHang IS NOT NULL AND hang.TenHang IS NULL);
  SELECT @@ROWCOUNT AS updated;
END;
GO
