local Players=game:GetService("Players")
local HS=game:GetService("HttpService")
local DSS=game:GetService("DataStoreService")
local MPS=game:GetService("MarketplaceService")
local RS=game.ReplicatedStorage
local R=require(RS.Rots)
local SHOP=require(RS.ShopConfig)
local Do,Msg=RS.Net.Do,RS.Net.Msg
local V,C=Vector3.new,Color3.fromRGB
local okS,store=pcall(DSS.GetDataStore,DSS,"Grove_v2")
local Guns=require(RS.Guns)
local GUNS={} for i,g in Guns.List do GUNS[i]={g[1],g[4],g[6],g[5],g[9]} end
-- name, price, range per shot
local DUMMY={}
for _,d in ipairs({{"Cardboard",1,1},{"Wood",50,2},{"Stone",500,5},{"Iron",5e3,10},{"Toaster",40e3,15},{"Noob",250e3,25},{"Gold",1e6,50},{"Croissant",4e6,100},{"Frost",15e6,150},{"Emerald",60e6,250},{"Electric",250e6,400},{"Magma",1e9,750},
 {"Obsidian",4e9,1200},{"Chinlet",15e9,2500},{"Inferno",60e9,5000},{"Titan",250e9,10e3},{"Mecha",1e12,15e3},{"Crystal",15e12,50e3},{"Glitch",250e12,200e3},{"Diamond",1e15,400e3},{"Solar",15e15,2e6},{"Galaxy",200e15,6e6},{"Rainbow",3e18,25e6},{"Void",400e18,344e6}}) do
 table.insert(DUMMY,{d[1],d[3],d[2]})
end
-- price of the next +2 pen slots, keyed by slots bought with cash (rebirth slots come on top)
local SLOTCOST={[10]=20000,[12]=250000}
local function rebirthCost(d) return 1e6*10^d.rebirths end
local live=Instance.new("Model") live.Name="Walkers" live.ModelStreamingMode=Enum.ModelStreamingMode.Persistent live.Parent=workspace
local penned=Instance.new("Model") penned.Name="Penned" penned.ModelStreamingMode=Enum.ModelStreamingMode.Persistent penned.Parent=workspace
local function node(parent,k,s,gold,pos,off)
 local p=Instance.new("Part") p.Name="Rot" p.Anchored=true p.Transparency=1 p.CanCollide=false p.CanQuery=false p.Size=V(1,1,1) p.Position=pos
 p:SetAttribute("Kind",k) p:SetAttribute("Size",s) p:SetAttribute("Gold",gold) p:SetAttribute("Off",off) p.Parent=parent return p
end
-- the eight creatures of a zone stand deeper the rarer they are
local function spawnIn(k)
 local zone,slot=R.zoneOfKind(k),(k-1)%8
 node(live,k,1,math.random(40)==1 and 3 or false,V(0,-22,-((zone-1)*R.ZoneLength+18+slot*22+math.random(0,12))),math.random()*112)
end
for zone=1,#R.Zones do
 local first=(zone-1)*8+1
 for k=first,first+7 do spawnIn(k) end
 for _,k in {first,first,first+1,first+2} do spawnIn(k) end
end

local data,taken={},{}
local function range(d) local _,bonus=R.trails(d.index) return math.floor((d.range+GUNS[d.gun][4])*(1+bonus)) end
local function has(d,key) return d.pass~=nil and d.pass[key]==true end
local function income(d) local n=0 for _,e in d.pen do n+=R.income(e.k,e.s,e.g) end local cash=R.trails(d.index) return math.floor(n*(has(d,"money2") and 2 or 1)*(1+.25*d.rebirths)*(1+cash)) end
local function setTrail(plr)
 local d=data[plr] local ch=plr.Character local root=ch and ch:FindFirstChild("HumanoidRootPart") if not d or not root then return end
 local _,_,best=R.trails(d.index)
 local old=root:FindFirstChild("IndexTrail") if old then if old:GetAttribute("Tier")==best then return end old:Destroy() end
 if best==0 then return end
 local t=Instance.new("Trail") t.Name="IndexTrail" t:SetAttribute("Tier",best)
 local a=Instance.new("Attachment") a.Position=V(0,1,0) a.Parent=root local b=Instance.new("Attachment") b.Position=V(0,-2,0) b.Parent=root
 t.Attachment0=a t.Attachment1=b t.Color=ColorSequence.new(R.Zones[best][6]) t.Transparency=NumberSequence.new(.2,1) t.Lifetime=.8 t.LightEmission=.6 t.Parent=root
end
local CODES={RELEASE={cash=5000},SNIPE={lucky=3},MUSHROOM={range=100}}
local function checkPasses(plr,d)
 for _,it in SHOP do if it.group=="pass" and it.id~=0 then
  local ok,own=pcall(MPS.UserOwnsGamePassAsync,MPS,plr.UserId,it.id) if ok and own then d.pass[it.key]=true end
 end end
end
local function push(plr)
 local d=data[plr] if not d then return end
 plr:SetAttribute("State",HS:JSONEncode({cash=math.floor(d.cash),range=d.range,total=range(d),zone=R.zone(range(d)),gun=d.gun,owned=d.owned,pen=d.pen,bag=d.bag,index=d.index,
  dummy=d.dummy,skin=d.skin,skins=d.skins,dice=d.dice,lucky=d.lucky,shots=d.shots,gift=d.gift,claimed=d.claimed,pass=d.pass,slots=d.slots,plot=d.plot,training=d.training,income=income(d),rebirths=d.rebirths,rebirthCost=rebirthCost(d)}))
end
local function say(plr,t) Msg:FireClient(plr,"say",t) end
local function drawPen(plr)
 local d=data[plr] local f=penned:FindFirstChild(plr.Name) if f then f:Destroy() end
 f=Instance.new("Folder") f.Name=plr.Name f.Parent=penned
 local cx=-138+(d.plot-1)*46.5+21.5
 for i,e in d.pen do node(f,e.k,e.s,e.g,V(cx-13.5+((i-1)%4)*9,0,108+((i-1)//4)*11),0) end
end
local function byValue(a,b) return R.income(a.k,a.s,a.g)>R.income(b.k,b.s,b.g) end
local function stop(plr)
 local d=data[plr] if not d then return end d.training=false
 local h=plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
 if h then h.WalkSpeed=20 h.JumpHeight=7.2 end
end
local holdGun
local acts={}
function acts.aim(plr,d)
 local ch=plr.Character if not ch or d.training then return end
 ch:PivotTo(CFrame.lookAt(V(0,3.5,5),V(0,3.5,-50)))
 return true
end
function acts.shoot(plr,d,target)
 if typeof(target)~="Instance" or target.Parent~=live then return {err="It got away!"} end
 local ch=plr.Character local root=ch and ch:FindFirstChild("HumanoidRootPart")
 if not root or root.Position.Z<-8 or root.Position.Y<-5 or root.Position.Z>40 then return {err="Shoot from the orange ledge!"} end
 if os.clock()-(d.last or 0)<GUNS[d.gun][3] then return {err="Reloading..."} end
 local need=R.need(-target.Position.Z)
 if need>range(d) then return {err="Too Far! Needs "..R.short(need).." Range (you have "..R.short(range(d))..")"} end
 d.last=os.clock()
 local k=target:GetAttribute("Kind")
 local zone=R.zoneOfKind(k)
 -- every die multiplies into one luck score; bought dice upgrades add golden dice
 local rolls,luck={},1
 local set=GUNS[d.gun][5]
 for kind,info in ipairs({{set[1],1,4},{set[2]+d.dice-1,2,6},{set[3],5,12}}) do
  for _=1,info[1] do local n=math.random(info[2],info[3]) table.insert(rolls,{kind,n}) luck*=n end
 end
 -- the score is softened so the biggest guns still leave something to chase
 local eff=luck^0.6
 if d.lucky>0 then d.lucky-=1 eff*=4 end
 if has(d,"luck10") then eff*=10 end
 -- every 15th shot is a jackpot
 d.shots+=1
 local jackpot=d.shots%15==0
 if jackpot then eff*=40 end
 local size=1 for i=#R.Sizes,2,-1 do if math.random()<math.min(eff/R.Sizes[i][2],.6) then size=i break end end
 local mut=1 for i=#R.Mutations,2,-1 do if math.random()<math.min(eff*(i==3 and has(d,"gold5") and 5 or 1)/R.Mutations[i][4],.6) then mut=i break end end
 if jackpot then size=math.max(size,4) mut=math.max(mut,3) end
 mut=math.max(mut,R.mutIndex(target:GetAttribute("Gold")))
 local gold=mut>1 and mut or false
 local depthPos=target.Position
 target:Destroy() task.delay(3,spawnIn,k)
 d.caught+=1
 local _,_,before=R.trails(d.index)
 local key=k..(gold and "g" or "n") local isNew=not (d.index[k.."n"] or d.index[k.."g"]) d.index[key]=true
 local _,_,after=R.trails(d.index)
 local e={k=k,s=size,g=gold} local full=false
 if #d.pen<d.slots then table.insert(d.pen,e) table.sort(d.pen,byValue) else table.insert(d.bag,e) full=true end
 drawPen(plr)
 local odds=R.Odds[k]*R.Sizes[size][2]*R.Mutations[mut][4]
 task.delay(8,setTrail,plr)
 d.best=math.max(d.best,odds)
 if odds>=5000 then task.delay(10,function() Msg:FireAllClients("announce",{who=plr.DisplayName,name=(gold and R.Mutations[mut][1].." " or "")..(size>1 and R.Sizes[size][1].." " or "")..R.Kinds[k][1]:upper(),odds=odds}) end) end
 return {k=k,s=size,g=gold,new=isNew,rolls=rolls,luck=luck,full=full,odds=odds,zone=zone,jackpot=jackpot,trail=after~=before and R.Zones[zone][3] or nil}
end
local function spot(d) return -138+(d.plot-1)*46.5+21.5 end
function acts.train(plr,d)
 local ch=plr.Character local h=ch and ch:FindFirstChildOfClass("Humanoid")
 if not h or d.training then return end
 d.training=true h.WalkSpeed=0 h.JumpHeight=0 h:UnequipTools()
 local x=spot(d)
 ch:PivotTo(CFrame.lookAt(V(x,3.5,94),V(x,3.5,84)))
 task.spawn(function()
  local nextBonus=os.clock()+5
  task.wait(1.5)
  while d.training and data[plr]==d and plr.Character==ch do
   local before=R.zone(range(d))
   local gain=DUMMY[d.dummy][2]*(os.clock()<(d.boost or 0) and 2 or 1)*(has(d,"range2x") and 2 or 1)
   d.range+=gain push(plr) Msg:FireClient(plr,"hit",gain)
   local now=R.zone(range(d)) if now>before then Msg:FireClient(plr,"celebrate",{title="NEW ZONE UNLOCKED!",text=R.Zones[now][1],color=R.Zones[now][6]}) end
   if os.clock()>nextBonus then nextBonus=os.clock()+math.random(8,12) d.offer=os.clock()+3 Msg:FireClient(plr,"bonus") end
   task.wait(.5/(1+.15*d.rebirths))
  end
  stop(plr)
 end)
end
function acts.boost(plr,d) if d.training and os.clock()<(d.offer or 0) then d.offer=0 d.boost=os.clock()+5 return "x2 Range for 5 seconds!" end end
function acts.rebirth(plr,d)
 local cost=rebirthCost(d)
 if d.cash<cost then return "Rebirth needs $"..R.short(cost) end
 stop(plr)
 d.rebirths+=1 d.slots+=1 d.cash=0 d.range=10 d.gun=1 d.owned={["1"]=true} d.dummy=1
 if plr.Character then holdGun(plr.Character) end drawPen(plr)
 return "Rebirth "..d.rebirths.."! +25% cash, +15% training speed, +1 pen slot"
end
function acts.leave(plr,d) stop(plr) if plr.Character then plr.Character:PivotTo(CFrame.new(spot(d),4,97)) end end
function acts.home(plr,d) if plr.Character then plr.Character:PivotTo(CFrame.lookAt(V(spot(d)-6,3.5,93),V(spot(d)-6,3.5,130))) end end
function acts.back(plr) if plr.Character then plr.Character:PivotTo(CFrame.new(0,3.5,16)) end end
local SKINS={{0,C(255,140,40)},{2500,C(90,220,70)},{25000,C(255,80,200)},{250000,C(90,190,255)}}
function acts.skin(plr,d,i)
 local k=SKINS[i] if not k then return end
 if not d.skins[tostring(i)] then if d.cash<k[1] then return "Not enough cash" end d.cash-=k[1] d.skins[tostring(i)]=true end
 d.skin=i if plr.Character then holdGun(plr.Character) end
 return "Skin equipped"
end
function acts.gun(plr,d,i)
 local g=GUNS[i] if not g then return end
 if not d.owned[tostring(i)] then if d.cash<g[2] then return "Not enough cash" end d.cash-=g[2] d.owned[tostring(i)]=true end
 d.gun=i if plr.Character then holdGun(plr.Character) end return "Equipped "..g[1]
end
function acts.pickup(plr,d,i) local e=d.pen[i] if not e then return end table.remove(d.pen,i) table.insert(d.bag,e) drawPen(plr) end
function acts.sell(plr,d,a)
 if type(a)~="table" or (a.from~="pen" and a.from~="bag") then return end
 local e=d[a.from][a.i] if not e then return end
 table.remove(d[a.from],a.i) local v=R.income(e.k,e.s,e.g)*30 d.cash+=v drawPen(plr) return "Sold for $"..R.short(v)
end
function acts.sellMany(plr,d,list)
 if type(list)~="table" or #list>500 then return end
 local pick={pen={},bag={}}
 for _,a in list do
  if type(a)~="table" or not pick[a.from] then return end
  local e=d[a.from][a.i]
  if not e or e.k~=a.k or e.s~=a.s or (e.g and true or false)~=(a.g and true or false) then return "Your brainrots changed, try again" end
  pick[a.from][a.i]=true
 end
 local total,count=0,0
 for from,set in pick do
  for i=#d[from],1,-1 do if set[i] then local e=d[from][i] total+=R.income(e.k,e.s,e.g)*30 count+=1 table.remove(d[from],i) end end
 end
 if count==0 then return end
 d.cash+=total drawPen(plr) return "Sold "..count.." for $"..R.short(total)
end
function acts.claim(plr,d,key)
 if type(key)~="string" or #key>4 then return end
 if not d.index[key] or d.claimed[key] then return end
 local k,v=key:match("^(%d+)([gn])$") k=tonumber(k) if not k then return end
 d.claimed[key]=true
 d.cash+=R.income(k,1,v=="g")*50 d.range+=k*20
 return "Reward claimed!"
end
function acts.gift(plr,d)
 if os.time()<d.gift then return "Free chest ready in "..(d.gift-os.time()).."s" end
 d.gift=os.time()+300 local v=100+income(d)*60 d.cash+=v return "Free chest: +$"..R.short(v)
end
function acts.best(plr,d)
 local all={} for _,e in d.pen do table.insert(all,e) end for _,e in d.bag do table.insert(all,e) end
 table.sort(all,byValue) d.pen,d.bag={},{}
 for i,e in all do table.insert(i<=d.slots and d.pen or d.bag,e) end drawPen(plr) return "Equipped your best!"
end
function acts.code(plr,d,text)
 if type(text)~="string" or #text>32 then return "Invalid code" end
 local key=text:upper():gsub("%s","")
 local reward=CODES[key] if not reward then return "Invalid code" end
 if d.codes[key] then return "Code already used" end
 d.codes[key]=true
 d.cash+=reward.cash or 0 d.lucky+=reward.lucky or 0 d.range+=reward.range or 0
 return "Code redeemed!"
end
MPS.PromptGamePassPurchaseFinished:Connect(function(plr,id,bought)
 local d=data[plr] if not d or not bought then return end
 for _,it in SHOP do if it.group=="pass" and it.id==id then d.pass[it.key]=true push(plr) end end
end)
Do.OnServerInvoke=function(plr,a,arg)
 local d=data[plr] if not d or type(a)~="string" or not acts[a] then return end
 local out=acts[a](plr,d,arg) push(plr) return out
end

-- Robux products (ids live in ShopConfig)
MPS.ProcessReceipt=function(info)
 local plr=Players:GetPlayerByUserId(info.PlayerId) local d=plr and data[plr]
 if not d or not d.canSave then return Enum.ProductPurchaseDecision.NotProcessedYet end
 if table.find(d.receipts,info.PurchaseId) then return Enum.ProductPurchaseDecision.PurchaseGranted end
 for _,it in SHOP do
  if it.id~=0 and it.id==info.ProductId then
   if it.group=="dice" then d.dice=math.max(d.dice,it.amount) elseif it.group=="lucky" then d.lucky+=it.amount
   elseif it.group=="cash" then d.cash+=it.amount else d.range+=it.amount end
   table.insert(d.receipts,info.PurchaseId) push(plr)
   return Enum.ProductPurchaseDecision.PurchaseGranted
  end
 end
 return Enum.ProductPurchaseDecision.NotProcessedYet
end

local SKINCOL={[2]=C(90,220,70),[3]=C(255,80,200),[4]=C(90,190,255)}
function holdGun(ch)
 local plr=Players:GetPlayerFromCharacter(ch) local d=plr and data[plr] if not d then return end
 local hand=ch:WaitForChild("RightHand",5) or ch:FindFirstChild("Right Arm") if not hand then return end
 local old=ch:FindFirstChild("HeldGun") if old then old:Destroy() end
 local g=Guns.build(d.gun,false) g.Name="HeldGun"
 for _,p in g:GetChildren() do if p.Name=="Accent" and SKINCOL[d.skin] then p.Color=SKINCOL[d.skin] end end
 g:PivotTo(hand.CFrame*CFrame.Angles(math.rad(-90),0,0))
 local w=Instance.new("WeldConstraint") w.Part0=hand w.Part1=g.PrimaryPart w.Parent=g.PrimaryPart
 g.Parent=ch
end

-- world: plot headers, plot signs, boards, free chest
local extra=Instance.new("Folder") extra.Name="Extras" extra.Parent=workspace
local function part(size,cf,col) local p=Instance.new("Part") p.Anchored=true p.Size=size p.CFrame=cf p.Color=col p.Material=Enum.Material.SmoothPlastic p.Parent=extra return p end
local function label(parent,t,col,y,h) local l=Instance.new("TextLabel") l.BackgroundTransparency=1 l.Size=UDim2.fromScale(1,h or 1) l.Position=UDim2.fromScale(0,y or 0) l.TextScaled=true l.Font=Enum.Font.FredokaOne l.TextColor3=col or C(255,255,255) l.Text=t l.Parent=parent
 local k=Instance.new("UIStroke") k.Thickness=3 k.Parent=l return l end
local function billboard(p,w,h) local b=Instance.new("BillboardGui") b.Size=UDim2.fromScale(w,h) b.MaxDistance=280 b.Parent=p return b end
local short=R.short
local function prompt(p,a,fn) local q=Instance.new("ProximityPrompt") q.ActionText=a q.RequiresLineOfSight=false q.MaxActivationDistance=11 q.Parent=p q.Triggered:Connect(function(plr) local d=data[plr] if d then fn(plr,d) push(plr) end end) end
local function board(x,z)
 local p=part(V(11,7,.8),CFrame.new(x,5,z),C(130,85,42))
 for _,dx in {-5.5,5.5} do part(V(1.2,9,1.2),CFrame.new(x+dx,4.5,z),C(95,60,30)) end
 local gui=Instance.new("SurfaceGui") gui.Face=Enum.NormalId.Front gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud gui.PixelsPerStud=40 gui.Parent=p
 local top=label(gui,"",nil,.05,.48) local btn=Instance.new("Frame") btn.Size=UDim2.fromScale(.7,.34) btn.Position=UDim2.fromScale(.15,.59) btn.BackgroundColor3=C(110,225,60) btn.Parent=gui
 Instance.new("UICorner",btn).CornerRadius=UDim.new(.25,0) return p,top,label(btn,"")
end
local headers,signs={},{}
for i=1,6 do
 local x0=-138+(i-1)*46.5
 local a=part(V(1,1,1),CFrame.new(x0+21.5,15,101),C(0,0,0)) a.Transparency=1 a.CanCollide=false
 local bb=billboard(a,13,10) local img=Instance.new("ImageLabel") img.BackgroundColor3=C(60,110,50) img.Size=UDim2.fromScale(.5,.65) img.Position=UDim2.fromScale(.25,0) img.Visible=false img.Parent=bb
 Instance.new("UICorner",img).CornerRadius=UDim.new(1,0) local ring=Instance.new("UIStroke") ring.Color=C(130,230,90) ring.Thickness=5 ring.Parent=img
 headers[i]={img=img,name=label(bb,"",nil,0,.14),inc=label(bb,"",C(120,255,100),.66,.26)}
 local p1,t1,c1=board(x0+7,98)
 prompt(p1,"Upgrade dummy",function(plr,d)
  if d.plot~=i then return end local nx=DUMMY[d.dummy+1]
  if not nx then return say(plr,"Dummy is maxed!") end
  if d.cash<nx[3] then return say(plr,"Need $"..short(nx[3])) end
  d.cash-=nx[3] d.dummy+=1 say(plr,nx[1].." dummy: +"..nx[2].." Range per shot")
 end)
 local p2,t2,c2=board(x0+36,98)
 prompt(p2,"Upgrade plot",function(plr,d)
  if d.plot~=i then return end local cost=SLOTCOST[d.slots-d.rebirths]
  if not cost then return say(plr,"Plot is maxed!") end
  if d.cash<cost then return say(plr,"Need $"..short(cost)) end
  d.cash-=cost d.slots+=2 say(plr,"Plot now holds "..d.slots.."!")
 end)
 signs[i]={t1,c1,t2,c2}
end
local boards={}
for i,b in {{"MOST SNIPES",C(235,165,35)},{"TOP MONEY",C(80,200,60)},{"LUCKIEST",C(150,75,225)}} do
 local z=95+(i-1)*19
 part(V(.8,20,16.6),CFrame.new(158,11,z),C(235,190,60))
 local p=part(V(1,18,15),CFrame.new(157.4,11,z),C(35,40,75))
 local gui=Instance.new("SurfaceGui") gui.Face=Enum.NormalId.Left gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud gui.PixelsPerStud=30 gui.Parent=p
 local head=Instance.new("Frame") head.Size=UDim2.fromScale(1,.16) head.BackgroundColor3=b[2] head.Parent=gui label(head,b[1])
 boards[i]=label(gui,"",nil,.19,.78)
end
local chest=part(V(8,4,5.5),CFrame.new(143,2,62),C(185,40,45))
part(V(8.4,2.4,5.9),CFrame.new(143,5,62),C(215,55,50)) for _,x in {-3,0,3} do part(V(.9,6.4,6.1),CFrame.new(143+x,3.2,62),C(255,200,45)) end
local cl=billboard(chest,10,4) cl.StudsOffsetWorldSpace=V(0,7,0) label(cl,"FREE",C(255,230,70),0,.6) label(cl,"Ready every 5 min",nil,.62,.3)
prompt(chest,"Claim",function(plr,d)
 if os.time()<d.gift then return say(plr,"Ready in "..(d.gift-os.time()).."s") end
 d.gift=os.time()+300 local v=100+income(d)*60 d.cash+=v say(plr,"+$"..short(v))
end)

local KEYS={"cash","range","gun","owned","pen","bag","index","dummy","dice","lucky","slots","caught","best","gift","receipts","skin","skins","codes","claimed","rebirths","v2","shots"}
local function join(plr)
 local plot for i=1,6 do if not taken[i] then plot=i break end end
 if not plot then plr:Kick("Server full") return end taken[plot]=plr
 local d={cash=0,range=10,gun=1,owned={["1"]=true},pen={},bag={},index={},dummy=1,dice=1,lucky=0,slots=10,rebirths=0,shots=0,caught=0,best=0,gift=0,receipts={},codes={},claimed={},pass={},skin=1,skins={["1"]=true}}
 if okS then local ok,sv=pcall(store.GetAsync,store,"u"..plr.UserId) d.canSave=ok if ok and sv then for k,v in sv do d[k]=v end if not sv.v2 then d.slots+=2 end end end
 d.v2=true
 d.plot=plot d.training=false data[plr]=d d.pass={} task.spawn(function() checkPasses(plr,d) push(plr) end)
 local function onChar(ch) d.training=false task.wait(0.3) holdGun(ch) setTrail(plr) local h=ch:FindFirstChildOfClass("Humanoid") if h then h.WalkSpeed=20 end end
 plr.CharacterAdded:Connect(onChar) if plr.Character then task.spawn(onChar,plr.Character) end
 task.spawn(function() local ok,url=pcall(Players.GetUserThumbnailAsync,Players,plr.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150) if ok then headers[plot].img.Image=url end end)
 drawPen(plr) push(plr)
end
local function save(plr)
 local d=data[plr] if not d or not d.canSave then return end
 local t={} for _,k in KEYS do t[k]=d[k] end
 pcall(store.SetAsync,store,"u"..plr.UserId,t)
end
Players.PlayerAdded:Connect(join) for _,p in Players:GetPlayers() do task.spawn(join,p) end
Players.PlayerRemoving:Connect(function(p) save(p) if data[p] then taken[data[p].plot]=nil end data[p]=nil local f=penned:FindFirstChild(p.Name) if f then f:Destroy() end end)
game:BindToClose(function() for _,p in Players:GetPlayers() do save(p) end end)
local tick=0
while true do
 task.wait(.25) tick+=1
 for p,d in data do
  local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  if root and not d.training and (V(root.Position.X,0,root.Position.Z)-V(spot(d),0,84)).Magnitude<6.5 then acts.train(p,d) push(p) end
  if root and root.Position.Y<-10 then p.Character:PivotTo(CFrame.new(0,5,60)) end
  if tick%4==0 then d.cash+=income(d) push(p) end
 end
 if tick%8==0 then
  local list={} for p,d in data do table.insert(list,{p,d}) end
  for bi,key in {"caught","cash","best"} do
   table.sort(list,function(a,b) return a[2][key]>b[2][key] end)
   local t={} for r,x in list do table.insert(t,r..". "..x[1].DisplayName.."   "..(bi==2 and "$" or bi==3 and "1 in " or "")..short(x[2][key])) end
   for _=#t+1,6 do table.insert(t,"-") end boards[bi].Text=table.concat(t,"\n")
  end
  for i=1,6 do local h,sg=headers[i],signs[i] local plr=taken[i] local d=plr and data[plr]
   h.img.Visible=d~=nil h.name.Text=d and plr.DisplayName or "" h.inc.Text=d and ("$"..short(income(d)).."/s") or ""
   local nx=d and DUMMY[d.dummy+1]
   local tier=d and d.dummy or 1
   if h.tier~=tier then h.tier=tier
    local models=RS:FindFirstChild("Models") local tpl=models and models.Dummies:FindFirstChild(DUMMY[tier][1])
    local stand=workspace.Map.Stations["Dummy"..i]
    local custom=tpl and not tpl:GetAttribute("Placeholder")
    local col=tpl and tpl:GetAttribute("Color")
    if h.custom then h.custom:Destroy() h.custom=nil end
    for _,q in stand:GetDescendants() do if q:IsA("BasePart") then
     if not q:GetAttribute("Base") then q:SetAttribute("Base",q.Color) q:SetAttribute("BaseT",q.Transparency) end
     q.Transparency=custom and 1 or q:GetAttribute("BaseT")
     if q.Size.X>1 and q.Position.Y>4 then q.Color=(not custom and col) or q:GetAttribute("Base") end
    end end
    if custom then local c=tpl:Clone() c:PivotTo(CFrame.lookAt(V(-138+(i-1)*46.5+21.5,0,84),V(-138+(i-1)*46.5+21.5,0,100))) for _,q in c:GetDescendants() do if q:IsA("BasePart") then q.Anchored=true end end c.Parent=extra h.custom=c end
   end
   sg[1].Text=d and (nx and ("DUMMY UPGRADE\n> "..nx[1]:upper()) or "DUMMY MAXED") or "DUMMY UPGRADE" sg[2].Text=nx and ("$"..short(nx[3])) or "-"
   local slots=d and d.slots or 10 local cost=SLOTCOST[slots-(d and d.rebirths or 0)]
   sg[3].Text="🐾 "..slots..(cost and (" > "..(slots+2)) or " MAX") sg[4].Text=cost and ("$"..short(cost)) or "-"
  end
 end
end
