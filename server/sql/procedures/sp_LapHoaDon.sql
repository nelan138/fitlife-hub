SET QUOTED_IDENTIFIER ON;
GO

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
