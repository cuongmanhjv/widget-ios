# 4Wins iOS (MVP v1.0)

Ứng dụng iOS SwiftUI phát triển bản thân theo khung **Jun Yuh's 4 Daily Wins** kết hợp giao diện Dark-Heatmap trực quan và **Dynamic Lock Screen Wallpaper** qua Apple Shortcuts.

## Tính năng bản v1.0
- **In-App (HabitKit Style):** 4 thẻ trụ cột (Mental, Physical, Spiritual, Accountability) với Dot-Heatmap 18 tuần, lưới 5 ngày gần nhất, Nhật ký Trách nhiệm cuối ngày, lịch tháng tương tác, hỗ trợ song ngữ **VI / EN** và Haptic Feedback.
- **Lock Screen Studio:** 3 bố cục hình nền khóa (*4 Wins + Year Progress*, *4 Wins + Dot Heatmap*, *Minimalist Focus & Calendar*), chọn ảnh nền từ thư viện Ảnh trên iPhone, thanh chỉnh Safe Zone dưới đồng hồ, lưu thẳng ảnh PNG `1179×2556` vào Photos.
- **Apple Shortcuts (`AppIntents`):** Cung cấp hành động `Get 4Wins Lock Screen Wallpaper` để tự động đổi hình nền khóa lúc 6h sáng và mỗi khi đóng app.

## Cách build miễn phí 0đ & cài lên iPhone từ Windows
1. Tạo 1 repository mới trên [GitHub](https://github.com/new) (ví dụ `4wins-ios`).
2. Push thư mục này lên GitHub (`git remote add origin ...` → `git push -u origin main`).
3. Vào tab **Actions** trên GitHub → đợi workflow `Build 4Wins iOS IPA` chạy xong (~2–3 phút) → tải Artifact `4Wins-iPhone-Sideloadly-IPA` và giải nén lấy file `4Wins-unsigned.ipa`.
4. Cắm dây iPhone vào laptop Windows → mở **Sideloadly** → kéo thả `4Wins-unsigned.ipa` → nhập Apple ID → bấm **Start**.
5. Trên iPhone: bật **Tin cậy** (Cài đặt → Cài đặt chung → Quản lý VPN & Thiết bị) và bật **Chế độ nhà phát triển** (Cài đặt → Quyền riêng tư & Bảo mật → Chế độ nhà phát triển).
