:- encoding(utf8).

% Bộ kiểm thử của nhóm: test_case(Id, Tokens, ExpectedTrees).
% Gồm 3 câu mơ hồ (tc01–tc03) và 4 cặp tối thiểu chuỗi bị bác bỏ – câu đối chứng (tc04–tc11).

% --- 3 câu mơ hồ (mỗi câu 2 cây kỳ vọng) ---
test_case(tc01, ['anh', 'sinh viên', 'này', 'rất', 'thích', 'đọc', 'báo', 'ở', 'thư viện'],
  [s(np(n('anh'), np(n('sinh viên'), dem('này'))), vp(advp(adv('rất')), v('thích'), vp(v('đọc'), np(n('báo'))), pp(p('ở'), np(n('thư viện'))))),
   s(np(n('anh'), np(n('sinh viên'), dem('này'))), vp(advp(adv('rất')), v('thích'), vp(v('đọc'), np(n('báo')))), pp(p('ở'), np(n('thư viện'))))]).

test_case(tc02, ['tối qua', ',', 'giảng viên', 'không', 'đọc', 'một', 'cuốn', 'tạp chí', 'mới', 'này', 'tại', 'nhà'],
  [s(advp_time('tối qua'), ',', np(n('giảng viên')), vp(neg('không'), v('đọc'), np(det(cd('một')), np(np(un('cuốn'), n('tạp chí')), adjp(adj('mới')), dem('này'))), pp(p('tại'), np(n('nhà'))))),
   s(advp_time('tối qua'), ',', np(n('giảng viên')), vp(neg('không'), v('đọc'), np(det(cd('một')), np(np(un('cuốn'), n('tạp chí')), adjp(adj('mới')), dem('này')))), pp(p('tại'), np(n('nhà'))))]).

test_case(tc03, ['các', 'giảng viên', 'đã', 'học', 'tại', 'lớp'],
  [s(np(det('các'), np(n('giảng viên'))), vp(advp(adv('đã')), v('học'), pp(p('tại'), np(n('lớp'))))),
   s(np(det('các'), np(n('giảng viên'))), vp(advp(adv('đã')), v('học')), pp(p('tại'), np(n('lớp'))))]).

% --- 4 cặp tối thiểu: chuỗi bị bác bỏ và câu đối chứng ngay sau ---
% Cặp 1: tiểu loại động từ (intransitive vs. transitive)
test_case(tc04, ['nam', 'làm việc', 'bài'], []).
test_case(tc05, ['nam', 'làm', 'bài'],
  [s(np(pn('nam')), vp(v('làm'), np(n('bài'))))]).

% Cặp 2: ràng buộc danh từ chỉ đơn vị – danh từ chính (unit_for/2)
test_case(tc06, ['an', 'tìm', 'một', 'quyển', 'báo'], []).
test_case(tc07, ['an', 'tìm', 'một', 'tờ', 'báo'],
  [s(np(pn('an')), vp(v('tìm'), np(det(cd('một')), np(un('tờ'), n('báo')))))]).

% Cặp 3: phân bố phó từ mức độ 'rất' trước động từ
test_case(tc08, ['anh ấy', 'rất', 'đọc', 'sách'], []).
test_case(tc09, ['anh ấy', 'rất', 'thích', 'sách'],
  [s(np(pn('anh ấy')), vp(advp(adv('rất')), v('thích'), np(n('sách'))))]).

% Cặp 4: danh từ xưng hô 'anh' đòi hỏi person_noun
test_case(tc10, ['anh', 'thư viện', 'đó', 'đang', 'nghỉ'], []).
test_case(tc11, ['anh', 'thủ thư', 'đó', 'đang', 'nghỉ'],
  [s(np(n('anh'), np(n('thủ thư'), dem('đó'))), vp(advp(adv('đang')), v('nghỉ')))]).
