-- 额外的独立验证。运行目录应为 solutions。不会改写练习文件。
local m = dofile("reference.lua")
local function ok(x, name) assert(x, name) end

-- 双向隔离。
local a={id=1,units={4,6}}
local b=m.copyTeam(a)
a.units[2]=8
b.units[1]=1
ok(a.units[1]==4 and b.units[2]==6,"01 ownership")

-- 用二维坐标的曼哈顿距离和反复全盘扫描构造参照结果，不复用队列算法。
-- 穷举 2 行 3 列、每格取 0/1/2 的棋盘。每个起点都尝试 1 和 2 两种颜色。
local function oracle(src,s,color)
    local seen={}
    if src[s]==0 or src[s]==color then return seen end
    seen[s]=true
    local again=true
    while again do
        again=false
        for i=1,6 do
            if seen[i] then
                for j=1,6 do
                    local dx=math.abs((i-1)%3-(j-1)%3)
                    local dy=math.abs(math.floor((i-1)/3)-math.floor((j-1)/3))
                    if dx+dy==1 and not seen[j] and src[j]==src[s] then
                        seen[j]=true
                        again=true
                    end
                end
            end
        end
    end
    return seen
end
local runs=0
for v=0,728 do
    local src={}
    for i=1,6 do src[i]=math.floor(v/3^(i-1))%3 end
    for s=1,6 do
        for color=1,2 do
            local expected=oracle(src,s,color)
            local grid={};for i=1,6 do grid[i]=src[i] end
            local result=m.fill(grid,3,s,color)
            local actual={}
            for _,i in ipairs(result) do
                ok(expected[i] and not actual[i],"02 extra or duplicate")
                actual[i]=true
            end
            for i=1,6 do
                ok(actual[i]==expected[i],"02 missing")
                ok(grid[i]==(expected[i] and color or src[i]),"02 result")
            end
            for _,i in ipairs(result) do grid[i]=src[s] end
            for i=1,6 do ok(grid[i]==src[i],"03 undo") end
            runs=runs+1
        end
    end
end
print("Boards / starts / colors checked",runs)
ok(m.outcome(0,0)=="win" and m.outcome(1,0)=="loss","03 last")
for cap=1,9 do for first=1,25 do
    local occupied={}
    for i=first,first+cap-1 do
        local slot=m.slot(i,cap)
        ok(slot>=1 and slot<=cap and not occupied[slot],"04 window")
        occupied[slot]=true
    end
end end
local bool={true,false}
for _,same in ipairs(bool) do for _,open in ipairs(bool) do for _,change in ipairs(bool) do
    local s={round=1,version=change and 2 or 1,choice=5,allowed=true}
    local r={round=same and 1 or 2,open=open,choice=2,allowed=false}
    local c,allowed=m.mergeVote(s,1,r)
    if not same then ok(c==5 and allowed==true,"05 context")
    elseif not open or not change then ok(c==2 and allowed==false,"05 accept")
    else ok(c==5 and allowed==false,"05 protect") end
end end end
ok(m.phase(.999,1,2)=="dusk" and m.phase(1,1,2)=="fade","06 release")
ok(m.phase(2.999,1,2)=="fade" and m.phase(3,1,2)=="night","06 end")
ok(m.phase(1,1,0)=="night","06 zero duration")
for _,n in ipairs({1,2}) do
    local at=14+10*n
    ok(not m.mayRetry(at-1,n,14,false) and m.mayRetry(at,n,14,false),"07 threshold")
    ok(not m.mayRetry(at,n,14,true),"07 in flight")
end
ok(not m.mayRetry(900,3,14,false),"07 cap")
local q={dose=2,stock=5,cost=3}
for stock=0,9 do
    local live={dose=2,stock=stock,cost=3,eligible=true}
    ok(m.canHeal(q,live,false)==(stock>=2),"08 first")
    ok(m.canHeal(q,live,true)==(stock==5),"08 retry")
end
for up=0,100 do for active=0,up do
    ok(m.power(100,active,up-active,10,15)==1000+5*up,"09 conservation")
end end
ok(m.power(100,90,11,10,15)==nil,"09 impossible")

-- 比较器的自身比较、双向冲突、传递性和全排列。
local data={{id=9,time=20,distance=100},{id=8,time=10,distance=1},
            {id=7,time=20,distance=1},{id=4,time=20,distance=1}}
for _,x in ipairs(data) do
    ok(not m.before(x,x),"10 self")
    for _,y in ipairs(data) do
        ok(not (m.before(x,y) and m.before(y,x)),"10 both")
        for _,z in ipairs(data) do
            if m.before(x,y) and m.before(y,z) then ok(m.before(x,z),"10 transitive") end
        end
    end
end
local permutations=0
local function permute(k)
    if k==5 then
        local t={data[1],data[2],data[3],data[4]}
        table.sort(t,m.before)
        for j,v in ipairs({4,7,9,8}) do ok(t[j].id==v,"10 order") end
        permutations=permutations+1
        return
    end
    for i=k,4 do
        data[k],data[i]=data[i],data[k]
        permute(k+1)
        data[k],data[i]=data[i],data[k]
    end
end
permute(1)
print("Orderings checked",permutations)
local r={id=4,generation=7}
for _,id in ipairs({4,5}) do for _,gen in ipairs({7,8}) do for _,alive in ipairs(bool) do
    local c={id=id,generation=gen,alive=alive}
    ok(m.canApply(r,c)==(id==4 and gen==7 and alive),"11 ownership")
end end end
local ack={period=1,level=4,run=3}
for p=1,2 do for l=4,5 do for u=3,4 do for _,visible in ipairs(bool) do
    local h,w=m.accept({period=p,level=l,run=u,visible=visible},ack)
    if p~=1 or l~=4 then ok(h==false and w==false,"12 stale")
    elseif u==3 and visible then ok(h==true and w==true,"12 current")
    else ok(h==true and w==false,"12 history") end
end end end end
ok(runs==8748 and permutations==24,"counts")
print("PASS | 12 topics")
