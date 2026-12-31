local V,C=Vector3.new,Color3.fromRGB
local G={}
-- name, rarity, rarity colour, price, extra range, cooldown, accent colour, shape
-- name, rarity, rarity colour, price, extra range, cooldown, accent colour, placeholder shape, dice {normal 1-4, golden 2-6, rainbow 5-12}
G.List={}
local COL={Common=C(140,150,175),Uncommon=C(70,180,70),Rare=C(50,130,240),Epic=C(150,70,225),Legendary=C(240,165,35),Mythic=C(225,50,60),Cosmic=C(235,60,200)}
for _,g in ipairs({
 {"Starter Rifle","Common",0,.80,C(255,140,40),"pistol",{1,0,0}},
 {"Cardboard Tube","Common",30,.75,C(200,160,100),"shotgun",{0,1,0}},
 {"Slingshot","Common",2000,.75,C(255,205,70),"revolver",{1,1,0}},
 {"Intervention","Uncommon",25000,.70,C(120,230,80),"sniper",{0,2,0}},
 {"Marksman","Uncommon",300e3,.70,C(255,190,60),"lever",{1,2,0}},
 {"Toaster Cannon","Uncommon",1.5e6,.65,C(255,120,60),"plasma",{0,3,0}},
 {"Repeater","Rare",20e6,.65,C(80,220,255),"smg",{1,3,0}},
 {"Golden AWP","Rare",300e6,.60,C(255,205,30),"sniper",{0,4,0}},
 {"Laser Sniper","Rare",3e9,.60,C(255,50,90),"sniper",{1,4,0}},
 {"Railgun","Epic",40e9,.55,C(90,170,255),"rail",{0,5,0}},
 {"Heavy Barrett","Epic",500e9,.55,C(120,255,120),"sniper",{1,5,0}},
 {"Prism Rifle","Epic",6e12,.50,C(255,120,230),"plasma",{0,6,0}},
 {"Phantom Scope","Legendary",75e12,.50,C(150,120,255),"sniper",{1,6,0}},
 {"Giga Blaster","Legendary",750e12,.45,C(90,235,255),"plasma",{0,7,0}},
 {"Titan Plasma","Legendary",6e15,.45,C(255,90,40),"plasma",{1,7,0}},
 {"Hyperion","Mythic",40e15,.40,C(255,230,90),"rail",{0,8,0}},
 {"Glitch Rifle","Mythic",300e15,.40,C(255,0,220),"smg",{0,7,1}},
 {"Void Piercer","Mythic",2.5e18,.35,C(170,80,255),"rail",{0,6,2}},
 {"Singularity","Cosmic",20e18,.35,C(90,255,210),"plasma",{0,5,3}},
 {"Obliterator","Cosmic",100e18,.30,C(255,40,40),"rail",{0,4,4}},
 {"Omega Abductor","Cosmic",300e18,.25,C(60,255,120),"rail",{0,3,5}},
}) do table.insert(G.List,{g[1],g[2],COL[g[2]],g[3],0,g[4],g[5],g[6],g[7]}) end
local METAL,DARK,STEEL,WOOD,WOOD2=C(52,54,66),C(24,24,32),C(165,170,188),C(140,85,45),C(105,62,32)
-- the grip is the model's origin and the barrel points along -Z
function G.shape(i,anchored)
 local d=G.List[i] local acc,shape=d[7],d[8]
 local m=Instance.new("Model") m.Name="Gun"
 local root=Instance.new("Part") root.Name="Root" root.Size=V(.1,.1,.1) root.Transparency=1
 root.Anchored=anchored root.CanCollide=false root.CanQuery=false root.Massless=true root.Parent=m m.PrimaryPart=root
 local function p(sx,sy,sz,x,y,z,col,o)
  o=o or {}
  local q=Instance.new(o.wedge and "WedgePart" or "Part")
  q.Size=V(sx,sy,sz) q.Color=col q.Material=o.neon and Enum.Material.Neon or (col==WOOD or col==WOOD2) and Enum.Material.Wood or Enum.Material.Metal
  if o.ball then q.Shape=Enum.PartType.Ball elseif o.cyl then q.Shape=Enum.PartType.Cylinder end
  local cf=CFrame.new(x,y,z)
  if o.rx then cf*=CFrame.Angles(o.rx,0,0) end
  if o.cyl then cf*=CFrame.Angles(0,math.pi/2,0) end
  if o.rz then cf*=CFrame.Angles(0,0,o.rz) end
  q.CFrame=cf q.Anchored=anchored q.CanCollide=false q.CanQuery=false q.CanTouch=false q.Massless=true q.CastShadow=false
  if col==acc then q.Name="Accent" end
  q.Parent=m
  if not anchored then local w=Instance.new("WeldConstraint") w.Part0=root w.Part1=q w.Parent=q end
  return q
 end
 local function tube(len,dia,y,z,col,o) o=o or {} o.cyl=true return p(len,dia,dia,0,y,z,col,o) end
 local function grip(col)
  p(.44,1.05,.55,0,-.12,.12,col,{rx=.28}) p(.5,.16,.66,0,-.68,.3,DARK,{rx=.28})
  for k=0,3 do p(.47,.06,.5,0,.18-k*.2,.04+k*.058,DARK,{rx=.28}) end
  p(.14,.08,.62,0,-.02,-.45,DARK) p(.14,.4,.08,0,.16,-.74,DARK) p(.12,.3,.09,0,.2,-.38,STEEL,{rx=-.35})
 end
 local function sights(y,front,back) p(.08,.16,.1,0,y,front,DARK) p(.08,.16,.1,.11,y,back,DARK) p(.08,.16,.1,-.11,y,back,DARK) p(.06,.06,.04,0,y+.1,front,acc,{neon=true}) end
 local function scope(y,z,len)
  tube(len,.36,y,z,DARK) tube(.3,.52,y,z-len/2,METAL) tube(.24,.46,y,z+len/2,METAL)
  tube(.04,.44,y,z-len/2-.16,acc,{neon=true}) p(.2,.22,.14,0,y+.24,z,DARK) p(.14,.3,.14,0,y-.24,z-len*.22,METAL) p(.14,.3,.14,0,y-.24,z+len*.22,METAL)
 end
 if shape=="pistol" then
  grip(METAL) p(.46,.34,2,0,.42,-.55,METAL) p(.52,.34,2.05,0,.72,-.57,DARK) p(.54,.08,1.3,0,.62,-.7,acc)
  for k=0,4 do p(.55,.22,.06,0,.76,.12+k*.11,STEEL) end
  tube(.3,.22,.7,-1.72,STEEL) tube(.04,.12,.7,-1.88,DARK) p(.3,.14,.7,0,.2,-1.05,DARK) sights(.97,-1.45,.3)
 elseif shape=="revolver" then
  grip(WOOD) p(.4,.56,.85,0,.55,-.25,METAL) tube(.72,.72,.55,-.3,STEEL)
  for k=0,5 do local a=k*math.pi/3 p(.74,.1,.1,math.cos(a)*.34,.55+math.sin(a)*.34,-.3,DARK,{cyl=true}) end
  tube(1.55,.28,.72,-1.45,STEEL) tube(1.2,.18,.45,-1.25,METAL) p(.12,.1,1.5,0,.9,-1.45,METAL) tube(.12,.36,.72,-2.2,acc)
  p(.18,.34,.2,0,.95,.25,DARK,{rx=.5}) sights(1.04,-2.1,.05)
 elseif shape=="shotgun" then
  grip(WOOD2) p(.42,.5,.95,0,.5,-.2,METAL) p(.44,.62,1.15,0,.3,.85,WOOD,{rx=.2}) p(.48,.72,.16,0,.18,1.45,DARK,{rx=.2})
  for _,x in {-.14,.14} do p(2.3,.28,.28,x,.66,-1.75,DARK,{cyl=true}) p(.06,.18,.18,x,.66,-2.92,METAL,{cyl=true}) end
  p(.58,.34,.9,0,.4,-1.35,WOOD) for k=0,3 do p(.6,.36,.05,0,.4,-1.7+k*.22,WOOD2) end
  p(.6,.4,.12,0,.64,-2.6,acc) p(.46,.12,.5,0,.8,-.2,acc) sights(.92,-2.75,.1)
 elseif shape=="lever" then
  grip(WOOD2) p(.4,.46,1.1,0,.52,-.3,acc) p(.38,.56,1.25,0,.32,.85,WOOD,{rx=.22}) p(.44,.7,.14,0,.18,1.5,METAL,{rx=.22})
  tube(2.5,.24,.66,-2.05,METAL) tube(2,.18,.4,-1.8,DARK) p(.42,.3,1.3,0,.45,-1.45,WOOD)
  p(.46,.34,.1,0,.52,-2.15,acc) p(.46,.34,.1,0,.52,-.88,acc)
  p(.12,.5,.1,0,-.22,-.78,STEEL,{rx=-.2}) p(.12,.1,.7,0,-.46,-.45,STEEL) sights(.9,-3.2,-.1)
 elseif shape=="smg" then
  grip(DARK) p(.55,.6,1.9,0,.55,-.45,METAL) p(.58,.12,1.9,0,.9,-.45,DARK) p(.36,1.15,.42,0,-.2,-.95,DARK,{rx=-.12}) p(.4,.12,.46,0,-.8,-1.02,acc,{rx=-.12})
  tube(1.1,.34,.6,-1.9,DARK) for k=0,3 do tube(.1,.46,.6,-1.55-k*.24,acc) end tube(.25,.42,.6,-2.55,STEEL)
  p(.14,.14,1.1,0,.62,1,STEEL) p(.14,.7,.14,0,.32,1.55,STEEL) p(.14,.14,1.1,0,.08,1,STEEL,{rx=-.02})
  p(.6,.14,.9,0,.55,-.45,acc,{neon=true}) p(.3,.28,.4,0,1.1,-.3,DARK) p(.18,.18,.04,0,1.14,-.52,acc,{neon=true})
 elseif shape=="sniper" then
  grip(DARK) p(.46,.5,1.7,0,.52,-.45,METAL) p(.4,.6,1.3,0,.34,.95,WOOD2,{rx=.14}) p(.46,.76,.18,0,.24,1.65,DARK,{rx=.14}) p(.36,.18,.8,0,.74,.85,DARK)
  tube(2.6,.22,.62,-2.55,STEEL) tube(1.3,.34,.62,-1.8,METAL) tube(.45,.36,.62,-3.95,DARK) for k=0,2 do p(.42,.08,.07,0,.62,-3.82-k*.14,acc) end
  p(.42,.42,1.2,0,.36,-1.55,WOOD2) scope(1.18,-.45,1.5) p(.34,.6,.4,0,.05,-.95,DARK)
  for _,x in {-.22,.22} do p(.09,.09,1.3,x,.14,-2.1,METAL) end p(.14,.14,.3,.34,.62,.1,STEEL,{ball=true}) p(.48,.08,1.2,0,.55,-.5,acc,{neon=true})
 elseif shape=="plasma" then
  grip(METAL) p(.7,.75,1.7,0,.62,-.35,C(232,236,248)) p(.74,.2,1.75,0,.95,-.35,METAL) p(.5,.4,.8,0,.55,.85,METAL,{rx=.1})
  p(.42,.42,.42,0,.62,-1.45,acc,{ball=true,neon=true})
  for k=0,3 do tube(.14,.78-k*.07,.62,-1.75-k*.42,METAL) tube(.24,.3,.62,-1.96-k*.42,acc,{neon=true}) end
  for _,x in {-.4,.4} do p(.12,.2,1.9,x,.62,-2.2,C(232,236,248)) p(.16,.45,.6,x,.62,-.2,acc,{neon=true}) end
  p(.3,.7,.3,0,1.3,-.1,acc,{neon=true,rx=-.5}) p(.2,.45,.2,.22,1.22,.3,acc,{neon=true,rx=-.3}) p(.5,.5,.5,0,.62,-3.4,acc,{ball=true,neon=true})
 else
  grip(DARK) p(.6,.7,1.6,0,.58,-.25,C(40,30,62)) p(.5,.6,1,0,.45,1.05,DARK,{rx=.12}) p(.64,.1,1.6,0,.96,-.25,C(255,200,50))
  for _,y in {.38,.86} do p(.34,.16,3,0,y,-2.5,C(60,45,90)) p(.36,.06,2.8,0,y+(y>.6 and .11 or -.11),-2.5,C(255,200,50)) end
  tube(2.9,.16,.62,-2.45,acc,{neon=true}) for k=0,4 do tube(.16,.72,.62,-1.35-k*.55,C(255,200,50)) tube(.18,.5,.62,-1.35-k*.55,DARK) end
  for _,x in {-.42,.42} do p(.12,.5,.9,x,.7,-.1,acc,{neon=true}) p(.3,.55,.9,x,.95,.55,C(255,200,50),{wedge=true}) end
  scope(1.3,-.2,1.1) p(.4,.4,.4,0,.62,-4.05,acc,{ball=true,neon=true})
 end
 return m
end
-- Tools in ReplicatedStorage.Models.Guns (matched by name) are used first. Each needs a Handle
-- (barrel pointing -Z from it) and a Muzzle attachment. Parts named Accent take skin colours.
function G.build(i,anchored)
 local models=game:GetService("ReplicatedStorage"):FindFirstChild("Models")
 local tpl=models and models:FindFirstChild("Guns") and models.Guns:FindFirstChild(G.List[i][1])
 local handle=tpl and tpl:FindFirstChild("Handle")
 if not handle then return G.shape(i,anchored) end
 local copy=tpl:Clone()
 local m=Instance.new("Model") m.Name="Gun"
 for _,c in ipairs(copy:GetChildren()) do if c:IsA("BasePart") or c:IsA("Model") then c.Parent=m end end
 copy:Destroy()
 local root=m:FindFirstChild("Handle") m.PrimaryPart=root
 for _,q in ipairs(m:GetDescendants()) do
  if q:IsA("JointInstance") or q:IsA("WeldConstraint") then q:Destroy() end
 end
 for _,q in ipairs(m:GetDescendants()) do
  if q:IsA("BasePart") then
   q.Anchored=anchored q.CanCollide=false q.CanQuery=false q.CanTouch=false q.Massless=true
   if not anchored and q~=root then local w=Instance.new("WeldConstraint") w.Part0=root w.Part1=q w.Parent=q end
  end
 end
 return m
end
return G
