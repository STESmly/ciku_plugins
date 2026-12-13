# 绝区零（ZZZ）绑定 / 图鉴 / 练度 —— Ciku DSL2 版
# 原 Python 插件布局/CSS（去掉评分卡），Cookie 走 Header，设备 ID 固定。
# 本地兜底：ZZZ/avatar_id_list.json 或 avatar_id_list.json（JSON 数组）

# ---------- 公共：从 Cookie JSON 生成 Cookie 头 ----------
[内部]生成CK[user]
cookies = $转json ZZZ/cookies/%user%.json$
如果 len(cookies) == 0
返回 ""
如果尾
ck = ltuid_v2=@%cookies%[ltuid_v2]; ltoken_v2=@%cookies%[ltoken_v2]; ltmid_v2=@%cookies%[ltmid_v2]; cookie_token_v2=@%cookies%[cookie_token_v2]; account_id_v2=@%cookies%[account_id_v2]; account_mid_v2=@%cookies%[account_mid_v2]; e_nap_token=@%cookies%[e_nap_token]
返回 %ck%

# ---------- 公共：拉取角色列表 + 详情（按 id 降序） ----------
[内部]更新数据[user uid ck]
ua = Mozilla/5.0 (Linux; Android 12; ANP-AN00 Build/V417IR; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/101.0.4951.61 Mobile Safari/537.36 miHoYoBBS/2.88.2
hdr = {"Cookie": "%ck%", "User-Agent": "%ua%", "x-rpc-device_fp": "38d80bb76ee47"}
r = $访问 https://api-takumi-record.mihoyo.com/event/game_record_zzz/api/zzz/avatar/basic?server=prod_gf_cn&role_id=%uid% GET %hdr%$
res = $url取 %r% json$
$写 ZZZ/uid/%user%.txt %uid%$
avatars = $排序 @%res%[data][avatar_list] 降序 0 id$
using_fallback = 0
如果 len(avatars) == 0
fallback = $转json ZZZ/avatar_id_list.json$
如果 len(fallback) == 0
fallback = $转json avatar_id_list.json$
如果尾
如果 len(fallback) == 0
返回 ""
如果尾
avatars = $排序 %fallback% 降序 0 id$
using_fallback = 1
如果尾
如果 len(avatars) == 0
返回 ""
如果尾
如果 using_fallback == 0
$写 ZZZ/list/%user%.json %res%$
否则
$写 ZZZ/list/%user%_fallback.json %avatars%$
如果尾
i = 0
循环 len(avatars) > i
aid = @%avatars%[%i%][id]
r2 = $访问 https://api-takumi-record.mihoyo.com/event/game_record_zzz/api/zzz/avatar/info?id_list[]=%aid%&need_wiki=true&server=prod_gf_cn&role_id=%uid% GET %hdr%$
info = $url取 %r2% json$
$写 ZZZ/info/%user%_%aid%.json %info%$
i = [%i%+1]
循环尾
返回 ""

# ---------- 公共：角色图鉴出图（按 id 降序） ----------
[内部]图鉴出图[user]
css_list = <style> @import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800;900&family=Noto+Sans+SC:wght@400;500;700;900&display=swap'); *{margin:0;padding:0;box-sizing:border-box} :root{ --bg:#080618;--card:rgba(18,15,35,0.9); --c:#00e0ff;--p:#ff3b7a;--g:#4ade80;--u:#a78bfa;--y:#ffb547; --t1:#f0edfa;--t2:#908ba8;--t3:#5a5570; --brd:rgba(255,255,255,0.06);--brdc:rgba(0,224,255,0.2); } body{ background:var(--bg);color:var(--t1); font-family:'Inter','Noto Sans SC','Microsoft YaHei',sans-serif; min-height:100vh;position:relative; } body::before{ content:'';position:fixed;inset:0;z-index:0;pointer-events:none; background:radial-gradient(ellipse 648px 432px at 162px 108px,rgba(0,224,255,0.05) 0px,transparent 594px), radial-gradient(ellipse 540px 432px at 918px 918px,rgba(255,59,122,0.04) 0px,transparent 594px); } .container{position:relative;z-index:1;max-width:1440px;margin:0 auto;padding:20px 24px} .header{text-align:center;padding:32px 0 20px} .header h1{font-size:2.6rem;font-weight:900;letter-spacing:6px;background:linear-gradient(135deg,var(--c),#7df,var(--p));-webkit-background-clip:text;background-clip:text;color:transparent} .header .subtitle{font-size:.8rem;color:var(--t2);letter-spacing:5px;margin-top:4px} .header-line{width:160px;height:1px;margin:10px auto;background:linear-gradient(90deg,transparent,var(--c),var(--p),transparent)} .stats-row{display:flex;justify-content:center;gap:12px;flex-wrap:wrap;margin:18px 0} .stat-card{background:var(--card);border:1px solid var(--brd);border-radius:12px;padding:14px 22px;text-align:center;backdrop-filter:blur(12px);transition:.25s} .stat-card:hover{border-color:var(--brdc);transform:translateY(-2px)} .stat-card .stat-value{font-size:1.6rem;font-weight:800;color:var(--c)} .stat-card .stat-label{font-size:.7rem;color:var(--t2);letter-spacing:2px;margin-top:2px} .grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(290px,1fr));gap:16px;margin-top:12px} .char-card{background:var(--card);border-radius:14px;overflow:hidden;border:1px solid var(--brd);transition:.3s;backdrop-filter:blur(12px)} .char-card:hover{transform:translateY(-4px);border-color:var(--brdc);box-shadow:0 12px 32px rgba(0,0,0,.4)} .char-card-header{display:flex;align-items:center;padding:14px 16px;gap:12px;background:rgba(10,8,20,.5)} .char-avatar{width:60px;height:60px;border-radius:30px;object-fit:cover;flex-shrink:0} .avatar-border-S{border:3px solid var(--y);box-shadow:0 0 14px rgba(255,181,71,.3)} .avatar-border-A{border:3px solid var(--u);box-shadow:0 0 14px rgba(167,139,250,.3)} .char-info{flex:1;min-width:0} .char-name{font-size:1.1rem;font-weight:700;letter-spacing:1px} .char-fullname{font-size:.72rem;color:var(--t2);margin-top:1px} .char-badges{display:flex;gap:5px;flex-wrap:wrap;margin-top:5px} .badge{padding:2px 9px;border-radius:10px;font-size:.65rem;font-weight:600;letter-spacing:1px;border:1px solid} .badge-element{background:rgba(0,224,255,.08);border-color:rgba(0,224,255,.25);color:var(--c)} .badge-profession{background:rgba(255,59,122,.08);border-color:rgba(255,59,122,.25);color:var(--p)} .badge-camp{background:rgba(167,139,250,.08);border-color:rgba(167,139,250,.25);color:var(--u)} .char-card-body{padding:12px 16px} .char-stats-row{display:flex;justify-content:space-around} .char-stat{text-align:center} .char-stat .value{font-size:1.05rem;font-weight:700;color:var(--c)} .char-stat .label{font-size:.65rem;color:var(--t2);letter-spacing:1px} .progress-bar{height:4px;border-radius:2px;background:rgba(255,255,255,.05);overflow:hidden} .progress-fill{height:4px;border-radius:2px;transition:width .5s} .footer{text-align:center;padding:20px;color:var(--t3);font-size:.7rem;letter-spacing:2px} @media(max-width:768px){.header h1{font-size:1.6rem}.grid{grid-template-columns:1fr}} </style>
basic = $转json ZZZ/list/%user%.json$
avatars = $排序 @%basic%[data][avatar_list] 降序 0 id$
如果 len(avatars) == 0
fallback = $转json ZZZ/list/%user%_fallback.json$
如果 len(fallback) == 0
fallback = $转json ZZZ/avatar_id_list.json$
如果尾
如果 len(fallback) == 0
fallback = $转json avatar_id_list.json$
如果尾
avatars = $排序 %fallback% 降序 0 id$
如果尾
如果 len(avatars) == 0
$发送 请先发送【绑定】使用米游社扫码登录$
返回
如果尾
n = 0
s_n = 0
lv_n = 0
camp_n = 0
camps = 
cards = 
i = 0
循环 len(avatars) > i
idv = @%avatars%[%i%][id]
nm = @%avatars%[%i%][name_mi18n]
full = @%avatars%[%i%][full_name_mi18n]
rarity = @%avatars%[%i%][rarity]
level = @%avatars%[%i%][level]
rankv = @%avatars%[%i%][rank]
url = @%avatars%[%i%][role_square_url]
et = @%avatars%[%i%][element_type]
pt = @%avatars%[%i%][avatar_profession]
camp = @%avatars%[%i%][camp_name_mi18n]
如果 len(str(idv)) > 0
n = [%n%+1]
如果 rarity == "S"
s_n = [%s_n%+1]
如果尾
如果 level == 60
lv_n = [%lv_n%+1]
如果尾
如果 len(str(camp)) > 0
如果 camp not in camps
camps = %camps%|%camp%|
camp_n = [%camp_n%+1]
如果尾
如果尾
ename = 未知
如果 et == 200
ename = 物理
另如果 et == 201
ename = 火
另如果 et == 202
ename = 冰
另如果 et == 203
ename = 电
另如果 et == 204
ename = 风
另如果 et == 205
ename = 以太
另如果 et == 300
ename = 流明
如果尾
pname = 未知
如果 pt == 1
pname = 强攻
另如果 pt == 2
pname = 击破
另如果 pt == 3
pname = 异常
另如果 pt == 4
pname = 支援
另如果 pt == 5
pname = 防护
另如果 pt == 6
pname = 命破
另如果 pt == 7
pname = 锋御
如果尾
cards = %cards%<div class="char-card"><div class="char-card-header"><img src="%url%" alt="%nm%" class="char-avatar avatar-border-%rarity%"><div class="char-info"><div class="char-name">%nm%</div><div class="char-fullname">%full%</div><div class="char-badges"><span class="badge badge-element">%ename%</span><span class="badge badge-profession">%pname%</span><span class="badge badge-camp">%camp%</span></div></div></div><div class="char-card-body"><div class="char-stats-row"><div class="char-stat"><div class="value">Lv.%level%</div><div class="label">等级</div></div><div class="char-stat"><div class="value">%rarity%</div><div class="label">稀有度</div></div><div class="char-stat"><div class="value">%rankv%</div><div class="label">影画</div></div></div></div></div>
如果尾
i = [%i%+1]
循环尾
h = $计算 100 + n * 60$
html = <!DOCTYPE html><html lang="zh-CN"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0"><title>绝区零角色图鉴</title>%css_list%</head><body><div class="container"><div class="header"><h1>绝区零·角色图鉴</h1><div class="subtitle">H O L L O W  ·  E X P L O R E R  ·  A R C H I V E</div><div class="header-line"></div><div class="stats-row"><div class="stat-card"><div class="stat-value">%n%</div><div class="stat-label">角色总数</div></div><div class="stat-card"><div class="stat-value">%s_n%</div><div class="stat-label">S级角色</div></div><div class="stat-card"><div class="stat-value">%lv_n%</div><div class="stat-label">满级角色</div></div><div class="stat-card"><div class="stat-value">%camp_n%</div><div class="stat-label">所属阵营</div></div></div></div><div class="grid">%cards%</div><div class="footer">绝区零 · 角色图鉴 | Ciku Bot v1.5.0_beta</div></div></body></html>
$写 ZZZ/out/%user%_list.html %html%$
img = $html ZZZ/out/%user%_list.html 1080 %h%$
如果 img == None
$发送 图鉴图片生成失败$
返回
如果尾
$发送 ±img %img%±$
返回

# ---------- 公共：单个角色练度出图（原布局，去掉评分） ----------
[内部]练度出图[user aid]
css_detail = <style> @import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800;900&family=Noto+Sans+SC:wght@400;500;700;900&display=swap'); *{margin:0;padding:0;box-sizing:border-box} :root{ --bg:#080618;--card:rgba(18,15,35,0.9); --c:#00e0ff;--p:#ff3b7a;--g:#4ade80;--u:#a78bfa;--y:#ffb547; --t1:#f0edfa;--t2:#908ba8;--t3:#5a5570; --brd:rgba(255,255,255,0.06); } body{background:var(--bg);color:var(--t1);font-family:'Inter','Noto Sans SC','Microsoft YaHei',sans-serif;min-height:100vh} body::before{content:'';position:fixed;inset:0;z-index:0;pointer-events:none;background:radial-gradient(ellipse 540px 432px at 216px 108px,rgba(0,224,255,0.04) 0px,transparent 540px),radial-gradient(ellipse 432px 540px at 918px 972px,rgba(255,59,122,0.03) 0px,transparent 540px)} .detail-container{position:relative;z-index:1;max-width:1160px;margin:0 auto;padding:16px 20px} .hero{display:flex;gap:20px;align-items:stretch;padding:20px;margin-bottom:14px;background:var(--card);border:1px solid var(--brd);border-radius:16px;backdrop-filter:blur(12px)} .hero-portrait{width:200px;min-height:360px;flex-shrink:0;border-radius:12px;overflow:hidden;border:1px solid rgba(255,255,255,.06)} .hero-portrait img{width:198px;height:358px;object-fit:cover;object-position:top} .hero-info{flex:1;display:flex;flex-direction:column;justify-content:center} .hero-name{font-size:2.2rem;font-weight:900;letter-spacing:3px;line-height:1.2} .hero-sub{font-size:.85rem;color:var(--t2);letter-spacing:2px;margin-top:2px} .hero-meta{display:flex;gap:8px;flex-wrap:wrap;margin-top:10px} .hero-meta span{padding:4px 14px;border-radius:12px;font-size:.72rem;font-weight:600;letter-spacing:1px;border:1px solid;background:rgba(12,10,24,.7)} .m-level{border-color:var(--c);color:var(--c)} .m-element{border-color:var(--u);color:var(--u)} .m-rarity{border-color:var(--y);color:var(--y)} .m-rank{border-color:var(--p);color:var(--p)} .hero-stats{display:grid;grid-template-columns:repeat(3,1fr);gap:4px 20px;margin-top:14px;padding-top:12px;border-top:1px solid rgba(255,255,255,.05)} .hero-stats .hs-item{display:flex;justify-content:space-between;font-size:.74rem;padding:2px 0} .hero-stats .hs-n{color:var(--t2);margin-right:8px}.hero-stats .hs-v{font-weight:700;white-space:nowrap} .rank-body h4{font-size:.8rem;margin-bottom:2px} .rank-body p{font-size:.72rem;line-height:1.5;color:var(--t2)} .sec-label{font-size:.72rem;color:var(--t2);letter-spacing:1px;margin-top:10px;margin-bottom:4px} .body-grid{display:grid;grid-template-columns:1fr 320px;gap:14px} .main-col{display:flex;flex-direction:column;gap:14px} .side-col{display:flex;flex-direction:column;gap:14px} .card{background:var(--card);border:1px solid var(--brd);border-radius:14px;padding:16px 18px;backdrop-filter:blur(12px)} .card-hd{font-size:.85rem;font-weight:700;letter-spacing:2px;margin-bottom:12px;padding-bottom:6px;border-bottom:1px solid rgba(255,255,255,.05);display:flex;align-items:center;gap:6px} .hd-a{color:var(--y);border-color:rgba(255,181,71,.15)} .hd-r{color:var(--p);border-color:rgba(255,59,122,.15)} .hd-g{color:var(--g);border-color:rgba(74,222,128,.15)} .hd-p{color:var(--u);border-color:rgba(167,139,250,.15)} .wp-row{display:flex;gap:14px;align-items:flex-start} .wp-icon{width:68px;height:68px;border-radius:10px;overflow:hidden;border:2px solid var(--y);flex-shrink:0} .wp-icon img{width:64px;height:64px;object-fit:cover} .wp-info h3{font-size:1.05rem;font-weight:700} .wp-tags{display:flex;gap:6px;margin:4px 0;flex-wrap:wrap} .wp-tags span{padding:2px 9px;border-radius:8px;font-size:.68rem;font-weight:600;letter-spacing:1px;border:1px solid} .t-a{border-color:var(--y);color:var(--y)} .t-p{border-color:var(--u);color:var(--u)} .t-b{border-color:var(--c);color:var(--c)} .wp-talent{margin-top:8px;padding:10px 12px;background:rgba(0,0,0,.2);border-radius:8px;font-size:.76rem;line-height:1.6;color:var(--t2);border-left:3px solid var(--y)} .equip-row{display:grid;grid-template-columns:repeat(6,1fr);gap:7px} .eq-slot{background:rgba(0,0,0,.2);border-radius:10px;padding:10px 7px;text-align:center;border:1px solid rgba(255,255,255,.03);transition:.2s} .eq-slot:hover{border-color:var(--c)} .eq-slot-icon{width:52px;height:52px;margin:0 auto 5px;border-radius:8px;overflow:hidden;border:1px solid rgba(255,255,255,.08);position:relative} .eq-slot-icon img{width:50px;height:50px;object-fit:cover} .eq-slot-lv{position:absolute;top:1px;left:1px;background:rgba(0,0,0,.85);color:var(--c);font-size:.55rem;font-weight:700;padding:1px 4px;border-radius:3px} .eq-slot-name{font-size:.65rem;font-weight:600;overflow:hidden;text-overflow:ellipsis;white-space:nowrap} .eq-slot-main{font-size:.6rem;color:var(--y);margin:2px 0} .eq-slot-subs{font-size:.58rem;line-height:1.5} .eq-slot-subs .eff{color:var(--g)}.eq-slot-subs .ineff{color:var(--t3)} .suit-box{margin-top:8px;padding:8px 12px;background:rgba(0,0,0,.15);border-radius:8px;font-size:.72rem;line-height:1.55;color:var(--t2)} .et0{border-color:var(--p);color:var(--p)} .et1{border-color:var(--y);color:var(--y)} .et2{border-color:var(--c);color:var(--c)} .et3{border-color:var(--g);color:var(--g)} .side-card{background:var(--card);border:1px solid var(--brd);border-radius:12px;padding:12px 14px;backdrop-filter:blur(12px)} .side-card-hd{font-size:.78rem;font-weight:700;letter-spacing:2px;color:var(--c);margin-bottom:8px;padding-bottom:5px;border-bottom:1px solid rgba(0,224,255,.1)} .prop-row{display:flex;justify-content:space-between;padding:4px 0;border-bottom:1px dashed rgba(255,255,255,.03);font-size:.76rem} .prop-row .pn{color:var(--t2)}.prop-row .pv{font-weight:700} .skill-row{display:flex;justify-content:space-between;padding:4px 0;border-bottom:1px dashed rgba(255,255,255,.03);font-size:.72rem} .skill-row .sk{color:var(--t2)}.skill-row .sl{font-weight:700;color:var(--c)} .rank-row{display:flex;gap:10px;padding:9px 0;border-bottom:1px dashed rgba(255,255,255,.03)} .rank-num{width:30px;height:30px;border-radius:15px;display:flex;align-items:center;justify-content:center;font-weight:700;flex-shrink:0;font-size:.75rem} .rank-on{background:linear-gradient(135deg,var(--c),#0098db);color:#fff;box-shadow:0 0 8px rgba(0,224,255,.2)} .rank-off{background:#2a2a2a;color:#555} .rank-body h4{font-size:.78rem;margin-bottom:1px;overflow:hidden;text-overflow:ellipsis} .rank-body p{font-size:.68rem;line-height:1.4;color:var(--t2);word-break:break-word} .rank-on-text h4{color:var(--c)}.rank-off-text h4{color:#555} .footer{text-align:center;padding:16px;color:var(--t3);font-size:.68rem;letter-spacing:2px} </style>
info = $转json ZZZ/info/%user%_%aid%.json$
如果 len(info) == 0
$发送 暂无该角色练度数据，请先发送【ZZZ更新数据】$
返回
如果尾
el = @%info%[data][avatar_list][0][element_type]
elname = 未知
如果 el == 200
elname = 物理
另如果 el == 201
elname = 火
另如果 el == 202
elname = 冰
另如果 el == 203
elname = 电
另如果 el == 204
elname = 风
另如果 el == 205
elname = 以太
另如果 el == 300
elname = 流明
如果尾
prof = @%info%[data][avatar_list][0][avatar_profession]
profname = 未知
如果 prof == 1
profname = 强攻
另如果 prof == 2
profname = 击破
另如果 prof == 3
profname = 异常
另如果 prof == 4
profname = 支援
另如果 prof == 5
profname = 防护
另如果 prof == 6
profname = 命破
另如果 prof == 6
profname = 锋御
如果尾
stats = 
j = 0
循环 j < 12
pn = @%info%[data][avatar_list][0][properties][%j%][property_name]
如果 len(str(pn)) > 0
stats = %stats%<div class="hs-item"><span class="hs-n">%pn%</span><span class="hs-v">@%info%[data][avatar_list][0][properties][%j%][final]</span></div>
如果尾
j = [%j%+1]
循环尾
j = 0
循环 j < 7
stype = @%info%[data][avatar_list][0][skills][%j%][skill_type]
sname = 技能%stype%
如果 stype == 0
sname = 普通攻击
另如果 stype == 1
sname = 特殊技
另如果 stype == 2
sname = 闪避技
另如果 stype == 3
sname = 终结技
另如果 stype == 5
sname = 核心被动
另如果 stype == 6
sname = 支援技
如果尾
sl = @%info%[data][avatar_list][0][skills][%j%][level]
如果 len(str(sl)) > 0
stats = %stats%<div class="hs-item"><span class="hs-n">%sname%</span><span class="hs-v">Lv.%sl%</span></div>
如果尾
j = [%j%+1]
循环尾
eqs = 
j = 0
循环 j < 6
en = @%info%[data][avatar_list][0][equip][%j%][name]
如果 len(str(en)) > 0
mpn = @%info%[data][avatar_list][0][equip][%j%][main_properties][0][property_name]
mpb = @%info%[data][avatar_list][0][equip][%j%][main_properties][0][base]
subs = 
k = 0
循环 k < 6
pn = @%info%[data][avatar_list][0][equip][%j%][properties][%k%][property_name]
如果 len(str(pn)) > 0
cls = ineff
如果 @%info%[data][avatar_list][0][equip][%j%][properties][%k%][valid] == True
cls = eff
如果尾
subs = %subs%<div class="%cls%">%pn%: @%info%[data][avatar_list][0][equip][%j%][properties][%k%][base]</div>
如果尾
k = [%k%+1]
循环尾
eqs = %eqs%<div class="eq-slot"><div class="eq-slot-icon"><img src="@%info%[data][avatar_list][0][equip][%j%][icon]" alt="%en%"><div class="eq-slot-lv">+@%info%[data][avatar_list][0][equip][%j%][level]</div></div><div class="eq-slot-name" title="%en%">%en%</div><div class="eq-slot-main">%mpn%: %mpb%</div><div class="eq-slot-subs">%subs%</div></div>
如果尾
j = [%j%+1]
循环尾
seen = 
suits = 
j = 0
循环 j < 6
sid = @%info%[data][avatar_list][0][equip][%j%][equip_suit][suit_id]
如果 len(str(sid)) > 0
如果 str(sid) not in seen
seen = %seen%|%sid%|
sname = @%info%[data][avatar_list][0][equip][%j%][equip_suit][name]
own = @%info%[data][avatar_list][0][equip][%j%][equip_suit][own]
d1 = @%info%[data][avatar_list][0][equip][%j%][equip_suit][desc1]
d2 = @%info%[data][avatar_list][0][equip][%j%][equip_suit][desc2]
如果 own >= 2
suits = %suits%<p><strong>%sname% (2件套)</strong>：%d1%</p>
如果尾
如果 own >= 4
suits = %suits%<p><strong>%sname% (4件套)</strong>：%d2%</p>
如果尾
如果尾
如果尾
j = [%j%+1]
循环尾
如果 suits == ""
suits = <p style="color:#666;">未激活任何套装效果</p>
如果尾
ranks = 
j = 0
循环 j < 6
rn = @%info%[data][avatar_list][0][ranks][%j%][name]
如果 len(str(rn)) > 0
cls = rank-off
tcls = rank-off-text
mark = ✗
unlocked = @%info%[data][avatar_list][0][ranks][%j%][is_unlocked]
posn = @%info%[data][avatar_list][0][ranks][%j%][pos]
chrank = @%info%[data][avatar_list][0][rank]
如果 unlocked == True
cls = rank-on
tcls = rank-on-text
mark = ✓
另如果 posn <= chrank
cls = rank-on
tcls = rank-on-text
mark = ✓
如果尾
ranks = %ranks%<div class="rank-row"><div class="rank-num %cls%">@%info%[data][avatar_list][0][ranks][%j%][pos]</div><div class="rank-body %tcls%"><h4>%rn% %mark%</h4><p>@%info%[data][avatar_list][0][ranks][%j%][desc]</p></div></div>
如果尾
j = [%j%+1]
循环尾
html = <!DOCTYPE html><html lang="zh-CN"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0"><title>@%info%[data][avatar_list][0][full_name_mi18n] - 角色详情</title>%css_detail%</head><body><div class="detail-container"><div class="hero"><div class="hero-portrait"><img src="@%info%[data][avatar_list][0][role_vertical_painting_url]" alt="@%info%[data][avatar_list][0][full_name_mi18n]"></div><div class="hero-info"><div class="hero-name">@%info%[data][avatar_list][0][full_name_mi18n]</div><div class="hero-sub">@%info%[data][avatar_list][0][name_mi18n] · @%info%[data][avatar_list][0][camp_name_mi18n]</div><div class="hero-meta"><span class="m-level">Lv.@%info%[data][avatar_list][0][level]</span><span class="m-element">%elname%</span><span class="m-rarity">@%info%[data][avatar_list][0][rarity]级</span><span class="m-rank">影画@%info%[data][avatar_list][0][rank]/6</span></div><div class="hero-stats">%stats%</div></div></div><div class="body-grid"><div class="main-col"><div class="card"><div class="card-hd hd-a">⚔️ 音擎 — @%info%[data][avatar_list][0][weapon][name]</div><div class="wp-row"><div class="wp-icon"><img src="@%info%[data][avatar_list][0][weapon][icon]" alt="@%info%[data][avatar_list][0][weapon][name]"></div><div style="flex:1;"><h3>@%info%[data][avatar_list][0][weapon][name]</h3><div class="wp-tags"><span class="t-a">@%info%[data][avatar_list][0][weapon][rarity]级</span><span class="t-p">进阶 @%info%[data][avatar_list][0][weapon][star]</span><span class="t-b">Lv.@%info%[data][avatar_list][0][weapon][level]</span></div><div class="wp-talent"><b>@%info%[data][avatar_list][0][weapon][talent_title]</b>: @%info%[data][avatar_list][0][weapon][talent_content]</div></div></div></div><div class="card"><div class="card-hd hd-r">🛡️ 驱动盘</div><div class="equip-row">%eqs%</div><div class="suit-box">%suits%</div></div><div class="card"><div class="card-hd hd-p">✨ 影画</div>%ranks%</div></div><div class="side-col"></div></div><div class="footer">绝区零 · @%info%[data][avatar_list][0][full_name_mi18n] 角色详情 | Ciku Bot v1.5.0_beta</div></div></body></html>
$写 ZZZ/out/%user%_detail.html %html%$
img = $html ZZZ/out/%user%_detail.html 1080 1500$
如果 img == None
$发送 练度图片生成失败$
返回
如果尾
$发送 ±img %img%±$
返回

# ==================== ZZZ 抽卡记录 ====================
[内部]取UID[user]
uid = $读 ZZZ/uid/%user%.txt 0$
如果 len(str(uid)) >= 2
返回 %uid%
如果尾
ck = $调用 生成CK #%user%$
如果 len(ck) == 0
返回 ""
如果尾
uag = Mozilla/5.0 (Linux; Android 9; 23113RKC6C Build/PQ3A.190605.06200901; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/91.0.4472.114 Mobile Safari/537.36 miHoYoBBS/2.75.2
hdrb = {"Cookie": "%ck%", "User-Agent": "%uag%", "Origin": "https://act.mihoyo.com", "Referer": "https://act.mihoyo.com/", "x-rpc-device_fp": "38d80bb76ee47"}
r = $访问 https://api-takumi.mihoyo.com/binding/api/getUserGameRolesByCookie?game_biz=nap_cn GET %hdrb%$
res = $url取 %r% json$
uid = @%res%[data][list][0][game_uid]
如果 len(str(uid)) < 2
返回 ""
如果尾
$写 ZZZ/uid/%user%.txt %uid%$
返回 %uid%

[内部]抽卡出图[user]
ck = $调用 生成CK #%user%$
如果 len(ck) == 0
$发送 请先发送【绑定】使用米游社扫码登录$
返回
如果尾
uid = $调用 取UID #%user%$
如果 len(str(uid)) < 2
$发送 未获取到绝区零 UID，请先发送【绑定】$
返回
如果尾
ua = Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/136.0.0.0 Safari/537.36 Edg/136.0.0.0
hdr = {"Cookie": "%ck%", "User-Agent": "%ua%", "Accept": "application/json, text/plain, */*", "Origin": "https://act.mihoyo.com", "Referer": "https://act.mihoyo.com/", "x-rpc-device_fp": "38d80bb76ee47"}
r = $访问 https://act-api-takumi.mihoyo.com/event/nap_gacha_record/api/zzz/index?uid=%uid%&region=prod_gf_cn GET %hdr%$
res = $url取 %r% json$
code = @%res%[retcode]
如果 int(code) != 0
$发送 抽卡数据读取失败：@%res%[message]$
返回
如果尾
stats = #绝区零抽卡统计\n
i = 0
循环 i < 10
gty = @%res%[data][type_stats][%i%][gacha_type]
如果 len(str(gty)) > 0
label = 未知
如果 gty == "GACHA_TYPE_CHARACTER_UP"
label = 角色活动
另如果 gty == "GACHA_TYPE_CHARACTER_RETURN"
label = 独家重映
另如果 gty == "GACHA_TYPE_WEAPON_UP"
label = 音擎活动
另如果 gty == "GACHA_TYPE_WEAPON_RETURN"
label = 音擎回响
另如果 gty == "GACHA_TYPE_PERMANENT"
label = 常驻
另如果 gty == "GACHA_TYPE_BANGBOO"
label = 邦布
如果尾
total = @%res%[data][type_stats][%i%][total_count]
sc = @%res%[data][type_stats][%i%][s_count]
upc = @%res%[data][type_stats][%i%][up_count]
avg = @%res%[data][type_stats][%i%][avr_up_count]
pity = @%res%[data][type_stats][%i%][next_s_cur_times]
cap = @%res%[data][type_stats][%i%][new_s_max_times]
stats = %stats%\n ##%label%\n > - 总抽数 ： %total%\n > - 总出金 ： %sc%\n > - UP数 ： %upc%\n > - 平均UP抽数 ： %avg% \n > - 已垫 ： %pity%/[%pity%+%cap%]
如果尾
i = [%i%+1]
循环尾
tickets = ##当前版本剩余货币\n >
i = 0
循环 i < 8
tt = @%res%[data][cur_tickets][%i%][ticket_type]
如果 len(str(tt)) > 0
tname = 其他
如果 tt == "GACHA_TICKET_TYPE_RECHARGE_MONOCHROME"
tname = 底片
另如果 tt == "GACHA_TICKET_TYPE_POLYCHROME"
tname = 菲林
另如果 tt == "GACHA_TICKET_TYPE_ENCRYPTED_MASTER_TAPE"
tname = 原装母带
另如果 tt == "GACHA_TICKET_TYPE_MASTER_TAPE"
tname = 母带
另如果 tt == "GACHA_TICKET_TYPE_BOOPON"
tname = 邦布券
如果尾
cnt = @%res%[data][cur_tickets][%i%][ticket_cnt]
tickets = %tickets%  %tname%: %cnt%
如果尾
i = [%i%+1]
循环尾
md_text = %stats%\n\n%tickets%
bt = {
  "rows": [
    {
      "buttons": [
        {
          "id": "btn_1797045541140",
          "render_data": {
            "label": "角色活动",
            "visited_label": "角色活动",
            "style": 1
          },
          "action": {
            "type": 1,
            "data": "抽卡记录_2",
            "permission": {
              "type": 2
            }
          }
        },
        {
          "id": "btn_1797045582777",
          "render_data": {
            "label": "音擎活动",
            "visited_label": "音擎活动",
            "style": 1
          },
          "action": {
            "type": 1,
            "data": "抽卡记录_3",
            "permission": {
              "type": 2
            }
          }
        },
        {
          "id": "btn_1797045637872",
          "render_data": {
            "label": "常驻",
            "visited_label": "常驻",
            "style": 1
          },
          "action": {
            "type": 1,
            "data": "抽卡记录_1",
            "permission": {
              "type": 2
            }
          }
        }
      ]
    },
    {
      "buttons": [
        {
          "id": "btn_1797045662840",
          "render_data": {
            "label": "邦布",
            "visited_label": "邦布",
            "style": 1
          },
          "action": {
            "type": 1,
            "data": "抽卡记录_5",
            "permission": {
              "type": 2
            }
          }
        },
        {
          "id": "btn_1797045732043",
          "render_data": {
            "label": "独家重映",
            "visited_label": "独家重映",
            "style": 1
          },
          "action": {
            "type": 1,
            "data": "抽卡记录_102",
            "permission": {
              "type": 2
            }
          }
        },
        {
          "id": "btn_1797045764558",
          "render_data": {
            "label": "音擎重映",
            "visited_label": "音擎重映",
            "style": 1
          },
          "action": {
            "type": 1,
            "data": "抽卡记录_103",
            "permission": {
              "type": 2
            }
          }
        }
      ]
    }
  ]
}
$发送 ±md %md_text%±±kd %bt%±$
返回

[内部]取当前卡池[uid ck gtype]
ua = Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/136.0.0.0 Safari/537.36 Edg/136.0.0.0
hdr = {"Cookie": "%ck%", "User-Agent": "%ua%", "Accept": "application/json, text/plain, */*", "Origin": "https://act.mihoyo.com", "Referer": "https://act.mihoyo.com/", "x-rpc-device_fp": "38d80bb76ee47"}
r = $访问 https://act-api-takumi.mihoyo.com/event/nap_gacha_record/api/zzz/cur_pool_stat?uid=%uid%&region=prod_gf_cn&gacha_type=%gtype% GET %hdr%$
res = $url取 %r% json$
h = 
i = 0
循环 i < 8
ver = @%res%[data][list][%i%][version]
如果 len(str(ver)) > 0
state = @%res%[data][list][%i%][gacha_state]
stname = 未知
stcls = off
如果 state == "GACHA_STATE_IN_PROGRESS"
stname = 进行中
stcls = on
另如果 state == "GACHA_STATE_NOT_START"
stname = 未开始
另如果 state == "GACHA_STATE_ENDED"
stname = 已结束
如果尾
st = @%res%[data][list][%i%][start_ts]
et = @%res%[data][list][%i%][end_ts]
h = %h%<div class="pool"><div class="ph"><span class="ver">%ver%</span><span class="badge %stcls%">%stname%</span></div><div class="meta" data-ts-pair>活动时间 <time data-ts="%st%">%st%</time> ~ <time data-ts="%et%">%et%</time></div><div class="items">
j = 0
循环 j < 8
iname = @%res%[data][list][%i%][cur_item_list][%j%][name]
如果 len(str(iname)) > 0
icon = @%res%[data][list][%i%][cur_item_list][%j%][icon]
ity = @%res%[data][list][%i%][cur_item_list][%j%][item_type]
irar = @%res%[data][list][%i%][cur_item_list][%j%][rarity]
iup = @%res%[data][list][%i%][cur_item_list][%j%][is_up]
itag = @%res%[data][list][%i%][cur_item_list][%j%][up_tag]
iupname = 常驻
如果 iup == True
iupname = UP
如果尾
itagnew = 
如果 itag == "UP_TAG_NEW"
itagnew =  · 新
如果尾
ityname = 其他
如果 ity == "ItemType_Avatar"
ityname = 角色
另如果 ity == "ItemType_Weapon"
ityname = 音擎
另如果 ity == "ItemType_Bangboo"
ityname = 邦布
如果尾
h = %h%<div class="item"><img src="%icon%" alt="%iname%"><div><div class="in">%iname%</div><div class="is">%irar% · %iupname%%itagnew% · %ityname%</div></div></div>
如果尾
j = [%j%+1]
循环尾
h = %h%</div><div class="records">
j = 0
循环 j < 80
rn = @%res%[data][list][%i%][cur_records][%j%][name]
如果 len(str(rn)) > 0
ricon = @%res%[data][list][%i%][cur_records][%j%][icon]
rrar = @%res%[data][list][%i%][cur_records][%j%][rarity]
rup = @%res%[data][list][%i%][cur_records][%j%][is_up]
rtag = @%res%[data][list][%i%][cur_records][%j%][up_tag]
rc = @%res%[data][list][%i%][cur_records][%j%][count]
rrt = @%res%[data][list][%i%][cur_records][%j%][record_time]
rupname = 常驻
rcls = non
如果 rup == True
rupname = UP
rcls = up
如果尾
rtagnew = 
如果 rtag == "UP_TAG_NEW"
rtagnew =  · 新
如果尾
h = %h%<div class="rec"><img src="%ricon%" alt="%rn%"><span class="rn">%rn%</span><span class="badge %rcls%">%rupname%%rtagnew%</span><span class="rc">第 %rc% 抽</span><span class="rt">%rrar% · <time data-ts="%rrt%">%rrt%</time></span></div>
如果尾
j = [%j%+1]
循环尾
h = %h%</div></div>
如果尾
i = [%i%+1]
循环尾
如果 h == ""
h = <div class="empty">当前没有开放中的卡池，或该类型暂无当前卡池数据。</div>
如果尾
返回 %h%

[内部]取历史批次[uid ck gtype vers]
ua = Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/136.0.0.0 Safari/537.36 Edg/136.0.0.0
hdr = {"Cookie": "%ck%", "User-Agent": "%ua%", "Accept": "application/json, text/plain, */*", "Origin": "https://act.mihoyo.com", "Referer": "https://act.mihoyo.com/", "x-rpc-device_fp": "38d80bb76ee47"}
r = $访问 https://act-api-takumi.mihoyo.com/event/nap_gacha_record/api/zzz/hist_pool_stat?uid=%uid%&region=prod_gf_cn&gacha_type=%gtype%&vers=%vers% GET %hdr%$
res = $url取 %r% json$
h = 
i = 0
循环 i < 8
ver = @%res%[data][list][%i%][version]
如果 len(str(ver)) > 0
state = @%res%[data][list][%i%][gacha_state]
stname = 未知
stcls = off
如果 state == "GACHA_STATE_IN_PROGRESS"
stname = 进行中
stcls = on
另如果 state == "GACHA_STATE_NOT_START"
stname = 未开始
另如果 state == "GACHA_STATE_ENDED"
stname = 已结束
如果尾
st = @%res%[data][list][%i%][start_ts]
et = @%res%[data][list][%i%][end_ts]
h = %h%<div class="pool"><div class="ph"><span class="ver">%ver%</span><span class="badge %stcls%">%stname%</span></div><div class="meta" data-ts-pair>活动时间 <time data-ts="%st%">%st%</time> ~ <time data-ts="%et%">%et%</time></div><div class="items">
j = 0
循环 j < 8
iname = @%res%[data][list][%i%][cur_item_list][%j%][name]
如果 len(str(iname)) > 0
icon = @%res%[data][list][%i%][cur_item_list][%j%][icon]
ity = @%res%[data][list][%i%][cur_item_list][%j%][item_type]
irar = @%res%[data][list][%i%][cur_item_list][%j%][rarity]
iup = @%res%[data][list][%i%][cur_item_list][%j%][is_up]
itag = @%res%[data][list][%i%][cur_item_list][%j%][up_tag]
iupname = 常驻
如果 iup == True
iupname = UP
如果尾
itagnew = 
如果 itag == "UP_TAG_NEW"
itagnew =  · 新
如果尾
ityname = 其他
如果 ity == "ItemType_Avatar"
ityname = 角色
另如果 ity == "ItemType_Weapon"
ityname = 音擎
另如果 ity == "ItemType_Bangboo"
ityname = 邦布
如果尾
h = %h%<div class="item"><img src="%icon%" alt="%iname%"><div><div class="in">%iname%</div><div class="is">%irar% · %iupname%%itagnew% · %ityname%</div></div></div>
如果尾
j = [%j%+1]
循环尾
h = %h%</div><div class="records">
j = 0
循环 j < 80
rn = @%res%[data][list][%i%][cur_records][%j%][name]
如果 len(str(rn)) > 0
ricon = @%res%[data][list][%i%][cur_records][%j%][icon]
rrar = @%res%[data][list][%i%][cur_records][%j%][rarity]
rup = @%res%[data][list][%i%][cur_records][%j%][is_up]
rtag = @%res%[data][list][%i%][cur_records][%j%][up_tag]
rc = @%res%[data][list][%i%][cur_records][%j%][count]
rrt = @%res%[data][list][%i%][cur_records][%j%][record_time]
rupname = 常驻
rcls = non
如果 rup == True
rupname = UP
rcls = up
如果尾
rtagnew = 
如果 rtag == "UP_TAG_NEW"
rtagnew =  · 新
如果尾
h = %h%<div class="rec"><img src="%ricon%" alt="%rn%"><span class="rn">%rn%</span><span class="badge %rcls%">%rupname%%rtagnew%</span><span class="rc">第 %rc% 抽</span><span class="rt">%rrar% · <time data-ts="%rrt%">%rrt%</time></span></div>
如果尾
j = [%j%+1]
循环尾
h = %h%</div></div>
如果尾
i = [%i%+1]
循环尾
返回 %h%

[内部]抽卡记录出图[user gtype]
ck = $调用 生成CK #%user%$
如果 len(ck) == 0
$发送 请先发送【绑定】使用米游社扫码登录$
返回
如果尾
uid = $调用 取UID #%user%$
如果 len(str(uid)) < 2
$发送 未获取到绝区零 UID，请先发送【绑定】$
返回
如果尾
gtype = %gtype%
如果 gtype == ""
gtype = 2
如果尾
gname = 未知
gapi = 
如果 gtype == 2
gname = 角色活动
gapi = GACHA_TYPE_CHARACTER_UP
另如果 gtype == 3
gname = 音擎活动
gapi = GACHA_TYPE_WEAPON_UP
另如果 gtype == 1
gname = 常驻
gapi = GACHA_TYPE_PERMANENT
另如果 gtype == 5
gname = 邦布
gapi = GACHA_TYPE_BANGBOO
另如果 gtype == 102
gname = 独家重映
gapi = GACHA_TYPE_CHARACTER_RETURN
另如果 gtype == 103
gname = 音擎回响
gapi = GACHA_TYPE_WEAPON_RETURN
如果尾
如果 len(str(gapi)) == 0
$发送 类型参数只支持 1 常驻 / 2 角色 / 3 音擎 / 5 邦布 / 102 独家重映 / 103 音擎回响$
返回
如果尾
ua = Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/136.0.0.0 Safari/537.36 Edg/136.0.0.0
hdr = {"Cookie": "%ck%", "User-Agent": "%ua%", "Accept": "application/json, text/plain, */*", "Origin": "https://act.mihoyo.com", "Referer": "https://act.mihoyo.com/", "x-rpc-device_fp": "38d80bb76ee47"}
r = $访问 https://act-api-takumi.mihoyo.com/event/nap_gacha_record/api/zzz/index?uid=%uid%&region=prod_gf_cn GET %hdr%$
res = $url取 %r% json$
hicon = @%res%[data][cur_head_icon_url]
headimg = 
如果 len(str(hicon)) > 0
headimg = <img class="herohead" src="%hicon%" alt="">
如果尾
tickets = 
i = 0
循环 i < 8
tt = @%res%[data][cur_tickets][%i%][ticket_type]
如果 len(str(tt)) > 0
tname = 其他
如果 tt == "GACHA_TICKET_TYPE_RECHARGE_MONOCHROME"
tname = 底片
另如果 tt == "GACHA_TICKET_TYPE_POLYCHROME"
tname = 菲林
另如果 tt == "GACHA_TICKET_TYPE_ENCRYPTED_MASTER_TAPE"
tname = 原装母带
另如果 tt == "GACHA_TICKET_TYPE_MASTER_TAPE"
tname = 母带
另如果 tt == "GACHA_TICKET_TYPE_BOOPON"
tname = 邦布券
如果尾
cnt = @%res%[data][cur_tickets][%i%][ticket_cnt]
tickets = %tickets%<span class="ticket">%tname%: %cnt%</span>
如果尾
i = [%i%+1]
循环尾
ttotal = 0
ts = 0
tup = 0
tavg = 0
tpity = 0
tmax = 0
tvers = 0
tvlist = 
k = 0
循环 k < 10
tg = @%res%[data][type_stats][%k%][gacha_type]
如果 tg == gapi
ttotal = @%res%[data][type_stats][%k%][total_count]
ts = @%res%[data][type_stats][%k%][s_count]
tup = @%res%[data][type_stats][%k%][up_count]
tavg = @%res%[data][type_stats][%k%][avr_up_count]
tpity = @%res%[data][type_stats][%k%][next_s_cur_times]
tmax = @%res%[data][type_stats][%k%][new_s_max_times]
tvers = 0
j = 0
循环 j < 40
v = @%res%[data][type_stats][%k%][has_data_vers][%j%]
如果 len(str(v)) > 0
tvers = [%tvers%+1]
tvlist = %tvlist%<span class="vt">%v%</span>
如果尾
j = [%j%+1]
循环尾
如果尾
k = [%k%+1]
循环尾
cur = $调用 取当前卡池 #%uid%#%ck%#%gtype%$
hist = 
frag = $调用 取历史批次 #%uid%#%ck%#%gtype%#3.3,3.2,3.1,3.0,2.8,2.7,2.6,2.5$
hist = %hist%%frag%
frag = $调用 取历史批次 #%uid%#%ck%#%gtype%#2.4,2.3,2.2,2.1,2.0,1.7,1.6,1.5$
hist = %hist%%frag%
frag = $调用 取历史批次 #%uid%#%ck%#%gtype%#1.4,1.3,1.2,1.1,1.0$
hist = %hist%%frag%
css = <style>body{margin:0;background:radial-gradient(circle at 20% 0%,#181130 0,#080618 48%,#05040c 100%);color:#f0edfa;font-family:'Microsoft YaHei',sans-serif;padding:22px}.wrap{max-width:1080px;margin:0 auto}.hero{position:relative;background:linear-gradient(135deg,#1b1435,#101018);border:1px solid #332c4d;border-radius:18px;padding:18px 20px;margin-bottom:14px}.eyebrow{color:#00e0ff;font-size:11px;letter-spacing:3px}.hero h1{font-size:28px;margin:4px 0}.uid{color:#908ba8;font-size:12px}.stat-grid{display:grid;grid-template-columns:repeat(4,1fr);gap:10px;margin-top:14px}.stat{background:#171722;border:1px solid #2a2a3a;border-radius:12px;padding:10px}.stat .k{font-size:11px;color:#908ba8}.stat .v{font-size:20px;font-weight:800;color:#00e0ff;margin-top:2px}.section{margin-top:16px}.sh{font-size:17px;font-weight:800;margin:0 0 8px;color:#ffb547}.pool{background:#15131f;border:1px solid #2a2a3a;border-radius:14px;padding:12px;margin-bottom:10px}.ph{display:flex;justify-content:space-between;align-items:center;gap:8px}.ver{font-size:16px;font-weight:800}.badge{font-size:11px;padding:2px 8px;border-radius:999px;border:1px solid}.on{color:#4ade80;border-color:#2f6b4f;background:#12251b}.off{color:#908ba8;border-color:#3a3650;background:#1b1926}.up{background:#3a1a2a;color:#ff3b7a;border-color:#7a2b4a}.non{background:#1b1926;color:#908ba8;border-color:#3a3650}.meta{font-size:11px;color:#706a85;margin-top:3px;word-break:break-all}.items{display:flex;flex-wrap:wrap;gap:8px;margin-top:10px}.item{display:flex;align-items:center;gap:8px;background:#1b1926;border:1px solid #2d2940;border-radius:10px;padding:8px;min-width:220px}.item img{width:52px;height:52px;border-radius:8px;object-fit:cover;background:#222}.item .in{font-size:14px;font-weight:800}.item .is{font-size:11px;color:#908ba8}.records{margin-top:8px;border-top:1px solid #262636;padding-top:6px}.rec{display:flex;align-items:center;gap:8px;padding:6px 0;border-bottom:1px dashed #262636;font-size:12px;flex-wrap:wrap}.rec img{width:34px;height:34px;border-radius:6px;object-fit:cover;background:#222}.rec .rn{flex:1;font-weight:700}.rec .rc{color:#00e0ff;font-weight:800}.rt{color:#706a85;font-size:10px;word-break:break-all}.empty{color:#706a85;font-size:12px;padding:10px 0}.vers{display:flex;gap:6px;flex-wrap:wrap;margin:6px 0 10px}.vt{background:#222033;border:1px solid #3a3650;border-radius:8px;padding:2px 8px;font-size:12px;color:#b9b3c9}.herohead{position:absolute;right:20px;top:18px;width:58px;height:58px;border-radius:50%;border:2px solid #00e0ff;object-fit:cover;background:#222}.tickets{display:flex;gap:10px;flex-wrap:wrap;margin-top:10px;font-size:12px;color:#ffb547}.ticket{background:#221c33;border:1px solid #3a2f55;border-radius:8px;padding:2px 8px}.footer{text-align:center;color:#5a5570;font-size:11px;margin-top:14px}</style>
html = <!DOCTYPE html><html lang="zh-CN"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0"><title>绝区零抽卡面板</title>%css%</head><body><div class="wrap"><div class="hero">%headimg%<div class="eyebrow">ZZZ / GACHA RECORD</div><h1>%gname% · 抽卡面板</h1><div class="uid">UID %uid%</div><div class="stat-grid"><div class="stat"><div class="k">总抽数</div><div class="v">%ttotal%</div></div><div class="stat"><div class="k">S 出货</div><div class="v">%ts%</div></div><div class="stat"><div class="k">UP 次数</div><div class="v">%tup%</div></div><div class="stat"><div class="k">平均 UP 抽</div><div class="v">%tavg%</div></div><div class="stat"><div class="k">当前垫抽 / 保底</div><div class="v">%tpity% / %tmax%</div></div><div class="stat"><div class="k">有数据版本数</div><div class="v">%tvers%</div></div><div class="stat"><div class="k">当前版本</div><div class="v">@%res%[data][cur_ver]</div></div><div class="stat"><div class="k">总抽 / 总 S</div><div class="v">@%res%[data][total_gacha_count] / @%res%[data][total_s_count]</div></div></div><div class="tickets">%tickets%</div></div><div class="section"><div class="sh">当前卡池</div>%cur%</div><div class="section"><div class="sh">该类型有记录的版本（%tvers%）</div><div class="vers">%tvlist%</div></div><div class="section"><div class="sh">历史记录</div>%hist%</div><div class="footer">数据来自米游社抽卡记录 API</div></div><script>for(const t of document.querySelectorAll('time[data-ts]')){const n=Number(t.dataset.ts);t.textContent=n>0?new Date(n*1000).toLocaleString('zh-CN',{month:'2-digit',day:'2-digit',hour:'2-digit',minute:'2-digit'}):'—'}for(const m of document.querySelectorAll('.meta[data-ts-pair]')){if([...m.querySelectorAll('time')].every(t=>t.dataset.ts==='0'))m.remove()}</script></body></html>
$写 ZZZ/out/%user%_gacha_rec.html %html%$
h = $计算 500 + (len(cur) + len(hist)) // 5$
img = $html ZZZ/out/%user%_gacha_rec.html 580 %h%$
如果 img == None
$发送 抽卡记录图片生成失败$
返回
如果尾
$发送 ±img %img%±$
返回

^抽卡统计$
$调用 抽卡出图 #%QQ%$

^抽卡记录_([0-9]+)(?:#([^#\s]+))?$
arg = %括号1%
如果 %括号2% == 
$调用 抽卡记录出图 #%QQ%#%arg%$
否则
$调用 抽卡记录出图 #%括号2%#%arg%$

^看抽卡<@.*>$
bt = {
  "rows": [
    {
      "buttons": [
        {
          "id": "btn_1797045541140",
          "render_data": {
            "label": "角色活动",
            "visited_label": "角色活动",
            "style": 1
          },
          "action": {
            "type": 1,
            "data": "抽卡记录_2#%AT1%",
            "permission": {
              "type": 2
            }
          }
        },
        {
          "id": "btn_1797045582777",
          "render_data": {
            "label": "音擎活动",
            "visited_label": "音擎活动",
            "style": 1
          },
          "action": {
            "type": 1,
            "data": "抽卡记录_3#%AT1%",
            "permission": {
              "type": 2
            }
          }
        },
        {
          "id": "btn_1797045637872",
          "render_data": {
            "label": "常驻",
            "visited_label": "常驻",
            "style": 1
          },
          "action": {
            "type": 1,
            "data": "抽卡记录_1#%AT1%",
            "permission": {
              "type": 2
            }
          }
        }
      ]
    },
    {
      "buttons": [
        {
          "id": "btn_1797045662840",
          "render_data": {
            "label": "邦布",
            "visited_label": "邦布",
            "style": 1
          },
          "action": {
            "type": 1,
            "data": "抽卡记录_5#%AT1%",
            "permission": {
              "type": 2
            }
          }
        },
        {
          "id": "btn_1797045732043",
          "render_data": {
            "label": "独家重映",
            "visited_label": "独家重映",
            "style": 1
          },
          "action": {
            "type": 1,
            "data": "抽卡记录_102#%AT1%",
            "permission": {
              "type": 2
            }
          }
        },
        {
          "id": "btn_1797045764558",
          "render_data": {
            "label": "音擎重映",
            "visited_label": "音擎重映",
            "style": 1
          },
          "action": {
            "type": 1,
            "data": "抽卡记录_103#%AT1%",
            "permission": {
              "type": 2
            }
          }
        }
      ]
    }
  ]
}
$发送 ±md 点击下方按钮查看±±kd %bt%±$

# ==================== 绑定 ====================
^绑定$
ua = Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/136.0.0.0 Safari/537.36 Edg/136.0.0.0
hdr0 = {"x-rpc-app_id": "bll8iq97cem8", "x-rpc-device_fp": "38d80bb76ee47", "x-rpc-device_id": "%uuid%", "User-Agent": "%ua%"}
r = $访问 https://passport-api.miyoushe.com/account/ma-cn-passport/web/createQRLogin POST %hdr0%$
res = $url取 %r% json$
qrurl = @%res%[data][url]
ticket = @%res%[data][ticket]
如果 len(qrurl) < 2
$发送 创建二维码失败，请稍后再试$
返回
如果尾
qr = $QR %qrurl%$
如果 len(qr) < 2
$发送 二维码生成失败$
返回
如果尾
$发送 ±img %qr%±请使用米游社扫码登录$
ticket_body = {"ticket": "%ticket%"}
ok = 0
循环 ok == 0
$延迟 1000$
r2 = $访问 https://passport-api.miyoushe.com/account/ma-cn-passport/web/queryQRLoginStatus POST %hdr0% %ticket_body%$
res2 = $url取 %r2% json$
st = @%res2%[data][status]
code = @%res2%[retcode]
如果 st == "Confirmed"
cookies = $url取 %r2% cookies$
$写 ZZZ/cookies/%QQ%.json %cookies%$
ok = 1
另如果 int(code) == -3501
$发送 扫码超时，请重新发送【绑定】以获取二维码$
ok = -1
另如果 int(code) == -3505
$发送 您已取消扫码，请重新发送【绑定】以获取二维码$
ok = -1
如果尾
循环尾
如果 ok != 1
返回
如果尾
$发送 扫码成功，正在获取游戏数据$
ck = $调用 生成CK #%QQ%$
如果 len(ck) == 0
$发送 获取登录信息失败，请重新发送【绑定】$
返回
如果尾
ua2 = Mozilla/5.0 (Linux; Android 9; 23113RKC6C Build/PQ3A.190605.06200901; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/91.0.4472.114 Mobile Safari/537.36 miHoYoBBS/2.75.2
hdr = {"Cookie": "%ck%", "User-Agent": "%ua2%", "Origin": "https://act.mihoyo.com", "Referer": "https://act.mihoyo.com/", "x-rpc-device_fp": "38d80bb76ee47"}
r3 = $访问 https://api-takumi.mihoyo.com/binding/api/getUserGameRolesByCookie?game_biz=nap_cn GET %hdr%$
res3 = $url取 %r3% json$
uid = @%res3%[data][list][0][game_uid]
如果 len(str(uid)) < 2
$发送 未获取到绝区零角色，请确认账号已创建角色后重试$
返回
如果尾
$调用 更新数据 #%QQ%#%uid%#%ck%$
$调用 图鉴出图 #%QQ%$

# ==================== ZZZ图鉴 ====================
^图鉴$
$调用 图鉴出图 #%QQ%$

^查图鉴<@.*>$
$调用 图鉴出图 #%AT0%$

^查练度<@.*>[ ]*(.*)$
name = %括号1%
如果 len(str(name)) == 0
$发送 用法：练度 角色全名$
返回
如果尾
basic = $转json ZZZ/list/%AT1%.json$
avatars = $排序 @%basic%[data][avatar_list] 降序 0 id$
如果 len(avatars) == 0
fallback = $转json ZZZ/list/%AT1%_fallback.json$
如果 len(fallback) == 0
fallback = $转json ZZZ/avatar_id_list.json$
如果尾
如果 len(fallback) == 0
fallback = $转json avatar_id_list.json$
如果尾
avatars = $排序 %fallback% 降序 0 id$
如果尾
如果 len(avatars) == 0
$发送 请先发送【绑定】使用米游社扫码登录$
返回
如果尾
idx = -1
i = 0
循环 len(avatars) > i
full = @%avatars%[%i%][full_name_mi18n]
aidx = @%avatars%[%i%][id]
如果 full == name
idx = %aidx%
如果尾
i = [%i%+1]
循环尾
如果 idx == -1
$发送 未找到角色“%name%”，请使用全名$
返回
如果尾
$调用 练度出图 #%AT1%#%idx%$

# ==================== ZZZ练度 ====================
^练度[ ]*(.*)$
name = %括号1%
如果 len(str(name)) == 0
$发送 用法：练度 角色全名$
返回
如果尾
basic = $转json ZZZ/list/%QQ%.json$
avatars = $排序 @%basic%[data][avatar_list] 降序 0 id$
如果 len(avatars) == 0
fallback = $转json ZZZ/list/%QQ%_fallback.json$
如果 len(fallback) == 0
fallback = $转json ZZZ/avatar_id_list.json$
如果尾
如果 len(fallback) == 0
fallback = $转json avatar_id_list.json$
如果尾
avatars = $排序 %fallback% 降序 0 id$
如果尾
如果 len(avatars) == 0
$发送 请先发送【绑定】使用米游社扫码登录$
返回
如果尾
idx = -1
i = 0
循环 len(avatars) > i
full = @%avatars%[%i%][full_name_mi18n]
aidx = @%avatars%[%i%][id]
如果 full == name
idx = %aidx%
如果尾
i = [%i%+1]
循环尾
如果 idx == -1
$发送 未找到角色“%name%”，请使用全名$
返回
如果尾
$调用 练度出图 #%QQ%#%idx%$

# ==================== ZZZ更新数据 ====================
^更新数据[ ]*(.*)$
arg = %括号1%
ck = $调用 生成CK #%QQ%$
如果 len(ck) == 0
$发送 请先发送【绑定】使用米游社扫码登录$
返回
如果尾
ua2 = Mozilla/5.0 (Linux; Android 9; 23113RKC6C Build/PQ3A.190605.06200901; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/91.0.4472.114 Mobile Safari/537.36 miHoYoBBS/2.75.2
hdr = {"Cookie": "%ck%", "User-Agent": "%ua2%", "Origin": "https://act.mihoyo.com", "Referer": "https://act.mihoyo.com/", "x-rpc-device_fp": "38d80bb76ee47"}
r = $访问 https://api-takumi.mihoyo.com/binding/api/getUserGameRolesByCookie?game_biz=nap_cn GET %hdr%$
res = $url取 %r% json$
uid = @%res%[data][list][0][game_uid]
如果 len(str(uid)) < 2
$发送 未获取到绝区零角色，请确认账号已创建角色后重试$
返回
如果尾
$调用 更新数据 #%QQ%#%uid%#%ck%$
$发送 更新成功，正在保存数据$
如果 arg == "图鉴"
$调用 图鉴出图 #%QQ%$
另如果 arg == "练度"
$发送 练度数据已更新$
否则
$调用 图鉴出图 #%QQ%$
如果尾