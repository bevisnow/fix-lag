local Players    = game:GetService("Players")
local Lighting   = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Stats      = game:GetService("Stats")

------------------------------------------------------------------
--  CAU HINH  (chi sua o day)
------------------------------------------------------------------
local CFG = {
    ENABLED          = true,

    FPS_CAP          = 30,     -- 30 la du cho treo dem, mat may hon nhieu
    KILL_PARTICLES   = true,   -- tat particle / trail / smoke / fire / beam
    KILL_SHADOWS     = true,   -- tat bong do
    KILL_POSTFX      = true,   -- tat bloom / blur / sunray / DOF
    KILL_DECALS      = true,  -- true = tat luon texture + decal (sach hon, xau hon)
    KILL_TEXTURE_MESH = true, -- true = go texture khoi MeshPart (nhe RAM nhat, nhin tho hon)

    DISABLE_3D       = false,  -- true = tat han render 3D (chi dung khi treo qua dem, mat hinh)
    RAM_WARN_MB      = 3200,   -- vuot nguong nay thi in canh bao ra console
    MAINT_SEC        = 45,     -- bao nhieu giay don lai 1 luot
}

if not CFG.ENABLED then
    print("[AA LAG BOOST] ENABLED = false -> khong lam gi ca.")
    return
end

------------------------------------------------------------------
--  1. FPS CAP + QUALITY
------------------------------------------------------------------
local function applyFpsCap()
    if setfpscap then pcall(setfpscap, CFG.FPS_CAP) end
    pcall(function()
        game:GetService("Settings").Rendering.QualityLevel = Enum.QualityLevel.Level01
    end)
end

------------------------------------------------------------------
--  2. DON LIGHTING
------------------------------------------------------------------
local function cleanLighting()
    pcall(function()
        Lighting.GlobalShadows            = (not CFG.KILL_SHADOWS)
        Lighting.Brightness               = 1
        Lighting.EnvironmentDiffuseScale  = 0
        Lighting.EnvironmentSpecularScale = 0
        Lighting.ShadowSoftness           = 0
        Lighting.FogStart                 = 1000000
        Lighting.FogEnd                   = 1000000
    end)

    for _, v in ipairs(Lighting:GetChildren()) do
        pcall(function()
            local c = v.ClassName
            if c == "PostEffect" or c == "BloomEffect" or c == "BlurEffect"
               or c == "SunRaysEffect" or c == "DepthOfFieldEffect"
               or c == "ColorCorrectionEffect" or c == "Atmosphere" then
                if CFG.KILL_POSTFX then v.Enabled = false end
            elseif c == "Sky" then
                v.StarCount = 0
                v.CelestialBodiesShown = false
            elseif c == "Clouds" then
                v.Enabled = false
                v.Cover = 0
            end
        end)
    end
end

------------------------------------------------------------------
--  3. DON OBJECT TRONG WORKSPACE
------------------------------------------------------------------
local VISUAL = {
    ParticleEmitter = true,
    Trail           = true,
    Beam            = true,
    Smoke           = true,
    Fire            = true,
    Sparkles        = true,
}

local function strip(obj)
    local ok, cls = pcall(function() return obj.ClassName end)
    if not ok or not cls then return end

    if CFG.KILL_PARTICLES and VISUAL[cls] then
        pcall(function() obj.Enabled = false end)
        return
    end

    if CFG.KILL_DECALS and (cls == "Decal" or cls == "Texture") then
        pcall(function() obj.Transparency = 1 end)
        return
    end

    if CFG.KILL_TEXTURE_MESH and cls == "MeshPart" then
        pcall(function() obj.TextureID = "" end)
    end
end

local function stripAll()
    for _, v in ipairs(workspace:GetDescendants()) do
        strip(v)
    end
end

------------------------------------------------------------------
--  4. HOOK - object moi spawn la don luon
------------------------------------------------------------------
workspace.DescendantAdded:Connect(function(obj)
    task.spawn(strip, obj)
end)

------------------------------------------------------------------
--  5. VONG LAP DUY TRI
------------------------------------------------------------------
task.spawn(function()
    while task.wait(5) do
        cleanLighting()
    end
end)

task.spawn(function()
    while task.wait(CFG.MAINT_SEC) do
        stripAll()
        applyFpsCap()
    end
end)

------------------------------------------------------------------
--  6. WATCH RAM  (chi de biet luc nao sap tran, khong can thiep gi)
------------------------------------------------------------------
task.spawn(function()
    while task.wait(60) do
        local ok, mb = pcall(function() return Stats:GetTotalMemoryUsageMb() end)
        if ok and mb then
            local tag = (mb >= CFG.RAM_WARN_MB) and "  <== SAP TRAN RAM, chuan bi rejoin tay!" or ""
            print(string.format("[AA LAG BOOST] RAM: %.0f MB%s", mb, tag))
        end
    end
end)

------------------------------------------------------------------
--  7. TAT RENDER 3D (tuy chon)
------------------------------------------------------------------
if CFG.DISABLE_3D then
    pcall(function() RunService:Set3dRenderingEnabled(false) end)
    print("[AA LAG BOOST] Da tat render 3D - man hinh se den, script van chay.")
end

------------------------------------------------------------------
--  8. CHAY LUOT DAU
------------------------------------------------------------------
applyFpsCap()
cleanLighting()
stripAll()

print("[AA LAG BOOST v2] Da bat. FPS cap = " .. CFG.FPS_CAP)
print("[AA LAG BOOST v2] Anti-AFK + auto-rejoin: KHONG dung, hub tu lo.")
