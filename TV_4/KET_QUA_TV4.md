# Kết quả TV4 – Lõi PRNG/LFSR 8 bit và kiểm chứng toán học

Huỳnh Anh Tuấn (TV4). Cập nhật 12/12/2026. Trang này tóm tắt kết quả; số liệu đầy đủ ở [docs/4_ket_qua.md](docs/4_ket_qua.md) và [docs/5_layout.md](docs/5_layout.md), cách dùng khối ở [HUONG_DAN_TV4.md](HUONG_DAN_TV4.md).

## Tiến độ theo kế hoạch nhóm

| Tuần | Việc của TV4 | Trạng thái |
|---|---|---|
| 1 | Golden model, bảng giá trị chuẩn | **Xong** (MATLAB) |
| 2 | Ghép MS_LFSR_8bit, TSPC_LFSR_8bit; so khớp golden model; dạng sóng; bảng định thời MS và TSPC | **Xong**: TSPC dùng flip-flop TV2 (bản tối ưu S_OPT/R_OPT từ 12/12/2026), MS dùng flip-flop TV1; thêm PVT 81 điểm |
| 3 | Layout dải LFSR 8 bit (pitch-matching), DRC/LVS | **Xong**: DRC 0 lỗi, LVS khớp, trích RC ra `av_extracted`, hậu layout PASS |
| 4 | Phần viết Chương 1 + Chương 4 | **Xong**: [`docs/report1,4.docx`](docs/report1%2C4.docx) |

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
| **TSPC_LFSR_8bit (TSPC_DFF_S_OPT/R_OPT của TV2, 15T/FF)** | **144** | **118,1 ps** | **42,5 µW** | **22,6 µW** | **65,1 µW** | **5,26 / 3,85 GHz** |
| TSPC so với MS | **−38,5 %** | **−6,6 %** | **−27,4 %** | +38,8 % | **−13,0 %** | **×1,26 / ×1,31** |
| TSPC_CFSR_8bit (V34 của TV3 + TSPC_DFF_R_OPT của TV2) | 155 | 126,2 ps | 45,5 µW | 22,6 µW | 68,1 µW | 4,00 / 2,78 GHz |
| LFSR + LT_RTPG, LP = 0 → 1 | 144 + 362 | 215,7 → 200,1 ps | 117,8 → 112,9 µW | 39,8 µW | – | 3,85 → 4,17 / 2,78 → 3,03 GHz |

P mạng clock của MS gồm cả inverter tạo CLKB nằm trong khối (`tb_MS_LFSR_ck`).

- **PVT** (3 corner × VDD 0,8/1,0/1,2 V × 0/27/125 °C): **81/81 điểm PASS 301/301** (MS, TSPC trước layout, TSPC sau layout). Trễ xấu nhất ở SS, 0,8 V, 125 °C: MS 420,1 ps, TSPC 396,6 ps, TSPC sau layout 711,1 ps.
- **Trễ theo chuẩn nhóm** ([Delay_Q](Delay_Q/README.md): CLK sườn 50 ps, tải 10 fF, mốc 50 %): t_pcq NN / SS của LFSR 86,1 / 120,4 ps, của TSPC_CFSR_8bit (V34 + R_OPT) 95,2 / 133,6 ps; t_ccq ở FF 48,1 / 50,6 ps.
- **LT-RTPG bật:** công suất tải ngõ vào CUT 7,00 → 4,09 µW (**−41,6 %**).
- **Tải clock:** 32 cổng MOS nối clock (TSPC) so với 66 (MS), không cần CLKB; nhưng công suất mạng clock của TSPC cao hơn 38,8 % vì MOS nối clock của cell TV2 rộng 290–480 nm (cổng truyền TV1 chỉ 120 nm).
- **Sườn clock:** TSPC đúng tới 200 ps, sai từ 300 ps; MS của TV1 đúng tới 1000 ps.
- **Flip-flop tối ưu của TV2 (từ 12/12/2026):** TSPC_LFSR_8bit (FF0 `TSPC_DFF_S_OPT`, FF1–FF7 `TSPC_DFF_R_OPT`) và LT_RTPG_8bit (8 `TSPC_DFF_R_OPT`), đồng bộ với TV2, TV3, TV5. So với bản dùng TSPC_DFF_S/R gốc: trễ CLK→Q −11,1 % (132,8 → 118,1 ps), trễ chuẩn nhóm −17,0 %, nhưng P_DUT + P_clock +8,3 % (60,1 → 65,1 µW); f_max trước layout không đổi. Bản cũ lưu ngoài repo.
- **Khối hồi tiếp CFSR:** TSPC_CFSR_8bit dùng V34 (`CFSR_FB_O16`, 35T) của TV3 với `TSPC_DFF_R_OPT` của TV2, cùng lựa chọn với TV3, TV5. So sánh các khối hồi tiếp của TV3 trong thanh ghi TSPC ở [docs/4_ket_qua.md, 4.4](docs/4_ket_qua.md#44-so-sánh-khối-hồi-tiếp-cfsr-của-tv3-trong-thanh-ghi-tspc).

![ADE L tb_TSPC_LFSR_8bit NN](docs/images/ade/ade_TSPC_LFSR.png)

## Layout và hậu layout (Assura, gpdk090; ADE L với `av_extracted`)

| Sau layout, NN, 500 MHz | Diện tích dải | Trễ CLK→Q | P_DUT + P_clock | f_max NN / SS |
|---|---:|---:|---:|---:|
| MS_LFSR_8bit (cell con layout TV1) | 485,87 µm² | 448,3 ps | 208,3 µW | 1,32 / 0,93 GHz |
| **TSPC_LFSR_8bit (layout S_OPT/R_OPT của TV2)** | **226,54 µm²** | **214,8 ps** | **106,4 µW** | **2,63 / 1,82 GHz** |
| TSPC so với MS | **−53,4 %** | **−52,1 %** | **−48,9 %** | **×2,0 / ×2,0** |

- Cả hai dải: một hàng cao 2,76 µm theo khuôn cell TV3, **DRC 0 lỗi, LVS khớp**, trích RC, hậu layout **PASS 301/301** ở NN, SS, FF.
- Diện tích cell một flip-flop: 24,59 µm² (TSPC_DFF_R_OPT, 8,91 × 2,76 µm) so với 44,71 µm² (4 NOR + 4 TG + INV_QB của TV1), **−45,0 %**. Dải MS còn thêm 64 cell FILL2 (95,4 µm²) để kéo chân cổng truyền ra ngoài.
- Sau layout, f_max của cả hai giới hạn bởi đường hồi tiếp Q0 → XOR → D0 chạy dọc hàng: dây Q0 dài khoảng 64 µm ở TSPC, 151 µm ở MS (dải MS dài 176 µm). MS chậm đi nhiều hơn (trễ ×3,5 so với ×1,8 của TSPC) vì cổng truyền 120 nm và NOR của TV1 phải kéo các dây dài này.

![f_max sau layout](docs/images/ade/bd_fmax_sau_layout.png)

### Dải TSPC_CFSR_8bit và LT_RTPG_8bit

| Dải | Kích thước | DRC / LVS | Hậu layout NN / SS / FF |
|---|---|---|---|
| TSPC_CFSR_8bit (V34 của TV3 + TSPC_DFF_R_OPT của TV2) | 88,02 × 2,76 µm = 242,9 µm² | 0 lỗi / khớp | PASS 301/301 cả 3 corner; trễ 247,6 / 350,0 / 193,7 ps; P_DUT NN 76,8 µW, P_clock 40,1 µW |
| LT_RTPG_8bit (sau TSPC_LFSR_8bit, 8 TSPC_DFF_R_OPT) | 171,72 × 2,76 µm = 474,0 µm² | 0 lỗi / khớp | LP = 1: PASS, trễ 269,8 / 384,2 / 209,2 ps; LP = 0: PASS, trễ 324,1 / 462,8 / 250,6 ps |

- f_max dải CFSR sau layout: **1,96 GHz** (NN), **1,37 GHz** (SS): đạt 1,2 GHz ở mọi corner nhưng ở SS chưa tới 1,5 GHz.
- f_max khối sinh mẫu LFSR + LT_RTPG sau layout: **2,27 GHz** (NN) và **1,61 GHz** (SS, cả LP = 0 và LP = 1): đạt cả dải mục tiêu 1,2–1,5 GHz ở mọi corner.
- LT-RTPG sau layout, LP = 1 so với LP = 0: công suất tải CUT 8,20 → 4,58 µW (**−44,1 %** ở NN).
- Mỗi dải TSPC có nhánh đệm clock riêng (`tb_LT_RTPG_clk2`), giữ sườn clock trong giới hạn của TSPC.
- Chi tiết: [docs/5_layout.md, mục 5.6](docs/5_layout.md#56-dải-tspc_cfsr_8bit-và-lt_rtpg_8bit-04122026).

## Đối chiếu mục tiêu đề tài

TSPC (TV2) so với MS (TV1), NN, 500 MHz, đo bằng ADE L.

| Chỉ tiêu | Mục tiêu | Kết quả (ADE L) | Đánh giá |
|---|---|---|---|
| Đúng chức năng, 255 trạng thái | khớp golden model | 301/301 ở mọi lần chạy, 3 corner, trước và sau layout | **Đạt** |
| PVT (3 corner × VDD 0,8/1,0/1,2 V × 0/27/125 °C) | chạy đúng ở 500 MHz | 81/81 điểm | **Đạt** |
| Transistor mỗi flip-flop | giảm 45–50 % | −42,3 % (15T so với 26T) | **Chưa đạt** (thiếu khoảng 3 điểm %) |
| Công suất động (DUT + clock), trước layout | giảm 40–45 % | −13,0 % (65,1 so với 74,8 µW) | **Chưa đạt** |
| Công suất động (DUT + clock), sau layout | giảm 40–45 % | −48,9 % (106,4 so với 208,3 µW) | **Đạt** |
| Công suất clock, trước layout | giảm | +38,8 % (22,6 so với 16,3 µW) | **Chưa đạt** |
| Công suất clock, sau layout | giảm | −8,2 % (39,6 so với 43,2 µW) | Giảm ít |
| Trễ CLK→Q, trước layout | (so sánh) | −6,6 % (118,1 so với 126,4 ps) | TSPC hơn một chút |
| Trễ CLK→Q, sau layout | (so sánh) | −52,1 % (214,8 so với 448,3 ps) | TSPC hơn |
| Diện tích dải, sau layout | (so sánh) | −53,4 % (226,54 so với 485,87 µm²) | TSPC hơn |
| f_max TSPC_LFSR sau layout, NN / SS | 1,2–1,5 GHz | 2,63 / 1,82 GHz | **Đạt** |
| f_max LFSR + LT_RTPG sau layout, NN / SS | 1,2–1,5 GHz | 2,27 / 1,61 GHz (cả LP = 0 và LP = 1) | **Đạt** |
| f_max TSPC_CFSR sau layout, NN / SS | 1,2–1,5 GHz | 1,96 / 1,37 GHz | **Đạt** ở NN; ở SS chỉ tới 1,37 GHz (chưa phủ 1,5 GHz) |
| f_max trước layout, NN / SS | (so sánh) | TSPC 5,26 / 3,85 GHz, MS 4,17 / 2,94 GHz (×1,26 / ×1,31) | TSPC hơn |
| LT-RTPG bật LP = 1: công suất tải CUT | golden model: −50 % số bit lật | −41,6 % trước layout, −44,1 % sau layout | Đạt về xu hướng; thấp hơn 50 % một chút |
| Sườn clock chịu được (TSPC) | ≥ sườn của cây clock | ≤ 200 ps | Đạt với 2 tầng đệm |

Hai mục chưa đạt nằm ở cell flip-flop: flip-flop TV2 có 15T (cần ≤ 14T để giảm ≥ 45 % so với 26T), và MOS nối clock của cell TV2 rộng 290–480 nm so với cổng truyền 120 nm của TV1. Bản flip-flop tối ưu của TV2 (S_OPT/R_OPT) nhanh hơn nhưng tốn công suất hơn bản gốc, nên mục tiêu công suất càng xa hơn. Hướng cải thiện: thu nhỏ các MOS nối clock của cell TSPC (việc của TV2) và đưa dây CLK của dải lên ray Metal4 riêng, xa các dây tín hiệu dài.

## Kết luận cho báo cáo

1. Golden model chứng minh đại số P(x) nguyên thủy và chuỗi đạt Golomb; phần cứng khớp golden model ở mọi chu kỳ, mọi corner, trước và sau layout, và ở cả 81 điểm PVT.
2. So với MS của TV1 (cùng điều kiện, trước layout): TSPC ít hơn 38,5 % transistor (−42,3 % mỗi flip-flop, mục tiêu nhóm ≥ 45 %), tổng công suất −13,0 %, f_max cao hơn 26–31 %, trễ thấp hơn 6,6 %. Công suất mạng clock của TSPC cao hơn 38,8 %, nên mục tiêu giảm công suất clock **không đạt** với kích thước cell TV2 hiện tại.
3. Sau layout (cả hai dùng layout flip-flop thật), TSPC đạt 214,8 ps, 106,4 µW, 2,63 GHz, 226,54 µm²: so với MS của TV1, diện tích −53,4 %, trễ −52,1 %, công suất −48,9 %, f_max gấp 2 lần ở NN và SS.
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
