-- ======================================================
-- SCRIPT THỰC THI TUẦN TỰ TẤT CẢ CÁC FILE CẤU TRÚC
-- ======================================================

START TRANSACTION;

-- Hiển thị thông báo bắt đầu
SELECT NOW() AS start_time, 'Bắt đầu thực thi cấu trúc database' AS message;

-- ======================================================
-- [0]_CleanUp.sql - Xóa các đối tượng cũ
-- ======================================================
SELECT 'Executing [0]_CleanUp.sql - Cleanup old objects' AS current_file;

-- Chèn toàn bộ nội dung file [0]_CleanUp.sql vào đây
\i 'd:/ReactJS/sm_tp/Database/Structure/[0]_CleanUp.sql'

-- ======================================================
-- [1]_Enum_Type.sql - Tạo các kiểu enum
-- ======================================================
SELECT 'Executing [1]_Enum_Type.sql - Create enum types' AS current_file;

\i 'd:/ReactJS/sm_tp/Database/Structure/[1]_Enum_Type.sql'

-- ======================================================
-- [1.1]_Security_Auth.sql - Bảo mật và xác thực (bổ sung)
-- ======================================================
SELECT 'Executing [1.1]_Security_Auth.sql - Security and authentication' AS current_file;

\i 'd:/ReactJS/sm_tp/Database/Structure/[1.1]_Security_Auth.sql'

-- ======================================================
-- [1.5]_System_Config.sql - Cấu hình hệ thống (bổ sung)
-- ======================================================
SELECT 'Executing [1.5]_System_Config.sql - System configuration' AS current_file;

\i 'd:/ReactJS/sm_tp/Database/Structure/[1.5]_System_Config.sql'

-- ======================================================
-- [2]_User_Role.sql - Người dùng và vai trò
-- ======================================================
SELECT 'Executing [2]_User_Role.sql - Users and roles' AS current_file;

\i 'd:/ReactJS/sm_tp/Database/Structure/[2]_User_Role.sql'

-- ======================================================
-- [3]_Product.sql - Sản phẩm và danh mục
-- ======================================================
SELECT 'Executing [3]_Product.sql - Products and categories' AS current_file;

\i 'd:/ReactJS/sm_tp/Database/Structure/[3]_Product.sql'

-- ======================================================
-- [3.1]_Product_SEO.sql - SEO cho sản phẩm (bổ sung)
-- ======================================================
SELECT 'Executing [3.1]_Product_SEO.sql - Product SEO' AS current_file;

\i 'd:/ReactJS/sm_tp/Database/Structure/[3.1]_Product_SEO.sql'

-- ======================================================
-- [4]_Carts.sql - Giỏ hàng
-- ======================================================
SELECT 'Executing [4]_Carts.sql - Shopping carts' AS current_file;

\i 'd:/ReactJS/sm_tp/Database/Structure/[4]_Carts.sql'

-- ======================================================
-- [5]_Orders_Payments.sql - Đơn hàng và thanh toán
-- ======================================================
SELECT 'Executing [5]_Orders_Payments.sql - Orders and payments' AS current_file;

\i 'd:/ReactJS/sm_tp/Database/Structure/[5]_Orders_Payments.sql'

-- ======================================================
-- [5.1]_Returns_Exchanges.sql - Đổi trả (bổ sung)
-- ======================================================
SELECT 'Executing [5.1]_Returns_Exchanges.sql - Returns and exchanges' AS current_file;

\i 'd:/ReactJS/sm_tp/Database/Structure/[5.1]_Returns_Exchanges.sql'

-- ======================================================
-- [6]_Shipping.sql - Vận chuyển
-- ======================================================
SELECT 'Executing [6]_Shipping.sql - Shipping' AS current_file;

\i 'd:/ReactJS/sm_tp/Database/Structure/[6]_Shipping.sql'

-- ======================================================
-- [7]_Inventory_Procurement.sql - Kho hàng và mua hàng
-- ======================================================
SELECT 'Executing [7]_Inventory_Procurement.sql - Inventory and procurement' AS current_file;

\i 'd:/ReactJS/sm_tp/Database/Structure/[7]_Inventory_Procurement.sql'

-- ======================================================
-- [8]_Customer_Engagement.sql - Tương tác khách hàng
-- ======================================================
SELECT 'Executing [8]_Customer_Engagement.sql - Customer engagement' AS current_file;

\i 'd:/ReactJS/sm_tp/Database/Structure/[8]_Customer_Engagement.sql'

-- ======================================================
-- [9]_Marketing_Sales.sql - Marketing và bán hàng
-- ======================================================
SELECT 'Executing [9]_Marketing_Sales.sql - Marketing and sales' AS current_file;

\i 'd:/ReactJS/sm_tp/Database/Structure/[9]_Marketing_Sales.sql'

-- ======================================================
-- [10]_ANALYTICS.sql - Phân tích dữ liệu
-- ======================================================
SELECT 'Executing [10]_ANALYTICS.sql - Data analytics' AS current_file;

\i 'd:/ReactJS/sm_tp/Database/Structure/[10]_ANALYTICS.sql'

-- ======================================================
-- [11]_Search_Support.sql - Hỗ trợ tìm kiếm
-- ======================================================
SELECT 'Executing [11]_Search_Support.sql - Search support' AS current_file;

\i 'd:/ReactJS/sm_tp/Database/Structure/[11]_Search_Support.sql'

-- ======================================================
-- [12]_Trigger_Functions.sql - Hàm trigger
-- ======================================================
SELECT 'Executing [12]_Trigger_Functions.sql - Trigger functions' AS current_file;

\i 'd:/ReactJS/sm_tp/Database/Structure/[12]_Trigger_Functions.sql'

-- ======================================================
-- [13]_Trigger_Link.sql - Liên kết trigger
-- ======================================================
SELECT 'Executing [13]_Trigger_Link.sql - Trigger links' AS current_file;

\i 'd:/ReactJS/sm_tp/Database/Structure/[13]_Trigger_Link.sql'

-- ======================================================
-- [14]_Index_Add.sql - Thêm chỉ mục
-- ======================================================
SELECT 'Executing [14]_Index_Add.sql - Add indexes' AS current_file;

\i 'd:/ReactJS/sm_tp/Database/Structure/[14]_Index_Add.sql'

-- ======================================================
-- [15]_Localization.sql - Hỗ trợ đa ngôn ngữ (bổ sung)
-- ======================================================
SELECT 'Executing [15]_Localization.sql - Localization support' AS current_file;

\i 'd:/ReactJS/sm_tp/Database/Structure/[15]_Localization.sql'

-- ======================================================
-- [15.5]_Cache_System.sql - Hệ thống cache (bổ sung)
-- ======================================================
SELECT 'Executing [15.5]_Cache_System.sql - Caching system' AS current_file;

\i 'd:/ReactJS/sm_tp/Database/Structure/[15.5]_Cache_System.sql'

-- Hiển thị thông báo kết thúc
SELECT NOW() AS end_time, 'Hoàn tất thực thi cấu trúc database' AS message;

COMMIT;

-- Hiển thị thông báo kết quả
SELECT 'Cấu trúc database đã được tạo thành công. Tiếp theo, bạn có thể nhập dữ liệu mẫu.' AS next_step;