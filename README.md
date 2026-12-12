# Bộ phân tích cú pháp DCG cho tiếng Việt

Đồ án học phần **Ngôn ngữ học máy tính** (`HK1 / 2026–2027`): thiết kế văn phạm phi ngữ cảnh (CFG), chuyển đổi sang văn phạm mệnh đề xác định (DCG) trong **SWI-Prolog** kèm tham số phụ mang thông tin cú pháp, xây dựng dữ liệu phái sinh/kiểm thử và đối chiếu cây cú pháp chuẩn cho một tập con tiếng Việt.

## Phạm vi ngữ pháp (H1–H5)

- **H1 — Nội động từ:** Các động từ không nhận tân ngữ (*mỉm cười*, *học*, *làm việc*, *nghỉ*).
- **H2 — Động từ có bổ ngữ:** Ngoại động từ đi với cụm danh từ (*đọc sách*, *mượn hai cuốn sách mới*) và động từ *thích* (`vp_complement_verb`) nhận bổ ngữ cụm động từ trần (*thích đọc sách*).
- **H3 — Cụm danh từ mở rộng:** Định từ (*các*, *những*, *mỗi*), số từ (*một*, *hai*, *ba*), danh từ chỉ đơn vị (*cuốn*, *quyển*, *tờ* ràng buộc qua `unit_for/2`), cụm tính từ (*mới*, *cũ*, *rất hay*), chỉ định từ (*này*, *đó*) và danh từ xưng hô (*anh*).
- **H4 — Trạng ngữ & cụm giới từ:** Trạng ngữ thời gian đầu câu kèm dấu phẩy `','` (*hôm qua*, *hôm nay*, *sáng nay*, *tuần trước*, *tối qua*) và cụm giới từ chỉ nơi chốn (*ở*, *trong*, *tại*) gắn vào `vp` hoặc `s`.
- **H5 — Phủ định:** Phó từ phủ định *không* hoặc *chưa* đứng trước động từ trong cụm động từ.

## Cấu trúc thư mục

| Tệp | Mô tả |
| :--- | :--- |
| `grammar.pl` | Văn phạm DCG (`s//1`), nạp `lexicon.pl` qua `:- ensure_loaded(lexicon).`, dùng tham số phụ hợp nhất và khử đệ quy trái qua `np_un//2`. |
| `lexicon.pl` | Từ vựng cố định được cung cấp (60 mục từ duy nhất, 62 sự kiện `entry/2` thuộc 19 lớp từ và 4 ràng buộc `unit_for/2`). |
| `corpus_seed.pl` | 20 câu hạt giống (`seed/4` từ `s01`–`s20`) và 4 cây chuẩn thay thế (`seed_alternative/2` cho `s09`–`s12`). |
| `derived.pl` | 18 bản ghi câu phái sinh (`derived/5`), mỗi phép biến đổi (`subst`, `neg`, `time`, `loc`, `dem`, `adjp`) gồm 3 câu từ 3 câu gốc khác nhau. |
| `tests.pl` | 11 ca kiểm thử (`test_case/3`): 3 câu mơ hồ (`tc01`–`tc03`) và 4 cặp tối thiểu chuỗi bị bác bỏ – câu đối chứng (`tc04`–`tc11`). |
| `report.md` | Báo cáo đồ án đầy đủ (Mục 1–6 và Phụ lục A–C). |
| `report.docx` | Bản báo cáo Word xuất theo định dạng của `4pdf.net_report_template_thap.pdf`. |
| `4pdf.net_requirements_thap.pdf` | Tài liệu yêu cầu đồ án. |
| `4pdf.net_conventions_thap.pdf` | Quy ước token, định dạng tệp dữ liệu và cây cú pháp. |
| `4pdf.net_report_template_thap.pdf` | Mẫu trình bày báo cáo đồ án. |

## Cách chạy trong SWI-Prolog

Mở SWI-Prolog tại thư mục gốc của repository và chạy các truy vấn sau:

```prolog
% Nạp văn phạm (tự động nạp lexicon.pl)
?- [grammar].

% Liệt kê toàn bộ cây cú pháp của một câu và đếm số nghiệm N
?- findall(T, phrase(s(T), ['lan', 'đang', 'mỉm cười']), Ts), length(Ts, N).

% Kiểm tra văn phạm có sinh đúng một cây chuẩn cụ thể hay không
?- phrase(s(s(np(pn('lan')), vp(advp(adv('đang')), v('mỉm cười')))),
          ['lan', 'đang', 'mỉm cười']).

% Nạp dữ liệu kiểm thử để đối chiếu
?- [corpus_seed, derived, tests].
?- derived('s13_loc', _, _, Tokens, GoldTrees),
   findall(T, phrase(s(T), Tokens), Ts), length(Ts, N).
?- test_case(tc01, Tokens, ExpectedTrees),
   findall(T, phrase(s(T), Tokens), Ts), length(Ts, N).
```

## Kết quả đối chiếu dữ liệu

Kết quả kiểm chứng tự động bằng kịch bản mô phỏng backtracking Prolog/DCG trên toàn bộ 49 câu (`Thiếu = 0`, `Thừa = 0`, không có mơ hồ giả):

| Tập dữ liệu | Số câu | Số câu đạt |
| :--- | :---: | :---: |
| Hạt giống (`corpus_seed.pl`) | 20 | 20 |
| Phái sinh (`derived.pl`) | 18 | 18 |
| Kiểm thử của nhóm (`tests.pl`) | 11 | 11 |
| **Tổng cộng** | **49** | **49** |

## Chuẩn bị nộp bài

1. Điền thông tin cá nhân/nhóm (Mã lớp, Họ tên, MSSV, phiên bản SWI-Prolog, bảng đóng góp thành viên) trong `report.docx` và xuất ra `report.pdf`.
2. Kiểm tra lại bằng SWI-Prolog với `?- [grammar].` đảm bảo nạp không lỗi, không cảnh báo.
3. Đóng gói đúng 6 tệp (`report.pdf`, `grammar.pl`, `lexicon.pl`, `corpus_seed.pl`, `derived.pl`, `tests.pl`) vào tệp `MSSV_DCG.zip` (hoặc `MSSV1_MSSV2_DCG.zip`).
