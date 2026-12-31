-- Lua 递归与深拷贝 · 纯数据教学实验。编号为手工标签，不读取内存地址。
-- 运行 lua copy_lab.lua 验证结果。加参数 trace 可输出逐步记录。
-- 主案例固定字段顺序，通用部分使用 next。无外部依赖，无文件读写。
local function clone(value, memo)
    if type(value) ~= "table" then return value end
    if memo[value] then return memo[value] end
    local out = {}
    memo[value] = out
    for k, v in next, value do
        local newKey = clone(k, memo)
        local newValue = clone(v, memo)
        out[newKey] = newValue
    end
    return out
end

local function copy(root)
    return clone(root, {})
end

-- 一份独立的练习数据。A 为队伍，B 为成员，C 为兵力。
local A = {name = "第一队"}
local B = {id = 101, level = 50, owner = A}
local C = {infantry = 10000}
A.main, A.selected, A.units = B, B, C

-- 输出固定次序的真实执行记录，便于逐步对照，不依赖 next 的遍历顺序。
local function replay()
    local fields = {
        [A] = {"name", "main", "selected", "units"},
        [B] = {"id", "level", "owner"},
        [C] = {"infantry"}
    }
    local label = {[A]="A", [B]="B", [C]="C"}
    local function show(x)
        if type(x)=="table" then return assert(label[x]) end
        if type(x)=="string" then return '"'..x..'"' end
        return tostring(x)
    end
    local history, frames, memo, outputs = {}, {}, {}, {}
    local count = 0
    local function mark(event, path, src, result)
        local maps, contents = {}, {}
        for _, old in ipairs({A,B,C}) do
            if memo[old] then maps[#maps+1]=label[old].."="..label[memo[old]] end
            local out = outputs[old]
            if out then
                local pairsWritten = {}
                for _, k in ipairs(fields[old]) do
                    if out[k] ~= nil then
                        pairsWritten[#pairsWritten+1]=k.."="..show(out[k])
                    end
                end
                contents[#contents+1]=label[out].."{"..table.concat(pairsWritten,",").."}"
            end
        end
        history[#history+1] = table.concat({
            #history+1, event, path, show(src), result ~= nil and show(result) or "-",
            table.concat(frames,">"), table.concat(maps,","),
            table.concat(contents,";")
        },"\t")
    end
    local function walk(x, path)
        frames[#frames+1] = path
        mark("enter",path,x)
        local function finish(v)
            mark("return",path,x,v)
            frames[#frames]=nil
            return v
        end
        if type(x)~="table" then return finish(x) end
        if memo[x] then
            mark("reuse",path,x,memo[x])
            return finish(memo[x])
        end
        local y = {}
        count=count+1
        label[y]=label[x].."'"
        outputs[x]=y  -- 只供输出快照，算法只查询 memo
        mark("new",path,x,y)
        memo[x]=y
        mark("memo",path,x,y)
        for _,k in ipairs(fields[x]) do
            local p=label[x].."."..k
            local key=walk(k,p.."#key")
            local value=walk(x[k],p)
            y[key]=value
            mark("write",p,x,value)
        end
        return finish(y)
    end
    local result=walk(A,"A")
    assert(count==3 and #history==50 and #frames==0)
    return result, history
end

local function verify(d)
    assert(d ~= A and d.name == A.name)
    assert(d.main ~= B and d.main == d.selected)
    assert(d.main.owner == d and d.main.owner ~= A)
    assert(d.units ~= C and d.units.infantry == 10000 and d.main.id == 101)
    d.main.level = 60
    assert(A.main.level == 50 and d.main.level == 60 and d.selected.level == 60)
    d.units.infantry = 7000
    assert(C.infantry == 10000)
end

local result, trace = replay()
verify(result)
verify(copy(A))

-- 额外边界。两个内容一样的不同对象不能被合并。
local t = { [false]=true, [2]="x", [9]="y", left={n=1}, right={n=1} }
local key = {}
t.self, t.ref, t[key] = t, key, key
local u=copy(t)
assert(u.self==u and u~=t and u[false]==true and u[2]=="x" and u[9]=="y")
assert(u.left~=u.right and u.ref~=key and u[u.ref]==u.ref and u[key]==nil)
assert(copy(t)~=u and copy(42)==42)

-- 只看共享，不含回边。两个独立复制调用会分成两份。
local shared = {{idx=1},{idx=4},{idx=2}}
local d=copy({undo=shared,animation=shared})
assert(d.undo==d.animation and d.undo~=shared and d.undo[1]~=shared[1])
assert(copy(shared)~=copy(shared))
local view={shared[1],shared[2],shared[3]}
table.remove(view)
assert(#shared==3)
view[1].idx=8
assert(shared[1].idx==8)

-- 故障注入。对错误算法设置教学深度上限，避免真的溢栈。
local function broken(source, mode, seen, depth, stop)
    if type(source)~="table" then return source end
    if depth>8 then stop.hit=true; return nil end
    if mode~="skip_lookup" and seen[source] then return seen[source] end
    local out={}
    if mode~="late" then seen[source]=out end
    for k,v in next,source do
        out[k]=broken(v,mode,seen,depth+1,stop) -- 这里用到的键都是字符串
        if stop.hit then return nil end
    end
    if mode=="late" then seen[source]=out end
    if mode=="forget" then seen[source]=nil end
    return out
end
for _,mode in ipairs({"late","skip_lookup"}) do
    local stop={}
    local partial=broken(A,mode,{},1,stop)
    assert(stop.hit and not partial)
end
local split=broken(A,"forget",{},1,{})
assert(split.main~=split.selected and split.main.owner==split)
local split2=broken({undo=shared,animation=shared},"skip_lookup",{},1,{})
assert(split2.undo~=split2.animation)

-- 棋盘变更记录同时交给动画与撤销。玩具棋盘以 B/R/G 表示蓝/红/绿。
local function undoDemo(removeLast)
    local grid={"R","R","R","R","G","G"}
    local list={1,4,2}
    local animation,undo=list,list
    if removeLast then table.remove(animation) end
    for _,idx in ipairs(undo) do grid[idx]="B" end
    return table.concat(grid)
end
assert(undoDemo(false)=="BBRBGG" and undoDemo(true)=="BRRBGG")
if arg and arg[1]=="trace" then
    for _,line in ipairs(trace) do print(line) end
else
    print("OK | 50 events | 17 calls | 3 new tables | 2 memo hits")
    print("A->A'  B->B'  C->C' | F F T T F F | 50 60 60")
    print("OK | cycles, shared children, keys, guards and undo")
end
