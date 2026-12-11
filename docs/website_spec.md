Website   
**Chia theo role, mỗi role có màn hình riêng hoặc chung với role khác, mỗi màn hình sẽ đề cập mục tham khảo về BR/code phần physical**   
**Theo role:**

- Hội viên  
- Lễ tân  
- Huấn luyện viên  
- Nhân viên bán hàng  
- Quản lý chi nhánh   
- Ban giám đốc   
1. **Hội viên:**  
- **Màn hình 1**: Hồ sơ (2.1.3, 2.1.9, code tại 3.3.3.7)   
+ Xem thông tin cá nhân, hạng hội viên, điểm Loyalty    
- **Màn hình 2**: Lịch tập (2.1.5, 2.1.6, 2.1.7, code tại 3.3.3.2 và 3.3.3.7)   
+ Xem lịch trống của HLV và đặt buổi PT  
+ Hủy lịch PT trước giờ tập, xem lịch sử tập luyện và lịch hẹn  
+ Đánh giá HLV từ 1-5 sau khi tập  
- **Màn hình 3:** Quét thẻ QR tại cửa vào/ra (2.1.5, code tại 3.3.3.1)    
+ “Quét” thẻ (chắc để người dùng input thông tin) khi vào/ra   
+ Khi vào, hệ thống kiểm tra ba điều kiện: hội viên có ít nhất một gói đang còn hạn, chi nhánh đang trong giờ mở cửa và hội viên không còn lượt tập nào chưa quét ra. \-\> đủ điều kiện, hệ thống ghi mã hội viên, mã chi nhánh, giờ vào và mã cửa quay, rồi mở cửa. Từ chối, lượt quét không được ghi vào lịch sử tập.  
+ Khi ra, quét lại và Hệ thống tìm lượt của hội viên đang để trống thời gian ra rồi cập nhật giờ ra vào dòng đó. Nếu không tìm thấy lượt đang mở, hệ thống báo lỗi, quên quét thì update thời gian ra \= thời gian đóng cửa   
2. **Lễ tân:**  
- **Màn hình 1:** Tra cứu/ cập nhật hồ sơ hội viên (2.1.3, 2.2.2, code tra cứu tại 3.3.3.7)   
+ Tra cứu theo mã hội viên, số điện thoại hoặc CCCD.   
- **Màn hình 2:** Hóa đơn gói dịch vụ  (2.1.4, 2.1.9, code tại 3.3.3.3)   
+ Chọn hội viên, chọn gói mua hoặc gia hạn, kiểm tra số tiền và xác nhận thanh toán.   
- **Màn hình 3:** Đặt lịch hộ hội viên (2.1.6, 2.2.2, code tại 3.3.3.2)   
+ Xem lịch trống, đặt và hủy hộ   
- **Màn hình 4:** Check check-in (2.1.5, 2.2.2, code tại 3.3.3.7)   
+ Xem danh sách hội viên đã vào chi nhánh trong ngày và lọc theo khung giờ.   
3. **Huấn luyện viên**  
- **Màn hình 1:** Lịch dạy (2.1.6, code tại 3.3.3.2)   
+ Xác nhận đã hoàn thành cho 1 lịch sau khi dạy   
- **Màn hình 2:** Hồ sơ (2.1.2, 2.1.7, code hoa hồng và lịch sử công tác tại 3.3.3.6, điểm đánh giá trung bình tại 3.3.3.7)   
+ Xem điểm review trung bình của các hội viên  
+ Chọn tháng để xem hoa hồng, xem lịch sử các chi nhánh đã làm việc   
4. **Nhân viên bán hàng:**   
- **Màn hình 1:** Sản phẩm và tồn kho (2.1.8, code tại 3.3.3.4)   
+ Tìm sản phẩm, xem giá và số lượng còn tại chi nhánh đang làm việc.   
- **Màn hình 2:** Hóa đơn sản phẩm (2.1.8, 2.1.9, code hóa đơn tại 3.3.3.3, code tra cứu và trừ tồn tại 3.3.3.4)   
+ Chọn hội viên, tìm sản phẩm, nhập số lượng từng món, xem thành tiền và xác nhận thanh toán. Khi bán thành công, hệ thống trừ tồn tại chi nhánh lập hóa đơn  
5. Quản lý chi nhánh   
- **Màn hình 1:** Tổng quan chi nhánh (2.1.1, 2.2.5, code tại 3.3.3.5)   
+ Xem doanh thu theo ngày, tháng, quý hoặc năm tại chi nhánh đang quản lý.   
+  Xem tỷ lệ lấp đầy theo khung giờ và danh sách gói tập, sản phẩm bán chạy tại chi nhánh đang quản lý.  
- **Màn hình 2:** Kho chi nhánh (2.1.1, 2.2.5, code tại 3.3.3.5)   
+ Xem báo cáo tồn từng sản phẩm. Chọn một sản phẩm để nhập thêm hàng hoặc điều chỉnh số lượng tồn (manual thay vì hệ thống)  
- **Màn hình 3:** Nhân viên/HLV (2.1.4, 2.1.5, 2.2.5, code tại 3.3.3.7)   
+ Khi chọn HLV, xem được số buổi đã dạy và điểm đánh giá    
- **Màn hình 4:** Hội viên (2.1.4, 2.1.5, 2.2.5, code tại 3.3.3.7)   
+ Xem hai danh sách hội viên sắp hết hạn gói và hội viên lâu chưa quay lại.   
- **Màn hình 5,6:** Hóa đơn (của lễ tân và nhân viên bán hàng) (2.1.4, 2.1.8, 2.1.9, code hóa đơn gói tại 3.3.3.3, hóa đơn sản phẩm tại 3.3.3.3 và 3.3.3.4)   
6. Ban giám đốc   
- **Màn hình 1:** Tổng quan hệ thống (2.1.1, 2.1.9, 2.2.6, code doanh thu và gói tại 3.3.3.5, tỷ lệ phân bổ hạng tại 3.3.3.7)   
+ Xem tổng doanh thu và so sánh 12 chi nhánh trong cùng kỳ  
+ Xem gói dịch vụ có doanh thu cao nhất trong 6 tháng gần nhất   
+ Xem tỷ lệ phân bổ hội viên theo hạng.   
- **Màn hình 2:** Nhân sự (2.1.2, 2.2.6, code điều chuyển và hoa hồng tại 3.3.3.6, cập nhật lương chưa có procedure)   
+ Cập nhật lương, điều chuyển và tính hoa hồng nhân viên   
+ Khi chọn chi nhánh mới cho HLV còn lịch ở trạng thái đã đặt, hệ thống chặn điều chuyển và hiển thị lý do  
+ Chọn tháng, xem hoa hồng theo HLV và theo chi nhánh. Đối chiếu hoa hồng giữa các chi nhánh. 


 