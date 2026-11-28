local function boot(s)pcall(function()game:GetService("StarterGui"):SetCore("SendNotification",{Title="brainrot",Text=s,Duration=5})end)warn("brainrot:",s)end
local ok,err=pcall(function()
local E=(getgenv and getgenv())or _G;if E.BCP then pcall(E.BCP)end;E.BCP=nil
local ID=106848769832476;local RIGHT=game.PlaceId==ID
local F=loadstring(game:HttpGet("https://github.com/ActualMasterOogway/Fluent-Renewed/releases/latest/download/Fluent.luau"))()
local SM=loadstring(game:HttpGet("https://raw.githubusercontent.com/ActualMasterOogway/Fluent-Renewed/master/Addons/SaveManager.luau"))()
local IM=loadstring(game:HttpGet("https://raw.githubusercontent.com/ActualMasterOogway/Fluent-Renewed/master/Addons/InterfaceManager.luau"))()
boot("libs ok")
local P=game:GetService("Players");local LP=P.LocalPlayer;local RS=game:GetService("RunService");local GS=game:GetService("GuiService")
local W=F:CreateWindow({Title="Brainrot police",Icon="house",SubTitle="crime",TabWidth=160,Size=UDim2.fromOffset(580,460),Acrylic=true,Theme="Dark",MinimizeKey=Enum.KeyCode.RightControl})
local T={Main=W:CreateTab({Title="Main",Icon="house"}),Farm=W:CreateTab({Title="Farm",Icon="sprout"}),Zones=W:CreateTab({Title="Zones",Icon="map"}),Misc=W:CreateTab({Title="Misc",Icon="wrench"}),Settings=W:CreateTab({Title="Settings",Icon="settings"})}
local O=F.Options
boot("ui ok place="..tostring(game.PlaceId))
T.Main:CreateSlider("WalkSpeed",{Title="WalkSpeed",Default=16,Min=16,Max=800,Rounding=0,Callback=function(v)local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")if h then h.WalkSpeed=v end end})
T.Main:CreateToggle("InstantSteal",{Title="Instant Steal",Description="ghost > delivered > snap",Default=false})
local SP=CFrame.new(-7,7,0),IGN={Trap=true,DumplingBat=true},did={},known={},base={},cl
local function note(t,c,d)pcall(function()F:Notify({Title=t,Content=c,Duration=d or 3})end)end
local function tools()local t={}local c=LP.Character;local b=LP:FindFirstChildOfClass("Backpack")for _,x in ipairs({c,b})do if x then for _,i in ipairs(x:GetChildren())do if i:IsA("Tool")and not IGN[i.Name]then t[#t+1]=i end end end end return t end
local function delivered()local s={}local g=LP:FindFirstChildOfClass("PlayerGui")if g then for _,o in ipairs(g:GetDescendants())do if o:IsA("TextLabel")or o:IsA("TextButton")or o:IsA("TextBox")then local x=o.Text;if type(x)=="string"and x:lower():find("delivered",1,true)then s[o]=x.."|"..tostring(o.Visible)end end end end return s end
local function has(n)local c=LP.Character;local b=LP:FindFirstChildOfClass("Backpack")for _,x in ipairs({c,b})do if x then for _,i in ipairs(x:GetChildren())do if i:IsA("Tool")and i.Name==n then return true end end end end return false end
local function ghost(c,r,n)
local h=c:FindFirstChildOfClass("Humanoid");local cam=workspace.CurrentCamera;if not(h and cam)then return note("Instant Steal","failed: no char")end
if cl then cl()end
local a=c.Archivable;c.Archivable=true;local g=c:Clone();c.Archivable=a;if not g then return note("Instant Steal","failed: clone")end
g.Name="Ghost"
for _,d in ipairs(g:GetDescendants())do
if d:IsA("LuaSourceContainer")or d:IsA("Tool")or d:IsA("Shirt")or d:IsA("Pants")or d:IsA("ShirtGraphic")or d:IsA("BodyColors")or d:IsA("Decal")or d:IsA("Texture")or d:IsA("SurfaceAppearance")then d:Destroy()
elseif d:IsA("SpecialMesh")then d.TextureId=""
elseif d:IsA("BasePart")and d.Name~="HumanoidRootPart"then if d:IsA("MeshPart")then d.TextureID=""end d.Color=Color3.new(1,1,1)d.Material=Enum.Material.Glass d.Transparency=.5 d.Reflectance=0 d.CastShadow=false end
end
local gr=g:FindFirstChild("HumanoidRootPart");local gh=g:FindFirstChildOfClass("Humanoid");if not(gr and gh)then g:Destroy()return note("Instant Steal","failed: ghost")end
gh.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None;g.Parent=workspace;cam.CameraSubject=gh
local an=gh:FindFirstChildOfClass("Animator")or Instance.new("Animator",gh);local r15=gh.RigType==Enum.HumanoidRigType.R15;local src=c:FindFirstChild("Animate");local tr={}
for k,v in pairs({idle={"idle","Animation1","507766666","180435571"},walk={"walk","WalkAnim","507777826","180426354"},jump={"jump","JumpAnim","507765000","125750702"},fall={"fall","FallAnim","507767968","180436148"}})do
local f=src and src:FindFirstChild(v[1]);local a2=f and f:FindFirstChild(v[2]);local id=(a2 and a2:IsA("Animation")and a2.AnimationId~=""and a2.AnimationId)or("rbxassetid://"..(r15 and v[3]or v[4]))
local A=Instance.new("Animation");A.AnimationId=id;local ok,t=pcall(function()return an:LoadAnimation(A)end);if ok and t then t.Priority=k=="idle"and Enum.AnimationPriority.Idle or Enum.AnimationPriority.Movement;tr[k]=t end
end
local cur
local function play(k,s)local t=tr[k]if not t then return end if cur~=k then if cur and tr[cur]then tr[cur]:Stop(.15)end t:Play(.15)cur=k end t:AdjustSpeed(s or 1)end
local parts={}for _,d in ipairs(c:GetDescendants())do if d:IsA("BasePart")then parts[#parts+1]=d end end
r.CFrame=SP
local dead=false
local conn=RS.Heartbeat:Connect(function()
if not(r.Parent and gr.Parent and h.Parent)then if cl then cl()end return end
r.CFrame=SP;r.AssemblyLinearVelocity=Vector3.zero;r.AssemblyAngularVelocity=Vector3.zero
gh:Move(h.MoveDirection,false);gh.Jump=h.Jump
local v=gr.AssemblyLinearVelocity;local m=Vector3.new(v.X,0,v.Z).Magnitude
if gh.FloorMaterial==Enum.Material.Air then play(gh:GetState()==Enum.HumanoidStateType.Jumping and "jump" or "fall")elseif m>.75 then play("walk",m/16)else play("idle")end
for _,p in ipairs(parts)do p.LocalTransparencyModifier=1 end
end)
local self
self=function()
if dead then return end;dead=true;conn:Disconnect()
if gr.Parent and r.Parent then r.CFrame=gr.CFrame;r.AssemblyLinearVelocity=Vector3.zero;r.AssemblyAngularVelocity=Vector3.zero end
for _,p in ipairs(parts)do p.LocalTransparencyModifier=0 end
if h.Parent then cam.CameraSubject=h end;g:Destroy();if cl==self then cl=nil end
task.spawn(function()task.wait(.75)if not F.Unloaded then note("Instant Steal",has(n)and("stolen: "..n)or("failed: "..n))end end)
end;cl=self
end
task.spawn(function()
local ready=false
while task.wait(.05)do
if F.Unloaded then break end
if O.InstantSteal.Value and RIGHT then
local ts=tools();local s=delivered()
if not ready then for _,i in ipairs(ts)do known[i]=true end ready=true
else for _,i in ipairs(ts)do if not known[i]then known[i]=true if not did[i.Name]then did[i.Name]=true local c=LP.Character;local r=c and c:FindFirstChild("HumanoidRootPart")if r then ghost(c,r,i.Name)end end end end end
if cl then for o,v in pairs(s)do if base[o]~=v then cl()break end end else base=s end
end
end
end)
local NO="No zones found"
local function gc(g)return g:IsA("BasePart")and g.CFrame or g:IsA("Model")and g:GetPivot()or g:IsA("Attachment")and g.WorldCFrame end
local function zl()local R=workspace:FindFirstChild("SteamerRegions");local z={}if R then for _,x in ipairs(R:GetChildren())do local g=x:FindFirstChild("Guard",true)if g then local cf=gc(g);z[#z+1]={n=x.Name,d=cf and(cf.Position-Vector3.new(0,-7,0)).Magnitude or -1}end end end table.sort(z,function(a,b)return a.d~=b.d and a.d>b.d or a.n<b.n end)local n={}for _,v in ipairs(z)do n[#n+1]=v.n end return #n>0 and n or{NO}end
local ZD=T.Zones:CreateDropdown("ZoneSelect",{Title="Zone",Values=zl(),Multi=false,Default=1})
T.Zones:CreateButton({Title="Teleport",Description="go to guard",Callback=function()local R=workspace:FindFirstChild("SteamerRegions");local z=R and R:FindFirstChild(O.ZoneSelect.Value);local g=z and z:FindFirstChild("Guard",true);local cf=g and gc(g);local r=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")if not cf then return F:Notify({Title="Zones",Content="no guard"})end if not r then return F:Notify({Title="Zones",Content="no char"})end r.CFrame=cf+Vector3.new(0,3,0)r.AssemblyLinearVelocity=Vector3.zero end})
T.Zones:CreateButton({Title="Refresh Zones",Description="reload list",Callback=function()local z=zl()ZD:SetValues(z)ZD:SetValue(z[1])F:Notify({Title="Zones",Content="found "..#zl().." zone(s)"})end})
local function run(n,u)local ok,e=pcall(function()loadstring(game:HttpGet(u))()end)F:Notify({Title=n,Content=ok and "Loaded." or ("Failed: "..tostring(e)),Duration=4})end
local M=T.Misc
M:CreateButton({Title="Remote Spy",Callback=function()run("Remote Spy","https://raw.githubusercontent.com/exxtremestuffs/SimpleSpySource/master/SimpleSpy.lua")end})
M:CreateButton({Title="Dex Explorer",Callback=function()run("Dex Explorer","https://raw.githubusercontent.com/infyiff/backup/main/dex.lua")end})
M:CreateButton({Title="Infinite Yield",Callback=function()run("Infinite Yield","https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source")end})
M:CreateToggle("HideGameplayPaused",{Title="Remove Gameplay Paused",Description="hide popup",Default=false,Callback=function(v)pcall(function()GS:SetGameplayPausedNotificationEnabled(not v)end)end})
task.spawn(function()while task.wait(1)do if F.Unloaded then break end if O.HideGameplayPaused.Value then pcall(function()GS:SetGameplayPausedNotificationEnabled(false)end)end end end)
task.spawn(function()while task.wait()do if F.Unloaded then break end if O.AutoFarm and O.AutoFarm.Value then task.wait(O.FarmDelay and O.FarmDelay.Value or 0)end end end)
local idled=LP.Idled:Connect(function()if O.AntiAFK and O.AntiAFK.Value then local V=game:GetService("VirtualUser")V:CaptureController()V:ClickButton2(Vector2.new())end end)
E.BCP=function()if cl then pcall(cl)end pcall(function()GS:SetGameplayPausedNotificationEnabled(true)end)if idled then idled:Disconnect()end F:Destroy()end
SM:SetLibrary(F)IM:SetLibrary(F)SM:IgnoreThemeSettings()SM:SetIgnoreIndexes({})IM:SetFolder("ExampleHub")SM:SetFolder("ExampleHub/configs")IM:BuildInterfaceSection(T.Settings)SM:BuildConfigSection(T.Settings)W:SelectTab(1)
F:Notify({Title="Game Detector",Content=RIGHT and("supported: "..ID)or("unsupported: "..tostring(game.PlaceId)),Duration=5})
F:Notify({Title="Example Hub",Content="loaded | RightCtrl",Duration=5})
SM:LoadAutoloadConfig()
boot("ready ID="..tostring(ID).." RIGHT="..tostring(RIGHT))
end)
if not ok then boot("ERR "..tostring(err))end
