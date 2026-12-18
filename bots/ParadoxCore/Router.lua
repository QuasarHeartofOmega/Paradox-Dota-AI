-- ParadoxCore/Router.lua : original Paradox code. Chat command/message routing.
local Co=require(GetScriptDirectory().."/ParadoxCore/Coach")
local Cm=require(GetScriptDirectory().."/ParadoxCore/Comms")
local R={}
function R.OnChat(msg)
    if msg==nil then return end
    local text=msg.string or ""
    local pid=msg.player_id
    local t=string.lower(text)
    if string.find(t,"!coach") or string.find(t,"!hints") then
        local on=Co.Toggle(pid)
        local bot=GetBot()
        if bot then pcall(function() bot:ActionImmediate_Chat(on and "Coach hints ON / Подсказки включены" or "Coach hints OFF / Подсказки выключены",true) end) end
        return
    end
    if string.find(t,"!gank") then
        Cm.OnPlayerRequest(pid,text)
        return
    end
    Cm.OnPlayerRequest(pid,text)
end
return R
