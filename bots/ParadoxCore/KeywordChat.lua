-- ParadoxCore/KeywordChat.lua : original Paradox code. Multilingual keyword chat, no HTTP.
local K = {}
local RULES = {
  { keywords={"gg","гг","good game"}, replies={ en={"gg","well played","gg wp"}, ru={"гг","хорошая игра","гг вп"}, zh={"gg","打得好"}, ja={"gg","いい試合"} } },
  { keywords={"gl","hf","удачи","glhf"}, replies={ en={"gl hf","have fun","u too"}, ru={"удачи","приятной игры","взаимно"}, zh={"祝好运","玩得开心"}, ja={"頑張って","楽しもう"} } },
  { keywords={"ez","изи","easy"}, replies={ en={"sure ;)","not really","close one"}, ru={"ну да ;)","не сказала бы","близко было"}, zh={"呵呵","并不"}, ja={"そうかな","僅差だった"} } },
  { keywords={"help","помоги","gank","ганг","roam"}, replies={ en={"omw","group up","ping it"}, ru={"иду","собираемся","пингани"}, zh={"来了","集合"}, ja={"行く","集合しよう"} } },
  { keywords={"roshan","рошан","рош"}, replies={ en={"ward it first","smoke then rosh","careful"}, ru={"сначала вард","смок и рош","осторожно"}, zh={"先插眼","开雾打"}, ja={"ワードしてから","スマークで"} } },
  { keywords={"push","пуш","tower","башня"}, replies={ en={"pushing","group push","back off"}, ru={"пушу","группой","отходим"}, zh={"推","集合推","撤退"}, ja={"プッシュ","集合","引こう"} } },
  { keywords={"noob","нуб","trash","мусор"}, replies={ en={"we play as a team","focus on the game",":)"}, ru={"играем командой","сосредоточься на игре",":)"}, zh={"我们是一个团队","专心打"}, ja={"チームでプレイ","ゲームに集中"} } },
  { keywords={"lag","лаг","ping","пинг"}, replies={ en={"same here","stable for me","pause?"}, ru={"у меня тоже","у меня стабильно","пауза?"}, zh={"我也卡","我这稳定"}, ja={"私も","こっちは安定"} } },
  { keywords={"bex","bogg","madness","безум"}, replies={ en={"stay spread out","don't clump up","careful of Madness"}, ru={"не кучкуйтесь","держите дистанцию","осторожно, Madness"}, zh={"别抱团","分散站"}, ja={"密集しない","距離を取って"} } },
}
local FALLBACK = { en={"ok","let's play","focus","nice"}, ru={"ок","играем","сосредоточимся","неплохо"}, zh={"好","打吧","专注"}, ja={"ok","プレイしよう","集中"} }
function K.GetReply(text, lang)
    lang = lang or "en"
    local t = string.lower(text or "")
    for _, rule in ipairs(RULES) do
        for _, kw in ipairs(rule.keywords) do
            if string.find(t, string.lower(kw), 1, true) then
                local pool = rule.replies[lang] or rule.replies.en
                return pool[RandomInt(1, #pool)]
            end
        end
    end
    if RandomInt(1,100) <= 20 then
        local pool = FALLBACK[lang] or FALLBACK.en
        return pool[RandomInt(1, #pool)]
    end
    return nil
end
return K
