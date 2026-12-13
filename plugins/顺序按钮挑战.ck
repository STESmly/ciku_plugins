^顺序挑战$
type = $读 测试/挑战/%QQ%状态 关$
如果 %type% == 关
listdata = []
i = 0
循环 %i% < 25
$json操作 加 %listdata% [%i%+1]$
i=[%i%+1]
循环尾
listdata = $乱序 %listdata%$
i = 0
num = $var:
end$
循环 %i% < 25
num = %num%\n<div class="cell">@%listdata%[%i%]</div>
i=[%i%+1]
循环尾
data=$var:
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>9x9 数独盘面</title>
<style>
  :root{
    --size: 52px;          /* 每格边长，可调 */
    --line: #d8d8d8;       /* 细线颜色 */
    --bold: #222;          /* 粗线颜色 */
    --num: #1a5fb4;        /* 数字颜色 */
    --cols: 5;             /* 列数，改这里即可 */
    --rows: 5;             /* 行数，改这里即可 */
  }
  *{ box-sizing: border-box; }
  body{
    margin: 0;
    min-height: 100vh;
    display: flex;
    align-items: center;
    justify-content: center;
    background: #f4f6f9;
    font-family: "Segoe UI", "PingFang SC", "Microsoft YaHei", sans-serif;
  }
  .board{
    display: grid;
    grid-template-columns: repeat(var(--cols), var(--size));
    grid-template-rows: repeat(var(--rows), var(--size));
    border: 3px solid var(--bold);
    border-radius: 8px;
    overflow: hidden;
    background: #fff;
    box-shadow: 0 8px 28px rgba(0,0,0,.10);
  }
  /* 每个格子 */
  .cell{
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: calc(var(--size) * 0.56);
    color: var(--num);
    border-right: 1px solid var(--line);
    border-bottom: 1px solid var(--line);
    user-select: none;
    transition: background .15s;
  }
  .cell:hover{ background: #eef4ff; }
  /* 去掉最右列、最底行的细线（外框已有粗线） */
  .cell:nth-child(5n)      { border-right: none; }   /* 9n → 5n */
  .cell:nth-child(n+21)    { border-bottom: none; }   /* n+73 → n+21 */
</style>
</head>
<body>
  <div class="board">
    %num%
</body>
</html>
end$
img=$html %data% 270 270$
±img %img%±
$发送 ±md±±at %QQ%±给你5秒钟的熟悉时间，5秒钟后挑战开始！$
$写 测试/挑战/%QQ% 0$
$写 测试/挑战/%QQ%状态 开$
$调用 续 #%listdata%$
如果尾

[内部]续[listdata]
data = {"rows":[]}
a = 0
i = 0
循环 %i% < 5
b = 0
btn = {"buttons":[]}
循环 %b% < 5
buttn = {
          "id": "btn_@%listdata%[%a%]",
          "render_data": {
            "label": "@%listdata%[%a%]",
            "visited_label": "@%listdata%[%a%]",
            "style": 1
          },
          "action": {
            "type": 1,
            "data": "顺序按数字_@%listdata%[%a%]",
            "permission": {
              "type": 0,
              "specify_user_ids":\["%QQ%"\]
            },
            "reply": true,
            "enter": true
          }
        }
$json操作 加 @%btn%[buttons] %buttn%$
b = [%b%+1]
a = [%a%+1]
循环尾
$json操作 加 @%data%[rows] %btn%$
i = [%i%+1]
循环尾
$延迟 5000$
±md±±at %QQ%±挑战开始！±kd %data%±

^顺序按数字_([0-9]+)$
type = $读 测试/挑战/%QQ%状态 关$
a=$读 测试/挑战/%QQ% 0$
如果 %type% == 关
未开启挑战
如果尾
否则
如果 [%a%+1] == %括号1% and %括号1% < 25
$写 测试/挑战/%QQ% [%a%+1]$
如果尾
另如果 [%a%+1] == %括号1% and %括号1% == 25
恭喜挑战结束
$写 测试/挑战/%QQ%状态 关$
如果尾
否则
挑战失败了呢，您按到了%括号1%，正确按钮[%a%+1]
$写 测试/挑战/%QQ%状态 关$
如果尾
如果尾