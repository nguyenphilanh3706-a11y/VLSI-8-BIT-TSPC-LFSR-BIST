# ve_dep — sinh lại symbol + schematic thư viện tv4

Các schematic/symbol trong `cadence/tv4` được vẽ tự động bằng bộ script này (không vẽ tay):
cổng logic dùng ký hiệu chuẩn (INV, NAND/AND, NOR, TG, MUX), khối dùng hình chữ nhật;
dây đi theo hàng/kênh, đủ dây nguồn, dây tín hiệu, chân vào/ra; testbench có nguồn, clock, tải.

| File | Việc |
|---|---|
| `symdef.py` | hình dạng symbol (kiểu symbol của TV3) |
| `cells.py` | đọc netlist `.scs` gốc trong repo, xếp instance thành hàng cho từng cell và 3 testbench |
| `router.py` | đi dây (ray nguồn, kênh, nhảy kênh), gộp dây trùng, tránh giao 4 nhánh, kiểm tra hình học |
| `emit_skill.py` | xuất `ve_dep.il` (SKILL) |
| `preview.py`, `run.py` | vẽ thử bằng matplotlib vào `prev/` và chạy kiểm tra |
| `xuat_anh.il`, `cat_anh.py` | xuất ảnh từ cửa sổ Virtuoso (nền đen, tắt lưới) rồi cắt vừa nội dung, dùng cho ảnh trong `docs/images` |
| `netcmp.py` | so netlist Virtuoso với netlist gốc (so đồ thị, không phụ thuộc tên net) |
| `pins.txt` | vị trí chân của symbol gpdk090, analogLib và cell TV2/TV3 (dò từ Virtuoso) |

Cách chạy:

```
python3 run.py                       # kiểm tra + ảnh xem trước
python3 emit_skill.py ve_dep.il      # sinh SKILL (ONLY_TB=DO: 3 testbench do tre tb_DO_TRE_LFSR, tb_DO_TRE_LT, tb_DO_TRE_CFSR; ONLY_TB=DOC: chi tb_DO_TRE_CFSR)
# trong CIW:  load("ve_dep.il")      # cần thư viện TV3_NEW (TV3_CELLS) và TV2_NEW (TV2_TSPC) để chép cell của TV2, TV3
python3 netcmp.py <thu_muc_netlist_virtuoso> <repo>
```

Kết quả lần chạy hiện tại: schCheck 0 lỗi, 0 cảnh báo cho 15 cell của TV4 và 3 testbench;
netlist của mọi cell khớp netlist gốc; testbench giữ nguyên nguồn, tham số và tên net (CLK, RST, Q0–Q7, V0–V7, ...).
