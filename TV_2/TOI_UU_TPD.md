# Tối ưu tpd TSPC_DFF_R, TSPC_DFF_S

Bản tối ưu: `TSPC_DFF_R_OPT`, `TSPC_DFF_S_OPT` (thư viện TV2_TSPC, netlist `cells/TSPC_DFF_*/TSPC_DFF_*_OPT.scs`). Bản gốc `TSPC_DFF_R`, `TSPC_DFF_S` giữ nguyên.

## Cách đo

- Mạch thử `TB_TSPC_DFF_*_TPD`: CLKin, Din qua 2 INV_X1 vào DUT, Q tải 4 INV_X1, RST/SET = 0, góc NN, VDD 1,2 V.
- tpHL, tpLH = t_CQ từ CLK lên (chân DUT) tới Q, đo tại 0,6 V (50 % VDD). tpd = (tpHL + tpLH) / 2.
- tpd cả đường: tính từ nguồn CLKin, gồm 2 INV đệm.
- Điều kiện chọn: tpHL, tpLH lệch nhau không quá 5 %, W ≥ 0,12 µm, setup không xấu hơn bản gốc. Trong các bản thỏa điều kiện, lấy bản có tpd cả đường nhỏ nhất.
- Setup đo trên `TB_TSPC_DFF_*_TPD_setup`, cùng nguồn D/CLK với `tb_TSPC_DFF_*_setup`.

## W thay đổi (µm, L = 0,1 µm)

| MOS | Vai trò | R gốc | R_OPT | S gốc | S_OPT |
|---|---|---|---|---|---|
| M9 | PMOS kéo QB lên | 0,48 | 0,60 | 0,48 | 0,98 |
| MSP | PMOS SET, nối tiếp M9 | | | 0,48 | 0,98 |
| M7, M8 | NMOS kéo QB xuống | 0,24 | 0,29 | 0,24 | 0,29 |
| MP | PMOS ra Q | 0,48 | 0,65 | 0,48 | 0,48 |
| MN | NMOS ra Q | 0,24 | 0,44 | 0,24 | 0,36 |

Các MOS còn lại giữ W gốc: M1, M2 0,48; M3 0,24; M4, M5 0,48; M6, MRP 0,48; MRN, MSN 0,24; keeper 0,12/0,4.

Với R_OPT, W của M9 được giữ ở mức tối đa 0,60 µm để vừa khung cao 2,76 µm mà không phải thêm cột. Sau đó MP, MN, M7, M8 được tìm lại để tpHL và tpLH cân bằng.

## Kết quả ADE L (NN)

| Cell | tpHL (ps) | tpLH (ps) | Lệch | tpd (ps) | tpd cả đường (ps) | Setup (ps) |
|---|---|---|---|---|---|---|
| TSPC_DFF_R gốc | 51,43 | 47,65 | 7,6 % | 49,54 | 90,16 | 35,2 |
| TSPC_DFF_R_OPT | 47,53 | 45,80 | 3,7 % | 46,67 | 87,84 | 35,7 |
| TSPC_DFF_S gốc | 62,65 | 49,16 | 24,1 % | 55,90 | 96,68 | 35,2 |
| TSPC_DFF_S_OPT | 50,94 | 49,62 | 2,6 % | 50,28 | 91,60 | 35,7 |

tpd giảm 5,8 % (R) và 10,1 % (S). Setup lấy theo hướng xấu hơn (D xuống), bước quét 10 ps nên mức tăng 0,5 ps nằm trong sai số.

Thu nhỏ tầng 1 (M1, M2, M3) và M6 làm tpd cả đường giảm thêm khoảng 8 ps, nhưng setup tăng lên 48,4 ps. Vì vậy bản này giữ W gốc cho các MOS đó.

## Với tải thật của CFSR_FB_OPT16 (TV3)

Mạch thử `TB_TSPC_DFF_R_O16`: 8 TSPC_DFF_R nối tiếp (Q_i vào D_i+1, FB vào D0). Q0..Q7 và QB (Q0n..Q7n) nối vào `CFSR_FB_OPT16` (bản sao `tb/CFSR_FB_OPT16.scs`, commit 4969bc4 của TV3), nên mỗi Q, QB mang đúng cổng và khuếch tán của khối. Q_i còn mang D của DFF kế tiếp. CLK 1 GHz, cạnh 50 ps, đo tại chân CLK của DFF.

| | clk→Q lớn nhất (ps) | clk→QB lớn nhất (ps) | QB mức cao thấp nhất (V) | QB mức thấp cao nhất (V) | Trạng thái đúng |
|---|---|---|---|---|---|
| TSPC_DFF_R gốc | 61,24 | 40,36 | 1,201 | −0,022 | 34/34, dịch sai 0 |
| TSPC_DFF_R_OPT | 56,33 | 40,77 | 1,204 | −0,026 | 34/34, dịch sai 0 |

QB lên xuống đủ mức và nhanh hơn Q. clk→QB chậm hơn bản gốc 0,4 ps vì M9 chỉ tăng đến 0,60 µm, nhưng vẫn nằm xa dưới clk→Q, nên không cần tăng thêm tầng lái QB. Chân QB đã có sẵn trong schematic, symbol, layout và av_extracted của cả R và S.

## Layout TSPC_DFF_R_OPT

Layout `TSPC_DFF_R_OPT` là bản sao của layout `TSPC_DFF_R`. Chỉ khuếch tán (Oxide) của M9, M7, M8, MP, MN được nới rộng, còn chân, rail, Nwell, độ rộng 8,91 µm và cao 2,76 µm giữ nguyên. Pimp hạ xuống y = 1,41 để bao khuếch tán P mới (luật PIMP.E.4). Layout `TSPC_DFF_R` gốc giữ nguyên.

| Kiểm tra | Kết quả |
|---|---|
| Assura DRC | 0 vi phạm (`assura/TSPC_DFF_R_OPT.drc.sum`) |
| Assura LVS (so với `assura/TSPC_DFF_R_OPT.cdl`) | Schematic and Layout Match |
| Assura RCX | view `av_extracted`, Assura terminated normally |

Ảnh: `anh/drc_lvs/TSPC_DFF_R_OPT.png`.

So sánh trước và sau layout, mạch thử `TB_TSPC_DFF_R_PL` (DUT `TSPC_DFF_R`) và `TB_TSPC_DFF_R_OPT_PL` (DUT `TSPC_DFF_R_OPT`), cùng nguồn và tải như `TB_TSPC_DFF_R_TPD`. State `ade_post` dùng view `av_extracted`.

| Cell | | tpHL (ps) | tpLH (ps) | Lệch | tpd (ps) | tpd cả đường (ps) |
|---|---|---|---|---|---|---|
| TSPC_DFF_R gốc | trước layout | 51,43 | 47,65 | 7,6 % | 49,54 | 90,16 |
| TSPC_DFF_R gốc | sau layout | 64,46 | 61,74 | 4,3 % | 63,10 | 113,34 |
| TSPC_DFF_R_OPT | trước layout | 47,53 | 45,80 | 3,7 % | 46,67 | 87,84 |
| TSPC_DFF_R_OPT | sau layout | 58,29 | 57,61 | 1,2 % | 57,95 | 108,69 |

Sau layout, tpd của R_OPT giảm 8,2 % so với bản gốc, và tpHL, tpLH chỉ lệch 1,2 %.

## Layout TSPC_DFF_S_OPT

M9 và MSP rộng 0,98 µm không vừa khung cao 2,76 µm, nên mỗi con chia thành 2 ngón 0,49 µm. Hai ngón không đặt cạnh nhau được vì M9 và MSP nối tiếp qua nút `ps`. Vì vậy layout chèn thêm một nhánh nối tiếp thứ hai, QB | M9b | ps2 | MSPb | VDD, vào khoảng trống 1,35 µm tại x = 5,48 (tầng N bên dưới khoảng này chỉ là khuếch tán nối n7 giữa M8 và M7). Bề rộng cell từ 8,10 lên 9,45 µm = 35 × 0,27 µm. Các điểm thay đổi so với `TSPC_DFF_S`:

- Cổng M9b nối poly Y. Cổng MSPb nối SET qua Metal2 ở y = 2,175 đến 2,325.
- Đường QB từ cực máng M9a chuyển từ Metal1 lên Metal2 (rãnh QB y = 1,405), để không chạm tiếp xúc VDD của MSPb.
- Khuếch tán P của M9a, MSPa nâng lên 0,49 µm. M7, M8 nâng lên 0,29 µm, MN lên 0,36 µm.
- Chân, rail, Nwell và chiều cao giữ nguyên; tiếp xúc rail thêm trong khoảng chèn vẫn theo lưới 0,27 µm.

| Kiểm tra | Kết quả |
|---|---|
| Assura DRC | 0 vi phạm (`assura/TSPC_DFF_S_OPT.drc.sum`) |
| Assura LVS (so với `assura/TSPC_DFF_S_OPT.cdl`, W được so) | Schematic and Layout Match; hai nhánh nối tiếp 0,49 µm gộp thành M9, MSP 0,98 µm |
| Assura RCX | view `av_extracted`, Assura terminated normally |

Ảnh: `anh/drc_lvs/TSPC_DFF_S_OPT.png`.

## Monte Carlo t_pcq của TSPC_DFF_R_OPT (ADE XL)

Chạy trên ADE XL, view `adexl` của `TB_TSPC_DFF_R_OPT_PL` (schematic, cùng nguồn và tải như `TB_TSPC_DFF_R_TPD`). Cấu hình: 100 điểm, Sampling Method LDS, hạt giống 12345, tích cả Process và Mismatch, góc NN, 27 °C. t_pcq là khoảng từ lúc CLK lên cắt 0,6 V đến lúc Q cắt 0,6 V. Mỗi điểm lấy giá trị lớn nhất trên 6 cạnh (hàm `tv2McPcq` trong `mc_adexl/mc_meas.il`).

| Đại lượng | Min (ps) | Max (ps) | Mean (ps) | Std Dev (ps) |
|---|---|---|---|---|
| t_pcq | 44,29 | 57,81 | 49,29 | 2,51 |
| t_pcq khi Q xuống | 43,59 | 54,12 | 48,07 | 2,31 |
| t_pcq khi Q lên | 40,16 | 57,81 | 46,66 | 3,41 |

Cả 100/100 điểm đều đo được t_pcq, không điểm nào lỗi. Mean + 3σ của t_pcq là 56,8 ps.

Thư viện gpdk090 chỉ có thống kê mismatch (`gpdk090_mos.scs`, section `stat_mis`), không có thống kê process. Ô Process vẫn được tích như yêu cầu, nhưng không tạo thêm sai lệch: toàn bộ độ trải trên đây là do mismatch.

Histogram kèm Mean, Std Dev trong ViVA: `anh/monte_carlo/mc_TSPC_DFF_R_OPT.png`. Chạy lại: trong VM, `cd ~/TV2_PROJ/mc_adexl` (có `.cdsinit` nạp `mc_meas.il`), rồi `ocean -nograph < run_mc.ocn`. Hoặc mở view `adexl`, History `Ocean.0`, Results, Plot All. Bảng từng điểm: `mc_adexl/run_mc.log`.

## Chạy lại trong Virtuoso

```
load("~/TV2_PROJ/tb_ade/tb_ade.il")
```

Mở state `ade_goc` hoặc `ade_toi_uu` của `TB_TSPC_DFF_R_TPD`, `TB_TSPC_DFF_S_TPD`, `TB_TSPC_DFF_*_TPD_SETUP`, `TB_TSPC_DFF_R_O16`, hoặc state `ade_truoc`, `ade_post` của `TB_TSPC_DFF_R_PL`, `TB_TSPC_DFF_R_OPT_PL` (ADE L, Session > Load State). Bấm Netlist and Run: cột Outputs hiện tpHL, tpLH, tpd, setup, clk→Q, clk→QB, còn ViVA vẽ dạng sóng. State `ade_toi_uu` dùng cell `_W` với biến thiết kế bằng đúng W của bản OPT.

Ảnh ViVA đo 50 %: `anh/tpd/`. V1 là lần cắt 0,6 V của CLK, V2 là của Q, H1 = 0,6 V. Log CIW: `log/tpd_ade_NN.log`.

