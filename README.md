# ZNode cho web cũ (V2Board / v2b-zic / ZicBoard)

ZNode lõi Rust, bản chạy với web cũ. Web không phải sửa gì. Kho này chứa trình cài và gói đã build.

> **Bản thử.** Đã thử cài, nâng cấp, quay về và gỡ trên máy ảo Linux ARM. Nên cài một VPS ít khách trước, theo dõi khoảng một ngày rồi mới làm các máy còn lại.
>
> VPS dùng **zboard** thì không dùng bản này.

## Cài

Cần VPS Linux dùng systemd (Intel/AMD hoặc ARM), chạy bằng root.

**VPS mới** (đổi tên miền và ID node; trình cài sẽ hỏi khoá kết nối node `server_token`):

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/AZZ-vopp/v2noderust/main/install.sh) --api-host https://ten-mien-web --node-id 12
```

Nhiều node thì ghi `--node-id 12,13`.

**VPS đang chạy v2node** (tự lấy web, node và khoá từ `/etc/v2node/config.json`):

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/AZZ-vopp/v2noderust/main/install.sh)
```

Bản mới được chạy thử ở cổng phụ trước. Không đạt thì dịch vụ đang chạy vẫn như cũ. Lúc chuyển từ v2node sang, khách phải nối lại một lần.

## Dùng

| Việc | Lệnh |
|---|---|
| Xem tình trạng | `znode status` |
| Xem nhật ký | `znode log` |
| Tự kiểm tra | `znode check` |
| Cập nhật | chạy lại lệnh cài, không cần tham số |
| Về bản ZNode trước | `znode rollback` |
| Gỡ, bật lại v2node cũ | `znode uninstall` |

`znode update` cố ý không dùng được ở bản này.

## Cần biết

- Một VPS chỉ theo một web; các node phải cùng địa chỉ web và cùng khoá.
- Lô lưu lượng không rõ web đã nhận chưa thì được cất riêng, không tự gửi lại, để khách không bị tính hai lần. `znode status` báo số lô. Chắc chắn web chưa nhận thì gửi bằng `znode traffic resend --all`.
- Chưa hỗ trợ node đặt ECH kiểu `custom`.
- Không có Terminal, ra lệnh từ xa và cảnh báo Telegram, vì web cũ không có chỗ nhận.

Lõi dựa trên [Duyvj/v2node](https://github.com/Duyvj/v2node) và xray-core, giấy phép MPL 2.0 (xem `LICENSE`).
