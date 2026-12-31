local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local TS=game:GetService("TweenService")
local HS=game:GetService("HttpService")
local MPS=game:GetService("MarketplaceService")
local RS=game.ReplicatedStorage
local R=require(RS:WaitForChild("Rots"))
local SHOP=require(RS:WaitForChild("ShopConfig"))
local Do,Msg=RS:WaitForChild("Net"):WaitForChild("Do"),RS.Net:WaitForChild("Msg")
local plr=Players.LocalPlayer
local cam=workspace.CurrentCamera
local V,C,U=Vector3.new,Color3.fromRGB,UDim2.new
pcall(function() game.StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false) game.StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) end)
local Guns=require(RS:WaitForChild("Guns"))
local function diceText(set) local t={} for i,n in ipairs({"Die","Gold","Rainbow"}) do if set[i]>0 then table.insert(t,set[i].." "..n) end end return table.concat(t," + ") end
local GUNS={} for i,g in Guns.List do GUNS[i]={g[1],g[4],diceText(g[9]),g[7]} end
local DICECOL={C(248,248,252),C(255,200,40),C(255,110,220)}
local TIERCOL={C(255,255,255),C(80,215,255),C(190,110,255),C(255,200,40),C(255,130,40),C(255,70,70),C(255,80,210),C(60,255,230)}
local SIZECOL={C(255,255,255),C(120,255,140),C(80,170,255),C(255,190,40),C(255,130,40),C(255,70,70),C(255,80,210),C(60,255,230)}
local mode="walk" -- walk, train, busy, aim, shot
local S={cash=0,range=10,total=10,zone=1,gun=1,pen={},bag={},index={},owned={["1"]=true},dummy=1,dice=1,lucky=0,slots=8,plot=1,income=0}
local function read() local j=plr:GetAttribute("State") if j then S=HS:JSONDecode(j) end end
local short=R.short
local function sfx(id,pitch,vol) local s=Instance.new("Sound") s.SoundId="rbxasset://sounds/"..id s.PlaybackSpeed=pitch or 1 s.Volume=vol or .5 s.Parent=game.SoundService s:Play() game.Debris:AddItem(s,3) end
local function tween(o,t,goal,style) local tw=TS:Create(o,TweenInfo.new(t,style or Enum.EasingStyle.Quad),goal) tw:Play() return tw end

-- UI kit (designed for 1100x720, scaled to any screen)
local function screen(name,order,full) local g=Instance.new("ScreenGui") g.Name=name g.ResetOnSpawn=false g.DisplayOrder=order g.ZIndexBehavior=Enum.ZIndexBehavior.Sibling g.IgnoreGuiInset=full or false g.Parent=plr:WaitForChild("PlayerGui")
 local root=Instance.new("Frame") root.BackgroundTransparency=1 root.Parent=g local sc=Instance.new("UIScale") sc.Parent=root
 local function fit() local v=cam.ViewportSize local k=math.min(v.X/1100,v.Y/720) sc.Scale=k root.Size=U(1/k,0,1/k,0) end
 cam:GetPropertyChangedSignal("ViewportSize"):Connect(fit) fit() return root end
local hud,over,cine=screen("HUD",1),screen("Over",5),screen("Cine",8,true)
local function corner(o,r) r=r or 5 if r<40 then r=math.min(r,5) end local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,r) c.Parent=o end
local FONT=Font.fromEnum(Enum.Font.FredokaOne)
local ITALIC=FONT
local function stroke(o,t,col,border) local s=Instance.new("UIStroke") s.Thickness=t s.Color=col or C(15,12,22) if border then s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border end s.Parent=o return s end
local function frame(par,pos,size,col,r) local f=Instance.new("Frame") f.Position=pos f.Size=size f.BackgroundColor3=col or C(30,30,40) f.BorderSizePixel=0 f.Parent=par corner(f,r) return f end
local function grad(o) local g=Instance.new("UIGradient") g.Rotation=90 g.Color=ColorSequence.new(C(255,255,255),C(238,205,222)) g.Parent=o end
local function text(par,pos,size,t,col,align,th) local l=Instance.new("TextLabel") l.Position=pos l.Size=size l.BackgroundTransparency=1 l.FontFace=FONT l.TextScaled=true l.Text=t l.TextColor3=col or C(255,255,255) l.TextXAlignment=align or Enum.TextXAlignment.Center l.Parent=par local c=l.TextColor3 stroke(l,th or 3,(c.R+c.G+c.B>2.7) and C(18,28,72) or c:Lerp(C(20,5,10),.72)) return l end
local NAVY,INK,RING=C(8,28,88),C(45,14,22),C(145,156,196)
local function pxSize(o)
 if o:IsA("ScreenGui") or o==nil then return 1100,720 end
 if o.Parent and o.Parent:IsA("ScreenGui") then return 1100,720 end
 local pw,ph=pxSize(o.Parent)
 if o.Parent:IsA("ScrollingFrame") then ph=math.max(ph,1) end
 return o.Size.X.Scale*pw+o.Size.X.Offset,o.Size.Y.Scale*ph+o.Size.Y.Offset
end
-- checkerboard and diagonal shine
local function decor(o,r,cellWanted)
 local w,h=pxSize(o)
 local cell=cellWanted or math.clamp(math.floor(math.sqrt(math.max(w*h,1)/170)),9,18)
 local ch=Instance.new("Frame") ch.Name="Checker" ch.BackgroundTransparency=1 ch.Position=U(0,2,0,2) ch.Size=U(1,-4,1,-4) ch.ClipsDescendants=true ch.ZIndex=0 ch.Parent=o
 for y=0,math.ceil(h/cell)-1 do for x=y%2,math.ceil(w/cell)-1,2 do
  local q=Instance.new("Frame") q.BorderSizePixel=0 q.BackgroundColor3=C(255,255,255) q.BackgroundTransparency=.82 q.Position=U(0,x*cell,0,y*cell) q.Size=U(0,cell,0,cell) q.Parent=ch
 end end
 local gl=frame(o,U(),U(1,0,1,0),C(255,255,255),r) gl.Name="Gloss" gl.BackgroundTransparency=0 gl.ZIndex=0
 local g=Instance.new("UIGradient") g.Rotation=28 g.Parent=gl
 local K=NumberSequenceKeypoint.new
 g.Transparency=NumberSequence.new({K(0,1),K(.14,1),K(.141,.72),K(.22,.72),K(.221,1),K(.25,1),K(.251,.8),K(.28,.8),K(.281,1),K(.68,1),K(.681,.72),K(.77,.72),K(.771,1),K(1,1)})
end
local function inner(o,r,col) local f=Instance.new("Frame") f.Name="Inner" f.BackgroundTransparency=1 f.Position=U(0,2,0,2) f.Size=U(1,-4,1,-4) f.ZIndex=0 f.Parent=o corner(f,r) local st=stroke(f,2,col,true) st.Transparency=.35 return f end
local function button(par,pos,size,col,t,fn,r)
 local b=Instance.new("TextButton") b.Position=pos b.Size=size b.BackgroundColor3=col b.Text="" b.AutoButtonColor=false b.Parent=par corner(b,r) stroke(b,3.5,INK,true) grad(b) decor(b,r) inner(b,r,col:Lerp(C(255,255,255),.6))
 local l=text(b,U(.06,0,.1,0),U(.88,0,.8,0),t) l.ZIndex=3 l:FindFirstChildOfClass("UIStroke").Color=col:Lerp(C(10,5,30),.75)
 local sc=Instance.new("UIScale") sc.Parent=b
 b.MouseEnter:Connect(function() tween(sc,.1,{Scale=1.05}) end) b.MouseLeave:Connect(function() tween(sc,.1,{Scale=1}) end)
 b.Activated:Connect(function() sfx("clickfast.wav") sc.Scale=.9 tween(sc,.2,{Scale=1},Enum.EasingStyle.Back) fn() end)
 return b,l
end
-- flat sticker icons with a navy outline, drawn from shapes on a 100x100 grid
local function bright(c) local _,sat=c:ToHSV() return sat<.25 and C(245,145,45) or c end
local function iconShapes(kind,tint)
 local L={}
 local function R(x,y,w,h,col,rad,rot) table.insert(L,{x,y,w,h,col,rad or 6,rot or 0}) end
 local function O(x,y,d,col) R(x,y,d,d,col,d/2) end
 local W,RED,RED2,GOLD,GOLD2=C(255,255,255),C(235,50,75),C(165,22,55),C(255,200,30),C(240,140,15)
 local function clover(cx,cy,s)
  local a,b=C(70,205,50),C(125,240,70)
  for i,d in {{-1,-1},{1,-1},{1,1},{-1,1}} do local col=i%2==1 and b or a
   O(cx+d[1]*19*s+d[1]*4*s,cy+d[2]*19*s-d[2]*5*s,24*s,col) O(cx+d[1]*19*s-d[1]*5*s,cy+d[2]*19*s+d[2]*4*s,24*s,col)
   R(cx+d[1]*11*s,cy+d[2]*11*s,22*s,22*s,col,5*s,45) end
  O(cx,cy,15*s,C(35,140,40))
 end
 local function target(cx,cy,s) O(cx,cy,86*s,RED) O(cx,cy,62*s,W) O(cx,cy,40*s,RED) O(cx,cy,17*s,W) O(cx-24*s,cy-28*s,9*s,C(255,150,160)) end
 local function note(cx,cy,w) R(cx,cy,w,w*.46,C(60,190,60),7) R(cx,cy,w-9,w*.46-9,C(135,235,85),5) O(cx,cy,w*.26,C(235,255,190)) end
 if kind=="basket" then
  R(33,27,9,38,C(70,45,70),4,35) R(67,27,9,38,C(70,45,70),4,-35) R(50,14,30,9,C(70,45,70),4)
  R(50,66,66,44,RED,10) R(50,43,86,18,C(255,80,100),8) R(50,42,68,6,RED2,3)
  for x=-2,2 do R(50+x*12,68,6,26,RED2,3) end R(50,86,58,6,RED2,3)
 elseif kind=="book" then
  R(52,54,66,78,C(215,125,10),9,-8) R(56,56,58,70,W,5,-8) R(47,49,62,74,GOLD,9,-8)
  R(22,53,9,72,GOLD2,4,-8) R(51,38,34,16,C(255,235,140),5,-8) R(65,86,11,22,RED,2,-8)
 elseif kind=="coin" then
  O(50,50,88,GOLD2) O(50,47,80,GOLD) O(50,47,58,C(255,170,20)) O(50,47,50,C(255,215,55))
  R(50,47,6,44,C(195,105,5),3) R(50,37,24,9,C(195,105,5),4) R(42,42,9,14,C(195,105,5),4) R(50,47,22,8,C(195,105,5),4) R(58,52,9,14,C(195,105,5),4) R(50,57,24,9,C(195,105,5),4)
  O(27,28,10,C(255,250,200))
 elseif kind=="cash" or kind=="cash2" or kind=="cash3" then
  if kind=="cash" then note(54,62,82) note(46,46,82)
  elseif kind=="cash2" then note(50,76,84) note(54,60,84) note(46,44,84) note(52,28,70)
  else note(32,78,56) note(68,78,56) note(34,61,56) note(66,61,56) note(34,44,56) note(66,44,56) note(50,26,62) end
 elseif kind=="target" then target(50,50,1)
 elseif kind=="targets2" then target(36,38,.66) target(64,62,.66)
 elseif kind=="targets3" then target(50,30,.55) target(28,68,.55) target(72,68,.55)
 elseif kind=="paw" then
  local c=tint or C(215,120,50)
  R(50,67,52,40,c,19) O(34,70,24,c) O(66,70,24,c) O(17,46,21,c) O(37,26,23,c) O(63,26,23,c) O(83,46,21,c)
  O(32,20,7,C(255,190,120)) O(40,59,9,C(255,190,120))
 elseif kind=="chest" then
  local WD,WD2=C(225,115,35),C(175,78,20)
  R(50,66,82,42,WD,8) R(50,36,86,30,C(250,145,50),14) R(50,50,88,9,GOLD,3)
  R(22,57,10,66,GOLD,3) R(78,57,10,66,GOLD,3) R(50,57,19,23,GOLD,6) R(50,59,6,11,WD2,3) R(40,28,24,6,C(255,200,120),3)
 elseif kind=="clover" then clover(50,50,1)
 elseif kind=="clovers2" then clover(34,38,.68) clover(66,64,.68)
 elseif kind=="clovers3" then clover(50,30,.6) clover(29,68,.6) clover(71,68,.6)
 elseif kind=="clovers4" then clover(31,31,.56) clover(69,31,.56) clover(31,69,.56) clover(69,69,.56)
 elseif kind=="dice" then
  local c=tint or W
  local pip=(c.R+c.G+c.B>2.5) and C(60,50,90) or W
  R(52,54,72,72,c:Lerp(C(40,20,80),.35),17,12) R(48,47,72,72,c,17,12)
  for _,p in {{-19,-19},{19,-19},{0,0},{-19,19},{19,19}} do local a=math.rad(12) O(48+p[1]*math.cos(a)-p[2]*math.sin(a),47+p[1]*math.sin(a)+p[2]*math.cos(a),13,pip) end
 elseif kind=="rainbow" then
  for i,c in {C(255,60,80),C(255,150,35),C(255,225,45),C(80,215,70),C(55,165,255)} do local rad=44-(i-1)*7
   for k=0,12 do local a=math.pi+k/12*math.pi R(50+math.cos(a)*rad,68+math.sin(a)*rad,12,9,c,3,math.deg(a)+90) end end
  for _,x in {18,82} do O(x,72,26,W) O(x-11,77,18,W) O(x+11,77,18,W) end
 elseif kind=="gift" then
  local P1,P2=C(165,75,245),C(130,45,210)
  R(50,68,72,48,P1,7) R(50,42,86,20,C(190,105,255),6) R(50,60,17,68,GOLD,2) R(36,23,32,18,GOLD,9,28) R(64,23,32,18,GOLD,9,-28) O(50,29,18,GOLD2) R(50,54,72,6,P2,2)
 elseif kind=="question" then
  local c=C(255,90,215)
  for _,p in {{31,33},{35,23},{45,17},{57,17},{67,24},{69,36},{62,45},{52,52},{50,62}} do R(p[1],p[2],19,19,c,9) end O(50,84,21,c)
 end
 return L
end
local function icon(par,kind,pos,size,tint,z)
 local holder=Instance.new("Frame") holder.BackgroundTransparency=1 holder.Position=pos holder.Size=size holder.ZIndex=z or 2 holder.Parent=par
 local sq=Instance.new("Frame") sq.BackgroundTransparency=1 sq.AnchorPoint=Vector2.new(.5,.5) sq.Position=U(.5,0,.5,0) sq.Size=U(.92,0,.92,0) sq.Parent=holder
 local ar=Instance.new("UIAspectRatioConstraint") ar.Parent=sq
 local shapes=iconShapes(kind,tint)
 for pass=1,2 do for _,d in shapes do
  local grow=pass==1 and 9 or 0 local w,h=d[3]+grow,d[4]+grow
  local f=Instance.new("Frame") f.BorderSizePixel=0 f.AnchorPoint=Vector2.new(.5,.5) f.Position=UDim2.fromScale(d[1]/100,d[2]/100) f.Size=UDim2.fromScale(w/100,h/100) f.Rotation=d[7]
  f.BackgroundColor3=pass==1 and NAVY or d[5] f.ZIndex=pass f.Parent=sq
  local c=Instance.new("UICorner") c.CornerRadius=UDim.new(math.min((d[6]+grow/2)/math.min(w,h),.5),0) c.Parent=f
 end end
 return holder
end
local function pop(o,from) local sc=Instance.new("UIScale") sc.Scale=from or 2 sc.Parent=o tween(sc,.3,{Scale=1},Enum.EasingStyle.Back) end

local toast=text(over,U(.2,0,0,150),U(.6,0,0,30),"")
local tn=0 local function say(t) tn+=1 local id=tn toast.Text=t pop(toast,1.3) task.delay(2.5,function() if id==tn then toast.Text="" end end) end
local function redPill(t) local f=frame(over,U(.5,-190,0,122),U(0,380,0,40),C(215,45,55),10) stroke(f,3,nil,true) text(f,U(0,8,0,6),U(1,-16,1,-12),t) pop(f,1.4) sfx("collide.wav",1.6,.4) game.Debris:AddItem(f,2.2) end

local gunModel,fx
function fx(size,cf,col,shape)
 local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Material=Enum.Material.Neon p.Color=col if shape then p.Shape=shape end p.Size=size p.CFrame=cf p.Parent=workspace return p
end
function gunModel(parent,accent,id)
 local m=Guns.build(id or S.gun or 1,true)
 if accent then for _,p in m:GetChildren() do if p.Name=="Accent" then p.Color=accent end end end
 m.Parent=parent return m
end
local function viewport(par,pos,size,model,look,from,fov)
 local vp=Instance.new("ViewportFrame") vp.Position=pos vp.Size=size vp.BackgroundTransparency=1 vp.Ambient=C(210,210,215) vp.Parent=par model.Parent=vp
 local c=Instance.new("Camera") c.FieldOfView=fov or 30 c.CFrame=CFrame.lookAt(from,look) c.Parent=vp vp.CurrentCamera=c return vp
end
local function rotView(par,pos,size,e,dark)
 local m,parts,sc=R.build(e.k,1,e.g) R.pose(parts,CFrame.Angles(0,.55,0),0,0,sc)
 if dark then for _,d in parts do d[1].Color=C(12,12,18) end local h=m:FindFirstChildOfClass("Highlight") if h then h:Destroy() end end
 return viewport(par,pos,size,m,V(0,3.9,0)*sc,V(0,6.5,19)*sc)
end

-- HUD: banner, side tiles, range + money, hotbar
local banner=text(hud,U(.5,-270,0,52),U(0,540,0,60),"",nil,nil,5)
local open,closePanels,startShot,openTrails
local function wide(y,kind,label,col,fn) local b,l=button(hud,U(0,12,0,y),U(0,152,0,58),col,label,fn,4) l.Position=U(0,58,0,13) l.Size=U(1,-64,0,32) icon(b,kind,U(0,0,0,-2),U(0,60,0,60),nil,3) end
local function small(y,kind,col,fn) local b=button(hud,U(1,-78,0,y),U(0,66,0,66),col,"",fn,4) icon(b,kind,U(0,0,0,0),U(1,0,1,0),nil,3) end
wide(300,"basket","Shop",C(105,235,60),function() open("shop") end)
wide(368,"book","Index",C(60,205,250),function() open("index") end)
small(220,"rainbow",C(228,60,60),function() openTrails() end)
small(294,"paw",C(255,170,50),function() open("rots") end)
local rangeI=icon(hud,"target",U(0,6,1,-124),U(0,64,0,62)) local rangeL=text(hud,U(0,76,1,-116),U(0,210,0,46),"",C(255,255,255),Enum.TextXAlignment.Left,5) rangeL:FindFirstChildOfClass("UIStroke").Color=C(95,12,35)
local cashI=icon(hud,"coin",U(0,4,1,-64),U(0,68,0,62)) local cashL=text(hud,U(0,76,1,-56),U(0,210,0,46),"",C(255,255,255),Enum.TextXAlignment.Left,5) cashL:FindFirstChildOfClass("UIStroke").Color=C(75,35,8)
button(rangeI,U(1,-26,1,-28),U(0,28,0,28),C(255,190,40),"+",function() open("shop") end,4)
local hotbar=frame(hud,U(.5,-233,1,-66),U(0,467,0,56),C(0,0,0),0) hotbar.BackgroundTransparency=1
local slots={}
for i=1,8 do local b,l=button(hotbar,U(0,(i-1)*59,0,0),U(0,54,0,54),C(60,190,255),"",function() if i==1 then say("Walk past the white line to shoot!") else open("rots") end end,5) b.BackgroundTransparency=0
 for _,c in b:GetChildren() do if c.Name=="Gloss" or c.Name=="Checker" then c:Destroy() end end
 text(b,U(0,3,0,1),U(0,14,0,15),tostring(i),nil,nil,2) slots[i]={b=b,inc=text(b,U(0,12,0,1),U(1,-13,0,14),"",C(140,255,110),nil,2)} end
local gunIcon,gunShown
local hotKey=""
local function refreshHotbar()
 if gunShown~=S.gun then gunShown=S.gun if gunIcon then gunIcon:Destroy() end gunIcon=viewport(slots[1].b,U(0,0,0,4),U(1,0,1,-4),gunModel(nil,nil,S.gun),V(0,.2,-.9),V(8.5,1.6,-.9),21) end
 local shown=1+math.min(#S.pen,7) hotbar.Position=U(.5,-(shown*59-5)/2,1,-66)
 local key=HS:JSONEncode(S.pen) if key==hotKey then return end hotKey=key
 for i=2,8 do local s=slots[i] local old=s.b:FindFirstChildOfClass("ViewportFrame") if old then old:Destroy() end
  local e=S.pen[i-1] s.b.Visible=e~=nil
  if e then rotView(s.b,U(0,0,0,8),U(1,0,1,-8),e) s.inc.Text="$"..short(R.income(e.k,e.s,e.g)).."/s" end end
end

-- panels
local panel
function closePanels() if panel then panel:Destroy() panel=nil end end
-- window frame: grey ring, white line, navy border
local function skin(p)
 p.BackgroundTransparency=1
 for i,d in {{10,RING},{7,C(255,255,255)},{4,NAVY}} do local f=frame(p,U(0,-d[1],0,-d[1]),U(1,d[1]*2,1,d[1]*2),d[2],14-i*2) f.ZIndex=i-5 end
 local body=frame(p,U(),U(1,0,1,0),C(255,255,255),5) body.ZIndex=-1
 local g=Instance.new("UIGradient") g.Rotation=90 g.Color=ColorSequence.new(C(250,253,255),C(208,235,255)) g.Parent=body
end
local function header(p,title,kind,hh)
 local head=frame(p,U(0,0,0,0),U(1,0,0,hh),C(255,255,255),4)
 local g=Instance.new("UIGradient") g.Rotation=90 g.Color=ColorSequence.new(C(0,232,255),C(0,155,255)) g.Parent=head
 decor(head,4,13) inner(head,4,C(190,250,255))
 frame(p,U(0,0,0,hh),U(1,0,0,5),NAVY,0)
 if kind then icon(head,kind,U(0,4,0,0),U(0,hh,0,hh),nil,3) end
 text(head,U(0,kind and hh+12 or 14,0,11),U(.6,0,1,-22),title,nil,Enum.TextXAlignment.Left,4).ZIndex=3
 button(head,U(1,-(hh-4),0,7),U(0,hh-14,0,hh-14),C(245,30,70),"X",closePanels,6)
 return head
end
local function chrome(title,col,w,h,pos,kind)
 closePanels()
 panel=frame(over,pos or U(.5,-w/2,.5,-h/2+4),U(0,w,0,h),C(255,255,255),6) pop(panel,.85) skin(panel)
 return header(panel,title,kind,68)
end
-- tabs hanging below a window, green when active
local GREEN,GREY=C(120,240,35),C(160,165,175)
local function tab(i,n,label,active,fn)
 local ring=frame(panel,U((i-1)/n,0,1,13),U(1/n,-4,0,48),RING,9)
 local b=button(panel,U((i-1)/n,4,1,17),U(1/n,-12,0,40),active and GREEN or GREY,label,fn,6)
 return b
end
local function window(title,headCol,w,h,pos,kind)
 local head=chrome(title,headCol,w,h,pos,kind)
 local sf=Instance.new("ScrollingFrame") sf.Position=U(0,12,0,80) sf.Size=U(1,-24,1,-90) sf.BackgroundTransparency=1 sf.BorderSizePixel=0 sf.ScrollBarThickness=8 sf.ScrollBarImageColor3=NAVY sf.AutomaticCanvasSize=Enum.AutomaticSize.Y sf.CanvasSize=U() sf.Parent=panel
 return sf,head
end
local function buy(item) if item.id==0 then say("Not set up yet: add this product's ID in ShopConfig") else MPS:PromptProductPurchase(plr,item.id) end end
local function shopCard(par,x,y,w,h,col,item,art,amount,ribbon,odds,tint)
 local f=frame(par,U(0,x,0,y),U(0,w,0,h),col,14) stroke(f,3,nil,true) grad(f)
 decor(f,14)
 icon(f,art,U(0,4,0,28),U(1,-8,0,h-112),tint)
 local pill=frame(f,U(0,10,1,-90),U(1,-20,0,28),C(0,0,0),12) pill.BackgroundTransparency=.5 text(pill,U(0,4,0,3),U(1,-8,1,-6),amount,nil,nil,2)
 button(f,U(0,10,1,-56),U(1,-20,0,46),C(150,240,60)," "..item.price,function() buy(item) end,12)
 if ribbon then local r=frame(f,U(0,10,0,6),U(1,-20,0,30),ribbon=="Good Value" and C(60,140,255) or ribbon=="Great Value" and C(255,165,40) or C(200,70,230),12) stroke(r,3,nil,true) text(r,U(0,4,0,3),U(1,-8,1,-6),ribbon)
 elseif odds then button(f,U(0,8,0,8),U(0,66,0,26),C(30,30,40),"ODDS",function() say(odds) end,8) end
 return f
end
local function openShop()
 local sf=window("Shop",C(105,235,60),700,530,U(.5,-350,.5,-292),"basket")
 panel:SetAttribute("Blur",true)
 local G={} for _,it in SHOP do G[it.group]=G[it.group] or {} table.insert(G[it.group],it) end
 local y=4
 local marks={}
 local HEADS={C(255,105,235),C(120,255,90),C(110,230,255),C(255,215,60),C(255,255,255)}
 local function section(name) table.insert(marks,y) text(sf,U(0,0,0,y),U(1,-12,0,30),"-- "..name:upper().." --",HEADS[#marks]) y+=42 end
 local rib={[2]="Good Value",[3]="Great Value",[4]="Most Value"}
 section("Dice Upgrades")
 for i,it in G.dice do
  local name=({"Rainbow Dice","Void Dice","Glitch Dice"})[i]
  local f=shopCard(sf,4+(i-1)*220,y,208,230,({C(230,70,170),C(160,20,255),C(0,185,235)})[i],it,"dice",S.dice>i and "OWNED" or name,nil,name..": adds "..i.." bonus Golden Dice to every shot",({C(255,255,255),C(185,110,255),C(90,240,220)})[i])
  if i==1 then f.BackgroundColor3=C(255,255,255) local gr=f:FindFirstChildOfClass("UIGradient") gr.Rotation=35 gr.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,C(255,70,90)),ColorSequenceKeypoint.new(.35,C(255,200,50)),ColorSequenceKeypoint.new(.65,C(70,220,110)),ColorSequenceKeypoint.new(1,C(90,110,255))}) end
 end y+=236
 text(sf,U(0,0,0,y),U(1,-12,0,22),"Dice are permanent!",C(150,255,130),nil,2) y+=32
 section("🍀 Lucky Snipes  ("..S.lucky..")")
 for i,it in G.lucky do shopCard(sf,(i-1)*165,y,158,245,C(255,190,20),it,({"clover","clovers2","clovers3","clovers4"})[i],"+"..it.amount.." Lucky Snipe"..(i>1 and "s" or ""),rib[i],"A Lucky Snipe multiplies your luck roll by 4") end y+=259
 section("Money & Range")
 for i,it in G.range do shopCard(sf,83+(i-1)*165,y,158,245,C(255,25,85),it,({"target","targets2","targets3"})[i],"+"..short(it.amount).." Range",({[2]="Good Value",[3]="Most Value"})[i]) end y+=253
 for i,it in G.cash do shopCard(sf,(i-1)*165,y,158,245,C(245,140,45),it,({"cash","cash2","cash3","chest"})[i],"+$"..short(it.amount),rib[i]) end y+=259
 section("Gamepasses")
 local P={{"cash2","x2","Double money from every brainrot!",C(255,190,20)},{"target","x2","Double range from every training shot!",C(255,25,85)},{"question","x5","5x the chance of a GOLD brainrot!",C(160,20,255)},{"clover","x10","10x the luck on every shot!",C(245,140,45)}}
 for i,it in G.pass do local d=P[i]
  local f=frame(sf,U(0,4+((i-1)%2)*326,0,y+((i-1)//2)*150),U(0,316,0,140),d[4],14) stroke(f,3,nil,true) grad(f)
  decor(f,14) icon(f,d[1],U(0,4,0,8),U(0,120,0,110)) text(f,U(0,62,0,84),U(0,70,0,46),d[2],C(255,215,50),nil,4).ZIndex=4
  local l=text(f,U(0,126,0,12),U(0,180,0,66),d[3]) l.TextWrapped=true
  local owned=S.pass and S.pass[it.key]
  button(f,U(0,140,1,-52),U(0,160,0,42),owned and C(120,120,135) or C(150,240,60),owned and "OWNED" or " "..it.price,function()
   if owned then return end if it.id==0 then say("Not set up yet: add this gamepass ID in ShopConfig") else MPS:PromptGamePassPurchase(plr,it.id) end end,12)
 end y+=308
 section("Codes")
 local box=frame(sf,U(0,4,0,y),U(0,642,0,164),C(135,55,215),4) stroke(box,4,nil,true) grad(box) decor(box,4)
 icon(box,"gift",U(0,6,0,14),U(0,140,0,136))
 text(box,U(0,150,0,14),U(1,-160,0,32),"Know a secret code?",C(255,230,60))
 text(box,U(0,150,0,50),U(1,-160,0,26),"Type it in for free gifts!")
 text(box,U(0,150,0,138),U(1,-160,0,20),"One use per player!",nil,nil,2)
 for i,n in {"Dice","Lucky","Money","Passes"} do
  local b b=tab(i,4,n,i==1,function() tween(sf,.25,{CanvasPosition=Vector2.new(0,marks[i==4 and 4 or i])}) for j,o in marks.tabs do o.BackgroundColor3=j==i and C(120,240,35) or C(160,165,175) end end)
  marks.tabs=marks.tabs or {} marks.tabs[i]=b
 end
end
local indexTab,indexSel,indexZone=false,1,1
local function openIndex()
 local n=0 for _ in S.index do n+=1 end
 chrome("Brainrot Index",nil,760,480,U(.5,-380,.5,-264),"book") panel:SetAttribute("Blur",true)
 for i,t in {{"World",false},{"Mutated",true}} do tab(i,2,t[1],indexTab==t[2],function() indexTab=t[2] openIndex() end) end
 local suffix=indexTab and "g" or "n"
 for z,zone in ipairs(R.Zones) do
  button(panel,U(0,10,0,82+(z-1)*35),U(0,156,0,31),z==indexZone and zone[6] or C(150,165,195),zone[1],function() indexZone=z indexSel=(z-1)*8+1 openIndex() end,6)
 end
 local first,have=(indexZone-1)*8,0
 local side=frame(panel,U(0,580,0,82),U(0,170,1,-92),C(255,255,255),6) stroke(side,3,C(8,28,88),true)
 local function detail()
  side:ClearAllChildren() corner(side,6) stroke(side,3,C(8,28,88),true)
  local k,K,key=indexSel,R.Kinds[indexSel],indexSel..suffix
  local got=S.index[key]
  rotView(side,U(0,4,0,6),U(1,-8,0,130),{k=k,s=1,g=indexTab},not got)
  text(side,U(0,4,0,140),U(1,-8,0,26),got and K[1] or "???")
  text(side,U(0,4,0,168),U(1,-8,0,22),K[3],K[4])
  text(side,U(0,4,0,194),U(1,-8,0,24),"$"..short(R.income(k,1,indexTab)).."/s",C(125,255,110))
  text(side,U(0,4,0,222),U(1,-8,0,20),"1 in "..short(R.Odds[k]*(indexTab and 30 or 1)),nil,nil,2)
  text(side,U(0,8,0,252),U(1,-16,0,18),"Reward: $"..short(R.income(k,1,indexTab)*50),nil,nil,2)
  text(side,U(0,8,0,272),U(1,-16,0,18),"+"..k*20 .." Range",nil,nil,2)
  local done=S.claimed and S.claimed[key]
  button(side,U(0,10,1,-52),U(1,-20,0,42),(got and not done) and C(120,240,35) or C(160,165,175),done and "CLAIMED!" or "CLAIM!",function()
   if done then return end if not got then say("Catch it first!") return end
   local msg=Do:InvokeServer("claim",key) if msg then say(msg) end read() openIndex()
  end,6)
 end
 for j=1,8 do
  local k=first+j local got=S.index[k..suffix] if got then have+=1 end
  local K=R.Kinds[k]
  local b=button(panel,U(0,176+((j-1)%4)*100,0,82+((j-1)//4)*138),U(0,94,0,130),bright(K[4]),"",function() indexSel=k detail() end,6)
  rotView(b,U(0,2,0,20),U(1,-4,1,-40),{k=k,s=1,g=indexTab},not got)
  text(b,U(0,3,0,4),U(1,-6,0,16),got and K[1] or "???",nil,nil,2).ZIndex=4
  text(b,U(0,3,1,-22),U(1,-6,0,17),K[3],nil,nil,2).ZIndex=4
 end
 local zone=R.Zones[indexZone]
 local bar=frame(panel,U(0,176,0,362),U(0,394,0,34),C(140,155,185),4) stroke(bar,3,C(8,28,88),true)
 local fill=frame(bar,U(),U(have/8,0,1,0),C(100,225,50),4) fill.Visible=have>0
 text(bar,U(0,0,0,5),U(1,0,1,-10),have.."/8").ZIndex=3
 text(panel,U(0,176,0,404),U(0,394,0,26),"Catch all 8: "..zone[3],zone[6])
 text(panel,U(0,176,0,436),U(0,394,0,22),"Total unlocked: "..n.."/160",nil,nil,2)
 detail()
end
local function act(a,arg) local r=Do:InvokeServer(a,arg) if type(r)=="string" then say(r) end read() end
local sellSort="value"
local WEIGHT={12,30,60,140,300,700,1600,4000}
local function weightOf(e) return math.floor(WEIGHT[(e.k-1)%8+1]*R.zoneOfKind(e.k)*R.Sizes[e.s][4]^3+.5) end
local function commas(n) local t=tostring(n):reverse():gsub("(%d%d%d)","%1,"):reverse() return (t:gsub("^,","")) end
local function openSell()
 chrome("Sell Brainrots",nil,740,480,U(.5,-370,.5,-264),"paw")
 panel:SetAttribute("Blur",true)
 local sf=Instance.new("ScrollingFrame") sf.Position=U(0,10,0,82) sf.Size=U(1,-16,1,-176) sf.BackgroundTransparency=1 sf.BorderSizePixel=0 sf.ScrollBarThickness=8 sf.ScrollBarImageColor3=NAVY sf.AutomaticCanvasSize=Enum.AutomaticSize.Y sf.CanvasSize=U() sf.Parent=panel
 local bottom=frame(panel,U(0,10,1,-86),U(1,-20,0,76),C(255,255,255),6) stroke(bottom,3.5,NAVY,true)
 text(bottom,U(0,16,0,22),U(0,200,0,34),"Total Value:",nil,Enum.TextXAlignment.Left)
 icon(bottom,"coin",U(0,228,0,8),U(0,60,0,60))
 local total=text(bottom,U(0,298,0,18),U(0,220,0,42),"$0",nil,Enum.TextXAlignment.Left,4)
 local cards,sellB={},nil
 local function refresh()
  local sum,c=0,0
  for _,d in cards do d.line.Color=d.on and C(70,255,40) or C(45,14,22) d.line.Thickness=d.on and 7 or 3.5 d.tick.Visible=d.on==true if d.on then sum+=d.value c+=1 end end
  total.Text="$"..short(sum) sellB.BackgroundColor3=c>0 and C(120,240,35) or C(160,165,175)
 end
 sellB=button(bottom,U(1,-186,0,12),U(0,172,0,52),C(160,165,175),"Sell",function()
  local list={} for _,d in cards do if d.on then table.insert(list,{from=d.from,i=d.i,k=d.e.k,s=d.e.s,g=d.e.g}) end end
  if #list==0 then say("Tap the brainrots you want to sell") return end
  local msg=Do:InvokeServer("sellMany",list) if msg then say(msg) end read() openSell()
 end,6)
 for _,from in {"bag","pen"} do for i,e in S[from] do
  local d={from=from,i=i,e=e,value=R.income(e.k,e.s,e.g)*30,weight=weightOf(e)}
  local b=button(sf,U(),U(0,134,0,134),e.g and R.mut(e.g)[3] or bright(R.Kinds[e.k][4]),"",function() d.on=not d.on refresh() end,6)
  d.b=b d.line=b:FindFirstChildOfClass("UIStroke")
  rotView(b,U(0,4,0,14),U(1,-8,0,72),e)
  text(b,U(0,6,0,4),U(1,-12,0,16),"("..commas(d.weight).."Kg)",nil,Enum.TextXAlignment.Left,2).ZIndex=4
  if from=="pen" then text(b,U(0,6,0,20),U(1,-12,0,13),"ON PLOT",C(255,230,60),Enum.TextXAlignment.Left,2).ZIndex=4 end
  d.tick=text(b,U(1,-32,0,2),U(0,28,0,28),"✓",C(120,255,60),nil,3) d.tick.ZIndex=5 d.tick.Visible=false
  text(b,U(0,4,0,78),U(1,-8,0,20),"$"..short(R.income(e.k,e.s,e.g)).."/s",C(215,255,150),nil,2.5).ZIndex=4
  local v=frame(b,U(0,6,1,-34),U(1,-12,0,29),C(120,240,35),5) v.ZIndex=3 grad(v) stroke(v,2.5,INK,true)
  icon(v,"coin",U(0,2,0,0),U(0,29,0,29))
  text(v,U(0,32,0,4),U(1,-36,1,-8),"$"..short(d.value),nil,nil,2.5)
  table.insert(cards,d)
 end end
 if #cards==0 then text(sf,U(0,0,0,90),U(1,-10,0,32),"No brainrots yet. Go shoot one!") end
 local sortB={}
 local function arrange()
  table.sort(cards,function(a,b) if a[sellSort]==b[sellSort] then return a.i<b.i end return a[sellSort]>b[sellSort] end)
  for n,d in cards do d.b.Position=U(0,5+((n-1)%5)*142,0,5+((n-1)//5)*144) end
  for k,b in sortB do b.BackgroundColor3=sellSort==k and C(120,240,35) or C(160,165,175) end
 end
 sortB.value=tab(1,3,"Sort: Value",true,function() sellSort="value" arrange() end)
 sortB.weight=tab(2,3,"Sort: Weight",false,function() sellSort="weight" arrange() end)
 tab(3,3,"Select All",false,function()
  local any,all=false,true for _,d in cards do if d.from=="bag" then any=true if not d.on then all=false end end end
  for _,d in cards do if d.from=="bag" then d.on=not all end end
  if not any then say("Select All only picks brainrots in your bag. Tap plot ones to sell them.") end
  refresh()
 end)
 arrange() refresh()
end
local function openRots()
 closePanels()
 panel=frame(over,U(1,-374,0,112),U(0,360,0,510),C(255,255,255),5) skin(panel)
 local pill=frame(panel,U(0,8,0,8),U(0,180,0,44),C(255,255,255),4) stroke(pill,3,nil,true)
 text(pill,U(0,8,0,9),U(1,-16,1,-18),#S.pen.."/"..S.slots.." Active")
 button(panel,U(0,196,0,8),U(1,-204,0,44),C(240,180,40),"SELL",openSell,4)
 button(panel,U(0,-56,0,220),U(0,50,0,50),C(225,55,55),">",closePanels,4)
 local sf=Instance.new("ScrollingFrame") sf.Position=U(0,8,0,62) sf.Size=U(1,-16,1,-134) sf.BackgroundColor3=C(214,236,255) sf.BorderSizePixel=0 sf.ScrollBarThickness=6 sf.ScrollBarImageColor3=NAVY sf.AutomaticCanvasSize=Enum.AutomaticSize.Y sf.CanvasSize=U() sf.Parent=panel
 local y=4
 for _,from in {"pen","bag"} do for i,e in S[from] do
  local f=frame(sf,U(0,4,0,y),U(1,-14,0,70),C(255,255,255),4) stroke(f,3,nil,true)
  local pic=frame(f,U(0,5,0,5),U(0,60,0,60),R.Kinds[e.k][4]:Lerp(C(40,40,60),.4),4) rotView(pic,U(0,0,0,0),U(1,0,1,0),e)
  text(f,U(0,72,0,10),U(0,142,0,24),R.Kinds[e.k][1],e.g and C(255,205,50) or nil,Enum.TextXAlignment.Left,2)
  text(f,U(0,72,0,38),U(0,142,0,20),"($"..short(R.income(e.k,e.s,e.g)).."/s)",C(125,255,110),Enum.TextXAlignment.Left,2)
  if from=="pen" then button(f,U(1,-104,0,16),U(0,96,0,40),C(228,45,45),"Unequip",function() act("pickup",i) openRots() end,4)
  else text(f,U(1,-104,0,24),U(0,96,0,22),"In bag",C(190,190,205),nil,2) end
  y+=78
 end end
 button(panel,U(0,70,1,-64),U(1,-140,0,54),C(120,235,60),"Equip Best",function() act("best") openRots() end,4)
end
local gunScroll=0
local RARECOL={Common=C(120,130,158),Uncommon=C(55,170,60),Rare=C(40,115,235),Epic=C(135,55,215),Legendary=C(232,150,28),Mythic=C(210,40,52)}
local function openGuns()
 chrome("Gun Shop",C(95,220,70),740,390,U(.5,-370,.5,-170),"target") panel:SetAttribute("Blur",true)
 local sf=Instance.new("ScrollingFrame") sf.Position=U(0,10,0,78) sf.Size=U(1,-20,0,274) sf.BackgroundTransparency=1 sf.BorderSizePixel=0 sf.ScrollBarThickness=7 sf.ScrollBarImageColor3=NAVY sf.ScrollingDirection=Enum.ScrollingDirection.X sf.AutomaticCanvasSize=Enum.AutomaticSize.X sf.CanvasSize=U() sf.Parent=panel
 for i,g in Guns.List do
  local f=frame(sf,U(0,5+(i-1)*178,0,4),U(0,170,0,256),RARECOL[g[2]],7) decor(f,7) stroke(f,S.gun==i and 6 or 3,S.gun==i and C(70,255,40) or nil,true) grad(f)
  local glow=frame(f,U(.5,-55,0,70),U(0,110,0,110),C(255,255,255),55) glow.BackgroundTransparency=.82
  text(f,U(0,4,0,6),U(1,-8,0,28),g[1]) text(f,U(0,4,0,34),U(1,-8,0,18),g[2],nil,nil,2)
  local vp=viewport(f,U(0,2,0,56),U(1,-4,0,128),gunModel(nil,nil,i),V(0,.3,-1.2),V(9,4.5,-4.2),21) vp.Rotation=-12
  local pill=frame(f,U(0,12,1,-70),U(1,-24,0,20),C(10,12,20),8) pill.BackgroundTransparency=.45 text(pill,U(0,4,0,2),U(1,-8,1,-4),diceText(g[9]),nil,nil,2)
  local own=S.owned[tostring(i)]
  button(f,U(0,10,1,-44),U(1,-20,0,36),S.gun==i and C(75,185,255) or own and C(80,150,240) or S.cash>=g[4] and C(110,230,70) or C(235,60,80),S.gun==i and "EQUIPPED" or own and "EQUIP" or "$"..short(g[4]),function() gunScroll=sf.CanvasPosition.X act("gun",i) openGuns() end,10)
 end
 task.defer(function() sf.CanvasPosition=Vector2.new(gunScroll,0) end)
 text(panel,U(0,10,1,-32),U(1,-20,0,22),"🍀 Better dice = bigger brainrots and better mutations!",C(150,255,130),nil,2)
end
function openSkins()
 local sf=window("Skins",C(190,110,255),640,330,nil,"rainbow")
 for i,k in {{"Ember",0,C(255,140,40)},{"Spore",2500,C(90,220,70)},{"Bubblegum",25000,C(255,80,200)},{"Frost",250000,C(90,190,255)}} do
  local f=frame(sf,U(0,(i-1)*153,0,4),U(0,145,0,215),k[3],7) decor(f,7) stroke(f,3,nil,true) grad(f)
  text(f,U(0,6,0,8),U(1,-12,0,26),k[1]) viewport(f,U(0,4,0,44),U(1,-8,0,100),gunModel(nil,k[3]),V(0,.3,-1.1),V(9,1.6,-1.1))
  local own=S.skins and S.skins[tostring(i)]
  button(f,U(0,8,1,-54),U(1,-16,0,44),S.skin==i and C(120,120,135) or own and C(80,170,255) or C(235,65,75),S.skin==i and "EQUIPPED" or own and "EQUIP" or "$"..short(k[2]),function() act("skin",i) openSkins() end,10)
 end
end
function open(name) if mode~="walk" then return end read() if name=="shop" then openShop() elseif name=="index" then openIndex() elseif name=="guns" then openGuns() elseif name=="skins" then openSkins() elseif name=="sell" then openSell() else openRots() end end

-- catch announcements
local function announce(a)
 local f=frame(over,U(.5,-230,0,-110),U(0,460,0,100),C(125,225,190),16) stroke(f,4,C(255,255,255),true)
 text(f,U(0,-30,0,0),U(0,100,0,100),"🍀") text(f,U(0,80,0,6),U(1,-90,0,22),a.who:upper().." CAUGHT",C(255,250,215))
 text(f,U(0,80,0,32),U(1,-90,0,34),a.name,C(255,200,40)) text(f,U(0,80,0,70),U(1,-90,0,24),"1 in "..short(a.odds))
 local t=text(f,U(1,-130,0,-18),U(0,160,0,28),"INSANE LUCK!",C(150,255,200)) t.Rotation=10
 tween(f,.45,{Position=U(.5,-230,0,4)},Enum.EasingStyle.Back) sfx("electronicpingshort.wav",1.2,.6) game.Debris:AddItem(f,5)
end

-- right-hand HUD: lucky snipe, chest timer, x2 range, new gun popup
local blur=Instance.new("BlurEffect") blur.Name="PanelBlur" blur.Size=14 blur.Enabled=false blur.Parent=game.Lighting
local function passOrProduct(key) for _,it in SHOP do if it.key==key then return it end end end
local luckyB,luckyL=button(hud,U(1,-188,0,66),U(0,180,0,46),C(150,60,225),"LUCKY SNIPE",function() buy(passOrProduct("snipe1")) end,10)
luckyL.Position=U(0,34,0,8) luckyL.Size=U(1,-40,1,-18)
icon(luckyB,"clover",U(0,-36,0,-18),U(0,78,0,78),nil,4)
local pricePill=frame(luckyB,U(.5,-52,1,4),U(0,120,0,24),C(18,14,30),12)
local luckyCount=text(pricePill,U(0,6,0,3),U(1,-12,1,-6),"",nil,nil,2)
button(luckyB,U(.5,-40,1,34),U(0,96,0,30),C(60,175,255),"DETAILS",function() say("A Lucky Snipe gives x4 luck on your next shot. You have "..S.lucky) end,8)
local chestB=Instance.new("TextButton") chestB.Position=U(1,-100,1,-132) chestB.Size=U(0,88,0,80) chestB.BackgroundTransparency=1 chestB.Text="" chestB.Parent=hud
icon(chestB,"chest",U(0,-6,0,-8),U(1,12,1,12))
chestB.Activated:Connect(function() local m=Do:InvokeServer("gift") if m then say(m) end end)
local chestT=text(chestB,U(0,-10,1,0),U(1,20,0,26),"",nil,nil,3) chestT.ZIndex=4
-- phones: keep clear of the thumbstick and jump button
if UIS.TouchEnabled and not UIS.KeyboardEnabled then
 rangeI.Position=U(0,10,0,62) rangeL.Position=U(0,68,0,68) cashI.Position=U(0,8,0,118) cashL.Position=U(0,68,0,124)
 chestB.Position=U(1,-270,1,-100)
end
local x2=passOrProduct("range2x")
local x2B=button(over,U(1,-230,1,-190),U(0,200,0,56),C(220,50,60),"🎯 x2 RANGE  "..x2.price,function() if x2.id==0 then say("Not set up yet: add this gamepass ID in ShopConfig") else MPS:PromptGamePassPurchase(plr,x2.id) end end,12) x2B.Visible=false
local dismissed,popGun={},nil
local pf=frame(hud,U(.5,-170,0,8),U(0,340,0,108),C(140,55,215),14) stroke(pf,4,nil,true) grad(pf) pf.Visible=false decor(pf,8)
text(pf,U(0,10,0,4),U(1,-60,0,30),"NEW GUN UNLOCKED!")
local pfName=text(pf,U(0,14,0,42),U(0,200,0,28),"",nil,Enum.TextXAlignment.Left)
local pfCost=text(pf,U(0,14,0,74),U(0,200,0,24),"",C(130,255,110),Enum.TextXAlignment.Left,2)
button(pf,U(1,-42,0,6),U(0,34,0,34),C(235,70,60),"X",function() if popGun then dismissed[popGun]=true end end,8)
button(pf,U(1,-112,1,-52),U(0,100,0,44),C(110,230,70),"BUY",function() if popGun then act("gun",popGun) end end,10)

-- brainrot visuals follow the server's invisible nodes
local vis={}
local hideLarge,autoSkip=false,false
local walkers,penned=workspace:WaitForChild("Walkers"),workspace:WaitForChild("Penned")
local function addVis(n,walking)
 if vis[n] or not n.Parent then return end
 local k,s,g=n:GetAttribute("Kind"),n:GetAttribute("Size"),n:GetAttribute("Gold")
 local m,parts,sc,h=R.build(k,(hideLarge and not walking and s>=7) and 1 or s,g) local K=R.Kinds[k]
 local anchor=Instance.new("Part") anchor.Anchored=true anchor.Transparency=1 anchor.CanCollide=false anchor.CanQuery=false anchor.Size=V(1,1,1) anchor.Parent=m
 local b=Instance.new("BillboardGui") b.Size=U(0,132,0,62) b.MaxDistance=walking and 95 or 110 b.Parent=anchor
 local tag=(g and R.mut(g)[1].." " or "")..R.Sizes[s][1]
 if tag~="" then text(b,U(0,0,0,0),U(1,0,.2,0),tag,g and R.mut(g)[3] or SIZECOL[s],nil,2) end
 text(b,U(0,0,.2,0),U(1,0,.26,0),K[1],nil,nil,2) text(b,U(0,0,.46,0),U(1,0,.18,0),K[3],K[4],nil,2)
 if walking then text(b,U(0,0,.64,0),U(1,0,.16,0),short(R.need(-n.Position.Z)).."m",C(210,230,255),nil,1.5) end
 text(b,U(0,0,.8,0),U(1,0,.2,0),"$"..short(R.income(k,s,g)).."/s",C(120,255,110),nil,2)
 m.Parent=workspace vis[n]={m=m,parts=parts,sc=sc,h=h,anchor=anchor,walking=walking,tag=b}
end
local function dropVis(n) if vis[n] then vis[n].m:Destroy() vis[n]=nil end end
local function watch(f,walking) f.ChildAdded:Connect(function(n) task.defer(addVis,n,walking) end) f.ChildRemoved:Connect(dropVis) for _,n in f:GetChildren() do addVis(n,walking) end end
watch(walkers,true)
local function watchPen(f) watch(f,false) end
penned.ChildAdded:Connect(watchPen) penned.ChildRemoved:Connect(function(f) for n,v in vis do if not v.walking and (n.Parent==f or n.Parent==nil) then dropVis(n) end end end)
for _,f in penned:GetChildren() do watchPen(f) end

-- rebirth window and the two view toggles
local function openRebirth()
 chrome("Rebirth",nil,500,340,nil,"dice") panel:SetAttribute("Blur",true)
 text(panel,U(0,20,0,90),U(1,-40,0,30),"Rebirths: "..(S.rebirths or 0),C(255,215,60))
 text(panel,U(0,20,0,132),U(1,-40,0,26),"+25% cash  ·  +15% training speed  ·  +1 pen slot",C(130,255,110),nil,2)
 text(panel,U(0,20,0,172),U(1,-40,0,24),"Resets your cash, range, guns and dummy.",C(255,110,110),nil,2)
 text(panel,U(0,20,0,202),U(1,-40,0,24),"Your brainrots and Index stay.",nil,nil,2)
 button(panel,U(.5,-150,1,-84),U(0,300,0,62),S.cash>=(S.rebirthCost or 1e6) and C(120,240,35) or C(160,165,175),"REBIRTH  $"..short(S.rebirthCost or 1e6),function() act("rebirth") openRebirth() end,8)
end
wide(436,"dice","Rebirth",C(170,90,255),openRebirth)
function openTrails()
 local sf=window("Trails",nil,600,480,nil,"rainbow") panel:SetAttribute("Blur",true)
 for z,zone in ipairs(R.Zones) do
  local have=0 for k=(z-1)*8+1,z*8 do if S.index[k.."n"] or S.index[k.."g"] then have+=1 end end
  local f=frame(sf,U(0,4,0,4+(z-1)*66),U(1,-20,0,60),have==8 and zone[6] or C(255,255,255),6) stroke(f,3,C(8,28,88),true)
  text(f,U(0,12,0,6),U(0,260,0,26),zone[3],zone[6],Enum.TextXAlignment.Left)
  local b={} if zone[4]>0 then table.insert(b,"+"..math.floor(zone[4]*100+.5).."% Cash") end if zone[5]>0 then table.insert(b,"+"..math.floor(zone[5]*100+.5).."% Range") end
  text(f,U(0,12,0,34),U(0,300,0,20),zone[1].."  ·  "..table.concat(b,"  "),nil,Enum.TextXAlignment.Left,2)
  text(f,U(1,-150,0,16),U(0,138,0,28),have==8 and "UNLOCKED" or have.."/8",have==8 and C(130,255,110) or nil)
 end
end
local function toggle(y,label,fn) local b,l b,l=button(hud,U(0,12,0,y),U(0,152,0,36),C(60,190,255),label..": OFF",function() local on=fn() l.Text=label..": "..(on and "ON" or "OFF") b.BackgroundColor3=on and C(120,240,35) or C(60,190,255) end,6) end
toggle(212,"Hide Large",function()
 hideLarge=not hideLarge
 local list={} for n,v in vis do table.insert(list,{n,v.walking}) end
 for _,x in list do dropVis(x[1]) addVis(x[1],x[2]) end
 return hideLarge
end)
toggle(254,"Skip Dice",function() autoSkip=not autoSkip return autoSkip end)

-- character poses
local armUp,armA,kickAt=false,0,0
Run.PreSimulation:Connect(function(dt)
 armA+=((armUp and 1 or 0)-armA)*math.min(dt*14,1)
 if armA<.01 then return end
 local ch=plr.Character local ua=ch and ch:FindFirstChild("RightUpperArm") local j=ua and ua:FindFirstChild("RightShoulder")
 if j then j.Transform=CFrame.Angles(math.rad(90)*armA+math.max(0,1-(os.clock()-kickAt)/.25)*.5,0,0) end
end)
local function heldVisible(on) local ch=plr.Character local g=ch and ch:FindFirstChild("HeldGun") if g then for _,p in g:GetChildren() do p.LocalTransparencyModifier=on and 0 or 1 end end end

-- celebrations: confetti, rising chimes and a bold banner
local function celebrate(title,sub,col)
 for _=1,70 do
  local q=frame(over,U(math.random(),0,-.05,0),U(0,math.random(8,16),0,math.random(8,16)),Color3.fromHSV(math.random(),.75,1),2) q.ZIndex=50 q.Rotation=math.random(0,90)
  local t=1.2+math.random()
  tween(q,t,{Position=q.Position+U(0,math.random(-90,90),.75+math.random()*.45,0),Rotation=q.Rotation+math.random(-360,360),BackgroundTransparency=.6},Enum.EasingStyle.Sine,Enum.EasingDirection.In)
  game.Debris:AddItem(q,t+.05)
 end
 for i=0,3 do task.delay(i*.11,sfx,"electronicpingshort.wav",.8+i*.25,.7) end
 local a=text(over,U(.5,-330,.17,0),U(0,660,0,62),title,col,nil,5) pop(a,2.4)
 local b=text(over,U(.5,-250,.17,62),U(0,500,0,34),sub,nil,nil,3) pop(b,1.8)
 for _,l in {a,b} do task.delay(2,function() tween(l,.5,{TextTransparency=1}) end) game.Debris:AddItem(l,2.6) end
end

-- shot cinematic
local fxf,shake,skip,picked=nil,0,false,nil
local function temp(p) p.Parent=fxf return p end
local function fxT(...) return temp(fx(...)) end
local function shaken(cf) shake*=.87 local r=function() return (math.random()-.5)*shake end return cf*CFrame.new(r(),r(),0)*CFrame.Angles(0,0,r()*.04) end
local skipAll=false
local function anim(t,fn) if skipAll then return end t*=workspace:GetAttribute("CineScale") or 1 local s=os.clock() repeat local a=math.min((os.clock()-s)/t,1) fn(a) Run.RenderStepped:Wait() until a>=1 or skipAll end
local function flash(t) local f=frame(cine,U(0,0,0,0),U(1,0,1,0),C(255,255,255),0) f.ZIndex=20 tween(f,t or .35,{BackgroundTransparency=1}) game.Debris:AddItem(f,(t or .35)+.05) end
local function clearCine() for _,x in cine:GetChildren() do if x:IsA("GuiObject") then x:Destroy() end end end
local function zonePill(name,y) local f=frame(cine,U(.5,-90,0,y),U(0,180,0,30),C(0,0,0),10) f.BackgroundTransparency=.45 return text(f,U(0,6,0,3),U(1,-12,1,-6),"🌿 "..name.." 🌿",C(130,255,120),nil,2),f end
local function dieFace(d,n) for _,c in d:GetChildren() do if c.Name=="Pip" then c:Destroy() end end
 local P={{{2,2}},{{1,1},{3,3}},{{1,1},{2,2},{3,3}},{{1,1},{3,1},{1,3},{3,3}},{{1,1},{3,1},{2,2},{1,3},{3,3}},{{1,1},{3,1},{1,2},{3,2},{1,3},{3,3}}}
 for _,p in P[n] do local q=frame(d,U((p[1]-1)*.29+.21,-8,(p[2]-1)*.29+.21,-8),U(0,16,0,16),C(35,35,45),8) q.Name="Pip" end end
local function muzzle(pos,dir,size,life)
 local core=fxT(V(1,1,1)*size,CFrame.new(pos),C(255,255,255),Enum.PartType.Ball) tween(core,life,{Size=V(.1,.1,.1),Transparency=1})
 local base=CFrame.lookAt(pos,pos+dir)
 for i=1,26 do local r=base*CFrame.Angles(0,0,i*math.pi/13)*CFrame.Angles(math.random(30,105)/100,0,0)
  local len=size*math.random(9,24)/10 local black=i%3==0
  local q=fxT(V(black and .18 or .4,black and .18 or .4,len),r*CFrame.new(0,0,-len/2),black and C(15,20,45) or C(255,255,255)) if black then q.Material=Enum.Material.SmoothPlastic end
  tween(q,life,{CFrame=r*CFrame.new(0,0,-len*1.6),Size=V(.02,.02,len*.5),Transparency=1})
 end
end
-- curved streaks that wrap the bullet, like a brush-stroke shockwave
local function makeSwirl(count) local t={} for i=1,count do local black=i%3==0 local q=fxT(V(.1,.1,1),CFrame.new(),black and C(12,16,40) or C(255,255,255)) if black then q.Material=Enum.Material.SmoothPlastic end
  t[i]={q=q,a=math.random()*math.pi*2,u=math.random(),len=math.random(10,30)/100,w=black and .12 or math.random(8,30)/100} end return t end
local function drawSwirl(sw,pos,dir,scale,t)
 local base=CFrame.lookAt(pos,pos+dir)
 for _,s in sw do
  local u=(s.u+t*.9)%1
  local function pt(x,an) return (base*CFrame.new(math.cos(an)*(.5+3.4*math.sqrt(x))*scale,math.sin(an)*(.5+3.4*math.sqrt(x))*scale,(x*6-1.6)*scale)).Position end
  local an=s.a+t*5+u*2.2 local p0,p1=pt(u,an),pt(u+s.len,an+s.len*2.4)
  s.q.Size=V(s.w*(1-u*.6)*scale,.06,(p1-p0).Magnitude) s.q.CFrame=CFrame.lookAt((p0+p1)/2,p1,(base.Position-p0).Unit) s.q.Transparency=math.max(0,u-.55)*2
 end
end
local function sphere(col,radius)
 local m=Instance.new("Model") m.Parent=fxf
 local cell=radius/5.2
 local shell=C(150,95,50)
 local function inside(x,y,z) local w=1-math.max(0,y)*.045 return (x*x+z*z)/(w*w*25)+(y*y)/46<=1 end
 for x=-5,5 do for y=-7,7 do for z=-5,5 do
  if inside(x,y,z) and not (inside(x+1,y,z) and inside(x-1,y,z) and inside(x,y+1,z) and inside(x,y-1,z) and inside(x,y,z+1) and inside(x,y,z-1)) then
   local q=Instance.new("Part") q.Anchored=true q.CanCollide=false q.CanQuery=false q.CastShadow=false q.Size=V(cell,cell,cell) q.CFrame=CFrame.new(V(x,y,z)*cell) q.Material=Enum.Material.SmoothPlastic
   local band=math.abs(y-(math.abs((x+z)%4-2)-1))<=0
   q.Color=band and col:Lerp(C(255,255,255),.25) or shell:Lerp(C(255,215,150),((x*7+y*13+z*3)%5)/14) q.Parent=m
  end
 end end end
 m.WorldPivot=CFrame.new() return m
end
local function fade(from,to,t) local f=frame(cine,U(0,0,0,0),U(1,0,1,0),C(0,0,0),0) f.ZIndex=40 f.BackgroundTransparency=from tween(f,t,{BackgroundTransparency=to}) game.Debris:AddItem(f,t+.08) return f end
local function bars() local t=frame(cine,U(0,0,0,0),U(1,0,0,62),C(0,0,0),0) t.Name="Bar" local b=frame(cine,U(0,0,1,-62),U(1,0,0,62),C(0,0,0),0) b.Name="Bar" return t,b end
local function clearExceptBars() for _,x in cine:GetChildren() do if x:IsA("GuiObject") and x.Name~="Bar" then x:Destroy() end end end
local function cinematicRun(node,v)
 local ghost=v.m:Clone()
 for _,x in ghost:GetDescendants() do if x:IsA("BillboardGui") then x:Destroy() end end
 local ground,gsc=-22,v.sc
 local target=V(v.anchor.Position.X,ground+3*gsc,v.anchor.Position.Z)
 local res=Do:InvokeServer("shoot",node)
 if not res or res.err then ghost:Destroy() redPill(res and res.err or "Miss!") return false end
 mode="shot" clearCine() ghost.Parent=fxf skipAll=autoSkip
 if res.jackpot then celebrate("LUCKY SNIPE JACKPOT!","Guaranteed high-luck roll",C(90,230,70)) shake=4 end
 local K=R.Kinds[res.k]
 local root=plr.Character.HumanoidRootPart
 local from=root.Position+V(1.5,.9,-4.5)
 local dir=(target-from).Unit
 local side=dir:Cross(V(0,1,0)).Unit
 for _,p in plr.Character:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier=0 end end heldVisible(true)
 bars()
 local skipT=text(cine,U(.5,-90,1,-44),U(0,180,0,22),"CLICK TO SKIP",C(210,210,215),nil,2)
 skip=false
 local watcher=UIS.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then skipAll=true end end)
 -- 0.00 muzzle star, side view (0.45s)
 flash(.3) sfx("swordslash.wav",.55,1) sfx("collide.wav",.4,1) shake=1.4 kickAt=os.clock()
 local camA=CFrame.lookAt(from+V(11,1.5,-5),from+V(-1,-.3,1))
 cam.FieldOfView=62 muzzle(from,dir,6,.55)
 anim(.45,function() cam.CFrame=shaken(camA) end)
 -- bullet time (3.3s)
 flash(.25)
 local dim=Instance.new("ColorCorrectionEffect") dim.Name="ShotDim" dim.Parent=game.Lighting tween(dim,.3,{Brightness=-.18,Contrast=.1})
 local bullet=Instance.new("Model") bullet.Parent=fxf
 local function bp(sz,z,col,shape) local q=fx(sz,CFrame.new(0,0,z)*(shape==Enum.PartType.Cylinder and CFrame.Angles(0,math.pi/2,0) or CFrame.new()),col,shape) q.Material=Enum.Material.SmoothPlastic q.Parent=bullet return q end
 local body=bp(V(1.9,.9,.9),0,C(236,214,160),Enum.PartType.Cylinder) bp(V(.9,.9,.9),-.95,C(224,190,130),Enum.PartType.Ball) bp(V(.3,.98,.98),.85,C(190,140,110),Enum.PartType.Cylinder)
 bullet.PrimaryPart=body body.PivotOffset=body.CFrame:Inverse()
 local trail=fxT(V(.4,.4,1),CFrame.new(from),C(255,255,255)) trail.Transparency=.55
 local swirl=makeSwirl(90)
 local lk=text(cine,U(.5,-260,.5,-55),U(0,520,0,80),"🍀 Luck x1 🍀",C(130,245,120),nil,5) pop(lk,2.4)
 local n=#res.rolls local w=math.min(56,math.floor(700/n)-6)
 local d=frame(cine,U(.5,0,.56,0),U(0,n*(w+6),0,w),C(0,0,0),0) d.AnchorPoint=Vector2.new(.5,.5) d.BackgroundTransparency=1 d.Visible=false
 local faces={} for i,roll in res.rolls do local f=frame(d,U(0,(i-1)*(w+6),0,0),U(0,w,0,w),DICECOL[roll[1]],10) stroke(f,3,nil,true) grad(f) faces[i]=text(f,U(.1,0,.1,0),U(.8,0,.8,0),"?") end
 local LOHI={{1,4},{2,6},{5,12}}
 local mult=text(cine,U(.5,-80,.56,-104),U(0,160,0,56),"",C(130,245,120),nil,5) mult.Size=U(0,320,0,60) mult.Position=U(.5,-160,.56,-104)
 local done,lastRoll={},0
 local function once(k) if done[k] then return false end done[k]=true return true end
 anim(3.3,function(a)
  local t=a*3.3
  local e=t<2.7 and t/2.7*.72 or .72+((t-2.7)/.6)*.28
  local pos=from:Lerp(target,math.min(e,1))
  bullet:PivotTo(CFrame.lookAt(pos,target)*CFrame.Angles(0,0,t*9))
  drawSwirl(swirl,pos,dir,1,t)
  local tl=math.min((pos-from).Magnitude,22) trail.Size=V(.3,.3,tl) trail.CFrame=CFrame.lookAt(pos-dir*(tl/2+1),pos)
  local sweep=math.clamp((t-2.7)/.35,0,1) sweep=sweep*sweep*(3-2*sweep)
  local off=(side*10+V(0,1.8,0)-dir*1):Lerp(-dir*12+side*4+V(0,5,0),sweep)
  cam.FieldOfView=58
  cam.CFrame=shaken(CFrame.lookAt(pos+off,pos+dir*(sweep*4)))
  if t>.3 and once("up") then tween(lk,.25,{Position=U(.5,-120,0,66),Size=U(0,240,0,40)}) end
  if t>.65 and once("die") then d.Visible=true pop(d,.3) end
  if t>.65 and t<1.3 then
   local k=math.sin((t-.65)/.65*math.pi) d.Position=U(.5,0,.56-k*.3,0)
   if os.clock()-lastRoll>.07 then lastRoll=os.clock() for i,roll in res.rolls do faces[i].Text=tostring(math.random(LOHI[roll[1]][1],LOHI[roll[1]][2])) end sfx("clickfast.wav",1.7,.25) end
  end
  if t>1.3 and once("land") then d.Position=U(.5,0,.56,0) for i,roll in res.rolls do faces[i].Text=tostring(roll[2]) end sfx("electronicpingshort.wav",1.2,.6) end
   if t>1.65 and once("slam") then for _,f in ipairs(d:GetChildren()) do if f:IsA("Frame") then tween(f,.18,{Position=U(.5,-w/2,0,0),Rotation=math.random(-30,30)},Enum.EasingStyle.Back,Enum.EasingDirection.In) end end end
   if t>1.85 and once("boom") then mult.Text="x"..short(res.luck).." LUCK!" pop(mult,3) flash(.2) shake=res.jackpot and 3 or 1.2 sfx("collide.wav",.8,.8) sfx("electronicpingshort.wav",1.8,.9) end
  if t>2.35 and once("fly") then tween(mult,.3,{Position=U(.5,-80,0,56),TextTransparency=1}) tween(lk,.3,{Size=U(0,340,0,58),Position=U(.5,-170,0,62)}) task.delay(.3,function() if lk.Parent then lk.Text="🍀 Luck x"..short(res.luck).." 🍀" pop(lk,1.5) tween(lk,.25,{Size=U(0,240,0,40),Position=U(.5,-120,0,66)}) end end) tween(d,.6,{Position=U(.5,0,.86,0),BackgroundTransparency=1}) end
  if t>2.7 and once("zone") then d.Visible=false tween(dim,.25,{Brightness=0,Contrast=0}) zonePill(R.Zones[res.zone][1],112) end
 end)
 bullet:Destroy() trail:Destroy() d:Destroy() mult:Destroy()
 -- impact: white burst (0.4s), swirl around the animal (0.35s)
 local camB=CFrame.lookAt(target-dir*(13+gsc*3)+side*5+V(0,6+gsc,0),target)
 if not skipAll then flash(.25) sfx("collide.wav",.32,1) shake=2 muzzle(target,-dir,4*gsc,.45) end
 anim(.4,function() cam.CFrame=shaken(camB) end)
 anim(.35,function(a) drawSwirl(swirl,target-dir*(1-a),dir,.9+a*.4*gsc,os.clock()*2) ghost:PivotTo(ghost:GetPivot()*CFrame.Angles(0,.12,0)) cam.CFrame=shaken(camB) end)
 for _,q in swirl do q.q:Destroy() end
 -- cubes (0.6s)
 ghost:Destroy() for _,x in cine:GetChildren() do if x:IsA("Frame") and x.Name~="Bar" then x:Destroy() end end lk:Destroy()
 if not skipAll then flash(.35) sfx("swordlunge.wav",.6,.9) end
 local cubes={} for i=1,22 do local q=fxT(V(1,1,1)*math.random(14,34)/10*gsc^.5,CFrame.new(target),i%4==0 and K[5]:Lerp(C(255,255,255),.4) or C(235,244,255)) q.Material=Enum.Material.SmoothPlastic
  cubes[i]={q,(camB.Position-target).Unit*math.random(5,20)+V(math.random(-12,12),math.random(-4,14),math.random(-12,12))} end
 local last=os.clock()
 anim(.6,function(a) local nw=os.clock() local dt=nw-last last=nw for _,q in cubes do q[1].CFrame=(q[1].CFrame+q[2]*dt*1.6)*CFrame.Angles(dt*5,dt*4,0) q[1].Transparency=math.max(0,a-.55)*2.2 end cam.CFrame=shaken(camB) end)
 for _,q in cubes do q[1]:Destroy() end dim:Destroy()
 -- voxel ball: base 1.0s, BIG 1.95s, LARGE and up 2.4s
 local radius=4*math.max(1,gsc*.7)
 local center=V(target.X,ground+radius+1,target.Z)
 local toCam=V(-dir.X,0,-dir.Z).Unit
 local camPos=center+toCam*radius*4.6+V(0,radius*1.1,0)
 local camC=CFrame.lookAt(camPos,center)
 local ball=sphere(K[5],radius)
 local rays={} for i=1,14 do rays[i]=fxT(V(1,1,1),CFrame.new(),C(255,255,255)) end
 local function drawRays(sc,alpha) local back=CFrame.lookAt(center-toCam*radius*2,camPos) for i,r in rays do local len=radius*(2.2+((i%3)*.4))*sc r.Size=V(radius*.22*sc,len,.1) r.Transparency=alpha r.CFrame=back*CFrame.Angles(0,0,i*math.pi/7+os.clock()*.5)*CFrame.new(0,len/2,0) end end
 local face=CFrame.lookAt(center,center-toCam)
 local odds=text(cine,U(.5,-200,.24,0),U(0,400,0,56),"",TIERCOL[1],nil,4)
 local tag=text(cine,U(.5,-150,1,-132),U(0,300,0,52),"",TIERCOL[2],nil,4)
 local cur=.25
 local function show(dur,scale,o0,o1)
  local s0,tick,t0=cur,0,os.clock()
  anim(dur,function()
   local t=os.clock()-t0
   local k=math.min(t/.4,1) local back=1+2.7*(k-1)^3+1.7*(k-1)^2
   ball:ScaleTo(s0+(scale-s0)*back) ball:PivotTo((face+V(0,math.sin(os.clock()*2.4)*.4,0))*CFrame.Angles(0,math.sin(os.clock()*1.7)*.55,0))
   drawRays(scale,.55) cam.CFrame=shaken(camC)
   if t<.45 then if os.clock()-tick>.06 then tick=os.clock() odds.Text="[1 in "..math.floor(o0+(o1-o0)*t/.45).."]" sfx("clickfast.wav",1+t,.35) end else odds.Text="[1 in "..short(o1).."]" end
  end)
  cur=scale
 end
 if not skipAll then flash(.3) end
 local base=R.Odds[res.k]
 show(res.s>1 and 1.0 or 1.6,.75,1,base)
 for i=2,res.s do
  if skipAll then break end
  local nm=R.Sizes[i][1]
  local huge=text(cine,U(.5,-200,1,-170),U(0,400,0,120),nm,TIERCOL[i],nil,6) tween(huge,.35,{Position=U(.5,-60,1,-126),Size=U(0,120,0,40),TextTransparency=1}) game.Debris:AddItem(huge,.4)
  local left=text(cine,U(.12,0,.44,0),U(0,200,0,64),nm.."!",TIERCOL[i],nil,5) left.Rotation=-10 pop(left,2.6) tween(left,1.2,{TextTransparency=1}) game.Debris:AddItem(left,1.25)
  local tint=frame(cine,U(0,0,0,0),U(1,0,1,0),TIERCOL[i],0) tint.BackgroundTransparency=.45 tint.ZIndex=0 tween(tint,.3,{BackgroundTransparency=1}) game.Debris:AddItem(tint,.35)
  tag.Text=nm tag.TextColor3=TIERCOL[i] odds.TextColor3=TIERCOL[i] shake=1.3 sfx("electronicpingshort.wav",.8+i*.25,1)
  show(i==2 and 1.4 or .8,.75+(i-1)*.1,base*R.Sizes[i-1][2],base*R.Sizes[i][2])
 end
 if res.g and not skipAll then tag.Text=R.mut(res.g)[1].." "..tag.Text tag.TextColor3=R.mut(res.g)[3] odds.TextColor3=R.mut(res.g)[3] flash(.4) show(.8,cur*1.08,res.odds,res.odds) end
 watcher:Disconnect() skipAll=false skipT:Destroy()
 -- morph into the animal (0.7s), then wait for a click
 if res.s>1 then tag.Text=(res.g and R.mut(res.g)[1].." " or "")..R.Sizes[res.s][1] tag.TextColor3=TIERCOL[res.s] end
 odds.Text="[1 in "..short(res.odds).."]"
 local m,parts,sc=R.build(res.k,res.s,res.g) m.Parent=fxf
 local spot=V(target.X,ground,target.Z)
 local faceRot=CFrame.lookAt(Vector3.zero,-toCam).Rotation
 local camD=CFrame.lookAt(spot+toCam*19*sc+V(0,8*sc,0),spot+V(0,3.6*sc,0))
 flash(.7) sfx("electronicpingshort.wav",.6,1) ball:Destroy()
 local t1,cont,nm,done2=os.clock(),nil,nil,false skip=false
 while true do
  local t=os.clock()-t1
  R.pose(parts,CFrame.new(spot+V(0,math.abs(math.sin(t*4))*.35,0))*faceRot*CFrame.Angles(0,math.sin(t*1.3)*.35,0),os.clock(),.6,sc)
  drawRays(1,.55+math.clamp(t-.7,0,1)*.4)
  cam.CFrame=camD
  if t>.7 and odds.Parent then odds:Destroy() tag:Destroy() skip=false cont=text(cine,U(.5,-140,1,-44),U(0,280,0,28),"CLICK TO CONTINUE",C(205,205,210),nil,2) end
  if t>.8 and not nm then nm=text(cine,U(.5,-300,.12,0),U(0,600,0,72),(res.g and R.mut(res.g)[1].." " or "")..K[1]:upper(),nil,nil,5) pop(nm,2.4)
   text(cine,U(.5,-150,.12,74),U(0,300,0,34),K[3]..(res.new and "  ·  NEW!" or ""),K[4],nil,4)
   local inc=text(cine,U(.5,-170,1,-140),U(0,340,0,54),"+$"..short(R.income(res.k,res.s,res.g)).."/s",C(135,255,100),nil,5) pop(inc,2.4)
   if res.s>1 then text(cine,U(.5,-90,1,-88),U(0,180,0,24),R.Sizes[res.s][1],TIERCOL[res.s],nil,3) end
  end
  if t>.8 and math.random()<.35 then local q=frame(cine,U(math.random(),0,.45+math.random()*.3,0),U(0,math.random(9,17),0,math.random(9,17)),Color3.fromHSV(math.random(),.25,1),2) q.Rotation=math.random(0,90)
   tween(q,1.4,{Position=q.Position+U(0,math.random(-40,40),.3,0),Rotation=q.Rotation+180,BackgroundTransparency=1},Enum.EasingStyle.Sine) game.Debris:AddItem(q,1.45) end
  if t>.9 and not done2 then done2=true
    if res.new then celebrate("NEW IN YOUR INDEX!",K[1],K[4]) elseif res.g then celebrate("RARE MUTATION!",R.mut(res.g)[1].." "..K[1],R.mut(res.g)[3]) end
    if res.trail then task.delay(1.2,celebrate,"TRAIL UNLOCKED!",res.trail,R.Zones[res.zone][6]) end
   end
   if (t>1.1 and skip) or t>7 then break end
  Run.RenderStepped:Wait()
 end
 local f=fade(1,0,.45) task.wait(.5)
 Do:InvokeServer("home") clearCine() hud.Visible=true
 fade(0,1,.45)
 if res.full then redPill("Pen full!") end
 return true
end

local function cleanup()
 if fxf then fxf:Destroy() fxf=nil end
 clearCine()
 local d=game.Lighting:FindFirstChild("ShotDim") if d then d:Destroy() end
 heldVisible(true)
 local ch=plr.Character if ch then for _,p in ch:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier=0 end end end
end
local function finish() cleanup() mode="walk" armUp=false cam.CameraType=Enum.CameraType.Custom cam.FieldOfView=70 hud.Visible=true end

local fov,wantExit=65,false
local function pick(at)
 local best,bd=nil,70
 for n,v in vis do if v.walking and math.abs(n.Position.Z-cam.CFrame.Position.Z)<650 then local p,on=cam:WorldToScreenPoint(v.anchor.Position-V(0,v.h*.5+2,0)) if on then local d=(Vector2.new(p.X,p.Y)-at).Magnitude if d<bd then best,bd=n,d end end end end
 return best
end
local function zoneOf(n) return R.zoneOfKind(n:GetAttribute("Kind")) end
local function aimLoop()
 mode="aim" fov=65 picked=nil wantExit=false
 local title=text(cine,U(.5,-270,0,92),U(0,540,0,50),"SHOOT A BRAINROT!",nil,nil,4)
 local pill=zonePill(R.Zones[S.zone][1],148)
 local function key(y,k,t) local f=frame(cine,U(0,26,0,y),U(0,38,0,38),C(245,245,250),10) stroke(f,3,nil,true) text(f,U(0,6,0,6),U(1,-12,1,-12),k,C(30,30,40),nil,0) text(cine,U(0,72,0,y+7),U(0,110,0,24),t,nil,Enum.TextXAlignment.Left) return f end
 local kw=key(180,"W","ZOOM IN") local ks=key(470,"S","ZOOM OUT")
 for _,k in {{kw,-5},{ks,5}} do local b=Instance.new("TextButton") b.Size=U(1,0,1,0) b.BackgroundTransparency=1 b.Text="" b.Parent=k[1] b.Activated:Connect(function() fov=math.clamp(fov+k[2]*2,9,65) end) end
 local bar=frame(cine,U(0,40,0,232),U(0,10,0,224),C(35,35,45),5) stroke(bar,3,nil,true)
 local fill=frame(bar,U(0,0,1,0),U(1,0,0,0),C(235,60,55),5) fill.AnchorPoint=Vector2.new(0,1)
 local knob=text(bar,U(.5,-16,1,-16),U(0,32,0,32),"🎯")
 button(cine,U(.5,-70,1,-84),U(0,140,0,52),C(235,65,75),"BACK",function() wantExit=true end)
 local hoverL=text(cine,U(0,0,0,0),U(0,200,0,24),"") hoverL.AnchorPoint=Vector2.new(.5,1)
 local maxL=text(cine,U(0,0,0,0),U(0,200,0,28),"🎯 MAX RANGE",C(255,70,60),nil,4) maxL.AnchorPoint=Vector2.new(.5,.5)
 local vm=gunModel(fxf) heldVisible(false)
 local dark=frame(cine,U(0,0,0,0),U(1,0,1,0),C(0,0,0),0) dark.ZIndex=30 tween(dark,.55,{BackgroundTransparency=1}) game.Debris:AddItem(dark,.6)
 local catch=Instance.new("TextButton") catch.Size=U(1,0,1,0) catch.BackgroundTransparency=1 catch.Text="" catch.ZIndex=0 catch.Parent=cine
 catch.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then picked=pick(Vector2.new(i.Position.X,i.Position.Y)) end end)
 local function tooFar(z2) local t=text(cine,U(.5,-150,0,196),U(0,300,0,52),"Too Far!",C(235,45,45),nil,4) pop(t,1.8) tween(t,1.4,{TextTransparency=1}) game.Debris:AddItem(t,1.45)
  local r=frame(cine,U(0,0,0,0),U(1,0,1,0),C(220,30,30),0) r.BackgroundTransparency=.62 r.ZIndex=0 tween(r,.9,{BackgroundTransparency=1}) game.Debris:AddItem(r,.95)
  say("You need "..short(z2).." Range for that one") sfx("collide.wav",1.6,.4) end
 local t0=os.clock()
 while mode=="aim" and not wantExit do
  Run.RenderStepped:Wait()
  if UIS:IsKeyDown(Enum.KeyCode.W) then fov=math.max(9,fov-.9) elseif UIS:IsKeyDown(Enum.KeyCode.S) then fov=math.min(65,fov+.9) end
  local m=UIS:GetMouseLocation() local vs=cam.ViewportSize
  local yaw,pitch=0,0 if UIS.MouseEnabled then local zk=math.clamp((60-cam.FieldOfView)/45,0,1) yaw,pitch=(m.X/vs.X-.5)*-.3*zk,(m.Y/vs.Y-.5)*-.16*zk end
  cam.FieldOfView+=(fov-cam.FieldOfView)*.2
  local reach=R.reach(S.total or S.range)
  local slide=math.max(0,reach-90)*math.clamp((65-fov)/56,0,1)
  cam.CFrame=CFrame.lookAt(V(0,13,8-slide),V(0,-15,-95-slide))*CFrame.Angles(pitch,yaw,0)
  local a=os.clock()-t0
  if vm then if a<1 then local k=math.tan(math.rad(cam.FieldOfView/2))/math.tan(math.rad(32.5)) vm:ScaleTo(k)
     vm:PivotTo(cam.CFrame*CFrame.new(1.3*k,(-1.15-math.max(0,a-.55)*8)*k,-3.3)*CFrame.Angles(.04,.1,0)) else vm:Destroy() vm=nil end end
  local mp=cam:WorldToViewportPoint(V(0,-16,-reach)) maxL.Text="🎯 MAX RANGE "..short(S.total or S.range).."m" maxL.Visible=mp.Z>0 maxL.Position=U(mp.X/vs.X,0,mp.Y/vs.Y,0)
  local z=(65-fov)/56 fill.Size=U(1,0,z,0) knob.Position=U(.5,-16,1-z,-16)
  local inset=game:GetService("GuiService"):GetGuiInset()
  local hover=UIS.MouseEnabled and pick(m-inset)
  if hover then local v=vis[hover] local p=cam:WorldToViewportPoint(v.anchor.Position-V(0,4*v.sc,0)) local k=R.Kinds[hover:GetAttribute("Kind")]
   hoverL.Text=k[3]:upper() hoverL.TextColor3=k[4] hoverL.Position=U(p.X/vs.X,0,p.Y/vs.Y,0) pill.Text="🌿 "..R.Zones[zoneOf(hover)][1].." 🌿" hoverL.Text=k[3]:upper().." · "..short(R.need(-hover.Position.Z)).."m"
  else hoverL.Text="" pill.Text="🌿 "..R.Zones[S.zone][1].." 🌿" end
  if picked then
   local n=picked picked=nil
   if vis[n] and R.need(-n.Position.Z)>(S.total or S.range) then tooFar(R.need(-n.Position.Z))
   elseif vis[n] then return n end
  end
 end
end
function startShot()
 if mode~="walk" then return end
 closePanels() mode="busy" read()
 if not Do:InvokeServer("aim") then mode="walk" return end
 local ok,err=pcall(function()
  hud.Visible=false
  fxf=Instance.new("Folder") fxf.Name="ShotFX" fxf.Parent=workspace
  local ch=plr.Character local root=ch.HumanoidRootPart
  local hum=ch:FindFirstChildOfClass("Humanoid") if hum then hum.WalkSpeed=0 hum.JumpHeight=0 end
  cam.CameraType=Enum.CameraType.Scriptable cam.FieldOfView=55 skipAll=false
  task.wait(.15)
  local look=root.Position+V(0,.8,0)
  bars() cam.CFrame=CFrame.lookAt(look+V(-5,1.5,-13),look) fade(0,1,.18)
  anim(.6,function(a) cam.CFrame=CFrame.lookAt(look+V(-5+a*1.6,1.5,-13),look) end)
  local g=gunModel(fxf) heldVisible(false) sfx("swordlunge.wav",1.2,.7)
  local start=root.Position+V(1.6,1,-1)
  local streak=fxT(V(.15,1,.15),CFrame.new(start),C(255,255,255))
  anim(.7,function(a)
   local h=math.sin(a*math.pi)*22
   local pos=start+V(0,h,0) g:PivotTo(CFrame.new(pos)*CFrame.Angles(a*math.pi*7,.6,0))
   streak.Size=V(.18,math.max(.1,h*.35),.18) streak.CFrame=CFrame.new(pos-V(0,h*.175,0)) streak.Transparency=.35+a*.65
   cam.CFrame=CFrame.lookAt(look+V(-3.4,1.5-math.sin(a*math.pi)*2,-13),look:Lerp(pos,.75*math.sin(a*math.pi)))
  end)
  g:Destroy() streak:Destroy() heldVisible(true) armUp=true sfx("snap.mp3",.9,.8)
  local sideCam=CFrame.lookAt(look+V(12,1.5,-6),look)
  anim(.65,function(a) local e=1-(1-math.min(a*2,1))^3 cam.CFrame=CFrame.lookAt((look+V(-3.4,1.5,-13)):Lerp(sideCam.Position,e),look) end)
  fade(1,0,.16) task.wait(.17) clearCine()
  for _,p in ch:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier=1 end end
  local node=aimLoop()
  if node and vis[node] then cinematicRun(node,vis[node]) else Do:InvokeServer("back") end
 end)
 if not ok then warn("Shot: "..tostring(err)) end
 local h=plr.Character and plr.Character:FindFirstChildOfClass("Humanoid") if h then h.WalkSpeed=20 h.JumpHeight=7.2 end
 finish()
end

-- training
local leaveB=button(over,U(.5,-95,1,-100),U(0,190,0,66),C(235,60,70),"LEAVE",function() Do:InvokeServer("leave") end,14) leaveB.Visible=false
local rangeTop=text(over,U(.5,-180,0,44),U(0,360,0,52),"",nil,nil,4)
local stations=workspace:WaitForChild("Map"):WaitForChild("Stations")
local dummy,home,dummyHit,dx,plotShown=nil,{},0,0,0
local sign=fx(V(1,1,1),CFrame.new(0,-50,84),C(0,0,0)) sign.Transparency=1
local sb=Instance.new("BillboardGui") sb.Size=UDim2.fromScale(10,2.2) sb.MaxDistance=120 sb.Parent=sign
local shotL=text(sb,U(0,0,0,0),U(1,0,1,0),"+1 🎯 / shot",C(255,255,255))
local function myDummy()
 local extras=workspace:FindFirstChild("Extras") if extras then for _,d in extras:GetDescendants() do if d:IsA("BillboardGui") then d.Enabled=mode=="walk" end end end
 if S.plot==plotShown and dummy then return end
 local m=stations:FindFirstChild("Dummy"..S.plot) if not m then return end
 dummy,home,plotShown=m,{},S.plot
 for _,p in m:GetDescendants() do if p:IsA("BasePart") then home[p]=p.CFrame end end
 dx=-138+(S.plot-1)*46.5+21.5 sign.CFrame=CFrame.new(dx,15,84)
end
local bonusB
Msg.OnClientEvent:Connect(function(kind,n)
 if kind=="celebrate" then celebrate(n.title,n.text,n.color) return elseif kind=="say" then say(n) return elseif kind=="announce" then announce(n) return
 elseif kind=="bonus" then
  if bonusB then bonusB:Destroy() end
  local b=button(over,U(.62,math.random(-40,40),.52,math.random(-40,40)),U(0,84,0,84),C(150,70,225),"👆",function() local r=Do:InvokeServer("boost") if r then say(r) end if bonusB then bonusB:Destroy() bonusB=nil end end,42)
  text(b,U(1,-34,1,-30),U(0,44,0,32),"x2") pop(b,2) bonusB=b
  task.delay(3,function() if bonusB==b then b:Destroy() bonusB=nil end end) return
 elseif kind~="hit" then return end
 kickAt=os.clock() sfx("snap.mp3",1.15,.55) sfx("clickfast.wav",.6,.8)
 local ch=plr.Character local held=ch:FindFirstChild("HeldGun")
 local muz=held and held:FindFirstChild("Muzzle",true)
 local hit=V(dx,7,85.5-24) local from=muz and muz.WorldPosition or ch:GetPivot().Position+V(.9,.9,-3)
 local t=fx(V(.22,.22,(hit-from).Magnitude),CFrame.lookAt((from+hit)/2,hit),C(120,255,240)) t.Material=Enum.Material.Neon tween(t,.14,{Size=V(.02,.02,(hit-from).Magnitude),Transparency=1}) game.Debris:AddItem(t,.16)
 local mz=fx(V(1.2,1.2,1.2),CFrame.new(from),C(255,235,140),Enum.PartType.Ball) mz.Material=Enum.Material.Neon game.Debris:AddItem(mz,.06)
 cam.FieldOfView=76 tween(cam,.18,{FieldOfView=70})
 task.delay(.06,function()
  dummyHit=os.clock()
  local ring=fx(V(1,1,1),CFrame.new(hit),C(255,255,255),Enum.PartType.Ball) ring.Material=Enum.Material.Neon ring.Transparency=.3 tween(ring,.22,{Size=V(5,5,5),Transparency=1}) game.Debris:AddItem(ring,.25)
  for _=1,10 do local p=fx(V(1,1,1)*math.random(3,8)/10,CFrame.new(hit),C(255,230,90)) p.Material=Enum.Material.Neon
   tween(p,.4,{Position=hit+V(math.random(-4,4),math.random(-3,4),math.random(0,4)),Size=V(.05,.05,.05),Transparency=1}) game.Debris:AddItem(p,.45) end
  local x=text(over,U(.5,-24,.42,0),U(0,48,0,48),"✕",C(255,255,255),nil,3) pop(x,2) game.Debris:AddItem(x,.18)
 end)
 local plus=text(over,U(.41,math.random(-90,30),.4,0),U(0,190,0,42),"+"..short(n).." RANGE!",C(255,105,95),nil,4)
 pop(plus,2.2) tween(plus,.95,{Position=plus.Position-U(0,0,0,90),TextTransparency=1}) game.Debris:AddItem(plus,1)
end)
local function trainCam() return CFrame.lookAt(V(dx-6,13,107),V(dx-1,6,72)) end
local hopA,lastHop=0,0

-- shop zones, arrows
local function dashed(cx,cz) for i=0,15 do local side=i//4 local t=(i%4)*4-6 local p=({V(t,0,-8),V(8,0,t),V(-t,0,8),V(-8,0,-t)})[side+1]
  local q=fx(side%2==0 and V(2.4,.1,.5) or V(.5,.1,2.4),CFrame.new(cx+p.X,.1,cz+p.Z),C(255,255,255)) q.Material=Enum.Material.SmoothPlastic end end
dashed(72,37) dashed(-72,37) dashed(-47,37)
local function tri(col,s) local m=Instance.new("Model") for _,side in {-1,1} do local w=Instance.new("WedgePart") w.Anchored=true w.CanCollide=false w.CanQuery=false w.CastShadow=false w.Color=col w.Material=Enum.Material.SmoothPlastic
  w.Size=V(.2,1.6*s,3*s) w.CFrame=CFrame.fromMatrix(V(side*.8*s,0,0),V(0,side,0),V(0,0,1),V(-side,0,0))*CFrame.Angles(0,0,0) w.Parent=m end m.WorldPivot=CFrame.new() m.Parent=workspace return m end
local arrows={} for i=1,14 do arrows[i]={tri(C(60,60,20),1.3),tri(C(255,220,30),1)} end
local zoneState,lastZ,camReady={},nil,false
local GAIN={1,2,5,10,15,25,50,100,150,250,400,750,1200,2500,5000,10e3,15e3,50e3,200e3,400e3,2e6,6e6,25e6,344e6}
-- the glowing barrier that shows exactly how far you can reach
local barrier={z=0}
do
 local f=Instance.new("Folder") f.Name="RangeBarrier" f.Parent=workspace
 local function bar(size,col,tr) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Material=Enum.Material.Neon p.Size=size p.Color=col p.Transparency=tr p.Parent=f return p end
 barrier.line,barrier.veil=bar(V(80,.6,1.4),C(190,255,60),0),bar(V(80,6,.2),C(255,240,60),.82)
 barrier.a,barrier.b=bar(V(1.4,9,1.4),C(255,235,50),.1),bar(V(1.4,9,1.4),C(255,235,50),.1)
end
local function near(x,z) local r=plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") return r and math.abs(r.Position.X-x)<8 and math.abs(r.Position.Z-z)<8 end

local zoneLast
read() plr:GetAttributeChangedSignal("State"):Connect(function() read() if not zoneLast then zoneLast=S.zone end end)
UIS.InputBegan:Connect(function(i,gp)
 local click=i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch
 if click then skip=true end
 if gp then return end
 
 
end)
UIS.InputChanged:Connect(function(i) if mode~="aim" then return end
 if i.UserInputType==Enum.UserInputType.MouseWheel then fov=math.clamp(fov-i.Position.Z*7,9,65) elseif i.UserInputType==Enum.UserInputType.Touch then fov=math.clamp(fov+i.Delta.Y*.15,9,65) end end)
plr.CharacterAdded:Connect(function() lastZ=nil if mode=="train" then leaveB.Visible=false rangeTop.Text="" finish() end end)

Run:BindToRenderStep("Grove",Enum.RenderPriority.Camera.Value+1,function()
 local now=workspace:GetServerTimeNow()
 for n,v in vis do
  v.tag.Enabled=mode~="shot"
  if v.walking then
   local x,d=R.walkX(now,n:GetAttribute("Off") or 0)
   R.pose(v.parts,CFrame.new(x,-22,n.Position.Z)*CFrame.Angles(0,d*math.pi/2,0),now+n.Position.Z,1,v.sc)
   v.anchor.Position=V(x,-22+v.h+2,n.Position.Z)
  elseif not v.walking then
   R.pose(v.parts,CFrame.new(n.Position)*CFrame.Angles(0,math.pi+math.sin(now*.6+n.Position.X)*.4,0),now+n.Position.X,.25,v.sc)
   v.anchor.Position=n.Position+V(0,v.h+2,0)
  end
 end
 rangeL.Text=short(S.total or S.range) cashL.Text=short(S.cash) refreshHotbar()
 local nextGun for i=2,#Guns.List do if not S.owned[tostring(i)] then nextGun=i break end end
 local can=nextGun and S.cash>=GUNS[nextGun][2]
 banner.Text=""
 popGun=nextGun
 local showPop=can and mode=="walk" and not dismissed[nextGun] and not panel
 pf.Visible=showPop and true or false
 if showPop then pfName.Text=GUNS[nextGun][1] pfCost.Text="$"..short(GUNS[nextGun][2]) end
 blur.Enabled=panel~=nil and panel:GetAttribute("Blur")==true
 luckyB.Visible=panel==nil
 if mode=="walk" then hotbar.Visible=panel==nil end
 barrier.z+=(-R.reach(S.total or S.range)-barrier.z)*.12
 barrier.line.CFrame=CFrame.new(0,-21.6,barrier.z) barrier.veil.CFrame=CFrame.new(0,-18.6,barrier.z) barrier.veil.Transparency=.8+math.sin(now*4)*.08
 barrier.a.CFrame=CFrame.new(-39,-17.5,barrier.z) barrier.b.CFrame=CFrame.new(39,-17.5,barrier.z)
 x2B.Visible=mode=="train" and not (S.pass and S.pass.range2x)
 luckyCount.Text="Jackpot in "..(15-(S.shots or 0)%15)
 local wait=math.max(0,(S.gift or 0)-math.floor(now))
 chestT.Text=wait>0 and string.format("%d:%02d",wait//60,wait%60) or "FREE!"
 local root=plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
 for i,pair in arrows do
  local show=can and mode=="walk" and root and root.Position.Y>-5
  local from=show and V(root.Position.X,0,root.Position.Z) local goal=V(72,0,37)
  local dist=5+(i-1)*7+(os.clock()*7)%7
  if show and dist<(goal-from).Magnitude then local p=from+(goal-from).Unit*dist
   pair[1]:PivotTo(CFrame.lookAt(p+V(0,.12,0),goal+V(0,.12,0))) pair[2]:PivotTo(CFrame.lookAt(p+V(0,.26,0),goal+V(0,.26,0)))
  else pair[1]:PivotTo(CFrame.new(0,-500,0)) pair[2]:PivotTo(CFrame.new(0,-500,0)) end
 end
 for name,z in {guns={72,37},sell={-72,37},skins={-47,37}} do local inside=near(z[1],z[2]) if inside and not zoneState[name] and mode=="walk" then open(name) elseif not inside and zoneState[name] then closePanels() end zoneState[name]=inside end
 myDummy()
 if S.dummy~=tierShown then tierShown=S.dummy shotL.Text="+"..short(GAIN[S.dummy] or 1).." 🎯 / shot"
 end
 if S.training and mode=="walk" and dummy then closePanels() mode="train" leaveB.Visible=true hotbar.Visible=false
  local from=cam.CFrame cam.CameraType=Enum.CameraType.Scriptable armUp=true
  task.spawn(function() local t0=os.clock() while mode=="train" and os.clock()-t0<.55 do local a=(os.clock()-t0)/.55 cam.CFrame=from:Lerp(trainCam(),a*a*(3-2*a)) Run.RenderStepped:Wait() end camReady=true end) end
 if mode=="train" then
  if not S.training then leaveB.Visible=false rangeTop.Text="" hotbar.Visible=true camReady=false if bonusB then bonusB:Destroy() bonusB=nil end finish()
  else if camReady then cam.CFrame=trainCam() end rangeTop.Text="🎯 RANGE: "..(S.total or S.range) banner.Text="" end
 end
 local rz=root and root.Position.Z
 if mode=="walk" and rz and lastZ and lastZ>10.5 and rz<=10.5 and math.abs(root.Position.X)<40 and root.Position.Y>0 then task.spawn(startShot) end
 lastZ=rz
 local nowT=os.clock() local step=math.min(nowT-lastHop,.1) lastHop=nowT
 hopA=math.clamp(hopA+((mode=="train") and 1 or -1)*step/.9,0,1)
 local away=CFrame.new(0,math.abs(math.sin(hopA*math.pi*3))*3.2,-24*hopA)
 local e=nowT-dummyHit local tilt=e<.45 and math.sin(e/.45*math.pi)*.32 or 0
 if hopA>0 and hopA<1 then tilt=-math.sin(hopA*math.pi*6)*.18 end
 local pivot=CFrame.new(dx,1.5,84) local rot=pivot*CFrame.Angles(-tilt,0,math.sin(e*22)*tilt*.35)*pivot:Inverse()
 for p,h in home do p.CFrame=away*(h.Y>2 and rot*h or h) end
 if dummy then sign.CFrame=CFrame.new(dx,15,84-24*hopA) end
end)
