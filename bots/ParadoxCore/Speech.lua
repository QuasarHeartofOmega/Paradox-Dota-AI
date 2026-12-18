-- ParadoxCore/Speech.lua : original Paradox code. Kindness-tiered, multilingual, context-aware.
local P=require(GetScriptDirectory().."/ParadoxCore/Persona")
local S={}
local PROFANE_RU={"бля","блядь","сука","хуй","пизд","ебат","ебан","нахуй","охуе","заеб","мудак","гандон","ублюд","дерьм","чёрт","черт","елд"}
local PROFANE_EN={"fuck","shit","bitch","damn","asshole","bastard","dick","crap","wtf","stfu","idiot","noob","trash","garbage"}
function S.DetectProfanity(text)
    local t=string.lower(text or "")
    for _,w in ipairs(PROFANE_RU) do if string.find(t,w,1,true) then return true end end
    for _,w in ipairs(PROFANE_EN) do if string.find(t,w,1,true) then return true end end
    return false
end
-- pools[lang][context][tier]
local L={
 ru={
  kill={toxic={"ебать, я его уничтожил","соси, нуб","лежать, собака","изи катка, чурки"},normal={"готово","минус один","хорошо зашёл","есть контакт"},polite={"получилось","удачный ганг","хорошая работа"}},
  death={toxic={"да блядь, лаги","сука, где тиммейты","пиздец, фокуснули"},normal={"не повезло","фокуснули","моя ошибка"},polite={"бывает","в следующий раз аккуратнее","нужна помощь"}},
  gank={toxic={"гангните мид, блядь","идите сюда, ебать","быстро ганг, сука"},normal={"ганг мид пожалуйста","нужен ганг","помогите с гангом"},polite={"не могли бы вы гангнуть?","нужна помощь на линии","прикройте, пожалуйста"}},
  roshan={toxic={"рошан, блядь, быстро","смок и рош, ебать"},normal={"рошан, смок","идём на рошана"},polite={"предлагаю рошана","смок на рошана?"}},
  push={toxic={"пушьте, сука","ломаем башню, ебать"},normal={"пушим","давите линию"},polite={"давайте пушить","аккуратно пушим"}},
  farm={toxic={"фармлю, не мешайте, блядь","мне нужен фарм, отвалите"},normal={"фармлю","иду фармить"},polite={"пойду фармить","нужно добрать предметы"}},
  lotus={toxic={"беру лотус, отвалите","лотус мой, сука"},normal={"беру лотус","иду за лотусом"},polite={"возьму лотос","подлечусь лотосом"}},
  jungle={toxic={"это мой кемп, блядь","не лезь в мой лес"},normal={"этот кемп мой","фармлю лес"},polite={"я возьму этот кемп","фармлю нейтралов"}},
  mistake={toxic={"ты чё творишь, мудак","ебать ты нуб","куда пошёл, идиот"},normal={"аккуратнее","не стоит так","осторожно"},polite={"будь осторожнее","лучше отойти","аккуратнее под башней"}},
  profanity={toxic={"сам такой, пиздуй","рот закрой, сука","ах ты ж блядь"},normal={"полегче","без оскорблений","спокойнее"},polite={"давайте без ругани","играем спокойно","вежливее, пожалуйста"}},
  generic={toxic={"чат, вы живые?","ебать вы молчуны"},normal={"ок","играем","понял"},polite={"принято","хорошо","играем"}},
 },
 en={
  kill={toxic={"get rekt noob","sit down dog","ez game trash","destroyed, bitch"},normal={"got him","minus one","nice gank","clean"},polite={"well played","good kill","nice one"}},
  death={toxic={"fucking lag","where is my team shit","focused, damn it"},normal={"unlucky","focused","my bad"},polite={"it happens","next time careful","need help"}},
  gank={toxic={"gank mid now fuck","come here bitch","gank fast damn"},normal={"gank mid please","need a gank","help with gank"},polite={"could you gank?","need help on lane","please cover"}},
  roshan={toxic={"rosh now fuck","smoke rosh damn"},normal={"rosh, smoke","lets rosh"},polite={"suggest roshan","smoke to rosh?"}},
  push={toxic={"push you shits","break tower fuck"},normal={"pushing","push lane"},polite={"lets push","careful push"}},
  farm={toxic={"im farming fuck off","need farm leave"},normal={"farming","going to farm"},polite={"going to farm","need items"}},
  lotus={toxic={"lotus mine fuck off","taking lotus bitch"},normal={"taking lotus","going lotus"},polite={"taking lotus","healing with lotus"}},
  jungle={toxic={"my camp fuck","dont touch my jungle"},normal={"this camp is mine","farming jungle"},polite={"ill take this camp","farming neutrals"}},
  mistake={toxic={"what are you doing idiot","you noob fuck","where going moron"},normal={"careful","dont do that","watch out"},polite={"be careful","better back off","careful under tower"}},
  profanity={toxic={"stfu yourself","shut it bitch","fuck you too"},normal={"easy there","no insults","calm down"},polite={"lets keep it clean","play calm","be polite please"}},
  generic={toxic={"chat you alive?","fuck you silent"},normal={"ok","playing","got it"},polite={"roger","good","lets play"}},
 },
 zh={
  kill={toxic={"菜鸡坐下","垃圾闭嘴"},normal={"击杀","漂亮","干得好"},polite={"打得好","配合不错"}},
  death={toxic={"该死卡了","队友呢"},normal={"可惜","被集火","我的锅"},polite={"没关系","下次小心"}},
  gank={toxic={"快来抓快"},normal={"求抓","需要支援"},polite={"能来抓一下吗"}},
  roshan={normal={"打盾","开雾打盾"},polite={"建议打盾"},toxic={"快打盾"}},
  push={normal={"推","推塔"},polite={"一起推"},toxic={"快推"}},
  farm={normal={"刷钱","去刷"},polite={"我去刷钱"},toxic={"别打扰我刷"}},
  lotus={normal={"拿莲花"},polite={"我去拿莲花"},toxic={"莲花我的"}},
  jungle={normal={"这个野我的"},polite={"我打这个野"},toxic={"别抢我野"}},
  mistake={normal={"小心","别这样"},polite={"请小心"},toxic={"你会不会玩"}},
  profanity={normal={"别骂人","冷静"},polite={"请文明"},toxic={"闭嘴"}},
  generic={normal={"好","打吧"},polite={"收到"},toxic={"说话啊"}},
 },
 ja={
  kill={toxic={"雑魚が座れ","ゴミ黙れ"},normal={"キル","ナイス","いいぞ"},polite={"ナイスプレイ","いい連携"}},
  death={toxic={"くそラグ","チームどこ"},normal={"残念","集中された","僕のミス"},polite={"仕方ない","次は慎重に"}},
  gank={toxic={"早くガンクしろ"},normal={"ガンクお願い","支援欲しい"},polite={"ガンクしてくれますか"}},
  roshan={normal={"ロシャン","スマークロシャン"},polite={"ロシャン提案"},toxic={"早くロシャン"}},
  push={normal={"プッシュ","塔折る"},polite={"一緒にプッシュ"},toxic={"早く押せ"}},
  farm={normal={"ファーム","稼ぐ"},polite={"ファームします"},toxic={"邪魔するな"}},
  lotus={normal={"ロータス取る"},polite={"ロータス取ります"},toxic={"ロータスは俺の"}},
  jungle={normal={"このキャンプ俺の"},polite={"このキャンプ取ります"},toxic={"俺の森に入るな"}},
  mistake={normal={"気をつけて","やめとけ"},polite={"慎重に"},toxic={"何やってる"}},
  profanity={normal={"暴言やめろ","落ち着け"},polite={"言葉遣いを"},toxic={"黙れ"}},
  generic={normal={"ok","プレイ"},polite={"了解"},toxic={"喋れよ"}},
 },
}
local function pick(lang,ctx,tier)
    local langT=L[lang] or L.en
    local ctxT=langT[ctx] or langT.generic
    local pool=ctxT[tier] or ctxT.normal or ctxT.polite
    if not pool or #pool==0 then pool=(L.en[ctx] or L.en.generic).normal end
    return pool[RandomInt(1,#pool)]
end
function S.GetReply(text,lang,bot)
    local tier=P.Tier(bot)
    if S.DetectProfanity(text) then return pick(lang,"profanity",tier) end
    local t=string.lower(text or "")
    local kw={gank={"gank","ганг","抓","ガンク","help","помоги"},roshan={"roshan","рош","盾","ロシャン"},push={"push","пуш","推","プッシュ"},farm={"farm","фарм","刷","ファーム"},lotus={"lotus","лотус","莲花","ロータス"},gg={"gg","гг"},gl={"gl","hf","удачи"}}
    for ctx,words in pairs(kw) do for _,w in ipairs(words) do if string.find(t,w,1,true) then return pick(lang,ctx,tier) end end end
    if RandomInt(1,100)<=25 then return pick(lang,"generic",tier) end
    return nil
end
function S.CommentAction(bot,action,lang)
    if RandomInt(1,100) > 30 + P.Kindness(bot)*3 then return nil end
    return pick(lang or "en",action,P.Tier(bot))
end
return S
