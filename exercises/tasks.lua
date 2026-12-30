-- 独立练习。只改这个文件，接口名称和参数顺序保持不变。
-- 先写预期，再从本目录运行 lua check.lua 1。切换数字可选周次。
-- 所有输入都是虚构数据，无须游戏工程或第三方库。
-- 把要实现的函数里的整行 TODO 替换为自己的代码。占位行仅用于通知检查器。
local M = {}

-- 01. team = {id=整数, units={角色编号, ...}}。给出可独立编辑的副本。
-- 成员数组可以为空。原表和结果互不影响。
function M.copyTeam(team)
    return coroutine.yield("TODO 01")
end

-- 02. grid 是一维、按行排列的矩形，w 是宽度，起点 start 从 1 开始。
-- 0 是障碍，color 是正整数。只染四向连通的同色格，直接修改 grid。
-- 返回无重复的变更索引数组，顺序不限。越界、障碍和同色点击返回空表。
function M.fill(grid, w, start, color)
    return coroutine.yield("TODO 02")
end

-- 03. nonTarget 为未达标格数，remaining 为剩余步数，均为非负整数。
-- 返回 "win"、"loss" 或 "play"。最后一步恰好达标视为胜利。
function M.outcome(nonTarget, remaining)
    return coroutine.yield("TODO 03")
end

-- 04. 关卡编号和窗口容量均为正整数，槽从 1 起算，满一圈后重复。
function M.slot(level, capacity)
    return coroutine.yield("TODO 04")
end

-- 05. state 包含 round, version, choice, allowed。
-- reply 包含 round, choice, allowed, open。sent 是查询发出时的本端选档版本。
-- 返回两个值，合并后的 choice 和 allowed，不改变输入。跨场次整包忽略。
-- 同场次总是接收权限。仍在投票且查询期间版本改变时保留已确认的选择。
function M.mergeVote(state, sent, reply)
    return coroutine.yield("TODO 05")
end

-- 06. 入夜后经过 t 秒。横幅结束或超时的时刻为 release，过渡耗时 fade。
-- 在释放前返回 "dusk"，过渡中 "fade"，结束时和结束后 "night"。时长可以为零。
function M.phase(t, release, fade)
    return coroutine.yield("TODO 06")
end

-- 07. 此刻能否发送？failures 是本轮已失败次数，last 是上次失败秒数。
-- 没失败过可以发。首次失败后等 10 秒，第二次等 20 秒。第三次后停止。
-- 请求在途时禁止重发。返回布尔值。
function M.mayRetry(now, failures, last, busy)
    return coroutine.yield("TODO 07")
end

-- 08. 已确认报价 quote 和最新状态 live 均有 cost, dose, stock 字段。
-- live.eligible 表示有资格。报价和用量必须相符且库存足够。
-- 本练习额外约定，使用药剂且处于验证后重试时，库存还要与快照一致。
-- 名单复制另练。此处只返回是否可发的布尔值。
function M.canHeal(quote, live, retry)
    return coroutine.yield("TODO 08")
end

-- 09. total 是总数，active 和 pending 是互不重叠的两批进阶单位。
-- 两批都按进阶单价 high 计算，余下按普通单价 low 计算。
-- 若两批合计超过总数，返回 nil。参数均为非负整数。
function M.power(total, active, pending, low, high)
    return coroutine.yield("TODO 09")
end

-- 10. 时间 time 降序，距离 distance 升序，编号 id 升序，都是小整数。
-- 返回 a 是否排在 b 前面。相同记录要返回 false。
function M.before(a,b)
    return coroutine.yield("TODO 10")
end

-- 11. request, current 含对象编号 id 和借用代次 generation。
-- 仅当 current.alive 为真且两个标识都相同时才可应用，返回布尔值。
function M.canApply(request, current)
    return coroutine.yield("TODO 11")
end

-- 12. current 与 ack 均含 period, level, run。current.visible 是界面可见性。
-- 已知均为同一玩家的成功响应。返回“能更新该期该关的历史成绩”
-- 和“能在当前页展示本局结算”两个布尔值。跨期或跨关都忽略。
-- 旧局或页面关闭只允许前者。本题约定不代表实际游戏协议。
function M.accept(current, ack)
    return coroutine.yield("TODO 12")
end

return M
