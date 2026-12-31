local V,C=Vector3.new,Color3.fromRGB
local R={}
local RS=game:GetService("ReplicatedStorage")

-- zone name, range needed, trail name, cash bonus, range bonus, zone colour
R.Zones={
 {"Crumb Valley",0,"Crumb Trail",.02,0,C(230,180,90)},
 {"Appliance Wasteland",25,"Static Trail",0,.02,C(150,200,230)},
 {"Jawline Ridge",750,"Chiseled Trail",.04,0,C(220,160,120)},
 {"Mutated Bakery",3000,"Frosting Trail",0,.04,C(255,150,200)},
 {"Liminal Office",15000,"Fluorescent Trail",.06,0,C(235,235,150)},
 {"Deep-Sea Weirdos",50000,"Bubble Trail",0,.06,C(70,190,255)},
 {"Glitch Sector",200000,"Pixel Trail",.08,0,C(255,70,220)},
 {"Forbidden Swamp",750000,"Sludge Trail",0,.08,C(120,190,60)},
 {"Geometry Pantheon",2500000,"Prism Trail",.10,0,C(200,240,255)},
 {"Eldritch Void",10000000,"Singularity Trail",.12,.12,C(160,80,255)},
}
local NAMES={
 {"Bloop","Snerb","Nugget Loaf","Plonko","Wiggler","Chonk Sprout","Goober Cube","King Glorp"},
 {"Legged Toaster","Walking Fridge","Cursed Microwave","Goblin Blender","CRT Gremlin","Washing Beast","Router Spider","Smart Fridge Overlord"},
 {"Chinlet","Squarejaw","Flex Pebble","Bicep Worm","Dumbbell Golem","Protein Brick","Marble Torso","Apex Chin"},
 {"Angry Croissant","Buff Baguette","Screaming Donut","Suspicious Waffle","Pretzel Serpent","Evil Cupcake","Sourdough Titan","Emperor Brioche"},
 {"Stapler Crab","Cubicle Stalker","Coffee Mug Mimic","Printer Demon","Chair Crawler","Watercooler Brute","Paperclip Hydra","The Regional Manager"},
 {"Flatfish Steve","Anvil Crab","Eyeball Jelly","Hammerhead Cube","Accordion Eel","Angler Lamp","Trench Walrus","Leviathan Loaf"},
 {"Missing Texture","Z-Fighter","Clipping Cube","Lag Spike","NaN Error","Polygon Shifter","Null Pointer","Kernel Panic"},
 {"Bog Tadpole","Moss Turtle","Pickle Gator","Mud Hippo","Toadstool Brute","Leech King","Swamp Cyclops","Primordial Frog"},
 {"Angry Triangle","Spinning Cone","Cube of Judgment","Torus Watcher","Octahedron","Dodeca-Beast","Tesseract","The Almighty Orb"},
 {"Void Sprout","Star Nibbler","Gravity Sloth","Nebula Worm","Blackhole Cat","Pulsar Titan","Astral Leviathan","Omega Brainrot"},
}
local INCOME={
 {2,5,12,25,60,120,300,800},
 {1.5e3,3.5e3,8e3,18e3,40e3,90e3,220e3,600e3},
 {1.5e6,3.5e6,8e6,18e6,45e6,100e6,250e6,700e6},
 {2e9,5e9,12e9,28e9,65e9,150e9,350e9,1e12},
 {3e12,8e12,20e12,50e12,120e12,300e12,800e12,2.5e15},
 {6e15,15e15,40e15,100e15,250e15,600e15,1.5e18,4e18},
 {10e18,25e18,60e18,150e18,400e18,1e21,2.5e21,7e21},
 {20e21,50e21,120e21,300e21,800e21,2e24,5e24,15e24},
 {40e24,100e24,250e24,600e24,1.5e27,4e27,10e27,30e27},
 {80e27,200e27,500e27,1.2e30,3e30,8e30,20e30,60e30},
}
local RARE={{"Common",C(220,220,220)},{"Common",C(220,220,220)},{"Uncommon",C(90,230,90)},{"Rare",C(70,170,255)},{"Epic",C(190,100,255)},{"Legendary",C(255,190,40)},{"Mythic",C(255,70,90)},{"Secret",C(30,255,230)}}
local ODDS={3,4,8,16,35,90,300,1000}
local SCALE={.85,.9,1,1.08,1.15,1.25,1.4,1.65}
R.Kinds,R.Odds={},{}
for z=1,10 do for i=1,8 do
 table.insert(R.Kinds,{NAMES[z][i],INCOME[z][i],RARE[i][1],RARE[i][2],R.Zones[z][6],SCALE[i]})
 table.insert(R.Odds,ODDS[i]*z)
end end
function R.zoneOfKind(k) return math.ceil(k/8) end

-- name, 1 in N, income multiplier, model scale (compressed so a Titanic still fits the canyon)
R.Sizes={{"",1,1,1},{"BIG",4,2,1.2},{"LARGE",12,3,1.4},{"HUGE",40,5,1.65},{"MASSIVE",150,10,1.9},{"GIGANTIC",600,20,2.2},{"COLOSSAL",2500,30,2.55},{"TITANIC",10000,40,2.9}}
R.Mutations={{"",1,C(255,255,255),1},{"SILVER",1.5,C(190,195,205),10},{"GOLD",3,C(255,235,30),30},{"RUBY",5,C(220,20,60),120},{"RAINBOW",10,C(255,90,220),600},{"FROST",15,C(120,235,255),2500}}
function R.mutIndex(g) return g==true and 3 or (type(g)=="number" and g) or 1 end
function R.mut(g) return R.Mutations[R.mutIndex(g)] end

function R.trails(index)
 local cash,rng,best=0,0,0
 for z,zone in ipairs(R.Zones) do
  local all=true
  for k=(z-1)*8+1,z*8 do if not (index[k.."n"] or index[k.."g"]) then all=false break end end
  if all then best=z cash+=zone[4] rng+=zone[5] end
 end
 return cash,rng,best
end
function R.short(n)
 for _,s in ipairs({{1e30,"No"},{1e27,"Oc"},{1e24,"Sp"},{1e21,"Sx"},{1e18,"Qi"},{1e15,"Qa"},{1e12,"T"},{1e9,"B"},{1e6,"M"},{1e3,"K"}}) do
  if n>=s[1] then return (string.format("%.2f",n/s[1]):gsub("%.?0+$",""))..s[2] end
 end
 return tostring(math.floor(n))
end
function R.zone(range) local z=1 for i,v in ipairs(R.Zones) do if range>=v[2] then z=i end end return z end
function R.income(k,s,g) return R.Kinds[k][2]*R.Sizes[s][3]*R.mut(g)[2] end
-- distance along the canyon: each zone is 200 studs, and range is interpolated inside it
R.ZoneLength=200
local function bound(i) return i<=#R.Zones and R.Zones[i][2] or 5e7 end
function R.need(depth)
 local i=math.clamp(math.floor(depth/200)+1,1,#R.Zones)
 local f=math.clamp(depth/200-(i-1),0,1)
 return math.floor(bound(i)+(bound(i+1)-bound(i))*f)
end
function R.reach(range)
 local i=R.zone(range)
 return (i-1)*200+math.clamp((range-bound(i))/(bound(i+1)-bound(i)),0,1)*200
end
function R.walkX(t,off) local u=(t*6+off)%112 return u<56 and u-28 or 84-u, u<56 and 1 or -1 end

-- Templates live in ReplicatedStorage.Models.Brainrots, one Model (or MeshPart) per creature name.
-- Parts may carry attributes Role (legA, legB, head, tail, jaw, wingL, wingR, orbit), Pivot and Eye.
local function template(k)
 local models=RS:WaitForChild("Models"):WaitForChild("Brainrots")
 return models:FindFirstChild(R.Kinds[k][1])
end
local function particles(parent,col,shape)
 local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/sparkles_main.dds" e.Color=ColorSequence.new(col) e.Rate=10 e.Lifetime=NumberRange.new(.8,1.5) e.Speed=NumberRange.new(1,3) e.SpreadAngle=Vector2.new(180,180) e.LightEmission=.8
 e.Size=NumberSequence.new(shape) if col==Color3.new(1,1,1) then e.Acceleration=V(0,-5,0) end e.Parent=parent
end
function R.build(k,s,g)
 local tpl=template(k)
 local model
 if tpl and tpl:IsA("Model") then model=tpl:Clone()
 else model=Instance.new("Model") local p=tpl and tpl:Clone() or Instance.new("Part") p.Parent=model model.PrimaryPart=p end
 model.Name=R.Kinds[k][1]
 local root=model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart",true)
 model.PrimaryPart=root
 local scale=R.Kinds[k][6]*R.Sizes[s][4]
 model:ScaleTo(model:GetScale()*scale)
 local boxCF,boxSize=model:GetBoundingBox()
 -- imported meshes may have their pivot in the middle: stand them on the floor
 local base=CFrame.new(boxCF.X,boxCF.Y-boxSize.Y/2,boxCF.Z)
 if root:GetAttribute("Feet") then base=root.CFrame end
 local inv=base:Inverse()
 local mi=R.mutIndex(g) local M=R.Mutations[mi]
 local parts={}
 for _,q in ipairs(model:GetDescendants()) do
  if q:IsA("BasePart") then
   q.Anchored=true q.CanCollide=false q.CanQuery=false q.CanTouch=false
   local off=inv*q.CFrame
   local role=q:GetAttribute("Role")
   local piv=q:GetAttribute("Pivot")
   piv=piv and piv*scale or off.Position
   local d={q,off,role,piv}
   if mi>1 and q.Transparency<1 and not q:GetAttribute("Eye") then
    if mi==2 then q.Color=q.Color:Lerp(M[3],.85) q.Material=Enum.Material.Metal
    elseif mi==3 then q.Color=q.Color:Lerp(M[3],.85) q.Material=Enum.Material.Foil
    elseif mi==4 then q.Color=q.Color:Lerp(M[3],.85) q.Material=Enum.Material.Glass q.Transparency=.15
    elseif mi==5 then q.Material=Enum.Material.Neon d[5]=(off.X+off.Y)*.04
    else q.Color=q.Color:Lerp(M[3],.8) q.Material=Enum.Material.Ice end
   end
   table.insert(parts,d)
  end
 end
 if mi>2 and mi~=5 then
  local a=Instance.new("Attachment") a.Position=V(0,boxSize.Y*.6,0) a.Parent=root
  if mi==3 then particles(a,C(255,240,120),.9*scale) elseif mi==4 then particles(a,C(255,40,60),.7*scale) else particles(a,Color3.new(1,1,1),.6*scale) end
 end
 model.WorldPivot=CFrame.new()
 return model,parts,scale,boxSize.Y
end

-- place every part relative to base, with walk cycle
function R.pose(parts,base,t,speed,scale)
 local sw=math.sin(t*7*speed)
 local bob=CFrame.new(0,math.abs(math.cos(t*7*speed))*0.22*scale,0)
 for _,d in ipairs(parts) do
  local q,off,role,piv=d[1],d[2],d[3],d[4]
  local r
  if role=="legA" then r=CFrame.Angles(sw*0.6,0,0) elseif role=="legB" then r=CFrame.Angles(-sw*0.6,0,0)
  elseif role=="head" then r=CFrame.Angles(math.sin(t*3.5)*0.07,0,math.sin(t*2.1)*0.06)
  elseif role=="tail" then r=CFrame.Angles(0,math.sin(t*5)*0.3,0)
  elseif role=="jaw" then r=CFrame.Angles(math.max(0,math.sin(t*4))*0.35,0,0)
  elseif role=="wingR" then r=CFrame.Angles(0,0,0.25+sw*0.35) elseif role=="wingL" then r=CFrame.Angles(0,0,-0.25-sw*0.35)
  elseif role=="orbit" then r=CFrame.Angles(0,t*1.5,0) piv=Vector3.zero end
  local cf=off
  if r then cf=CFrame.new(piv)*r*CFrame.new(-piv)*off end
  if role~="legA" and role~="legB" then cf=bob*cf end
  q.CFrame=base*cf
  if d[5] then q.Color=Color3.fromHSV((t*.45+d[5])%1,.75,1) end
 end
end
return R
