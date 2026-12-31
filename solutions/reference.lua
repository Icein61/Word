-- 练习参考。先口述预测，再展开阅读。只使用虚构规则和普通 Lua 数据。
local M = {}

function M.copyTeam(team)
    local out = {id=team.id, units={}}
    for i, id in ipairs(team.units) do
        out.units[i] = id
    end
    return out
end

-- observe 是可选的演示观察器，不能改写盘面或队列。
function M.fill(grid, w, start, color, observe)
    local queue, head = {}, 1
    local old = grid[start]
    if old == nil or old == 0 or old == color then
        return queue
    end
    local function visit(i)
        if grid[i] ~= old then return end
        grid[i] = color
        queue[#queue+1] = i
    end
    visit(start)
    while head <= #queue do
        local i = queue[head]
        head = head + 1
        if (i-1) % w > 0 then visit(i-1) end
        if i % w > 0 then visit(i+1) end
        visit(i+w)
        visit(i-w)
        if observe then observe(i, head, queue, grid) end
    end
    return queue
end

function M.outcome(nonTarget, remaining)
    if nonTarget == 0 then return "win" end
    if remaining == 0 then return "loss" end
    return "play"
end

function M.slot(level, capacity)
    return (level-1) % capacity + 1
end

function M.mergeVote(state, sent, reply)
    if reply.round ~= state.round then
        return state.choice, state.allowed
    end
    local choice = reply.choice
    if reply.open and state.version ~= sent then
        choice = state.choice
    end
    return choice, reply.allowed
end

function M.phase(t, release, fade)
    if t < release then return "dusk" end
    if t < release + fade then return "fade" end
    return "night"
end

function M.mayRetry(now, failures, last, busy)
    if busy or failures >= 3 then return false end
    if failures == 0 then return true end
    local wait = failures == 1 and 10 or 20
    return now - last >= wait
end

function M.canHeal(quote, live, retry)
    if not live.eligible then return false end
    if live.cost ~= quote.cost then return false end
    if live.dose ~= quote.dose then return false end
    if live.stock < quote.dose then return false end
    if retry and quote.dose > 0 then
        return live.stock == quote.stock
    end
    return true
end

function M.power(total, active, pending, low, high)
    local upgraded = active + pending
    if upgraded > total then return nil end
    return upgraded * high + (total - upgraded) * low
end

function M.before(a, b)
    if a.time ~= b.time then return a.time > b.time end
    if a.distance ~= b.distance then
        return a.distance < b.distance
    end
    return a.id < b.id
end

function M.canApply(request, current)
    return current.alive == true
        and request.id == current.id
        and request.generation == current.generation
end

function M.accept(current, ack)
    local history = current.period == ack.period
        and current.level == ack.level
    local popup = history and current.visible
        and current.run == ack.run
    return history, popup
end

return M
