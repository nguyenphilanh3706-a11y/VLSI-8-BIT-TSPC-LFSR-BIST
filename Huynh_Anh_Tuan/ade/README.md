# ade/ – Đo bằng ADE L

Cách dùng đầy đủ: [docs/3_mo_phong.md](../docs/3_mo_phong.md). Kết quả: [`so_lieu/TONG_HOP.md`](so_lieu/TONG_HOP.md).

| File / thư mục | Nội dung |
|---|---|
| `tv4_ade.il` | hàm cho cột Outputs của ADE L (so với golden model, trễ CLK→Q, công suất 3 nguồn), chạy OCEAN, quét f_max |
| `gen_exp.py`, `exp/` | sinh và chứa bảng giá trị mong đợi (từ `golden_model/out/`) |
| `luu_tin_hieu.scs`, `luu_tin_hieu_lt.scs` | file thêm vào Model Libraries: lưu dòng 3 nguồn và các nút CLK, RST, Q, V |
| `batch/` | file OCEAN: 500 MHz trước/sau layout, so sánh CFSR, f_max, PVT, sườn clock |
| `so_lieu/`, `tong_hop.py` | CSV của từng lượt chạy và bảng gộp `TONG_HOP.md` |
| `sau_layout/` | `rcx_dfii.sh` (Assura LVS + RCX ra `av_extracted`), `tv4_cfg.il` (view config sau layout) |
| `anh/` | chụp ảnh ADE L / ViVA (`chup_anh.sh`, `tv4_anh.il`, `ds_anh.txt`), vẽ đồ thị quét (`tv4_bieu_do.il`, `ve_bieu_do.sh`), cắt vùng đồ thị (`cat_vung_do_thi.py`) |

Đường dẫn trong các file `.il`, `.sh` là của máy ảo TV4 (`/home/buet/...`, thư mục chia sẻ `/mnt/hgfs/cadence-work`); đổi lại nếu chạy ở máy khác.
