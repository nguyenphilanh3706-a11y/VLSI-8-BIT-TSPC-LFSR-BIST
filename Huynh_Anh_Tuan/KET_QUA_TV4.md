# Kết quả TV4 – Lõi PRNG/LFSR 8 bit và kiểm chứng toán học

Huỳnh Anh Tuấn (TV4). Cập nhật 12/12/2026. Trang này tóm tắt kết quả; số liệu đầy đủ ở [docs/4_ket_qua.md](docs/4_ket_qua.md) và [docs/5_layout.md](docs/5_layout.md), cách dùng khối ở [HUONG_DAN_TV4.md](HUONG_DAN_TV4.md).

## Tiến độ theo kế hoạch nhóm

| Tuần | Việc của TV4 | Trạng thái |
|---|---|---|
| 1 | Golden model, bảng giá trị chuẩn | **Xong** (MATLAB) |
| 2 | Ghép MS_LFSR_8bit, TSPC_LFSR_8bit; so khớp golden model; dạng sóng; bảng định thời MS và TSPC | **Xong**: TSPC dùng flip-flop TV2, MS dùng flip-flop TV1; thêm PVT 81 điểm |
| 3 | Layout dải LFSR 8 bit (pitch-matching), DRC/LVS | **Xong**: DRC 0 lỗi, LVS khớp, trích RC ra `av_extracted`, hậu layout PASS |
| 4 | Phần viết Chương 1 + Chương 4 | **Xong**: [`report1,4.docx`](report1,4.docx) |

**Trạng thái phần TV4: Hoàn thành.** Mọi số liệu đo bằng ADE L trong Virtuoso (testbench schematic, trước layout và sau layout qua view config), cùng cách với các thành viên khác.

## Golden model (MATLAB)

| Kiểm tra | Kết quả |
|---|---|
| P(x) = 1 + x + x⁶ + x⁷ + x⁸, seed 0x01 | chu kỳ **255**, không qua 0x00; T²⁵⁵ = I, T⁸⁵, T⁵¹, T¹⁵ ≠ I ⇒ đa thức nguyên thủy |
| Golomb trên Q7 | cân bằng 128/127; phân bố run đúng; tự tương quan hai mức (255 / −1) |
| CFSR từ 0x00 | **256** trạng thái |
| LT-RTPG k = 2 | số bit lật −50,0 % (4,016 → 2,008 mỗi chu kỳ), 101 vector khác nhau |
| MISR tham khảo (CUT cộng 4 bit) | chữ ký đúng 0xDE (LP = 0), 0x79 (LP = 1); phát hiện 10/10 lỗi stuck-at ở ngõ ra |

## Kiểm chứng ADE L trước layout (500 MHz, 300 chu kỳ)

**21/21 lần chạy PASS 301/301** (7 mạch × NN, SS, FF): phần cứng khớp golden model ở từng chu kỳ.

| NN, 27 °C | Transistor | Trễ CLK→Q | P_DUT (logic) | P mạng clock | P_DUT + P_clock | f_max NN / SS |
|---|---:|---:|---:|---:|---:|---:|
| MS_LFSR_8bit (cell TV1, 26T/FF) | 234 | 126,4 ps | 58,6 µW | 16,3 µW | 74,8 µW | 4,17 / 2,94 GHz |
| **TSPC_LFSR_8bit (cell TV2, 15T/FF)** | **144** | **132,8 ps** | **37,9 µW** | **22,2 µW** | **60,1 µW** | **5,26 / 3,85 GHz** |
| TSPC so với MS | **−38,5 %** | +5,1 % | **−35,3 %** | +36,5 % | **−19,7 %** | **×1,26 / ×1,31** |
| TSPC_CFSR_8bit (CFSR_FB_OPT3 của TV3) | 156 | 120,3 ps | 38,8 µW | 22,2 µW | 61,0 µW | 5,00 / 3,57 GHz |
| LFSR + LT_RTPG, LP = 0 → 1 | 144 + 362 | 229,4 → 200,4 ps | 109,6 → 104,6 µW | 39,1 µW | – | 3,85 → 4,17 / 2,78 → 2,94 GHz |

P mạng clock của MS gồm cả inverter tạo CLKB nằm trong khối (`tb_MS_LFSR_ck`).

- **PVT** (3 corner × VDD 0,8/1,0/1,2 V × 0/27/125 °C): **81/81 điểm PASS 301/301** (MS, TSPC trước layout, TSPC sau layout). Trễ xấu nhất ở SS, 0,8 V, 125 °C: MS 420,1 ps, TSPC 437,4 ps, TSPC sau layout 758,7 ps.
- **LT-RTPG bật:** công suất tải ngõ vào CUT 7,03 → 4,10 µW (**−41,7 %**).
- **Tải clock:** 32 cổng MOS nối clock (TSPC) so với 66 (MS), không cần CLKB; nhưng công suất mạng clock của TSPC cao hơn 36,5 % vì MOS nối clock của cell TV2 rộng 240–480 nm (cổng truyền TV1 chỉ 120 nm).
- **Sườn clock:** TSPC đúng tới 200 ps, sai từ 300 ps; MS của TV1 đúng tới 1000 ps.
- **Khối hồi tiếp CFSR:** trong 4 khối của TV3 gắn vào thanh ghi TSPC, CFSR_FB_OPT3 (36T) ít transistor nhất, P_DUT thấp nhất (−5,2 % so với CFSR_FB) và f_max cao nhất (5,00 GHz NN; 4,17 GHz với `av_extracted` của khối, +16,7 % so với CFSR_FB).

![ADE L tb_TSPC_LFSR_8bit NN](docs/images/ade/ade_TSPC_LFSR.png)

## Layout và hậu layout (Assura, gpdk090; ADE L với `av_extracted`)

| Sau layout, NN, 500 MHz | Diện tích dải | Trễ CLK→Q | P_DUT + P_clock | f_max NN / SS |
|---|---:|---:|---:|---:|
| MS_LFSR_8bit (cell con layout TV1) | 485,87 µm² | 448,3 ps | 208,3 µW | 1,32 / 0,93 GHz |
| **TSPC_LFSR_8bit (layout flip-flop TV2)** | **218,10 µm²** | **233,9 ps** | **100,1 µW** | **2,63 / 1,85 GHz** |
| TSPC so với MS | **−55,1 %** | **−47,8 %** | **−52,0 %** | **×2,0 / ×2,0** |

- Cả hai dải: một hàng cao 2,76 µm theo khuôn cell TV3, **DRC 0 lỗi, LVS khớp**, trích RC, hậu layout **PASS 301/301** ở NN, SS, FF.
- Diện tích cell một flip-flop: 23,96 µm² (TSPC_DFF_R) so với 44,71 µm² (4 NOR + 4 TG + INV_QB của TV1), **−46,4 %**. Dải MS còn thêm 64 cell FILL2 (95,4 µm²) để kéo chân cổng truyền ra ngoài.
- Sau layout, f_max của cả hai giới hạn bởi đường hồi tiếp Q0 → XOR → D0 chạy dọc hàng: dây Q0 dài 62 µm ở TSPC, 151 µm ở MS (dải MS dài 176 µm). MS chậm đi nhiều hơn (trễ ×3,5 so với ×1,8 của TSPC) vì cổng truyền 120 nm và NOR của TV1 phải kéo các dây dài này.

![f_max sau layout](docs/images/ade/bd_fmax_sau_layout.png)

### Dải TSPC_CFSR_8bit và LT_RTPG_8bit

| Dải | Kích thước | DRC / LVS | Hậu layout NN / SS / FF |
|---|---|---|---|
| TSPC_CFSR_8bit (CFSR_FB_OPT3 của TV3) | 84,02 × 2,76 µm = 231,9 µm² | 0 lỗi / khớp | PASS 301/301 cả 3 corner; trễ 205,6 / 291,1 / 160,3 ps; P_DUT NN 63,7 µW, P_clock 37,7 µW |
| LT_RTPG_8bit (sau TSPC_LFSR_8bit) | 169,88 × 2,76 µm = 468,9 µm² | 0 lỗi / khớp | LP = 1: PASS, trễ 279,1 / 397,6 / 216,3 ps; LP = 0: PASS, trễ 351,7 / 495,1 / 275,0 ps |

- f_max dải CFSR sau layout: **2,27 GHz** (NN), **1,59 GHz** (SS), trên mục tiêu 1,2–1,5 GHz.
- f_max khối sinh mẫu LFSR + LT_RTPG sau layout: **2,27 GHz** (NN) và **1,61 GHz** (SS), cả LP = 0 và LP = 1: đạt cả dải mục tiêu 1,2–1,5 GHz ở mọi corner.
- LT-RTPG sau layout, LP = 1 so với LP = 0: công suất tải CUT 8,30 → 4,60 µW (**−44,6 %** ở NN).
- Mỗi dải TSPC có nhánh đệm clock riêng (`tb_LT_RTPG_clk2`), giữ sườn clock trong giới hạn của TSPC.
- Chi tiết: [docs/5_layout.md, mục 5.6](docs/5_layout.md#56-dải-tspc_cfsr_8bit-và-lt_rtpg_8bit-04122026).

## Kết luận cho báo cáo

1. Golden model chứng minh đại số P(x) nguyên thủy và chuỗi đạt Golomb; phần cứng khớp golden model ở mọi chu kỳ, mọi corner, trước và sau layout, và ở cả 81 điểm PVT.
2. So với MS của TV1 (cùng điều kiện, trước layout): TSPC ít hơn 38,5 % transistor (−42,3 % mỗi flip-flop, mục tiêu nhóm ≥ 45 %), tổng công suất −19,7 %, f_max cao hơn 26–31 %; trễ gần ngang (+5,1 %). Công suất mạng clock của TSPC cao hơn 36,5 %, nên mục tiêu giảm công suất clock **không đạt** với kích thước cell TV2 hiện tại.
3. Sau layout (cả hai dùng layout flip-flop thật), TSPC đạt 233,9 ps, 100,1 µW, 2,63 GHz, 218,10 µm²: so với MS của TV1, diện tích −55,1 %, trễ −47,8 %, công suất −52,0 %, f_max gấp 2 lần ở NN và SS.
4. Giới hạn của TSPC: cần sườn clock ≤ 200 ps.

## File chính

| Nội dung | File |
|---|---|
| Golden model | [`golden_model/lfsr_golden_tv4.m`](golden_model/lfsr_golden_tv4.m), kết quả [`golden_model/out/`](golden_model/out/) |
| Netlist khối | [`blocks/`](blocks/), cell của TV4 [`cells/`](cells/), bản sao TV1/TV2/TV3 [`depend/`](depend/) |
| Đo bằng ADE L, số liệu | [`ade/`](ade/), [`ade/so_lieu/TONG_HOP.md`](ade/so_lieu/TONG_HOP.md) |
| Ảnh ADE L, ViVA | [`docs/images/ade/`](docs/images/ade/) |
| Layout | [`layout/`](layout/), ảnh Virtuoso trong [docs/5_layout.md](docs/5_layout.md) |
| Thư viện Virtuoso | [`cadence/`](cadence/README.md) |
