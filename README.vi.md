# LoomCursor

*[English](README.md)*

Plugin Claude Code cho kiến trúc sư và dân BIM dùng Windows. Claude điều khiển Revit và các phần mềm BIM khác bằng chuột và bàn phím thật của bạn, phối hợp với pyRevit AI Agent.

![Hộp thoại xin phép](docs/dialog.png)

Dùng cho những việc API không làm được: lưu, sync, xuất file, in, cửa sổ add-in, hộp thoại đang chặn Revit, phần mềm không có API, và những việc làm bằng tay sẽ đẹp hơn, ví dụ chỉnh tag trên sheet.

> **Tình trạng:** các bài tự kiểm tra đều đạt, nhưng plugin chưa được thử trên dự án Revit thật. Hãy bắt đầu với một bản copy của model.

## Cách hoạt động

1. **Claude chia việc.** Việc nào pyRevit Agent, API hoặc lệnh làm tốt thì dùng cách đó. Chỉ phần còn lại mới dùng chuột.
2. **Hộp thoại xin phép một lần.** Nó ghi rõ phần mềm nào, lý do, những gì sẽ thay đổi và mất bao lâu.
3. **Claude làm từng bước nhỏ:** chụp màn hình, xem ảnh, click hoặc gõ, rồi chụp lại. Viền xanh quanh màn hình cho biết máy đang được dùng.
4. **Claude kiểm tra kết quả,** báo lại đã làm gì, rồi trả máy cho bạn.

## Hộp thoại xin phép

| Bạn làm gì | Kết quả |
|---|---|
| Không bấm gì trong 5 giây | **Tính là đồng ý,** để công việc vẫn chạy khi bạn vắng mặt |
| Bấm **Show steps** | Ngừng đếm để bạn đọc. Sau 9 phút không chọn thì tính là từ chối |
| Bấm **Allow** | Bắt đầu chạy |
| Bấm **Don't allow** | Claude không dùng chuột |

## Tạm dừng và dừng hẳn

- **Tạm dừng:** chạm nhẹ vào chuột. Nó làm tiếp khi không ai chạm vào máy trong 5 giây.
- **Dừng hẳn:** chạm chuột, rồi nhắn Claude dừng trong chat. Claude có thể chỉ đọc được tin sau khi xong bước đang chạy. Muốn ngắt ngay, nhấn **Esc** trong Claude Code.

## Ai làm việc gì trong Revit

| pyRevit Agent | LoomCursor |
|---|---|
| Đọc và kiểm tra model | Lưu, sync, xuất file, in |
| Tạo và sửa cấu kiện, view, sheet, schedule | Dùng cửa sổ add-in không có API |
| Mở đúng view, chọn, zoom | Trả lời hộp thoại đang chặn Revit |
| Kiểm tra kết quả trong model | Căn tag, dim, text bằng mắt |

LoomCursor vẫn chạy khi không có pyRevit, nhưng khi đó mọi việc đều làm bằng chuột nên chậm hơn và kém chính xác hơn.

## Cài đặt

Bạn cần:
- Windows 10 hoặc 11
- Claude Code chạy trên chính máy đó
- PowerShell 7: `winget install Microsoft.PowerShell`
- Nếu làm Revit, nên có thêm pyRevit MCP server đã kết nối với Claude Code

Gõ trong Claude Code:

```
/plugin marketplace add huunhan2261/loomcursor
/plugin install loomcursor@loomcursor
```

## Thử lần đầu

1. Mở một **bản copy** của dự án Revit. Không dùng model đang nối với file central.
2. Yêu cầu: "Trên sheet A-101, căn thẳng các tag cửa, rồi xuất sheet ra PDF vào thư mục Documents."
3. Ngồi tại máy. Bấm **Show steps** trong hộp thoại, đọc, rồi bấm **Allow**.
4. Chạm chuột một lần để xem nó tạm dừng thế nào.
5. Kiểm tra lại sheet và file PDF.

## Ví dụ

- **Revit:** "Tìm cửa chưa có tag trên sheet A-101, thêm tag, căn cho đẹp rồi xuất sheet ra PDF."
- **Add-in không có API:** "Mở cửa sổ xuất file của add-in, chọn các thiết lập theo danh sách này rồi chạy."
- **AutoCAD:** "Mở 5 bản vẽ này và chạy add-in dọn dẹp trên bản copy của từng file."
- **Navisworks:** "Lưu ảnh của từng viewpoint đã lưu."

Bình thường Claude tự dùng plugin khi cần. Bạn cũng có thể gõ `/loomcursor:take-the-mouse`.

## Cần biết trước khi dùng

- **Có thể không ai kiểm tra trước khi công việc chạy,** vì hộp thoại tự Allow. Claude được dặn chỉ sync, ghi đè, xóa hoặc gửi khi bạn đã yêu cầu trong chat. Đây là lời dặn, không phải khóa.
- **Làm trên bản copy** với file quan trọng. Claude có thể nhìn nhầm màn hình.
- **Ảnh chụp màn hình được gửi tới Anthropic,** giống như nội dung chat. Ảnh chụp toàn bộ màn hình chính, nên hãy đóng các cửa sổ riêng tư và cân nhắc với dự án bảo mật. Script vẫn chụp được màn hình ngay cả khi chưa được phép.
- **Chỉ click và gõ trong phần mềm có tên trong hộp thoại,** và từ chối các terminal, trình soạn code phổ biến. Các ứng dụng từ Microsoft Store dùng chung một tiến trình (`ApplicationFrameHost`), nên cho phép một ứng dụng là cho phép cả những ứng dụng còn lại.
- **Giấy phép là hàng rào, không phải ổ khóa.** Claude có thể chạy lệnh khác trên máy bằng quyền của bạn. Hãy giữ phần hỏi quyền của Claude Code luôn bật.
- **Giấy phép có thời hạn:** gấp ba lần thời gian ước tính, ít nhất 30 phút. Các bước đang chạy sẽ được làm xong, sau đó hộp thoại hiện lại.
- Claude được dặn không bao giờ gõ mật khẩu, đăng nhập hoặc trả lời thông báo bảo mật.

## Khi nào không nên dùng

- Sửa hàng trăm cấu kiện, hoặc việc cần tọa độ chính xác: dùng pyRevit.
- Trang web, hoặc quay video.
- Khi bạn đang cần dùng máy: cả máy chỉ có một con chuột.

## Khi gặp trục trặc

| Hiện tượng | Nguyên nhân và cách xử lý |
|---|---|
| Click không ăn | Phần mềm đang chạy bằng quyền Administrator nên Windows chặn. Hãy mở lại theo cách bình thường |
| Chờ mãi không chạy | Có người đang chạm chuột hoặc bàn phím. Nó bắt đầu sau 5 giây máy yên, và bỏ cuộc sau 8 phút |
| Dừng khi bạn vắng mặt | Máy bị khóa hoặc ngủ. Hãy tắt chế độ này khi có việc dài |
| pyRevit báo bận | Revit còn hộp thoại hoặc lệnh đang mở. Đóng lại, hoặc nhờ Claude đóng |
| Không thấy cửa sổ | Plugin chỉ dùng màn hình chính. Hãy kéo cửa sổ sang đó |
| Không tìm thấy `pwsh` | Chưa cài PowerShell 7, xem mục Cài đặt |

## Tự kiểm tra

`pwsh -File tests/test.ps1` chạy xong trong chưa đến một phút. Con trỏ không di chuyển. Một hộp thoại thử hiện ra vài giây: đừng bấm gì vào đó.
