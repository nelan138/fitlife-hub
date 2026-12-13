SET QUOTED_IDENTIFIER ON;
GO

-- Đặt một buổi PT: kiểm tra HLV, giờ mở cửa, gói và số buổi còn lại rồi mới ghi.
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

  -- HLV phải đang làm ở chi nhánh này vào ngày tập
  IF NOT EXISTS (SELECT 1
                 FROM NhanVien N
                 JOIN CongTac CT ON CT.MaNV = N.MaNV
                 WHERE N.MaNV = @MaNV AND N.ChucVu = N'HLV'
                   AND CT.MaCN = @MaCN
                   AND CT.NgayBatDau <= CAST(@NgayGioTap AS DATE)
                   AND (CT.NgayKetThuc IS NULL OR CT.NgayKetThuc >= CAST(@NgayGioTap AS DATE)))
    THROW 50000, N'HLV không công tác tại chi nhánh vào ngày tập.', 1;

  -- Buổi tập dài 60 phút, phải xong trước giờ đóng cửa
  IF NOT EXISTS (SELECT 1 FROM ChiNhanh
                 WHERE MaCN = @MaCN
                   AND CAST(@NgayGioTap AS TIME) >= GioMoCua
                   AND CAST(DATEADD(HOUR, 1, @NgayGioTap) AS TIME) <= GioDongCua)
    THROW 50000, N'Giờ tập ngoài giờ mở cửa.', 1;

  -- Gói PT còn hạn tới ngày tập
  SELECT @SoBuoiPT = G.SoBuoiPT
  FROM ChiTietHD_GDV C
  JOIN GoiDichVu G ON G.MaGoi = C.MaGoi
  WHERE C.MaHD = @MaHD AND C.MaGoi = @MaGoi
    AND G.SoBuoiPT IS NOT NULL
    AND C.NgayBatDau <= CAST(@NgayGioTap AS DATE)
    AND DATEADD(MONTH, G.ThoiHan, C.NgayBatDau) >= CAST(@NgayGioTap AS DATE);
  IF @SoBuoiPT IS NULL
    THROW 50000, N'Gói PT không hợp lệ hoặc đã hết hạn.', 1;

  -- Gói còn buổi chưa dùng
  SELECT @DaDung = COUNT(*)
  FROM LichHenPT
  WHERE MaHD = @MaHD AND MaGoi = @MaGoi AND TrangThai <> N'Hủy';
  IF @DaDung >= @SoBuoiPT
    THROW 50000, N'Gói đã dùng hết số buổi PT.', 1;

  -- Hội viên không được có buổi khác cùng giờ
  IF EXISTS (SELECT 1 FROM LichHenPT L JOIN HoaDon H ON H.MaHD = L.MaHD
             WHERE H.MaHV = (SELECT MaHV FROM HoaDon WHERE MaHD = @MaHD)
               AND L.NgayGioTap = @NgayGioTap AND L.TrangThai <> N'Hủy')
    THROW 50000, N'Hội viên đã có lịch khác vào giờ này.', 1;

  -- HLV bị đặt trùng giờ thì unique index trên LichHenPT(MaNV, NgayGioTap) chặn lúc INSERT
  INSERT INTO LichHenPT (NgayGioTap, TrangThai, MaHD, MaGoi, MaNV, MaCN)
  VALUES (@NgayGioTap, N'Đã đặt', @MaHD, @MaGoi, @MaNV, @MaCN);
END;
GO
