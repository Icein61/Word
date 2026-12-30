-- 在本目录运行 lua check.lua 1 或 lua check.lua all
local m = dofile("tasks.lua")
local which = arg[1] or "all"
local week = tonumber(which)
if which ~= "all" and (not week or week < 1 or week > 12 or week % 1 ~= 0) then
    print("Usage: lua check.lua [1..12|all]")
    os.exit(2)
end
local checks = 0
local function eq(a,b,label)
    checks=checks+1
    if a~=b then coroutine.yield((label or "value").." expected "..tostring(b)..", got "..tostring(a)) end
end
local function array(a,b,label)
    eq(#a,#b,label.." length")
    for i=1,#b do eq(a[i],b[i],label.." ["..i.."]") end
end
local cases={}
cases[1]=function()
    local a={id=8,units={31,47}}
    local b=m.copyTeam(a)
    eq(b.id,8,"id")
    array(b.units,{31,47},"copy")
    b.units[1]=3
    eq(a.units[1],31,"source")
    a.units[2]=7
    eq(b.units[2],47,"copy")
    local empty=m.copyTeam({id=9,units={}})
    eq(#empty.units,0,"empty")
end
cases[2]=function()
    local function paint(t,w,i,c,ids,board)
        local got=m.fill(t,w,i,c)
        table.sort(got)
        array(got,ids,"changes")
        array(t,board,"grid")
    end
    paint({1,1,1,1},2,1,2,{1,2,3,4},{2,2,2,2})
    paint({2,2,1,1,2,2},3,3,2,{3},{2,2,2,1,2,2})
    paint({1,0,1,1},1,4,3,{3,4},{1,0,3,3})
    paint({1,2,2,1},2,1,2,{1},{2,2,2,1})
    paint({1,1,0},3,1,3,{1,2},{3,3,0})
    for _,i in ipairs({0,1,2,4}) do paint({1,0,2},3,i,1,{},{1,0,2}) end
end
cases[3]=function()
    eq(m.outcome(0,0),"win","last")
    eq(m.outcome(1,0),"loss","unfinished")
    eq(m.outcome(0,2),"win","early")
    eq(m.outcome(1,2),"play","continue")
end
cases[4]=function()
    for i,v in ipairs({2,3,4,1}) do eq(m.slot(i+17,4),v,"scroll") end
    eq(m.slot(99,1),1,"single")
    eq(m.slot(6,3),3,"edge")
end
cases[5]=function()
    local function run(round,version,sent,open,want,can)
        local s={round=1,choice=5,version=version,allowed=true}
        local r={round=round,choice=2,open=open,allowed=false}
        local a,b=m.mergeVote(s,sent,r)
        eq(a,want,"choice")
        eq(b,can,"allowed")
        eq(s.choice,5,"state")
        eq(s.allowed,true,"state access")
        eq(r.choice,2,"reply")
    end
    run(1,1,0,true,5,false)
    run(1,0,0,true,2,false)
    run(1,1,0,false,2,false)
    run(2,1,0,true,5,true)
    run(1,1,1,true,2,false)
end
cases[6]=function()
    eq(m.phase(0,1,2),"dusk")
    eq(m.phase(1,1,2),"fade")
    eq(m.phase(1.5,1,2),"fade")
    eq(m.phase(3,1,2),"night")
    eq(m.phase(2,2,0),"night")
end
cases[7]=function()
    local n,last,times=0,0,{}
    for _,t in ipairs({0,9,12,31,32,72}) do
        if m.mayRetry(t,n,last,false) then
            times[#times+1]=t
            n,last=n+1,t
        end
    end
    array(times,{0,12,32},"retry")
    eq(m.mayRetry(50,1,2,true),false,"busy")
    eq(m.mayRetry(32,2,14,false),false,"late failure")
    eq(m.mayRetry(34,2,14,false),true,"boundary")
end
cases[8]=function()
    local q={stock=10,dose=5,cost=3}
    local s={stock=11,dose=5,cost=3,eligible=true}
    eq(m.canHeal(q,s,false),true,"initial")
    eq(m.canHeal(q,s,true),false,"retry")
    s.stock=10
    eq(m.canHeal(q,s,true),true,"unchanged")
    s.cost=5
    eq(m.canHeal(q,s,false),false,"price")
    s.cost=3
    s.eligible=false
    eq(m.canHeal(q,s,false),false,"eligibility")
    s.eligible=true
    s.stock=4
    eq(m.canHeal(q,s,false),false,"shortage")
    s.dose=0
    eq(m.canHeal(q,s,false),false,"dose")
    q.dose=0
    eq(m.canHeal(q,s,true),true,"no dose")
end
cases[9]=function()
    eq(m.power(100,80,20,10,15),1500)
    eq(m.power(100,100,0,10,15),1500)
    eq(m.power(100,80,0,10,15),1400)
    eq(m.power(100,100,20,10,15),nil,"too many")
end
cases[10]=function()
    local a={time=20,distance=100,id=9}
    local b={time=10,distance=1,id=8}
    local c={time=20,distance=1,id=7}
    local d={time=20,distance=1,id=4}
    local t={d,c,a,b}
    for i,x in ipairs(t) do
        for j,y in ipairs(t) do eq(m.before(x,y),i<j,"pair "..i.."/"..j) end
    end
end
cases[11]=function()
    local r={id=4,generation=7}
    local c={id=4,generation=7,alive=true}
    eq(m.canApply(r,c),true,"current")
    c.generation=8
    eq(m.canApply(r,c),false,"borrowed again")
    c.generation=7
    c.id=5
    eq(m.canApply(r,c),false,"swapped")
    c.id=4
    c.alive=false
    eq(m.canApply(r,c),false,"disposed")
end
cases[12]=function()
    local current={period=1,level=4,run=10,visible=true}
    local function test(p,l,r,history,page)
        local a,b=m.accept(current,{period=p,level=l,run=r})
        eq(a,history,"history")
        eq(b,page,"page")
    end
    test(1,4,10,true,true)
    test(1,4,9,true,false)
    test(1,5,10,false,false)
    test(2,4,10,false,false)
    current.visible=false
    test(1,4,10,true,false)
end
local fail=0
for n=1,#cases do
    if not week or n==week then
        local prev=checks
        local runner=coroutine.create(cases[n])
        local ok,err=coroutine.resume(runner)
        if ok and coroutine.status(runner)=="dead" then
            print(string.format("Week %02d PASS (%d checks)",n,checks-prev))
        else
            fail=fail+1
            print(string.format("Week %02d %s",n,tostring(err)))
        end
    end
end
if fail>0 then os.exit(1) end
