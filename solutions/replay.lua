-- 从本目录运行 lua replay.lua 或 lua replay.lua 5。每次先算再断言。
-- 每行是周次、动作、观测、解释。相互独立的条件试验会重用同一基线。
local m = dofile("reference.lua")
local selected = arg and arg[1] and tonumber(arg[1])
local week = 0
local function step(action, value, reason)
    if not selected or selected == week then
        print(table.concat({week,action,tostring(value),reason},"\t"))
    end
end
local function eq(a,b) assert(a==b, tostring(a).." ~= "..tostring(b)); return a end
local function yn(v) return v and "是" or "否" end
local function list(t,first)
    return "["..table.concat(t,",",first or 1).."]"
end
week=1
do
    local a={id=7,units={31,47}}
    local t=a
    step("直接赋值",yn(eq(t==a,true)),"两个变量都能写同一张队伍表。")
    local s={id=a.id,units=a.units}
    step("只复制第一层",yn(eq(s.units==a.units,true)),"比较内部名单，外层已经独立。")
    s.units[2]=91
    step("改浅副本的副将",eq(a.units[2],91),"写入共享名单，原队也改变。")
    a.units[2]=47
    local b=m.copyTeam(a)
    step("还原后逐项复制",yn(eq(a.units==b.units,false)),"比较名单身份。副本拥有新名单。")
    b.units[2]=90
    step("副本换将",list(a.units).." / "..list(b.units),"按原队、副本的顺序读取。")
    a.units[1]=55
    step("原队换将",list(a.units).." / "..list(b.units),"双向修改都不应传给对方。")
    eq(b.units[1],31);eq(a.units[2],47)
    local f=setmetatable({off=false},{__index={on=true}})
    step("读继承值",tostring(f.on).." / "..tostring(rawget(f,"on")),"普通查找可以回退，原始查找只看本表。")
    step("读显式关闭",tostring(rawget(f,"off")),"false 是已有值，键并未删除。")
end

week=2
do
    local g={1,1,0,1,1,2,0,1,1}
    step("从 1 染为 2",list(g),"宽 3，0 为障碍。按左、右、下、上扩展。")
    local q=m.fill(g,3,1,2,function(i,h,queue,grid)
        local why=({[1]="2 和 4 入队时立即变色。",[2]="5 由 2 首次发现。",[4]="5 已变色，不能重复入队。",[5]="右边 6 本就是目标色，只把 8 加入队列。",[8]="9 从 8 可达。",[9]="队列耗尽，结束扩展。"})[i]
        step("展开格 "..i,list(queue,h),assert(why))
    end)
    eq(list(q),"[1,2,4,5,8,9]")
    step("核对变更顺序",list(q),"数组前段虽然已出队，仍可供撤销使用。")
    step("最终盘面",eq(list(g),"[2,2,0,2,2,2,0,2,2]"),"只剩障碍与目标色，变更 6 格。")
    eq(#m.fill({1,1,1,1},2,1,2),4)
end

week=3
do
    local g,moves,undo={1,1,2,3,3,2},{},{}
    local function paint(i,color)
        local old=g[i];local cells=m.fill(g,3,i,color)
        if #cells>0 then
            moves[#moves+1]={i,color}
            undo[#undo+1]={old=old,cells=cells}
        end
    end
    local function show(s,why)
        local n=0
        for _,c in ipairs(g) do if c~=0 and c~=2 then n=n+1 end end
        step(s,table.concat(g).." / "..(2-#moves).." / "..m.outcome(n,2-#moves),why)
    end
    show("开局","依次读盘面、剩余步数、状态。目标为 2。")
    paint(1,1); show("同色点击","无变更，不扣步，也不写入历史。")
    paint(1,3);show("1 号染 3","上排两格并入下方的 3 色区域。")
    local u=table.remove(undo);table.remove(moves)
    for _,i in ipairs(u.cells) do g[i]=u.old end
    show("撤回第一步","移除操作与撤销记录，按旧色恢复。")
    eq(table.concat(g),"112332")
    paint(1,3);show("重新走第一步","记录合法点击与新颜色。")
    paint(4,2);show("4 号染 2","最后一步恰好全达标，先判胜。")
    local restored={1,1,2,3,3,2}
    for _,move in ipairs(moves) do m.fill(restored,3,move[1],move[2]) end
    step("按顺序重放",eq(table.concat(restored),table.concat(g)),"重放从原始盘面开始，不能重复扣除已花步数。")
    step("反例，差 1 格",eq(m.outcome(1,0),"loss"),"同样剩零步，未达标才失败。")
end

week=4
do
    local slots={}
    local function bind(first)
        for i=first,first+3 do
            local j=m.slot(i,4);local old=slots[j]
            slots[j]={level=i,gen=old and old.gen+1 or 1}
        end
    end
    bind(1)
    step("初次绑定","槽 2 → "..slots[2].level,"四个对象承载最初四关。")
    local down=slots[2]
    step("按下第二关","第 "..down.gen.." 代","保存关卡与代次，抬起前不提交。")
    bind(18)
    for i=18,21 do local j=m.slot(i,4)
        step("绑定第 "..i.." 关","槽 "..j.." / 第 "..slots[j].gen.." 代","槽编号按容量取模。物理顺序和视觉顺序可以不同。")
    end
    step("旧按压抬起",yn(eq(down.level==slots[2].level and down.gen==slots[2].gen,false)),"同一槽已显示别的关卡，拒绝本次点击。")
    local n,cols=5,2
    step("每行两项，六变五","末行空 "..(math.ceil(n/cols)*cols-n).." 项","禁用空位交互，清空残留内容。")
end

week=5
do
    local function test(desc,round,version,sent,open,choice,access,why)
        local s={round=1,version=version,allowed=true,choice=5}
        local c,a=m.mergeVote(s,sent,{round=round,choice=2,allowed=false,open=open})
        step(desc,eq(c,choice).." / "..yn(eq(a,access)),why)
        eq(s.choice,5);eq(s.allowed,true)
    end
    step("基线","5 / 是","当前选择与权限。以下回包均给出 2 和关闭，分支独立。")
    test("旧查询，仍开放",1,1,0,true,5,false,"版本 0 → 1。保留已确认的 5，同场权限更新。")
    test("没有改选成功",1,0,0,true,2,false,"版本未变，接受查询。")
    test("已经截票",1,1,0,false,2,false,"本题按结束快照处理，不再保护选择。")
    test("其他场次",2,1,0,true,5,true,"连权限也不能写入。")
    test("改选后再查",1,1,1,true,2,false,"查询期间没有新写入，练习规则按返回值合并。")
    test("补查也读到旧值",1,2,2,true,2,false,"本地版本无法判断副本延迟，真实决策需要服务端版本。")
end

week=6
do
    for i,t in ipairs({0,0.5,1,1.5,2,3,4}) do
        local p=eq(m.phase(t,1,2),({"dusk","dusk","fade","fade","fade","night","night"})[i])
        local percent=math.min(100,math.max(0,(t-1)*50))
        step(t.." 秒",p.." / "..string.format("%.0f%%",percent),({"规则入夜，画面等待提示。","仍在等待。","释放时刻进入过渡。","已过 0.5 秒，进度四分之一。","过渡一半，刷新时按当前时刻重算。","右端点切到完整夜景。","到达终点后不再增长。"})[i])
    end
    step("零时长，释放时",eq(m.phase(2,2,0),"night"),"跳过插值，避免除以零。")
end

week=7
do
    local n,last,times=0,0,{}
    for i,t in ipairs({0,9,12,31,32,72}) do
        local yes=m.mayRetry(t,n,last,false)
        if yes then times[#times+1]=t;n,last=n+1,t end
        step(t.." 秒",(yes and "发" or "不发").." / 累计失败 "..n,({"首次发送，模拟当场失败。","尚未等满 10 秒。","错过第 10 秒，下次检查才发。","距失败 19 秒，还差 1 秒。","满 20 秒，最后一次发送。","已失败三次，本轮停止。"})[i])
    end
    eq(list(times),"[0,12,32]")
    step("变式，32 秒",yn(eq(m.mayRetry(32,2,14,false),false)),"第二次到 14 秒才失败，32 秒不能发。")
    step("变式，34 秒",yn(eq(m.mayRetry(34,2,14,false),true)),"从实际失败时刻计时，恰好可发。")
    step("变式，仍在途",yn(eq(m.mayRetry(34,2,14,true),false)),"在途标记优先阻止重复请求。")
end

week=8
do
    local q={cost=3,dose=5,stock=10}
    local function heal(desc,cost,dose,stock,eligible,retry,want,why)
        local live={cost=cost,dose=dose,stock=stock,eligible=eligible}
        step(desc,yn(eq(m.canHeal(q,live,retry),want)),why)
    end
    heal("库存 11，首次",3,5,11,true,false,true,"库存足够，报价和用量相符。")
    heal("库存 11，重试",3,5,11,true,true,false,"本题重试用药还要求库存与原快照相同。")
    heal("库存 10，重试",3,5,10,true,true,true,"所有条件同时满足。")
    heal("费用升到 5",5,5,10,true,false,false,"价格变化，重新确认。")
    heal("资格取消",3,5,10,false,false,false,"即使余额充足也要拒绝。")
    heal("库存只剩 4",3,5,4,true,false,false,"不能满足 5 份用量。")
    heal("实际用量变 4",3,4,10,true,false,false,"比原报价少也要重新确认。")
    q.dose=0
    heal("不用药，库存变了",3,0,11,true,true,true,"无用药量时不依赖库存快照相等。")
end

week=9
do
    for _,r in ipairs({{0,0,1000},{80,0,1400},{80,20,1500},{90,10,1500},{100,0,1500},{100,20,nil}}) do
        local a,p=r[1],r[2]
        local val=eq(m.power(100,a,p,10,15),r[3])
        local reason=val and ("普通 "..(100-a-p).."，进阶 "..(a+p).."，合计 100。") or "两组之和超过总数，要求核对来源。"
        step("已生效 "..a.."，待生效 "..p,tostring(val),reason)
    end
    local slots={}
    local rev=0;local pending=rev
    slots[1]=7;rev=rev+1
    if not next(slots) and rev==pending then slots[1]=1 end
    step("等待中手动编辑",eq(slots[1],7),"旧请求回来时保留玩家新写入的队伍。")
    slots={};rev=rev+1
    if not next(slots) and rev==pending then slots[1]=1 end
    step("主动清空后回包",yn(next(slots)~=nil),"版本已变，不应用旧导入。空表本身无法表达意图。")
end

week=10
do
    local a,b,c,d={time=20,distance=100,id=9},{time=10,distance=1,id=8},
                  {time=20,distance=1,id=7},{time=20,distance=1,id=4}
    step("9 与 8 比时间",yn(eq(m.before(a,b),true)),"9 更新时间更晚，距离更远也优先。")
    step("8 反向比较 9",yn(eq(m.before(b,a),false)),"反方向不能同时成立。")
    step("7 与 9 同时刻",yn(eq(m.before(c,a),true)),"距离 1 比 100 近。")
    step("4 与 7 同时间距",yn(eq(m.before(d,c),true)),"按唯一编号升序打破并列。")
    step("4 与自己比较",yn(eq(m.before(d,d),false)),"不能用小于等于。")
    local order={a,b,c,d};table.sort(order,m.before)
    local ids={};for i,x in ipairs(order) do ids[i]=x.id end
    step("最终顺序",eq(list(ids),"[4,7,9,8]"),"输入不变与比较器一致性同样重要。")
    local masks={}
    for n=0,7 do masks[#masks+1]=string.format("%d%d%d",math.floor(n/4),math.floor(n/2)%2,n%2) end
    step("三类筛选",eq(#masks,8).." 种","000 代表全部关闭。是否展示全部由规则约定。")
    step("点击 12，受理 8，加入 3",string.format("%.0f%%",100*3/12),"假设都是同一批去重用户。分母若换成 8 则为 37.5%。")
end

week=11
do
    local r={id=4,generation=7}
    local c={id=4,generation=7,alive=true}
    local function probe(s,w,v)step(s,yn(eq(m.canApply(r,c),v)),w) end
    probe("当前借用","对象 4，第 7 代，仍在使用。",true)
    c.alive=false;probe("已归还","编号相同，已失活。",false)
    c.alive=true;c.generation=8;probe("同一对象再借出","代次变成 8，旧请求无权写入。",false)
    c.id=5;c.generation=7;probe("不同对象同代次","代次相同也必须核对编号。",false)
    c.id=4;c.generation=8;r.generation=8;probe("新请求返回","设为第 8 代的请求，检查通过。",true)
    local wanted,dragging=false,true
    step("本来隐藏，开始拖动",yn(wanted and not dragging),"记录业务可见意图与临时隐藏。")
    dragging=false
    step("拖动结束",yn(wanted and not dragging),"解除临时抑制，不强行显示。")
    wanted=true
    step("业务改为显示",yn(wanted and not dragging),"最终状态随最新意图更新。")
end

week=12
do
    local a={period=1,level=4,run=10}
    local function accept(s,p,l,r,v,h,w,reason)
        local x,y=m.accept({period=p,level=l,run=r,visible=v},a)
        step(s,yn(eq(x,h)).." / "..yn(eq(y,w)),reason)
    end
    step("第 10 局本地达标","尚未确认","成绩和弹窗都要等待对应的成功响应。")
    step("提交请求","等待结果","记录期次、关卡、局号。发送不等于确认。")
    accept("关闭后成功",1,4,10,false,true,false,"可合并同一关历史，关闭页面不弹窗。")
    accept("第 11 局收到旧成功",1,4,11,true,true,false,"历史可更新，新局仍由玩家继续操作。")
    accept("已进入第 5 关",1,5,11,true,false,false,"本题的当前关卡容器忽略其他关。")
    accept("换到第 2 期",2,4,10,true,false,false,"期次不同，关卡和局号重复也无效。")
    accept("对照，原局仍可见",1,4,10,true,true,true,"两项均允许，仍需单独防止重复发奖或弹窗。")
    local seen={}
    for i=1,2 do
        local applied=not seen[10];seen[10]=true
        step("同一结果第 "..i.." 次",yn(applied),"此处固定玩家、期次和关卡，局号只在这个范围内唯一。")
    end
end
