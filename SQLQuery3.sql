USE master;
GO

IF DB_ID(N'QuanLyBanDienThoai') IS NULL
BEGIN
    CREATE DATABASE QuanLyBanDienThoai;
END
GO

USE QuanLyBanDienThoai;
GO


DROP TABLE IF EXISTS ChiTietPhieuNhap;
DROP TABLE IF EXISTS PhieuNhap;
DROP TABLE IF EXISTS ChiTietHoaDon;
DROP TABLE IF EXISTS HoaDon;
DROP TABLE IF EXISTS SanPham;
DROP TABLE IF EXISTS HangDienThoai;
DROP TABLE IF EXISTS NhaCungCap;
DROP TABLE IF EXISTS KhachHang;
DROP TABLE IF EXISTS TaiKhoan;
DROP TABLE IF EXISTS NhanVien;
GO

-- Bảng Nhân Viên
CREATE TABLE NhanVien (
    MaNV INT IDENTITY(1,1) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    GioiTinh NVARCHAR(10) NOT NULL CHECK (GioiTinh IN (N'Nam', N'Nữ', N'Khác')),
    NgaySinh DATE NULL,
    SoDienThoai VARCHAR(15) NOT NULL UNIQUE,
    DiaChi NVARCHAR(255) NULL,
    ChucVu NVARCHAR(50) NOT NULL DEFAULT N'Nhân viên bán hàng'
);
GO

-- Bảng Tài Khoản (Liên kết 1-1 hoặc N-1 với Nhân Viên)
CREATE TABLE TaiKhoan (
    MaTK INT IDENTITY(1,1) PRIMARY KEY,
    TenDangNhap VARCHAR(50) NOT NULL UNIQUE,
    MatKhau VARCHAR(100) NOT NULL,
    VaiTro VARCHAR(20) NOT NULL CHECK (VaiTro IN ('admin', 'nhanvien')),
    MaNV INT NOT NULL,
    TrangThai BIT NOT NULL DEFAULT 1, -- 1: Hoạt động, 0: Khóa
    CONSTRAINT FK_TaiKhoan_NhanVien FOREIGN KEY (MaNV) REFERENCES NhanVien(MaNV)
);
GO

-- Bảng Khách Hàng
CREATE TABLE KhachHang (
    MaKH INT IDENTITY(1,1) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    SoDienThoai VARCHAR(15) NOT NULL UNIQUE,
    Email VARCHAR(100) NULL,
    DiaChi NVARCHAR(255) NULL
);
GO

-- Bảng Nhà Cung Cấp
CREATE TABLE NhaCungCap (
    MaNCC INT IDENTITY(1,1) PRIMARY KEY,
    TenNCC NVARCHAR(150) NOT NULL,
    SoDienThoai VARCHAR(15) NOT NULL,
    DiaChi NVARCHAR(255) NULL
);
GO

-- Bảng Hãng Điện Thoại
CREATE TABLE HangDienThoai (
    MaHang INT IDENTITY(1,1) PRIMARY KEY,
    TenHang NVARCHAR(50) NOT NULL UNIQUE
);
GO

-- Bảng Sản Phẩm
CREATE TABLE SanPham (
    MaSP INT IDENTITY(1,1) PRIMARY KEY,
    TenSP NVARCHAR(150) NOT NULL,
    MaHang INT NOT NULL,
    MauSac NVARCHAR(50) NOT NULL,
    DungLuong NVARCHAR(30) NOT NULL, -- VD: 128GB, 256GB, 512GB
    GiaBan DECIMAL(18,0) NOT NULL CHECK (GiaBan > 0),
    SoLuongTon INT NOT NULL DEFAULT 0 CHECK (SoLuongTon >= 0),
    BaoHanh INT NOT NULL DEFAULT 12 CHECK (BaoHanh >= 0), -- Số tháng bảo hành
    MoTa NVARCHAR(500) NULL,
    TrangThai BIT NOT NULL DEFAULT 1, -- 1: Đang kinh doanh, 0: Ngừng kinh doanh
    CONSTRAINT FK_SanPham_Hang FOREIGN KEY (MaHang) REFERENCES HangDienThoai(MaHang)
);
GO

-- Bảng Hóa Đơn
CREATE TABLE HoaDon (
    MaHD INT IDENTITY(1,1) PRIMARY KEY,
    NgayLap DATETIME NOT NULL DEFAULT GETDATE(),
    MaNV INT NOT NULL,
    MaKH INT NOT NULL,
    TongTien DECIMAL(18,0) NOT NULL DEFAULT 0 CHECK (TongTien >= 0),
    CONSTRAINT FK_HoaDon_NhanVien FOREIGN KEY (MaNV) REFERENCES NhanVien(MaNV),
    CONSTRAINT FK_HoaDon_KhachHang FOREIGN KEY (MaKH) REFERENCES KhachHang(MaKH)
);
GO

-- Bảng Chi Tiết Hóa Đơn
CREATE TABLE ChiTietHoaDon (
    MaHD INT NOT NULL,
    MaSP INT NOT NULL,
    SoLuong INT NOT NULL CHECK (SoLuong > 0),
    DonGia DECIMAL(18,0) NOT NULL CHECK (DonGia > 0),
    ThanhTien AS (CAST(SoLuong AS DECIMAL(18,0)) * DonGia) PERSISTED,
    PRIMARY KEY (MaHD, MaSP),
    CONSTRAINT FK_CTHD_HoaDon FOREIGN KEY (MaHD) REFERENCES HoaDon(MaHD) ON DELETE CASCADE,
    CONSTRAINT FK_CTHD_SanPham FOREIGN KEY (MaSP) REFERENCES SanPham(MaSP)
);
GO

-- Bảng Phiếu Nhập
CREATE TABLE PhieuNhap (
    MaPN INT IDENTITY(1,1) PRIMARY KEY,
    NgayNhap DATETIME NOT NULL DEFAULT GETDATE(),
    MaNCC INT NOT NULL,
    MaNV INT NOT NULL,
    TongTien DECIMAL(18,0) NOT NULL DEFAULT 0 CHECK (TongTien >= 0),
    CONSTRAINT FK_PhieuNhap_NCC FOREIGN KEY (MaNCC) REFERENCES NhaCungCap(MaNCC),
    CONSTRAINT FK_PhieuNhap_NhanVien FOREIGN KEY (MaNV) REFERENCES NhanVien(MaNV)
);
GO

-- Bảng Chi Tiết Phiếu Nhập
CREATE TABLE ChiTietPhieuNhap (
    MaPN INT NOT NULL,
    MaSP INT NOT NULL,
    SoLuong INT NOT NULL CHECK (SoLuong > 0),
    DonGiaNhap DECIMAL(18,0) NOT NULL CHECK (DonGiaNhap > 0),
    ThanhTien AS (CAST(SoLuong AS DECIMAL(18,0)) * DonGiaNhap) PERSISTED,
    PRIMARY KEY (MaPN, MaSP),
    CONSTRAINT FK_CTPN_PhieuNhap FOREIGN KEY (MaPN) REFERENCES PhieuNhap(MaPN) ON DELETE CASCADE,
    CONSTRAINT FK_CTPN_SanPham FOREIGN KEY (MaSP) REFERENCES SanPham(MaSP)
);
GO

-- =========================================================================
-- 3. THÊM DỮ LIỆU MẪU
-- =========================================================================

-- Nhân viên (2 nhân viên)
INSERT INTO NhanVien (HoTen, GioiTinh, NgaySinh, SoDienThoai, DiaChi, ChucVu) VALUES
(N'Nguyễn Văn An', N'Nam', '1995-05-12', '0901234567', N'123 Giải Phóng, Hà Nội', N'Quản lý cửa hàng'),
(N'Trần Thị Bình', N'Nữ', '2000-08-20', '0912345678', N'45 Định Công, Hà Nội', N'Nhân viên bán hàng');
GO

-- Tài khoản (2 tài khoản: admin và nhanvien)
INSERT INTO TaiKhoan (TenDangNhap, MatKhau, VaiTro, MaNV) VALUES
('admin', '123456', 'admin', 1),
('nhanvien', '123456', 'nhanvien', 2);
GO

-- Khách hàng (3 khách hàng)
INSERT INTO KhachHang (HoTen, SoDienThoai, Email, DiaChi) VALUES
(N'Lê Hoàng Nam', '0987654321', 'namlh@gmail.com', N'88 Cầu Giấy, Hà Nội'),
(N'Phạm Minh Thu', '0977112233', 'thupm@gmail.com', N'12 Nguyễn Trãi, Hà Nội'),
(N'Đỗ Quang Huy', '0966554433', 'huydq@gmail.com', N'56 Láng Hạ, Hà Nội');
GO

-- Nhà cung cấp (2 nhà cung cấp)
INSERT INTO NhaCungCap (TenNCC, SoDienThoai, DiaChi) VALUES
(N'Công ty Phân phối FPT Trading', '02473008888', N'Khu CNC Hòa Lạc, Hà Nội'),
(N'Công ty TNHH Thế Giới Số Digiworld', '02839290059', N'Quận 1, TP. Hồ Chí Minh');
GO

-- Hãng điện thoại (4 hãng)
INSERT INTO HangDienThoai (TenHang) VALUES
(N'Apple'),
(N'Samsung'),
(N'Xiaomi'),
(N'OPPO');
GO

-- Sản phẩm (6 sản phẩm)
INSERT INTO SanPham (TenSP, MaHang, MauSac, DungLuong, GiaBan, SoLuongTon, BaoHanh, MoTa) VALUES
(N'iPhone 16 Pro Max', 1, N'Titan Sa Mạc', N'256GB', 33990000, 15, 12, N'Chip A18 Pro, màn hình 6.9 inch Super Retina XDR'),
(N'iPhone 15', 1, N'Hồng', N'128GB', 19490000, 20, 12, N'Dynamic Island, camera chính 48MP, cổng USB-C'),
(N'Samsung Galaxy S24 Ultra', 2, N'Xám Titan', N'512GB', 29990000, 12, 12, N'Tích hợp Galaxy AI, bút S-Pen, chip Snapdragon 8 Gen 3'),
(N'Samsung Galaxy A55 5G', 2, N'Xanh Iceblue', N'128GB', 9490000, 25, 12, N'Khung kim loại, kháng nước IP67, pin 5000mAh'),
(N'Xiaomi 14T Pro', 3, N'Đen Titan', N'512GB', 16990000, 18, 24, N'Ống kính Leica, sạc nhanh HyperCharge 120W'),
(N'OPPO Reno12 5G', 4, N'Bạc Vũ Trụ', N'256GB', 12490000, 10, 12, N'Thiết kế mỏng nhẹ, tính năng xóa vật thể AI');
GO

-- Dữ liệu mẫu Hóa đơn & Chi tiết hóa đơn (Để test chức năng xem hóa đơn & thống kê ngay)
INSERT INTO HoaDon (NgayLap, MaNV, MaKH, TongTien) VALUES
(DATEADD(DAY, -2, GETDATE()), 2, 1, 53480000),
(GETDATE(), 2, 2, 29990000);
GO

INSERT INTO ChiTietHoaDon (MaHD, MaSP, SoLuong, DonGia) VALUES
(1, 1, 1, 33990000),
(1, 2, 1, 19490000),
(2, 3, 1, 29990000);
GO

-- Dữ liệu mẫu Phiếu nhập & Chi tiết phiếu nhập
INSERT INTO PhieuNhap (NgayNhap, MaNCC, MaNV, TongTien) VALUES
(DATEADD(DAY, -5, GETDATE()), 1, 1, 150000000);
GO

INSERT INTO ChiTietPhieuNhap (MaPN, MaSP, SoLuong, DonGiaNhap) VALUES
(1, 1, 5, 30000000);
GO

PRINT N'Khởi tạo CSDL QuanLyBanDienThoai thành công!';
GO
