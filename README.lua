--!nocheck
--[[ RIP X | ULTIMATE v3.7 (hata düzeltme sürümü, fling bölümü değiştirilmedi) ]]

local Players    = game:GetService("Players")
local UIS        = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Tween      = game:GetService("TweenService")
local Lighting   = game:GetService("Lighting")
local Stats      = game:GetService("Stats")
local Http       = game:GetService("HttpService")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")
local VERSION = "v4.0"

-- önceki çalıştırmayı temizle
if type(_G.RIPX_CLEANUP) == "function" then pcall(_G.RIPX_CLEANUP) end

---------------------------------------------------------------- İLERİ BİLDİRİMLER
local SHELL
local consolePush
local abortRoute, setVehNoCollide, bindAction, resetConfig
local applyTheme, applyScale
local BINDS, KB_HANDLERS, W_KB_RENDER = {}, {}, {}
local TOGGLE_RENDER = {}
local setFeature, emergency
local UIREF = {}
local T = { coords = {}, hist = {}, fpsH = {}, pingH = {}, memH = {}, placeProfiles = {}, flyVel = Vector3.zero,
    curSpeed = 0, fc = { yaw = 0, pitch = 0 }, frames = 0, lastWarn = 0, autoNext = 0, flingT0 = 0, timers = {} }
local vehicle, mainPart = nil, nil

---------------------------------------------------------------- 0. SABİTLER
local LIMITS = {
    flySpeed = {20, 600}, vehSpeed = {20, 600}, spinPower = {100, 2000},
    flingPower = {200, 3000}, flingDur = {0.2, 6}, flingOffset = {0, 25},
    clickDur = {0.2, 6}, dwell = {0.1, 5}, fov = {40, 120},
    alarmVol = {0, 10}, fireRadius = {5, 200},
    uiScale = {0.7, 1.3}, uiAnim = {0, 0.6}, uiTransp = {0, 0.7},
    freecamSpeed = {10, 300}, jumpPower = {20, 300}, lowFpsLimit = {10, 60}, uiCorner = {0, 2}, accHue = {0, 1},
}
local THEMES = {
    klasik     = {BG=Color3.fromRGB(236,233,216), PANEL=Color3.fromRGB(255,255,255),
                  ACC=Color3.fromRGB(49,106,197), ORG=Color3.fromRGB(255,120,30),
                  W=Color3.fromRGB(0,0,0), G=Color3.fromRGB(113,111,100),
                  OK=Color3.fromRGB(24,150,70), INFO=Color3.fromRGB(0,70,170),
                  WARN=Color3.fromRGB(176,96,0), ONACC=Color3.fromRGB(255,255,255),
                  LINE=Color3.fromRGB(172,168,153)},
    varsayilan = {BG=Color3.fromRGB(15,15,18), PANEL=Color3.fromRGB(24,24,29),
                  ACC=Color3.fromRGB(210,35,45), ORG=Color3.fromRGB(255,120,30),
                  W=Color3.fromRGB(240,240,240), G=Color3.fromRGB(150,150,160),
                  OK=Color3.fromRGB(60,210,120), INFO=Color3.fromRGB(90,160,255),
                  WARN=Color3.fromRGB(240,190,60), ONACC=Color3.fromRGB(255,255,255),
                  LINE=Color3.fromRGB(60,60,70)},
    gece       = {BG=Color3.fromRGB(8,10,16), PANEL=Color3.fromRGB(16,20,32),
                  ACC=Color3.fromRGB(80,120,255), ORG=Color3.fromRGB(120,180,255),
                  W=Color3.fromRGB(220,230,255), G=Color3.fromRGB(120,140,175),
                  OK=Color3.fromRGB(70,200,170), INFO=Color3.fromRGB(120,170,255),
                  WARN=Color3.fromRGB(230,190,90), ONACC=Color3.fromRGB(255,255,255),
                  LINE=Color3.fromRGB(45,55,85)},
    kontrast   = {BG=Color3.fromRGB(0,0,0), PANEL=Color3.fromRGB(28,28,28),
                  ACC=Color3.fromRGB(255,225,0), ORG=Color3.fromRGB(255,255,255),
                  W=Color3.fromRGB(255,255,255), G=Color3.fromRGB(200,200,200),
                  OK=Color3.fromRGB(0,255,120), INFO=Color3.fromRGB(0,200,255),
                  WARN=Color3.fromRGB(255,180,0), ONACC=Color3.fromRGB(0,0,0),
                  LINE=Color3.fromRGB(255,255,255)},
    ozel       = {BG=Color3.fromRGB(18,18,24), PANEL=Color3.fromRGB(30,30,38),
                  ACC=Color3.fromRGB(80,120,255), ORG=Color3.fromRGB(255,160,60),
                  W=Color3.fromRGB(235,235,240), G=Color3.fromRGB(150,150,165),
                  OK=Color3.fromRGB(60,210,120), INFO=Color3.fromRGB(130,170,255),
                  WARN=Color3.fromRGB(240,190,60), ONACC=Color3.fromRGB(255,255,255),
                  LINE=Color3.fromRGB(70,70,85)},
}
local COL = {}
for k, v in pairs(THEMES.klasik) do COL[k] = v end

local CONFIG_FILE = "RIPX_v40_config.json"
local CONFIG_VER  = 6
local MAX_TOASTS  = 5
local TRANSIENT   = { flingOn = true, freecam = true }

local IS_TOUCH = UIS.TouchEnabled and not UIS.KeyboardEnabled
local SCALE = 0.86
local SAFE_TOP = 0

---------------------------------------------------------------- 1. DURUM
local S = {
    fly=false, flySpeed=110, noclip=false, spin=false, spinPower=800,
    infZoom=false, fullbright=false, fov=70, crosshair=false,
    esp=false, espHl=true, espTag=false, espDist=false,
    fpsShow=false, pingShow=false, antiAfk=true,
    flingOn=false, clickFling=false, flingMode="vehicle", flingPower=900,
    flingDur=1.5, flingOffset=3, flingReturn=true, clickDur=1.5,
    alarmOn=false, alarmVol=5, fireRadius=10,
    vehSpeed=110, vehStab=false,
    uiScale=0.86, uiAnim=0.22, uiTransp=0, theme="klasik",
    soundOn=true, dwell=0.6,
    lang="tr", menuLock=false, miniMenu=false, perfMode=false, lowFpsWarn=true, lowFpsLimit=25,
    jumpOn=false, jumpPower=50, waypointShow=false, freecam=false, freecamSpeed=60, moveProfile="normal",
    profile="Varsayılan", autoProfile=false, vehAlign=false, flingRamp=true, flingAuto=false,
    uiCorner=1, accHue=0.6, hudSpeed=false,
}
local DEFAULTS = {}
for k, v in pairs(S) do DEFAULTS[k] = v end

local FEATURE_KEY = { fly="fly", noclip="noclip", spin="spin", antiafk="antiAfk", esp="esp", alarm="alarmOn",
    fling="flingOn", freecam="freecam", perf="perfMode" }

local DIRS = {f=false, b=false, l=false, r=false, u=false, d=false}
local JOY = Vector2.zero
local JOY_ACTIVE = false
local JOY_ID = nil
local CONNS = {}
local FEATURES = {}
local STATE_WATCHERS = {}
local CONTROL_RENDER = {}
local ERRORS = {}
local SCALED = {}
local THEMED = {}
local espCache = {}
local burstUntil = 0
local flingTarget = nil
local flingHome = nil
local origPlat = {}
local savedVel = {}
local ORIG_LIGHT = {
    Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, Brightness = Lighting.Brightness,
}

---------------------------------------------------------------- 2. YARDIMCILAR
local RNG = { inst = Random.new() }
local function rf(a, b) return RNG.inst:NextNumber(a, b) end

local function clampNum(v, lo, hi)
    v = tonumber(v)
    if not v then return nil end
    if v ~= v then return lo end
    return math.clamp(v, lo, hi)
end

local function stamp()
    local ok, d = pcall(os.date, "%H:%M:%S")
    return ok and d or "--:--:--"
end

local function flatDir(v)
    local f = Vector3.new(v.X, 0, v.Z)
    return f.Magnitude > 1e-3 and f.Unit or Vector3.zero
end

local function isVec3(v) return typeof(v) == "Vector3" end
local function cam() return workspace.CurrentCamera end

local function hum()
    local c = LP.Character
    if not c or not c.Parent then return nil end
    local h = c:FindFirstChildOfClass("Humanoid")
    if not h or h.Health <= 0 then return nil end
    return h
end

local function hrp()
    local h = hum()
    if not h then return nil end
    return LP.Character:FindFirstChild("HumanoidRootPart")
end

local function alive() return hum() ~= nil and hrp() ~= nil end

local function conn(fn)
    local ok, c = pcall(fn)
    if ok and c then table.insert(CONNS, c) end
    return ok and c or nil
end

local function disconnectAll()
    for _, c in ipairs(CONNS) do pcall(function() c:Disconnect() end) end
    table.clear(CONNS)
end

-- kamera yönü: dik bakışta da geçerli, yukarı bakışta ters dönmez
local function camForward(cf)
    local look = cf.LookVector
    local f = flatDir(look)
    if f.Magnitude > 0.2 then return f end
    local up = flatDir(cf.UpVector)
    if up.Magnitude == 0 then return Vector3.zero end
    return look.Y < 0 and up or -up
end

---------------------------------------------------------------- 3. HATA / LOG
local lastErr = { key = "", t = 0 }
local function logErr(src, err)
    local key = tostring(src) .. tostring(err)
    if key == lastErr.key and os.clock() - lastErr.t < 2 then return end
    lastErr.key, lastErr.t = key, os.clock()
    local rec = { t = stamp(), src = tostring(src), msg = tostring(err) }
    table.insert(ERRORS, 1, rec)
    if #ERRORS > 100 then table.remove(ERRORS) end
    if type(consolePush) == "function" then pcall(consolePush, rec) end
end

local function safe(src, fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then logErr(src, err) end
    return ok, err
end

---------------------------------------------------------------- 4. DURUM DOĞRULAMA
local function setState(key, value)
    local lim = LIMITS[key]
    if lim then
        local n = clampNum(value, lim[1], lim[2])
        if not n then return false end
        value = n
    elseif type(DEFAULTS[key]) == "boolean" then
        value = value and true or false
    elseif key == "theme" then
        if not THEMES[value] then value = "klasik" end
    elseif key == "flingMode" then
        if value ~= "vehicle" and value ~= "char" then value = "vehicle" end
    end
    S[key] = value
    local w = STATE_WATCHERS[key]
    if w then safe("watch:" .. key, w, value) end
    return true
end

local function refreshControls()
    for _, r in pairs(TOGGLE_RENDER) do pcall(r) end
    for _, r in pairs(CONTROL_RENDER) do pcall(r) end
end

---------------------------------------------------------------- 5. ÖLÇEK / TEMA
local REPAINT = {}

local function pruneList(list)
    local j = 0
    for i = 1, #list do
        local e = list[i]
        if e.o and e.o.Parent then j = j + 1; list[j] = e end
    end
    for i = #list, j + 1, -1 do list[i] = nil end
end

applyScale = function()
    SCALE = math.clamp(S.uiScale, 0.7, 1.3)
    pruneList(SCALED)
    for _, e in ipairs(SCALED) do
        if e.kind == "size" then
            e.o.Size = UDim2.fromOffset(e.base.X * SCALE, e.base.Y * SCALE)
        elseif e.kind == "text" then
            e.o.TextSize = math.max(10, math.floor(e.base * SCALE))
        elseif e.kind == "corner" then
            e.o.CornerRadius = UDim.new(0, math.floor(e.base * SCALE * S.uiCorner + 0.5))
        elseif e.kind == "height" then
            local s = e.o.Size
            e.o.Size = UDim2.new(s.X.Scale, s.X.Offset, 0, math.floor(e.base * SCALE))
        end
    end
end

local function regScale(o, base, kind)
    table.insert(SCALED, { o = o, base = base, kind = kind })
    return o
end

local function refreshEnv()
    IS_TOUCH = UIS.TouchEnabled and not UIS.KeyboardEnabled
    SAFE_TOP = IS_TOUCH and 26 or 0
end

local function customTheme()
    local h = S.accHue
    local t = THEMES.ozel
    t.ACC = Color3.fromHSV(h, 0.75, 0.85)
    t.INFO = Color3.fromHSV(h, 0.45, 1)
    t.ORG = Color3.fromHSV((h + 0.08) % 1, 0.8, 1)
end

applyTheme = function(name)
    name = name or S.theme
    if name == "ozel" then customTheme() end
    local t = THEMES[name] or THEMES.klasik
    for k, v in pairs(t) do COL[k] = v end
    pruneList(THEMED)
    for _, e in ipairs(THEMED) do
        pcall(function() e.o[e.prop] = COL[e.key] end)
    end
    pruneList(REPAINT)
    for _, e in ipairs(REPAINT) do pcall(e.fn) end
    if SHELL and SHELL.refreshTab then pcall(SHELL.refreshTab) end
end

local function bindTheme(o, prop, key)
    table.insert(THEMED, { o = o, prop = prop, key = key })
    pcall(function() o[prop] = COL[key] end)
    return o
end

---------------------------------------------------------------- 6. GUI
local GUI = Instance.new("ScreenGui")
GUI.Name = "RIPX_ULTIMATE"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = false
GUI.DisplayOrder = 1000
GUI.Parent = PG
local GUI_OK = true

---------------------------------------------------------------- 7. TOAST / DİL / BİLDİRİM GEÇMİŞİ
local EN = {
    -- sekmeler
    ["Ana"]="Main", ["Hareket"]="Movement", ["Rota"]="Route", ["Araç"]="Vehicle", ["Karakter"]="Character",
    ["Görsel"]="Visual", ["Performans"]="Performance", ["Sistem"]="System", ["Modül"]="Modules",
    ["Bildirim"]="Alerts", ["Ayarlar"]="Settings",
    -- başlıklar
    ["DURUM"]="STATUS", ["PROFİL"]="PROFILE", ["HIZLI"]="QUICK", ["HIZ"]="SPEED", ["HAREKET PROFİLİ"]="MOVE PROFILE",
    ["ZIPLAMA"]="JUMP", ["KAMERA"]="CAMERA", ["MOD"]="MODE", ["GÜÇ"]="POWER", ["HEDEF"]="TARGET", ["KONTROL"]="CONTROL",
    ["NOKTALAR"]="POINTS", ["ARAÇ"]="VEHICLE", ["ALARM"]="ALARM", ["BİLGİ"]="INFO", ["KOORDİNATLAR"]="COORDINATES",
    ["WAYPOINT"]="WAYPOINT", ["GEÇMİŞ"]="HISTORY", ["GÖRÜŞ"]="VIEW", ["GRAFİKLER"]="GRAPHS", ["BELLEK"]="MEMORY",
    ["BAĞLANTI"]="CONNECTION", ["KAYNAK"]="RESOURCES", ["PERFORMANS MODU"]="PERFORMANCE MODE", ["KONSOL"]="CONSOLE",
    ["KOMUT"]="COMMAND", ["ARAÇLAR"]="TOOLS", ["RAPOR"]="REPORT", ["MODÜLLER"]="MODULES", ["BİLDİRİMLER"]="NOTIFICATIONS",
    ["ARAYÜZ"]="INTERFACE", ["TEMA"]="THEME", ["SEKME DÜZENİ"]="TAB ORDER", ["TUŞLAR"]="KEYS", ["CONFIG"]="CONFIG",
    ["GÜVENLİK"]="SECURITY", ["TELEMETRİ"]="TELEMETRY", ["OYUN PROFİLİ"]="GAME PROFILE",
    -- etiketler / butonlar
    ["Hedef Seç (en yakın)"]="Pick Target (nearest)", ["ACİL DURDURMA"]="EMERGENCY STOP",
    ["Karakter hızı"]="Character speed", ["Araç hızı"]="Vehicle speed", ["Araç stabilizasyonu"]="Vehicle stabilizer",
    ["Araç yönü takip"]="Vehicle follows heading", ["Spin gücü"]="Spin power", ["Nokta bekleme"]="Point wait",
    ["Rota aktifken manuel hareket devre dışı kalır."]="Manual movement is disabled during a route.",
    ["Zıplama kontrolü"]="Jump control", ["Zıplama gücü"]="Jump power", ["Freecam hızı"]="Freecam speed",
    ["Freecam"]="Freecam", ["Hareket profili"]="Move profile", ["Profil"]="Profile",
    ["Otomatik profil"]="Auto profile", ["Bu oyun için kaydet"]="Save for this game",
    ["Profili uygula"]="Apply profile", ["Fling modu"]="Fling mode", ["Güç"]="Power", ["Süre"]="Duration",
    ["Sapma"]="Spread", ["Bitince geri dön"]="Return when done", ["Rampa (yumuşak başlangıç)"]="Ramp-up",
    ["Otomatik hedef değiştir"]="Auto-cycle target", ["Tıklayarak hedef seç"]="Click to pick target",
    ["Sürekli fling"]="Continuous fling", ["Fling Başlat"]="Start Fling", ["Fling Durdur"]="Stop Fling",
    ["Önceki Hedef"]="Previous Target", ["Sonraki Hedef"]="Next Target", ["En Yakın Hedef"]="Nearest Target",
    ["Hedefi Temizle"]="Clear Target", ["Düşük güç"]="Low power", ["Orta güç"]="Medium power", ["Yüksek güç"]="High power",
    ["Kayıtlı nokta: "]="Saved points: ", ["Mevcut Konumu Ekle"]="Add Current Position", ["Son Noktayı Sil"]="Delete Last Point",
    ["Listeyi Temizle"]="Clear List", ["Rotayı Başlat"]="Start Route", ["Döngülü Başlat"]="Start Looped",
    ["Rotayı Durdur"]="Stop Route", ["Koordinatları Rotaya Aktar"]="Copy Coordinates to Route",
    ["Aracı Buraya Getir"]="Bring Vehicle Here", ["Parça Listesini Yenile"]="Refresh Part List",
    ["Yakınlık alarmı"]="Proximity alarm", ["Ses"]="Volume", ["Yarıçap"]="Radius",
    ["Konumu Kaydet"]="Save Position", ["Son Konumu Sil"]="Delete Last Position", ["Tüm Konumları Sil"]="Clear Positions",
    ["Waypoint işaretleri"]="Waypoint markers", ["Hız göstergesi (ekran)"]="Speed meter (HUD)",
    ["Güvenli Yeniden Doğma"]="Safe Respawn", ["Geçmişi Yenile"]="Refresh History",
    ["Fullbright"]="Fullbright", ["Crosshair"]="Crosshair", ["InfZoom"]="InfZoom", ["FOV"]="FOV", ["ESP"]="ESP",
    ["Highlight"]="Highlight", ["İsim"]="Name", ["Mesafe"]="Distance", ["FPS"]="FPS", ["Ping"]="Ping",
    ["Performans modu"]="Performance mode", ["Düşük FPS uyarısı"]="Low FPS warning", ["Uyarı sınırı"]="Warning limit",
    ["Konsolu Temizle"]="Clear Console", ["Self-Test Çalıştır"]="Run Self-Test", ["Durum Denetimi"]="Health Check",
    ["Çakışma Denetimi"]="Conflict Check", ["Hata Raporu Oluştur"]="Build Error Report", ["Güncellemeyi Kontrol Et"]="Check for Update",
    ["Otomatik Temizlik"]="Auto Cleanup", ["Komut yaz (help)"]="Type command (help)",
    ["Rapor burada görünür (kopyalanamazsa elle seç)"]="Report appears here (select manually if copy fails)",
    ["Hepsini Kapat"]="Disable All", ["Modül Durumunu Yaz"]="Print Module Status", ["Bildirimleri Temizle"]="Clear Notifications",
    ["Ölçek"]="Scale", ["Saydamlık"]="Transparency", ["Animasyon süresi"]="Animation time", ["Köşe yuvarlaklığı"]="Corner radius",
    ["Özel tema rengi"]="Custom theme hue", ["Tema"]="Theme", ["Dil"]="Language", ["Menü kilidi"]="Menu lock",
    ["Mini menü"]="Mini menu", ["Otomatik Ölçek"]="Auto Scale", ["Sekmeyi Yukarı"]="Move Tab Up", ["Sekmeyi Aşağı"]="Move Tab Down",
    ["Kaydet"]="Save", ["Yükle"]="Load", ["Varsayılanlara Dön"]="Reset to Defaults",
    ["Fly"]="Fly", ["Noclip"]="Noclip", ["Spin"]="Spin", ["Anti-AFK"]="Anti-AFK", ["Fling"]="Fling",
    ["Acil Durdur"]="Emergency", ["Menü"]="Menu", ["Hedef Seç"]="Pick Target", ["Rotayı Başlat "]="Start Route ",
    ["Sürekli Fling"]="Loop Fling", ["Sonraki Hedef "]="Next Target ", ["Ses efektleri"]="Sound effects",
    ["Pil/ağ: yok"]="Net: n/a", ["Hedef: —"]="Target: —", ["Araç: —"]="Vehicle: —",
    -- bildirimler
    ["Hedef bulunamadı"]="No target found", ["Karakter hazır değil"]="Character not ready", ["Fling: araç gerekli"]="Fling: vehicle required",
    ["Fling (hedefsiz)"]="Fling (no target)", ["Rota tamamlandı"]="Route finished", ["Konum yok"]="No position", ["Araç yok"]="No vehicle",
    ["Menü kilitli"]="Menu is locked", ["ACİL DURDURMA — tüm sistemler sıfırlandı"]="EMERGENCY STOP — everything reset",
    ["Varsayılanlara dönüldü"]="Reset to defaults", ["Config kaydedildi"]="Config saved", ["Kayıt hatası"]="Save error",
    ["Yüklenecek config yok"]="No config to load", ["Konuma dönüldü"]="Returned to position",
    ["Güvenli yeniden doğma..."]="Safe respawn...", ["Fly açık"]="Fly on", ["Fly kapalı"]="Fly off",
    ["Freecam açık"]="Freecam on", ["Freecam kapalı"]="Freecam off", ["Performans modu açık"]="Performance mode on",
    ["Performans modu kapalı"]="Performance mode off", ["Temizlik tamam"]="Cleanup done",
    ["Sorun bulunamadı"]="No problems found", ["Çakışma yok"]="No conflicts", ["Rapor panoya kopyalandı"]="Report copied",
    ["Rapor hazır (aşağıdan kopyala)"]="Report ready (copy from below)", ["Güncelleme adresi ayarlanmamış"]="Update URL not set",
    ["Sürüm güncel"]="Up to date", ["Konum kaydedildi"]="Position saved",
}

local function L(s)
    if S.lang == "en" then return EN[s] or s end
    return s
end

local LANG_ITEMS = {}
local function tx(o, src)
    o.Text = L(src)
    table.insert(LANG_ITEMS, { o = o, src = src })
    return o
end

local function applyLang()
    pruneList(LANG_ITEMS)
    for _, e in ipairs(LANG_ITEMS) do e.o.Text = L(e.src) end
end

local NOTIFS = {}
local notifPush

local toastHolder
local liveToasts = {}

local function ensureToastHolder()
    if toastHolder and toastHolder.Parent then return toastHolder end
    if not GUI or not GUI.Parent then return nil end
    toastHolder = Instance.new("Frame", GUI)
    toastHolder.Name = "Toasts"
    toastHolder.Size = UDim2.new(0, 250 * SCALE, 0, 0)
    toastHolder.Position = UDim2.new(1, -12, 0, 10 + SAFE_TOP)
    toastHolder.AnchorPoint = Vector2.new(1, 0)
    toastHolder.BackgroundTransparency = 1
    toastHolder.AutomaticSize = Enum.AutomaticSize.Y
    toastHolder.ZIndex = 900
    local l = Instance.new("UIListLayout", toastHolder)
    l.Padding = UDim.new(0, 5)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    return toastHolder
end

local toastN = 0
local function notify(msg, kind)
    kind = kind or "info"
    local text = L(tostring(msg))
    local rec = { t = stamp(), kind = kind, msg = text }
    table.insert(NOTIFS, 1, rec)
    if #NOTIFS > 100 then table.remove(NOTIFS) end
    if notifPush then pcall(notifPush, rec) end

    local holder = ensureToastHolder()
    if not holder then return end

    while #liveToasts >= MAX_TOASTS do
        local oldCard = table.remove(liveToasts, 1)
        if oldCard and oldCard.Parent then oldCard:Destroy() end
    end

    toastN = toastN + 1
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundTransparency = S.uiTransp
    card.ZIndex = 901
    card.LayoutOrder = toastN
    card.BorderSizePixel = 0
    card.Parent = holder
    bindTheme(card, "BackgroundColor3", "PANEL")
    local c = Instance.new("UICorner", card); regScale(c, 6, "corner")
    local st = Instance.new("UIStroke", card)
    st.Thickness = 1; st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    bindTheme(st, "Color", "LINE")
    local pad = Instance.new("UIPadding", card)
    pad.PaddingTop = UDim.new(0, 8); pad.PaddingBottom = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 12); pad.PaddingRight = UDim.new(0, 10)

    local colorKey = (kind == "err" and "ACC") or (kind == "ok" and "OK") or (kind == "warn" and "WARN") or "INFO"
    local bar = Instance.new("Frame", card)
    bar.Size = UDim2.new(0, 4, 1, 0)
    bar.ZIndex = 902
    bar.BorderSizePixel = 0
    bindTheme(bar, "BackgroundColor3", colorKey)

    local lb = Instance.new("TextLabel", card)
    lb.Size = UDim2.new(1, -6, 0, 0)
    lb.AutomaticSize = Enum.AutomaticSize.Y
    lb.Position = UDim2.new(0, 6, 0, 0)
    lb.BackgroundTransparency = 1
    lb.Text = text
    bindTheme(lb, "TextColor3", "W")
    lb.Font = Enum.Font.Arial
    lb.TextWrapped = true
    lb.TextXAlignment = Enum.TextXAlignment.Left
    lb.ZIndex = 902
    regScale(lb, 12, "text")

    table.insert(liveToasts, card)
    if S.soundOn then
        local snd = Instance.new("Sound", GUI)
        snd.SoundId = "rbxasset://sounds/electronicpingshort.wav"
        snd.Volume = kind == "err" and 0.4 or 0.15
        snd:Play()
        task.delay(1, function() if snd then snd:Destroy() end end)
    end
    task.delay(2.8, function()
        for i, x in ipairs(liveToasts) do
            if x == card then table.remove(liveToasts, i) break end
        end
        if card and card.Parent then card:Destroy() end
    end)
end

---------------------------------------------------------------- 8. SÜRÜKLEME
-- döndürdüğü fonksiyon: "az önce sürüklendi mi" (tıklamayı bastırmak için)
local function makeDraggable(frame, handle)
    handle = handle or frame
    local dragging, startPos, startInput, moved = false, nil, nil, false
    conn(function() return handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; moved = false
            startPos = frame.Position
            startInput = i.Position
        end
    end) end)
    conn(function() return UIS.InputChanged:Connect(function(i)
        if not dragging then return end
        if i.UserInputType ~= Enum.UserInputType.MouseMovement
        and i.UserInputType ~= Enum.UserInputType.Touch then return end
        local d = i.Position - startInput
        if d.Magnitude > 6 then moved = true end
        if moved then
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end) end)
    conn(function() return UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end) end)
    return function() return moved end
end

---------------------------------------------------------------- 9. WIDGET ALTYAPISI
local W = {}
local currentPage
local ORDER = setmetatable({}, { __mode = "k" })
local SEARCH = {}

local function mk(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props or {}) do pcall(function() o[k] = v end) end
    parent = parent or currentPage
    if parent and parent == currentPage then
        ORDER[parent] = (ORDER[parent] or 0) + 1
        o.LayoutOrder = ORDER[parent]
    end
    o.Parent = parent
    return o
end

local function reg(o, src)
    table.insert(SEARCH, { o = o, text = (tostring(src or "") .. " " .. (EN[src] or "")):lower() })
    return o
end

local function locked(key)
    if S.menuLock and key ~= "menuLock" then
        notify("Menü kilitli", "warn")
        return true
    end
    return false
end

local function stroke(o, key)
    local s = Instance.new("UIStroke")
    s.Thickness = 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = o
    bindTheme(s, "Color", key or "LINE")
    return s
end

-- klasik menü öğesi görünümü: beyaz zemin, üzerine gelince mavi vurgu + beyaz yazı
local function hoverStyle(b)
    local hover, down = false, false
    local function paint()
        local on = hover or down
        b.BackgroundColor3 = on and COL.ACC or COL.PANEL
        b.TextColor3 = on and COL.ONACC or COL.W
    end
    b.MouseEnter:Connect(function() hover = true; paint() end)
    b.MouseLeave:Connect(function() hover = false; down = false; paint() end)
    b.MouseButton1Down:Connect(function() down = true; paint() end)
    b.MouseButton1Up:Connect(function() down = false; paint() end)
    table.insert(REPAINT, { o = b, fn = paint })
    paint()
end

local function row()
    local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 34 * SCALE), BackgroundTransparency = 1 })
    regScale(r, 34, "height")
    return r
end

function W.header(text)
    local l = mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22 * SCALE), BackgroundTransparency = 1,
        Font = Enum.Font.ArialBold, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Bottom,
    })
    tx(l, text)
    bindTheme(l, "TextColor3", "ACC")
    regScale(l, 12, "text"); regScale(l, 22, "height")
    local line = Instance.new("Frame", l)
    line.Size = UDim2.new(1, 0, 0, 1)
    line.Position = UDim2.new(0, 0, 1, 0)
    line.AnchorPoint = Vector2.new(0, 1)
    line.BorderSizePixel = 0
    bindTheme(line, "BackgroundColor3", "LINE")
    return reg(l, text)
end

function W.label(text, colorKey)
    local l = mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, Font = Enum.Font.Arial,
        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
    })
    tx(l, text)
    bindTheme(l, "TextColor3", colorKey or "G")
    regScale(l, 12, "text")
    return reg(l, text)
end

function W.button(text, onClick)
    local b = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 36 * SCALE), AutoButtonColor = false,
        Font = Enum.Font.Arial, BorderSizePixel = 0,
    })
    tx(b, text)
    regScale(b, 12, "text"); regScale(b, 36, "height")
    regScale(Instance.new("UICorner", b), 4, "corner")
    stroke(b)
    hoverStyle(b)
    b.Activated:Connect(function() safe("btn:" .. tostring(text), onClick) end)
    return reg(b, text)
end

function W.toggle(key, label, onChange)
    local r = row()
    local lbl = mk("TextLabel", {
        Size = UDim2.new(1, -60, 1, 0), BackgroundTransparency = 1,
        Font = Enum.Font.Arial, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, r)
    tx(lbl, label)
    bindTheme(lbl, "TextColor3", "W")
    regScale(lbl, 13, "text")

    local track = mk("TextButton", {
        Size = UDim2.fromOffset(46 * SCALE, 22 * SCALE), AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0), AutoButtonColor = false, Text = "", BorderSizePixel = 0,
    }, r)
    regScale(track, Vector2.new(46, 22), "size")
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
    stroke(track)
    local knob = mk("Frame", {
        Size = UDim2.new(0.4, 0, 0.72, 0), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.24, 0, 0.5, 0), BorderSizePixel = 0,
    }, track)
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local function render()
        local on = S[key] and true or false
        track.BackgroundColor3 = on and COL.OK or COL.PANEL
        knob.BackgroundColor3 = on and COL.ONACC or COL.G
        Tween:Create(knob, TweenInfo.new(S.uiAnim, Enum.EasingStyle.Quad), {
            Position = UDim2.new(on and 0.76 or 0.24, 0, 0.5, 0),
        }):Play()
    end
    local prevRender = TOGGLE_RENDER[key]
    TOGGLE_RENDER[key] = function() if prevRender then pcall(prevRender) end render() end
    table.insert(REPAINT, { o = track, fn = render })
    track.Activated:Connect(function()
        if locked(key) then return end
        setState(key, not S[key])
        if onChange then safe("toggle:" .. key, onChange, S[key]) end
        render()
    end)
    render()
    return reg(r, label)
end

function W.slider(key, label, step, onChange)
    local lim = LIMITS[key] or { 0, 100 }
    local box = mk("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1 })
    local lbl = mk("TextLabel", {
        Size = UDim2.new(1, -64, 0, 20), BackgroundTransparency = 1,
        Font = Enum.Font.Arial, TextXAlignment = Enum.TextXAlignment.Left,
    }, box)
    bindTheme(lbl, "TextColor3", "W")
    regScale(lbl, 12, "text")

    local bar = mk("Frame", { Size = UDim2.new(1, 0, 0, 8), Position = UDim2.new(0, 0, 0, 30), BorderSizePixel = 0 }, box)
    bindTheme(bar, "BackgroundColor3", "PANEL")
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
    stroke(bar)
    local fill = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, bar)
    bindTheme(fill, "BackgroundColor3", "ACC")
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local function paint()
        local a = (S[key] - lim[1]) / math.max(1e-6, lim[2] - lim[1])
        fill.Size = UDim2.new(math.clamp(a, 0, 1), 0, 1, 0)
        lbl.Text = string.format("%s: %s", L(label), tostring(S[key]))
    end
    CONTROL_RENDER[key] = paint

    local function apply(v)
        if locked(key) then return end
        if step then v = math.floor(v / step + 0.5) * step end
        v = math.floor(v * 1000 + 0.5) / 1000
        setState(key, v)
        paint()
        if onChange then safe("slider:" .. key, onChange, S[key]) end
    end

    local drag = false
    local function fromX(x)
        local w = math.max(1, bar.AbsoluteSize.X)
        local a = math.clamp((x - bar.AbsolutePosition.X) / w, 0, 1)
        apply(lim[1] + (lim[2] - lim[1]) * a)
    end

    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag = true; fromX(i.Position.X)
        end
    end)
    conn(function() return UIS.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            fromX(i.Position.X)
        end
    end) end)
    conn(function() return UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
    end) end)

    local function small(txt, x)
        local b = mk("TextButton", {
            Size = UDim2.fromOffset(28, 22), AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, x, 0, 0), AutoButtonColor = false,
            Text = txt, Font = Enum.Font.ArialBold, TextSize = 14, BorderSizePixel = 0,
        }, box)
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
        stroke(b)
        hoverStyle(b)
        return b
    end
    small("-", -32).Activated:Connect(function() apply(S[key] - (step or 1)) end)
    small("+", 0).Activated:Connect(function() apply(S[key] + (step or 1)) end)

    paint()
    return reg(box, label)
end

local function sideButton(r, w, h)
    local b = mk("TextButton", {
        Size = UDim2.fromOffset(w * SCALE, h * SCALE), AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0), AutoButtonColor = false,
        Font = Enum.Font.Arial, Text = "", BorderSizePixel = 0,
    }, r)
    regScale(b, 12, "text"); regScale(b, Vector2.new(w, h), "size")
    regScale(Instance.new("UICorner", b), 4, "corner")
    stroke(b)
    hoverStyle(b)
    return b
end

function W.keybind(action, label)
    local r = row()
    local lbl = mk("TextLabel", {
        Size = UDim2.new(1, -140, 1, 0), BackgroundTransparency = 1,
        Font = Enum.Font.Arial, TextXAlignment = Enum.TextXAlignment.Left,
    }, r)
    tx(lbl, label)
    bindTheme(lbl, "TextColor3", "W"); regScale(lbl, 13, "text")
    local btn = sideButton(r, 100, 26)
    local function render()
        btn.Text = BINDS[action] and BINDS[action].Name or "YOK"
    end
    W_KB_RENDER[action] = render
    btn.Activated:Connect(function()
        if locked("keybind") then return end
        btn.Text = "..."
        W.capturing = true
        local capture
        capture = UIS.InputBegan:Connect(function(i)
            if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
            capture:Disconnect()
            task.defer(function() W.capturing = false end)
            if i.KeyCode ~= Enum.KeyCode.Escape then bindAction(action, i.KeyCode) end
            render()
        end)
    end)
    render()
    return reg(r, label)
end

function W.select(key, label, options, onChange)
    local r = row()
    local lbl = mk("TextLabel", {
        Size = UDim2.new(1, -140, 1, 0), BackgroundTransparency = 1,
        Font = Enum.Font.Arial, TextXAlignment = Enum.TextXAlignment.Left,
    }, r)
    tx(lbl, label)
    bindTheme(lbl, "TextColor3", "W"); regScale(lbl, 13, "text")
    local btn = sideButton(r, 100, 26)
    local function render() btn.Text = L(tostring(S[key])) end
    CONTROL_RENDER[key] = render
    btn.Activated:Connect(function()
        if locked(key) then return end
        local idx = 1
        for i, o in ipairs(options) do if o == S[key] then idx = i break end end
        local nxt = options[idx % #options + 1]
        setState(key, nxt)
        render()
        if onChange then safe("select:" .. key, onChange, S[key]) end
    end)
    render()
    return reg(r, label)
end

function W.input(placeholder, onSubmit, height)
    local box = mk("TextBox", {
        Size = UDim2.new(1, 0, 0, height or 30), Font = Enum.Font.Code, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
        ClearTextOnFocus = false, TextWrapped = true, BorderSizePixel = 0, Text = "",
        MultiLine = (height or 30) > 40,
    })
    box.PlaceholderText = L(placeholder)
    bindTheme(box, "BackgroundColor3", "PANEL")
    bindTheme(box, "TextColor3", "W")
    bindTheme(box, "PlaceholderColor3", "G")
    stroke(box)
    Instance.new("UIPadding", box).PaddingLeft = UDim.new(0, 6)
    if onSubmit then
        box.FocusLost:Connect(function(enter)
            if enter then safe("input", onSubmit, box.Text) end
        end)
    end
    return reg(box, placeholder)
end

local lineN = 0
function W.area(height)
    local list = mk("ScrollingFrame", {
        Size = UDim2.new(1, 0, 0, height or 160), BorderSizePixel = 0,
        ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
    })
    bindTheme(list, "BackgroundColor3", "PANEL")
    stroke(list)
    local l = Instance.new("UIListLayout", list)
    l.Padding = UDim.new(0, 2); l.SortOrder = Enum.SortOrder.LayoutOrder
    Instance.new("UIPadding", list).PaddingLeft = UDim.new(0, 5)
    return reg(list, "")
end

function W.addLine(list, text, colorKey, onClick, order)
    lineN = lineN + 1
    local b = Instance.new(onClick and "TextButton" or "TextLabel")
    b.Size = UDim2.new(1, -8, 0, 0)
    b.AutomaticSize = Enum.AutomaticSize.Y
    b.BackgroundTransparency = 1
    b.Font = Enum.Font.Arial
    b.TextSize = 12
    b.TextWrapped = true
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.LayoutOrder = order or lineN
    b.Text = text
    if onClick then
        b.AutoButtonColor = false
        b.Activated:Connect(function() safe("line", onClick) end)
    end
    b.Parent = list
    bindTheme(b, "TextColor3", colorKey or "W")
    return b
end

function W.graph(label, colorKey)
    local box = mk("Frame", { Size = UDim2.new(1, 0, 0, 88), BackgroundTransparency = 1 })
    local lbl = mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Font = Enum.Font.Arial,
        TextXAlignment = Enum.TextXAlignment.Left, TextSize = 12,
    }, box)
    bindTheme(lbl, "TextColor3", "W")
    local plot = mk("Frame", { Size = UDim2.new(1, 0, 0, 62), Position = UDim2.new(0, 0, 0, 22), BorderSizePixel = 0 }, box)
    bindTheme(plot, "BackgroundColor3", "PANEL")
    stroke(plot)
    local bars = {}
    for i = 1, 60 do
        local b = Instance.new("Frame")
        b.BorderSizePixel = 0
        b.AnchorPoint = Vector2.new(0, 1)
        b.Position = UDim2.new((i - 1) / 60, 0, 1, 0)
        b.Size = UDim2.new(1 / 60, -1, 0, 0)
        b.Parent = plot
        bindTheme(b, "BackgroundColor3", colorKey)
        bars[i] = b
    end
    local g = {}
    function g.set(arr, maxv, text)
        lbl.Text = L(label) .. ": " .. tostring(text)
        local n = #arr
        for i = 1, 60 do
            local v = arr[n - 60 + i]
            bars[i].Size = UDim2.new(1 / 60, -1, v and math.clamp(v / maxv, 0, 1) or 0, 0)
        end
    end
    reg(box, label)
    return g
end

---------------------------------------------------------------- 10. KABUK / SEKMELER
local PAGES = {}

-- dönen yin-yang
local function disc(parent, size, cx, cy, color)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(size, 0, size, 0)
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Position = UDim2.new(cx, 0, cy, 0)
    f.BackgroundColor3 = color
    f.BorderSizePixel = 0
    f.Parent = parent
    Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
    return f
end

local function buildYinYang(parent)
    local WHITE, BLACK = Color3.fromRGB(245, 245, 245), Color3.fromRGB(20, 20, 20)
    -- gri boyalı zemin
    local back = disc(parent, 1, 0.5, 0.5, Color3.fromRGB(150, 150, 150))
    local bs = Instance.new("UIStroke", back)
    bs.Thickness = 2; bs.Color = Color3.fromRGB(95, 95, 95)
    local spin = Instance.new("Frame")
    spin.Size = UDim2.new(0.86, 0, 0.86, 0)
    spin.AnchorPoint = Vector2.new(0.5, 0.5)
    spin.Position = UDim2.new(0.5, 0, 0.5, 0)
    spin.BackgroundTransparency = 1
    spin.Parent = back
    local base = disc(spin, 1, 0.5, 0.5, WHITE)
    local g = Instance.new("UIGradient", base)
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, WHITE), ColorSequenceKeypoint.new(0.5, WHITE),
        ColorSequenceKeypoint.new(0.501, BLACK), ColorSequenceKeypoint.new(1, BLACK),
    })
    local rim = Instance.new("UIStroke", base)
    rim.Thickness = 1.5; rim.Color = BLACK
    disc(spin, 0.5, 0.5, 0.25, WHITE)
    disc(spin, 0.5, 0.5, 0.75, BLACK)
    disc(spin, 0.14, 0.5, 0.25, BLACK)
    disc(spin, 0.14, 0.5, 0.75, WHITE)
    return spin
end

local function buildMini()
    local f = mk("Frame", {
        Size = UDim2.fromOffset(124, 0), AutomaticSize = Enum.AutomaticSize.Y,
        Position = UDim2.new(1, -140, 0.5, 0), Visible = false, ZIndex = 650, BorderSizePixel = 0,
    }, GUI)
    bindTheme(f, "BackgroundColor3", "BG")
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)
    stroke(f)
    local ll = Instance.new("UIListLayout", f)
    ll.Padding = UDim.new(0, 3); ll.SortOrder = Enum.SortOrder.LayoutOrder
    local pd = Instance.new("UIPadding", f)
    pd.PaddingTop = UDim.new(0, 4); pd.PaddingBottom = UDim.new(0, 4)
    pd.PaddingLeft = UDim.new(0, 4); pd.PaddingRight = UDim.new(0, 4)

    local handle = Instance.new("TextLabel")
    handle.Size = UDim2.new(1, 0, 0, 20); handle.LayoutOrder = 0; handle.Text = "::: RIP X :::"
    handle.Font = Enum.Font.ArialBold; handle.TextSize = 11; handle.BorderSizePixel = 0
    handle.Parent = f
    bindTheme(handle, "BackgroundColor3", "ACC"); bindTheme(handle, "TextColor3", "ONACC")
    Instance.new("UICorner", handle).CornerRadius = UDim.new(0, 4)

    local btns = {}
    local n = 0
    local function add(label, key, fn)
        n = n + 1
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, 28); b.LayoutOrder = n; b.AutoButtonColor = false
        b.Font = Enum.Font.Arial; b.TextSize = 12; b.BorderSizePixel = 0
        b.Parent = f
        tx(b, label)
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
        stroke(b)
        b.Activated:Connect(function() safe("mini:" .. label, fn) end)
        table.insert(btns, { b = b, key = key })
    end
    add("Fly", "fly", function() setFeature("fly", not S.fly) end)
    add("Noclip", "noclip", function() setFeature("noclip", not S.noclip) end)
    add("Sürekli Fling", "flingOn", function() setFeature("fling", not S.flingOn) end)
    add("Freecam", "freecam", function() setFeature("freecam", not S.freecam) end)
    add("Acil Durdur", nil, function() emergency() end)

    local function refresh()
        for _, e in ipairs(btns) do
            local on = e.key and S[e.key]
            e.b.BackgroundColor3 = on and COL.ACC or COL.PANEL
            e.b.TextColor3 = on and COL.ONACC or COL.W
        end
    end
    table.insert(REPAINT, { o = f, fn = refresh })
    makeDraggable(f, handle)
    refresh()
    return f, refresh
end

local function buildShell()
    local BUBBLE = mk("TextButton", {
        Size = UDim2.fromOffset(58, 58), Position = UDim2.new(0, 12, 0.42, 0),
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 800,
    }, GUI)
    regScale(BUBBLE, Vector2.new(58, 58), "size")
    local spin = buildYinYang(BUBBLE)
    conn(function() return RunService.RenderStepped:Connect(function()
        spin.Rotation = (os.clock() * 110) % 360
    end) end)

    local MAIN = mk("Frame", {
        Size = UDim2.fromOffset(370, 500), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0), Visible = false, ZIndex = 500,
        ClipsDescendants = true, BorderSizePixel = 0,
    }, GUI)
    regScale(MAIN, Vector2.new(370, 500), "size")
    bindTheme(MAIN, "BackgroundColor3", "BG")
    regScale(Instance.new("UICorner", MAIN), 8, "corner")
    stroke(MAIN)

    local TOP = mk("Frame", { Size = UDim2.new(1, 0, 0, 36), ZIndex = 501, BorderSizePixel = 0 }, MAIN)
    bindTheme(TOP, "BackgroundColor3", "ACC")
    local title = mk("TextLabel", {
        Size = UDim2.new(1, -160, 1, 0), Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1, Text = "RIP X " .. VERSION,
        Font = Enum.Font.ArialBold, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 502,
    }, TOP)
    bindTheme(title, "TextColor3", "ONACC"); regScale(title, 15, "text")

    local fpsLbl = mk("TextLabel", {
        Size = UDim2.fromOffset(110, 20), Position = UDim2.new(1, -150, 0, 8),
        BackgroundTransparency = 1, Text = "", Font = Enum.Font.Code, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 502, Visible = false,
    }, TOP)
    bindTheme(fpsLbl, "TextColor3", "ONACC")

    local close = mk("TextButton", {
        Size = UDim2.fromOffset(26, 24), Position = UDim2.new(1, -34, 0, 6),
        AutoButtonColor = false, Text = "×", Font = Enum.Font.ArialBold, ZIndex = 502, TextSize = 18,
        BackgroundColor3 = Color3.fromRGB(205, 65, 45), TextColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
    }, TOP)
    Instance.new("UICorner", close).CornerRadius = UDim.new(0, 4)
    local cs = Instance.new("UIStroke", close)
    cs.Thickness = 1; cs.Color = Color3.new(1, 1, 1)

    local TABS = mk("ScrollingFrame", {
        Size = UDim2.new(1, 0, 0, 32), Position = UDim2.new(0, 0, 0, 38),
        BackgroundTransparency = 1, ScrollBarThickness = 2,
        ScrollingDirection = Enum.ScrollingDirection.X, ZIndex = 501,
        AutomaticCanvasSize = Enum.AutomaticSize.X, CanvasSize = UDim2.new(0, 0, 0, 0),
        BorderSizePixel = 0,
    }, MAIN)
    local tl = Instance.new("UIListLayout", TABS)
    tl.FillDirection = Enum.FillDirection.Horizontal
    tl.Padding = UDim.new(0, 4)
    tl.SortOrder = Enum.SortOrder.LayoutOrder
    tl.VerticalAlignment = Enum.VerticalAlignment.Center
    Instance.new("UIPadding", TABS).PaddingLeft = UDim.new(0, 6)

    local searchBox = mk("TextBox", {
        Size = UDim2.new(1, -12, 0, 26), Position = UDim2.new(0, 6, 0, 72), ZIndex = 501,
        Font = Enum.Font.Arial, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false, Text = "", BorderSizePixel = 0,
    }, MAIN)
    searchBox.PlaceholderText = "🔍 Ara / Search"
    bindTheme(searchBox, "BackgroundColor3", "PANEL"); bindTheme(searchBox, "TextColor3", "W")
    bindTheme(searchBox, "PlaceholderColor3", "G")
    Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 4)
    stroke(searchBox)
    Instance.new("UIPadding", searchBox).PaddingLeft = UDim.new(0, 8)

    local CONTENT = mk("ScrollingFrame", {
        Size = UDim2.new(1, -12, 1, -106), Position = UDim2.new(0, 6, 0, 100),
        ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0), BorderSizePixel = 0, ZIndex = 501,
    }, MAIN)
    bindTheme(CONTENT, "BackgroundColor3", "BG")
    CONTENT.BackgroundTransparency = 1
    local cl = Instance.new("UIListLayout", CONTENT)
    cl.Padding = UDim.new(0, 6); cl.SortOrder = Enum.SortOrder.LayoutOrder
    local cpad = Instance.new("UIPadding", CONTENT)
    cpad.PaddingLeft = UDim.new(0, 4); cpad.PaddingRight = UDim.new(0, 8); cpad.PaddingTop = UDim.new(0, 4)

    local curName
    local tabBtns, tabNames, tabLabels = {}, {}, {}

    local function refreshTab()
        for n, b in pairs(tabBtns) do
            local on = (n == curName)
            b.BackgroundColor3 = on and COL.ACC or COL.PANEL
            b.TextColor3 = on and COL.ONACC or COL.W
        end
    end
    local function openPage(name)
        if not PAGES[name] then return end
        for n, p in pairs(PAGES) do p.Visible = (n == name) end
        curName = name
        currentPage = PAGES[name]
        refreshTab()
    end
    local function relayout()
        for i, n in ipairs(tabNames) do tabBtns[n].LayoutOrder = i end
    end
    local function moveTab(name, dir)
        local idx = table.find(tabNames, name)
        if not idx then return end
        local j = idx + dir
        if j < 1 or j > #tabNames then return end
        tabNames[idx], tabNames[j] = tabNames[j], tabNames[idx]
        relayout()
    end
    local function setOrder(list)
        local new, seen = {}, {}
        for _, n in ipairs(list or {}) do
            if tabBtns[n] and not seen[n] then table.insert(new, n); seen[n] = true end
        end
        for _, n in ipairs(tabNames) do
            if not seen[n] then table.insert(new, n) end
        end
        tabNames = new
        relayout()
    end

    local function addTab(name, label)
        local page = mk("Frame", {
            Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1,
            AutomaticSize = Enum.AutomaticSize.Y, Visible = false, ZIndex = 501,
        }, CONTENT)
        local pl = Instance.new("UIListLayout", page)
        pl.Padding = UDim.new(0, 6); pl.SortOrder = Enum.SortOrder.LayoutOrder
        PAGES[name] = page

        local tab = mk("TextButton", {
            Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X,
            Name = name, AutoButtonColor = false,
            Font = Enum.Font.Arial, ZIndex = 502, TextSize = 12, BorderSizePixel = 0,
        }, TABS)
        tx(tab, label)
        local pad = Instance.new("UIPadding", tab)
        pad.PaddingLeft = UDim.new(0, 10); pad.PaddingRight = UDim.new(0, 10)
        Instance.new("UICorner", tab).CornerRadius = UDim.new(0, 4)
        stroke(tab)
        tab.Activated:Connect(function() searchBox.Text = ""; openPage(name) end)
        tabBtns[name] = tab
        tabLabels[name] = label
        table.insert(tabNames, name)
        relayout()
        return page
    end

    local function doSearch()
        local q = string.lower(searchBox.Text or "")
        if q == "" then
            for _, e in ipairs(SEARCH) do if e.o.Parent then e.o.Visible = true end end
            openPage(curName or "Ana")
            return
        end
        for _, p in pairs(PAGES) do p.Visible = true end
        for _, e in ipairs(SEARCH) do
            if e.o.Parent then e.o.Visible = string.find(e.text, q, 1, true) ~= nil end
        end
    end
    searchBox:GetPropertyChangedSignal("Text"):Connect(doSearch)

    local function toggleMenu()
        MAIN.Visible = not MAIN.Visible
        if MAIN.Visible and not curName then openPage("Ana") end
    end

    local bubbleMoved = makeDraggable(BUBBLE)
    BUBBLE.Activated:Connect(function() if not bubbleMoved() then toggleMenu() end end)
    close.Activated:Connect(toggleMenu)
    makeDraggable(MAIN, TOP)

    local mini, miniRefresh = buildMini()

    local frames, last = 0, os.clock()
    conn(function() return RunService.RenderStepped:Connect(function()
        frames = frames + 1
        local now = os.clock()
        if now - last >= 0.5 then
            if S.fpsShow or S.pingShow then
                local ping = 0
                pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
                fpsLbl.Visible = true
                fpsLbl.Text = (S.fpsShow and ("FPS " .. math.floor(frames / (now - last))) or "")
                    .. ((S.fpsShow and S.pingShow) and " " or "")
                    .. (S.pingShow and ("PING " .. ping) or "")
            else
                fpsLbl.Visible = false
            end
            frames, last = 0, now
        end
    end) end)

    return {
        MAIN = MAIN, BUBBLE = BUBBLE, addTab = addTab, openPage = openPage,
        toggleMenu = toggleMenu, refreshTab = refreshTab, moveTab = moveTab, setOrder = setOrder,
        getOrder = function() return tabNames end, tabLabels = tabLabels, mini = mini, miniRefresh = miniRefresh,
        doSearch = doSearch,
    }
end

---------------------------------------------------------------- 11. KONSOL
local consoleList
local consoleN = 0
local function pushConsole(rec)
    if not consoleList or not consoleList.Parent then return end
    consoleN = consoleN + 1
    local line = Instance.new("TextLabel")
    line.Size = UDim2.new(1, -8, 0, 0)
    line.AutomaticSize = Enum.AutomaticSize.Y
    line.BackgroundTransparency = 1
    line.Font = Enum.Font.Code
    line.TextWrapped = true
    line.TextSize = 10
    line.TextXAlignment = Enum.TextXAlignment.Left
    line.LayoutOrder = -consoleN
    line.Text = string.format("[%s] %s — %s", rec.t, rec.src, rec.msg)
    line.Parent = consoleList
    bindTheme(line, "TextColor3", "ACC")
    local kids = consoleList:GetChildren()
    if #kids > 120 then
        for _, k in ipairs(kids) do
            if k:IsA("TextLabel") then k:Destroy() break end
        end
    end
end
consolePush = pushConsole

---------------------------------------------------------------- 12. KEYBIND
local ACTION_LABELS = {
    fly = "Fly", noclip = "Noclip", spin = "Spin", emergency = "Acil Durdur",
    menu = "Menü", fling = "Fling", route = "Rotayı Başlat", target = "Hedef Seç",
    flingLoop = "Sürekli Fling", freecam = "Freecam", nextTarget = "Sonraki Hedef",
}

bindAction = function(action, key)
    for other, k in pairs(BINDS) do
        if k == key and other ~= action then
            BINDS[other] = nil
            local r = W_KB_RENDER[other]
            if r then pcall(r) end
            notify(L(ACTION_LABELS[other] or other) .. " -> " .. key.Name .. " ✓", "warn")
        end
    end
    BINDS[action] = key
end

local function defaultBinds()
    table.clear(BINDS)
    BINDS.fly = Enum.KeyCode.F
    BINDS.noclip = Enum.KeyCode.G
    BINDS.spin = Enum.KeyCode.R
    BINDS.fling = Enum.KeyCode.Q
    BINDS.flingLoop = Enum.KeyCode.E
    BINDS.emergency = Enum.KeyCode.X
    BINDS.menu = Enum.KeyCode.RightShift
    BINDS.target = Enum.KeyCode.T
    BINDS.nextTarget = Enum.KeyCode.N
    BINDS.route = Enum.KeyCode.V
    BINDS.freecam = Enum.KeyCode.Y
end

conn(function() return UIS.InputBegan:Connect(function(i, gp)
    if gp or W.capturing then return end
    if i.UserInputType == Enum.UserInputType.Keyboard then
        for action, key in pairs(BINDS) do
            if key == i.KeyCode then
                local h = KB_HANDLERS[action]
                if h then safe("key:" .. action, h) end
                return
            end
        end
    end
end) end)

---------------------------------------------------------------- 13. ARAÇ SİSTEMİ
local vehParts, vehRoots = {}, {}
local origCollide = {}
local noCollideSet = false
local vehWatchers = {}
local refreshQueued = false

local function isSeat(s)
    return s and (s:IsA("VehicleSeat") or s:IsA("Seat"))
end

local function rootModel(seat)
    local fallback = seat:FindFirstAncestorOfClass("Model")
    local m, best = fallback, nil
    while m do
        local hasSeat = m:FindFirstChildWhichIsA("VehicleSeat", true)
                     or m:FindFirstChildWhichIsA("Seat", true)
        if m.PrimaryPart and hasSeat then best = m break end
        local p = m.Parent
        if not (p and p:IsA("Model")) then break end
        m = p
    end
    return best or fallback
end

local function refreshVehParts()
    table.clear(vehParts); table.clear(vehRoots)
    mainPart = nil
    if not vehicle then return end
    local best, bestVol = nil, 0
    local set = {}
    for _, d in ipairs(vehicle:GetDescendants()) do
        if d:IsA("BasePart") then
            table.insert(vehParts, d)
            set[d] = true
            if d.AssemblyRootPart == d then table.insert(vehRoots, d) end
            local v = d.Size.X * d.Size.Y * d.Size.Z
            if v > bestVol and d.Transparency < 0.95 then best, bestVol = d, v end
        end
    end
    local pp = vehicle.PrimaryPart
    if pp and set[pp] and pp.Transparency < 0.95 then mainPart = pp else mainPart = best end
    for p in pairs(origCollide) do
        if not set[p] then origCollide[p] = nil end
    end
    -- çarpışma kapalıysa yalnızca yeni parçaları kaydet+kapat (orijinal değerler bozulmaz)
    if noCollideSet then
        for _, p in ipairs(vehParts) do
            if origCollide[p] == nil then
                origCollide[p] = p.CanCollide
                p.CanCollide = false
            end
        end
    end
end

local function queueRefresh()
    if refreshQueued then return end
    refreshQueued = true
    task.defer(function()
        refreshQueued = false
        refreshVehParts()
    end)
end

local function watchVehicle()
    for _, c in ipairs(vehWatchers) do pcall(function() c:Disconnect() end) end
    table.clear(vehWatchers)
    if not vehicle then return end
    table.insert(vehWatchers, vehicle.DescendantAdded:Connect(function(d)
        if d:IsA("BasePart") then queueRefresh() end
    end))
    table.insert(vehWatchers, vehicle.DescendantRemoving:Connect(function(d)
        if d:IsA("BasePart") then queueRefresh() end
    end))
end

setVehNoCollide = function(v)
    if v then
        if noCollideSet or not vehicle then return end
        for _, p in ipairs(vehParts) do
            origCollide[p] = p.CanCollide
            p.CanCollide = false
        end
        noCollideSet = true
    elseif noCollideSet then
        for p, orig in pairs(origCollide) do
            if p.Parent then p.CanCollide = orig end
        end
        table.clear(origCollide)
        noCollideSet = false
    end
end

local function clearVehicle(restore)
    if restore then setVehNoCollide(false) else table.clear(origCollide); noCollideSet = false end
    vehicle, mainPart = nil, nil
    table.clear(vehParts); table.clear(vehRoots)
    flingHome = nil
    watchVehicle()
    abortRoute("araç değişti")
end

local function detectVehicle()
    local h = hum()
    local seat = h and h.SeatPart
    if not (isSeat(seat) and seat.Parent and seat:IsDescendantOf(workspace)) then
        if vehicle then clearVehicle(true) end
        return
    end
    local m = rootModel(seat)
    if not m or not m:IsDescendantOf(workspace) then return end
    if m ~= vehicle then
        if vehicle then setVehNoCollide(false) end
        vehicle = m
        refreshVehParts()
        watchVehicle()
        flingHome = nil
        abortRoute("araç değişti")
        notify("Araç: " .. (m.Name or "?"), "info")
    end
end

local function zeroVel()
    for _, p in ipairs(vehRoots) do
        p.AssemblyLinearVelocity = Vector3.zero
        p.AssemblyAngularVelocity = Vector3.zero
    end
end

local function saveVel()
    table.clear(savedVel)
    local targets = vehicle and vehParts or { hrp() }
    for _, p in ipairs(targets) do
        if p then savedVel[p] = { p.AssemblyLinearVelocity, p.AssemblyAngularVelocity } end
    end
end

local function restoreVel()
    for p, v in pairs(savedVel) do
        if p.Parent then
            p.AssemblyLinearVelocity = v[1]
            p.AssemblyAngularVelocity = v[2]
        end
    end
    table.clear(savedVel)
end

---------------------------------------------------------------- 14. FLING (DEĞİŞTİRİLMEDİ)
local function targetPos()
    if not flingTarget then return nil end
    local c = flingTarget.Character
    local r = c and c:FindFirstChild("HumanoidRootPart")
    if r and r.Parent then return r.Position end
end

local function nearestPlayer(maxDist)
    local r = hrp()
    if not r then return nil end
    local best, bd = nil, maxDist or 300
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and pl.Character then
            local rr = pl.Character:FindFirstChild("HumanoidRootPart")
            if rr then
                local d = (rr.Position - r.Position).Magnitude
                if d < bd then best, bd = pl, d end
            end
        end
    end
    return best
end

local function pickTarget()
    local n = nearestPlayer()
    if n then
        flingTarget = n
        notify("Hedef: " .. n.Name, "ok")
    else
        notify("Hedef bulunamadı", "warn")
    end
end

local function saveHome()
    if S.flingMode == "vehicle" and vehicle and mainPart then
        flingHome = { kind = "vehicle", model = vehicle, cf = vehicle:GetPivot() }
    else
        local r = hrp()
        if r then flingHome = { kind = "char", hrp = r, cf = r.CFrame } end
    end
end

local function returnHome()
    local h = flingHome
    flingHome = nil
    if not h then return end
    if h.kind == "vehicle" then
        if h.model and h.model.Parent then
            h.model:PivotTo(h.cf)
            if h.model == vehicle then zeroVel() end
        end
    elseif h.hrp and h.hrp.Parent then
        h.hrp.CFrame = h.cf
    end
end

local function restorePlat()
    local h = origPlat.h
    if h and h.Parent then
        h.PlatformStand = origPlat.p
        h.AutoRotate = origPlat.a
    end
    origPlat = {}
end

local function flingTick()
    if not alive() then return end
    local o, pw = S.flingOffset, S.flingPower
    if S.flingRamp then pw = pw * math.clamp((os.clock() - T.flingT0) / 0.5, 0.2, 1) end
    if S.flingMode == "vehicle" then
        if not (vehicle and mainPart) then
            if not vehicle then notify("Fling: araç yok", "warn") end
            return
        end
        setVehNoCollide(true)
        local base = targetPos() or mainPart.Position
        local pos = base + Vector3.new(rf(-o, o), 0, rf(-o, o))
        vehicle:PivotTo(CFrame.new(pos) * CFrame.Angles(rf(-3, 3), rf(-3, 3), rf(-3, 3)))
        for _, p in ipairs(vehParts) do
            p.AssemblyLinearVelocity = Vector3.new(rf(-pw, pw), rf(pw * 0.2, pw * 0.8), rf(-pw, pw))
            p.AssemblyAngularVelocity = Vector3.new(rf(-pw, pw), rf(-pw, pw), rf(-pw, pw))
        end
    else
        local r, h = hrp(), hum()
        if not (r and h) then return end
        if not origPlat.h then
            origPlat = { h = h, p = h.PlatformStand, a = h.AutoRotate }
        end
        h.PlatformStand = true
        h.AutoRotate = false
        local base = targetPos() or r.Position
        r.CFrame = CFrame.new(base + Vector3.new(rf(-o, o), 0, rf(-o, o)))
            * CFrame.Angles(rf(-3, 3), rf(-3, 3), rf(-3, 3))
        r.AssemblyLinearVelocity = Vector3.new(rf(-pw * 1.5, pw * 1.5), pw * 0.5, rf(-pw * 1.5, pw * 1.5))
        r.AssemblyAngularVelocity = Vector3.new(rf(-pw, pw), rf(-pw, pw), rf(-pw, pw))
    end
end

local function startFling(dur)
    if not alive() then notify("Karakter hazır değil", "warn") return end
    if S.flingMode == "vehicle" and not vehicle then
        notify("Fling: araç gerekli", "warn") return
    end
    if S.flingReturn and not flingHome then saveHome() end
    saveVel()
    T.flingT0 = os.clock()
    burstUntil = os.clock() + (dur or S.flingDur)
    if not flingTarget then flingTarget = nearestPlayer() end
    if flingTarget then notify("Fling -> " .. flingTarget.Name, "ok")
    else notify("Fling (hedefsiz)", "info") end
    T.checkConflicts("fling")
end

local function stopFling(restore)
    burstUntil = 0
    if S.flingOn then return end
    restorePlat()
    setVehNoCollide(S.noclip)
    if restore ~= false then
        if S.flingReturn then returnHome() else restoreVel() end
    end
end

---------------------------------------------------------------- 14.5 FLING EKLERİ
local function playerList()
    local t = {}
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") then
            table.insert(t, pl)
        end
    end
    table.sort(t, function(a, b) return a.Name:lower() < b.Name:lower() end)
    return t
end

local function cycleTarget(dir, quiet)
    local list = playerList()
    if #list == 0 then
        flingTarget = nil
        if not quiet then notify("Hedef bulunamadı", "warn") end
        return
    end
    local idx = flingTarget and table.find(list, flingTarget) or (dir > 0 and 0 or #list + 1)
    idx = ((idx - 1 + dir) % #list) + 1
    flingTarget = list[idx]
    if not quiet then notify("Hedef: " .. flingTarget.Name, "ok") end
end

---------------------------------------------------------------- 15. HAREKET / ROTA
local points = {}
local routeJob = nil

abortRoute = function(reason)
    if not routeJob then return end
    routeJob = nil
    if reason then notify("Rota iptal: " .. reason, "warn") end
end

local function validPoints()
    if #points == 0 then return false, "nokta yok" end
    for i, p in ipairs(points) do
        if not isVec3(p) then return false, "nokta " .. i .. " Vector3 değil" end
    end
    return true
end

local function startRoute(loop)
    local ok, why = validPoints()
    if not ok then notify("Rota: " .. why, "err") return false end
    if not alive() then notify("Karakter hazır değil", "err") return false end
    local list = {}
    for i = 1, #points do list[i] = i end
    routeJob = { list = list, i = 1, wait = os.clock() + S.dwell, loop = loop and true or false }
    notify("Rota başladı (" .. #list .. " nokta)", "ok")
    if T.checkConflicts then T.checkConflicts("route") end
    return true
end

local function validRoute()
    if not routeJob then return false end
    if type(routeJob.list) ~= "table" or #routeJob.list == 0 then return false end
    if type(routeJob.i) ~= "number" or routeJob.i ~= routeJob.i then return false end
    if routeJob.i < 1 or routeJob.i > #routeJob.list then return false end
    if type(routeJob.wait) ~= "number" then return false end
    return true
end

local function moveVehicle(pos, rot)
    vehicle:PivotTo(CFrame.new(pos) * (rot or vehicle:GetPivot().Rotation))
    zeroVel()
end

-- hareket profilleri: {hız çarpanı, yumuşatma süresi}
T.MOVEPROF = { normal = { 1, 0 }, hassas = { 0.4, 0.06 }, sinematik = { 0.6, 0.28 } }

local function moveTick(dt)
    if vehicle and not vehicle.Parent then clearVehicle(false) end

    if routeJob then
        if not validRoute() then abortRoute("geçersiz durum") return end
        if os.clock() < routeJob.wait then return end
        local tp = points[routeJob.list[routeJob.i]]
        if not isVec3(tp) then abortRoute("nokta silindi") return end
        local r = hrp()
        local base = vehicle and vehicle:GetPivot().Position or (r and r.Position)
        if not base then return end
        local diff = tp - base
        local step = (vehicle and S.vehSpeed or S.flySpeed) * dt
        if diff.Magnitude <= step then
            if vehicle then moveVehicle(tp) elseif r then r.CFrame = CFrame.new(tp) end
            if routeJob.i < #routeJob.list then
                routeJob.i = routeJob.i + 1
                routeJob.wait = os.clock() + S.dwell
            elseif routeJob.loop then
                routeJob.i = 1
                routeJob.wait = os.clock() + S.dwell
            else
                abortRoute(nil)
                notify("Rota tamamlandı", "ok")
            end
        else
            local d = diff.Unit * step
            if vehicle then moveVehicle(base + d) elseif r then r.CFrame = r.CFrame + d end
        end
        return
    end

    if S.fly and alive() and not S.freecam then
        local c = cam()
        if c then
            local cf = c.CFrame
            local fwd = camForward(cf)
            local rgt = flatDir(cf.RightVector)
            local v = Vector3.zero
            if DIRS.f then v += fwd end
            if DIRS.b then v -= fwd end
            if DIRS.r then v += rgt end
            if DIRS.l then v -= rgt end
            if DIRS.u then v += Vector3.yAxis end
            if DIRS.d then v -= Vector3.yAxis end
            if JOY_ACTIVE then v += fwd * (-JOY.Y) + rgt * JOY.X end

            local prof = T.MOVEPROF[S.moveProfile] or T.MOVEPROF.normal
            local speed = (vehicle and S.vehSpeed or S.flySpeed) * prof[1]
            local want = v.Magnitude > 0 and v.Unit * speed or Vector3.zero
            if prof[2] > 0 then
                T.flyVel = T.flyVel:Lerp(want, 1 - math.exp(-dt / prof[2]))
            else
                T.flyVel = want
            end
            if T.flyVel.Magnitude > 0.05 then
                local step = T.flyVel * dt
                if vehicle then
                    local piv = vehicle:GetPivot()
                    local rot
                    if S.vehAlign then
                        local dir = flatDir(T.flyVel)
                        if dir.Magnitude > 0 then
                            rot = piv.Rotation:Lerp(CFrame.lookAt(Vector3.zero, dir), math.min(1, dt * 6))
                        end
                    end
                    moveVehicle(piv.Position + step, rot)
                    if S.vehStab then
                        for _, p in ipairs(vehRoots) do p.AssemblyAngularVelocity = Vector3.zero end
                    end
                else
                    local r = hrp()
                    if r then
                        r.CFrame = r.CFrame + step
                        r.AssemblyLinearVelocity = Vector3.zero
                    end
                end
            end
        end
    else
        T.flyVel = Vector3.zero
    end

    -- spin fly'dan bağımsız
    if S.spin and vehicle then
        vehicle:PivotTo(vehicle:GetPivot() * CFrame.Angles(0, (S.spinPower / 100) * dt, 0))
        zeroVel()
    end
end

---------------------------------------------------------------- 16. GÖRSEL
local crosshair

local function applyFullbright(on)
    if on then
        Lighting.Ambient = Color3.fromRGB(178, 178, 178)
        Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
        Lighting.Brightness = 2
    else
        Lighting.Ambient = ORIG_LIGHT.Ambient
        Lighting.OutdoorAmbient = ORIG_LIGHT.OutdoorAmbient
        Lighting.Brightness = ORIG_LIGHT.Brightness
    end
end

local function applyFov()
    local c = cam()
    if not c then return end
    c.FieldOfView = S.infZoom and 25 or S.fov
end

local function espFor(pl)
    local e = espCache[pl]
    local ch = pl.Character
    local head = ch and (ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart"))
    if not head then return end
    if not e then e = {}; espCache[pl] = e end
    if S.espHl and not e.hl then
        local hl = Instance.new("Highlight")
        hl.Name = "RIPX_HL"
        hl.FillColor = COL.ACC
        hl.FillTransparency = 0.6
        hl.OutlineColor = COL.W
        hl.Adornee = ch
        hl.Parent = GUI
        e.hl = hl
    end
    if (S.espTag or S.espDist) and not e.tag then
        local bb = Instance.new("BillboardGui")
        bb.Name = "RIPX_TAG"
        bb.Size = UDim2.fromOffset(160, 34)
        bb.StudsOffset = Vector3.new(0, 2.6, 0)
        bb.AlwaysOnTop = true
        bb.Adornee = head
        bb.Parent = GUI
        local tl = Instance.new("TextLabel", bb)
        tl.Size = UDim2.new(1, 0, 1, 0)
        tl.BackgroundTransparency = 1
        tl.Font = Enum.Font.GothamBold
        tl.TextColor3 = COL.W
        tl.TextSize = 12
        tl.TextStrokeTransparency = 0.4
        e.tag, e.tagLbl, e.tagAdornee = bb, tl, head
    end
    if e.hl then e.hl.Adornee = ch end
    if e.tag then
        if e.tagAdornee ~= head then e.tagAdornee = head; e.tag.Adornee = head end
        local parts = {}
        if S.espTag then table.insert(parts, pl.Name) end
        if S.espDist then
            local r = hrp()
            if r then table.insert(parts, math.floor((head.Position - r.Position).Magnitude) .. "m") end
        end
        e.tagLbl.Text = table.concat(parts, " ")
    end
end

local function espClean(pl)
    local e = espCache[pl]
    if not e then return end
    if e.hl then e.hl:Destroy() end
    if e.tag then e.tag:Destroy() end
    espCache[pl] = nil
end

local function applyEsp(on)
    if not on then
        for pl in pairs(espCache) do espClean(pl) end
        table.clear(espCache)
    end
end

local function refreshCrosshair()
    if crosshair then crosshair.Visible = S.crosshair end
end

---------------------------------------------------------------- 17. ALARM
local alarmSound
local function alarmTick()
    if not S.alarmOn or not vehicle or not mainPart then
        if alarmSound then alarmSound:Stop() end
        return
    end
    local near = nil
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and pl.Character then
            local rr = pl.Character:FindFirstChild("HumanoidRootPart")
            if rr and (rr.Position - mainPart.Position).Magnitude <= S.fireRadius then near = pl break end
        end
    end
    if near then
        if not alarmSound or not alarmSound.Parent then
            alarmSound = Instance.new("Sound", GUI)
            alarmSound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
            alarmSound.Looped = true
        end
        alarmSound.Volume = S.alarmVol / 10
        if not alarmSound.IsPlaying and S.soundOn then alarmSound:Play() end
    elseif alarmSound then
        alarmSound:Stop()
    end
end

---------------------------------------------------------------- 18. FEATURE MANAGER
local function regFeature(id, startFn, stopFn, requires)
    FEATURES[id] = { isRunning = false, start = startFn, stop = stopFn, requires = requires }
end

local function depsOk(f)
    for _, r in ipairs(f.requires or {}) do
        if r == "vehicle" and not vehicle then return false, "araç gerekli" end
        if r == "char" and not alive() then return false, "karakter gerekli" end
    end
    return true
end

-- çakışma tablosu: iki özellik aynı anda açıksa birbirini bozar
T.CONFLICTS = {
    { "fling", "fly", "Fling konumu sürekli değiştirir, Fly ezilir" },
    { "fling", "spin", "Fling ve Spin aynı araç dönüşünü kullanır" },
    { "fling", "route", "Fling rota hareketini bozar" },
    { "fling", "freecam", "Freecam sırasında fling hedefi izlenemez" },
    { "route", "fly", "Rota aktifken Fly girdileri yok sayılır" },
    { "freecam", "fly", "Freecam açıkken Fly girdileri kamerayı yönetir" },
    { "route", "freecam", "Freecam rota takibini zorlaştırır" },
}

function T.isActive(name)
    if name == "fly" then return S.fly end
    if name == "spin" then return S.spin end
    if name == "noclip" then return S.noclip end
    if name == "freecam" then return S.freecam end
    if name == "route" then return routeJob ~= nil end
    if name == "fling" then return S.flingOn or os.clock() < burstUntil end
    return false
end

function T.findConflicts(only)
    local out = {}
    for _, c in ipairs(T.CONFLICTS) do
        if (not only or only == c[1] or only == c[2]) and T.isActive(c[1]) and T.isActive(c[2]) then
            table.insert(out, string.format("%s + %s: %s", c[1], c[2], c[3]))
        end
    end
    return out
end

function T.checkConflicts(only)
    local list = T.findConflicts(only)
    for _, s in ipairs(list) do notify("Çakışma — " .. s, "warn") end
    return list
end

-- S durumunu ve toggle görünümünü gerçek durumla eşitler
setFeature = function(id, on)
    on = on and true or false
    local f = FEATURES[id]
    if not f then
        logErr("setFeature", "bilinmeyen özellik: " .. tostring(id))
        notify("Bilinmeyen özellik: " .. tostring(id), "err")
        return false
    end
    local key = FEATURE_KEY[id]
    local function sync(v)
        if key then
            setState(key, v)
            local r = TOGGLE_RENDER[key]
            if r then pcall(r) end
        end
        if SHELL and SHELL.miniRefresh then pcall(SHELL.miniRefresh) end
    end
    if on == f.isRunning then sync(on) return true end
    if on then
        local ok, why = depsOk(f)
        if not ok then notify(id .. ": " .. why, "warn"); sync(false) return false end
    end
    local ok, err = pcall(on and f.start or f.stop)
    if not ok then
        logErr(id, err)
        pcall(on and f.stop or f.start)
        sync(f.isRunning)
        notify(id .. " başlatılamadı", "err")
        return false
    end
    f.isRunning = on
    sync(on)
    if on then T.checkConflicts(id) end
    return true
end

local function killAllFeatures(except)
    local ids = {}
    for id in pairs(FEATURES) do
        if not (except and except[id]) then table.insert(ids, id) end
    end
    for _, id in ipairs(ids) do setFeature(id, false) end
end

---------------------------------------------------------------- 19. ACİL DURDURMA
-- bildirimsiz sıfırlama (emergency ve güvenli respawn kullanır)
function T.quiesce()
    killAllFeatures({ antiafk = true, perf = true })
    for _, k in ipairs({ "fly", "noclip", "spin", "esp", "alarmOn", "freecam" }) do setState(k, false) end
    burstUntil = 0
    flingTarget = nil
    abortRoute(nil)
    table.clear(DIRS)
    JOY = Vector2.zero
    JOY_ACTIVE = false
    T.flyVel = Vector3.zero
    restorePlat()
    setVehNoCollide(false)
    restoreVel()
    flingHome = nil
    if alarmSound then alarmSound:Stop() end
    S.flingOn = false
    refreshControls()
    if SHELL and SHELL.miniRefresh then pcall(SHELL.miniRefresh) end
end

emergency = function()
    T.quiesce()
    applyFullbright(false)
    setState("fullbright", false)
    refreshControls()
    notify("ACİL DURDURMA — tüm sistemler sıfırlandı", "err")
end

---------------------------------------------------------------- 20. RESPAWN
local function onCharacter(char)
    task.wait(0.4)
    burstUntil = 0
    flingHome = nil
    origPlat = {}
    table.clear(savedVel)
    table.clear(DIRS)
    abortRoute(nil)
    T.jpApplied = false
    if T.pendingCF then
        local cf = T.pendingCF
        T.pendingCF = nil
        local r = char and char:WaitForChild("HumanoidRootPart", 5)
        if r then
            task.wait(0.25)
            r.CFrame = cf
            notify("Konuma dönüldü", "ok")
        end
        return
    end
    local r = char and char:FindFirstChild("HumanoidRootPart")
    if r and vehicle and vehicle.Parent then
        pcall(function() r.CFrame = CFrame.new(vehicle:GetPivot().Position + Vector3.new(0, 4, 0)) end)
    end
end

---------------------------------------------------------------- 21. JOYSTICK
local function buildJoystick()
    local pad = mk("Frame", {
        Size = UDim2.fromOffset(110, 110), Position = UDim2.new(0, 18, 1, -140 - SAFE_TOP),
        BackgroundTransparency = 0.6, Visible = false, ZIndex = 700,
    }, GUI)
    bindTheme(pad, "BackgroundColor3", "PANEL")
    Instance.new("UICorner", pad).CornerRadius = UDim.new(1, 0)
    local knob = mk("Frame", {
        Size = UDim2.fromOffset(46, 46), Position = UDim2.new(0.5, -23, 0.5, -23),
        BackgroundTransparency = 0.2, ZIndex = 701,
    }, pad)
    bindTheme(knob, "BackgroundColor3", "ACC")
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local function reset()
        JOY = Vector2.zero
        JOY_ACTIVE = false
        JOY_ID = nil
        knob.Position = UDim2.new(0.5, -23, 0.5, -23)
    end

    pad.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch then JOY_ID = i; JOY_ACTIVE = true end
    end)
    conn(function() return UIS.InputChanged:Connect(function(i)
        if not JOY_ACTIVE or i ~= JOY_ID then return end
        local center = pad.AbsolutePosition + pad.AbsoluteSize / 2
        local d = Vector2.new(i.Position.X, i.Position.Y) - center
        local m = math.min(d.Magnitude, pad.AbsoluteSize.X / 2)
        local n = d.Magnitude > 0 and d.Unit or Vector2.zero
        JOY = n * (m / (pad.AbsoluteSize.X / 2))
        knob.Position = UDim2.new(0.5, -23 + n.X * m, 0.5, -23 + n.Y * m)
    end) end)
    conn(function() return UIS.InputEnded:Connect(function(i)
        if i == JOY_ID then reset() end
    end) end)

    STATE_WATCHERS.fly = function(v)
        pad.Visible = (v and UIS.TouchEnabled) and true or false
        if not v then reset() end
    end
    return pad
end

---------------------------------------------------------------- 22. SELF TEST
local function selfTest()
    local results = {}
    local function check(name, cond)
        table.insert(results, (cond and "OK " or "FAIL ") .. name)
        if not cond then logErr("selftest", name) end
    end
    check("clampNum üst sınır", clampNum(9999, 0, 100) == 100)
    check("clampNum nan", clampNum(0 / 0, 5, 100) == 5)
    check("clampNum nil", clampNum(nil, 5, 100) == nil)
    check("flatDir dik", flatDir(Vector3.new(0, -1, 0)).Magnitude == 0)
    check("flatDir yatay", math.abs(flatDir(Vector3.new(0, 0, -5)).Magnitude - 1) < 1e-6)
    check("isVec3", isVec3(Vector3.one) and not isVec3(CFrame.new()))
    local down = CFrame.lookAt(Vector3.zero, Vector3.new(0, -1, 0) + Vector3.new(0, 0, -0.001))
    check("camForward aşağı bakış", camForward(down).Magnitude > 0.9)
    local saved = points
    points = { Vector3.zero, "x" }
    check("validPoints tip hatası", select(1, validPoints()) == false)
    points = {}
    check("validPoints boş", select(1, validPoints()) == false)
    points = saved
    local oldS = S.flySpeed
    setState("flySpeed", 1e9)
    check("setState sınır", S.flySpeed == LIMITS.flySpeed[2])
    setState("flySpeed", oldS)
    check("tema tablosu", THEMES[S.theme] ~= nil)
    local ok = 0
    for _, r in ipairs(results) do if r:sub(1, 2) == "OK" then ok = ok + 1 end end
    return ok, #results, results
end

---------------------------------------------------------------- 22.5 ARAÇ KUTUSU (T)
function T.t(tr, en) return S.lang == "en" and en or tr end

function T.every(name, iv)
    local now = os.clock()
    local last = T.timers[name]
    if not last then T.timers[name] = now return false end
    if now - last >= iv then T.timers[name] = now return true end
    return false
end

local function pushHist(a, v)
    a[#a + 1] = v
    if #a > 60 then table.remove(a, 1) end
end

-- ---------- performans örnekleme / grafikler / bağlantı / bellek
function T.sample()
    local now = os.clock()
    T.frames = T.frames + 1
    T.lastSample = T.lastSample or now
    T.t0 = T.t0 or now
    local el = now - T.lastSample
    if el < 1 then return end
    T.lastSample = now
    local fps = T.frames / el
    T.frames = 0
    local ping, mem, recv, send = 0, 0, 0, 0
    pcall(function() ping = Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
    pcall(function() mem = Stats:GetTotalMemoryUsageMb() end)
    pcall(function() recv = Stats.DataReceiveKbps; send = Stats.DataSendKbps end)
    pushHist(T.fpsH, fps); pushHist(T.pingH, ping); pushHist(T.memH, mem)
    T.last = { fps = fps, ping = ping, mem = mem }

    if S.lowFpsWarn and now - T.t0 > 6 and fps < S.lowFpsLimit and now - T.lastWarn > 10 then
        T.lastWarn = now
        notify(T.t("Düşük FPS: ", "Low FPS: ") .. math.floor(fps), "warn")
    end

    if SHELL and SHELL.MAIN.Visible then
        if UIREF.gFps then UIREF.gFps.set(T.fpsH, 120, string.format("%.0f", fps)) end
        if UIREF.gPing then
            local mx = 100
            for _, v in ipairs(T.pingH) do if v > mx then mx = v end end
            UIREF.gPing.set(T.pingH, mx, string.format("%.0f ms", ping))
        end
        if UIREF.mem then
            local lo, hi = mem, mem
            for _, v in ipairs(T.memH) do lo = math.min(lo, v); hi = math.max(hi, v) end
            UIREF.mem.Text = string.format("%s: %.0f MB (min %.0f / max %.0f)", T.t("İstemci belleği", "Client memory"), mem, lo, hi)
        end
        if UIREF.net then
            local st = ping < 120 and T.t("İyi", "Good") or (ping < 250 and T.t("Orta", "Fair") or T.t("Kötü", "Poor"))
            UIREF.net.Text = string.format("%s: %s | Ping %.0f ms | ↓%.0f ↑%.0f KB/s", T.t("Bağlantı", "Connection"), st, ping, recv, send)
        end
        if UIREF.res then UIREF.res.Text = T.resText() end
    end
end

function T.resText()
    local run, total, esp = 0, 0, 0
    for _, f in pairs(FEATURES) do
        total = total + 1
        if f.isRunning then run = run + 1 end
    end
    for _ in pairs(espCache) do esp = esp + 1 end
    return string.format("%s: %d | %s: %d/%d | Toast: %d | ESP: %d | UI: %d",
        T.t("Bağlantı", "Conns"), #CONNS, T.t("Modül", "Modules"), run, total, #liveToasts, esp, #SCALED + #THEMED)
end

-- ---------- performans modu
function T.perf(on)
    if on then
        if T.perfSaved then return end
        local sv = { shadows = Lighting.GlobalShadows, fx = {}, parts = {} }
        T.perfSaved = sv
        Lighting.GlobalShadows = false
        pcall(function()
            sv.q = settings().Rendering.QualityLevel
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)
        for _, e in ipairs(Lighting:GetChildren()) do
            if e:IsA("PostEffect") and e.Enabled then e.Enabled = false; table.insert(sv.fx, e) end
        end
        task.spawn(function()
            local n = 0
            for _, d in ipairs(workspace:GetDescendants()) do
                if T.perfSaved ~= sv then return end
                if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Smoke")
                    or d:IsA("Fire") or d:IsA("Sparkles") then
                    if d.Enabled then d.Enabled = false; table.insert(sv.parts, d) end
                end
                n = n + 1
                if n % 400 == 0 then task.wait() end
            end
        end)
    else
        local sv = T.perfSaved
        if not sv then return end
        T.perfSaved = nil
        Lighting.GlobalShadows = sv.shadows
        pcall(function() if sv.q then settings().Rendering.QualityLevel = sv.q end end)
        for _, e in ipairs(sv.fx) do if e.Parent then e.Enabled = true end end
        for _, d in ipairs(sv.parts) do if d.Parent then d.Enabled = true end end
    end
end

-- ---------- koordinat kaydedici / waypoint / hareket geçmişi
local function curPos()
    if vehicle and vehicle.Parent then return vehicle:GetPivot().Position end
    local r = hrp()
    return r and r.Position
end

function T.tp(pos)
    if vehicle and vehicle.Parent then
        vehicle:PivotTo(CFrame.new(pos + Vector3.new(0, 3, 0)) * vehicle:GetPivot().Rotation)
        zeroVel()
    else
        local r = hrp()
        if r then r.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)) end
    end
end

function T.refreshCoords()
    local list = UIREF.coordList
    if not (list and list.Parent) then return end
    for _, c in ipairs(list:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
    for i, c in ipairs(T.coords) do
        local p = c.pos
        W.addLine(list, string.format("%d. %s (%.0f, %.0f, %.0f)", i, c.name, p.X, p.Y, p.Z), "W", function() T.tp(p) end, i)
    end
end

function T.rebuildWp()
    if T.wp then T.wp:Destroy(); T.wp = nil end
    if not S.waypointShow then return end
    local f = Instance.new("Folder")
    f.Name = "RIPX_WP"
    f.Parent = workspace
    T.wp = f
    for _, c in ipairs(T.coords) do
        local p = Instance.new("Part")
        p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
        p.Material = Enum.Material.Neon; p.Color = COL.ACC; p.Transparency = 0.35
        p.Size = Vector3.new(0.6, 40, 0.6)
        p.CFrame = CFrame.new(c.pos + Vector3.new(0, 20, 0))
        p.Parent = f
        local bb = Instance.new("BillboardGui")
        bb.Size = UDim2.fromOffset(150, 26); bb.StudsOffset = Vector3.new(0, 22, 0)
        bb.AlwaysOnTop = true; bb.Adornee = p; bb.Parent = p
        local lb = Instance.new("TextLabel", bb)
        lb.Size = UDim2.new(1, 0, 1, 0); lb.BackgroundTransparency = 1
        lb.Font = Enum.Font.ArialBold; lb.TextSize = 13; lb.TextColor3 = Color3.new(1, 1, 1)
        lb.TextStrokeTransparency = 0.3; lb.Text = c.name
        c.label = lb
    end
end

function T.saveCoord(name)
    local base = curPos()
    if not base then notify("Konum yok", "warn") return end
    name = name or ("K" .. (#T.coords + 1))
    table.insert(T.coords, { name = name, pos = base })
    T.refreshCoords()
    T.rebuildWp()
    notify("Konum kaydedildi", "ok")
end

function T.wpLabels()
    if not T.wp then return end
    local base = curPos()
    if not base then return end
    for _, c in ipairs(T.coords) do
        if c.label and c.label.Parent then
            c.label.Text = string.format("%s %.0fm", c.name, (c.pos - base).Magnitude)
        end
    end
end

function T.histStep()
    local p = curPos()
    if not p then return end
    local last = T.hist[#T.hist]
    if last and (last.pos - p).Magnitude < 3 then return end
    table.insert(T.hist, { t = stamp(), pos = p })
    if #T.hist > 30 then table.remove(T.hist, 1) end
end

function T.refreshHist()
    local list = UIREF.histList
    if not (list and list.Parent) then return end
    for _, c in ipairs(list:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
    for i = #T.hist, math.max(1, #T.hist - 9), -1 do
        local h = T.hist[i]
        W.addLine(list, string.format("[%s] %.0f, %.0f, %.0f", h.t, h.pos.X, h.pos.Y, h.pos.Z), "W", function() T.tp(h.pos) end, #T.hist - i)
    end
end

-- ---------- bilgi paneli / görünüm / zıplama
function T.infoText()
    local r, h = hrp(), hum()
    if not (r and h) then return T.t("Karakter yok", "No character") end
    local p = r.Position
    local st = tostring(h:GetState()):gsub("Enum.HumanoidStateType.", "")
    return string.format("%s: %.0f st/s\n%s: %.0f, %.0f, %.0f\n%s: %s | HP %.0f/%.0f\n%s: %s",
        T.t("Hız", "Speed"), T.curSpeed, T.t("Konum", "Position"), p.X, p.Y, p.Z,
        T.t("Durum", "State"), st, h.Health, h.MaxHealth,
        T.t("Araç", "Vehicle"), vehicle and vehicle.Name or "—")
end

function T.appearText()
    local h = hum()
    if not h then return "—" end
    local animator = h:FindFirstChildOfClass("Animator")
    local tracks = animator and #animator:GetPlayingAnimationTracks() or 0
    local acc = 0
    for _, c in ipairs(LP.Character:GetChildren()) do if c:IsA("Accessory") then acc = acc + 1 end end
    return string.format("Rig: %s | %s: %d | %s: %d | HipHeight: %.1f",
        h.RigType.Name, T.t("Animasyon", "Animations"), tracks, T.t("Aksesuar", "Accessories"), acc, h.HipHeight)
end

function T.jumpStep()
    local h = hum()
    if not h then return end
    if S.jumpOn then
        if not T.jpApplied then T.jpOrig = h.JumpPower; T.jpOrigUse = h.UseJumpPower; T.jpApplied = true end
        h.UseJumpPower = true
        h.JumpPower = S.jumpPower
    elseif T.jpApplied then
        h.JumpPower = T.jpOrig or 50
        h.UseJumpPower = T.jpOrigUse ~= false
        T.jpApplied = false
    end
end

function T.buildHud()
    local l = Instance.new("TextLabel")
    l.Name = "SpeedHud"
    l.Size = UDim2.fromOffset(160, 24)
    l.AnchorPoint = Vector2.new(0.5, 0)
    l.Position = UDim2.new(0.5, 0, 0, 6 + SAFE_TOP)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.ArialBold
    l.TextSize = 18
    l.TextColor3 = Color3.new(1, 1, 1)
    l.TextStrokeTransparency = 0.3
    l.Visible = false
    l.ZIndex = 600
    l.Parent = GUI
    UIREF.hud = l
end

-- ---------- freecam
function T.freecamStart()
    local c = cam()
    if not c then error("kamera yok") end
    local fc = T.fc
    fc.saved = { type = c.CameraType, subj = c.CameraSubject }
    local h = hum()
    if h then fc.ws = h.WalkSpeed; h.WalkSpeed = 0 end
    local look = c.CFrame.LookVector
    fc.yaw = math.atan2(-look.X, -look.Z)
    fc.pitch = math.asin(math.clamp(look.Y, -1, 1))
    fc.pos = c.CFrame.Position
    c.CameraType = Enum.CameraType.Scriptable
    notify("Freecam açık", "ok")
end

function T.freecamStop()
    local c, fc = cam(), T.fc
    if c then
        c.CameraType = Enum.CameraType.Custom
        local h = hum()
        c.CameraSubject = (h or (fc.saved and fc.saved.subj))
    end
    local h = hum()
    if h and fc.ws then h.WalkSpeed = fc.ws end
    UIS.MouseBehavior = Enum.MouseBehavior.Default
    fc.saved, fc.ws, fc.pos = nil, nil, nil
    notify("Freecam kapalı", "info")
end

function T.freecamStep(dt)
    if not S.freecam then return end
    local c, fc = cam(), T.fc
    if not c or not fc.pos then return end
    dt = math.min(dt, 0.1)
    if c.CameraType ~= Enum.CameraType.Scriptable then c.CameraType = Enum.CameraType.Scriptable end
    if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        UIS.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
        local d = UIS:GetMouseDelta()
        fc.yaw = fc.yaw - d.X * 0.004
        fc.pitch = math.clamp(fc.pitch - d.Y * 0.004, -1.5, 1.5)
    else
        UIS.MouseBehavior = Enum.MouseBehavior.Default
    end
    local rot = CFrame.fromOrientation(fc.pitch, fc.yaw, 0)
    local v = Vector3.zero
    if DIRS.f then v += rot.LookVector end
    if DIRS.b then v -= rot.LookVector end
    if DIRS.r then v += rot.RightVector end
    if DIRS.l then v -= rot.RightVector end
    if DIRS.u then v += Vector3.yAxis end
    if DIRS.d then v -= Vector3.yAxis end
    if JOY_ACTIVE then v += rot.LookVector * (-JOY.Y) + rot.RightVector * JOY.X end
    if v.Magnitude > 0 then fc.pos = fc.pos + v.Unit * S.freecamSpeed * dt end
    c.CFrame = CFrame.new(fc.pos) * rot
    c.Focus = c.CFrame
end

function T.hookInput()
    conn(function() return RunService.RenderStepped:Connect(function(dt)
        safe("freecam", T.freecamStep, dt)
    end) end)
    conn(function() return UIS.InputChanged:Connect(function(i)
        if S.freecam and i.UserInputType == Enum.UserInputType.Touch and i ~= JOY_ID then
            T.fc.yaw = T.fc.yaw - i.Delta.X * 0.005
            T.fc.pitch = math.clamp(T.fc.pitch - i.Delta.Y * 0.005, -1.5, 1.5)
        end
    end) end)
end

-- ---------- güvenli yeniden doğma
function T.safeRespawn()
    local r, h = hrp(), hum()
    if not (r and h) then notify("Karakter hazır değil", "warn") return end
    T.pendingCF = r.CFrame
    T.quiesce()
    notify("Güvenli yeniden doğma...", "info")
    h.Health = 0
end

-- ---------- profiller
T.PORDER = { "Varsayılan", "Araç", "Yürüyüş", "Hassas", "Sinematik", "Performans" }
T.PKEYS = { "flySpeed", "vehSpeed", "vehStab", "vehAlign", "moveProfile", "fov", "perfMode" }
T.PROFILES = {
    ["Varsayılan"] = {},
    ["Araç"] = { vehSpeed = 160, vehStab = true, vehAlign = true, fov = 80 },
    ["Yürüyüş"] = { flySpeed = 70, fov = 70 },
    ["Hassas"] = { moveProfile = "hassas", flySpeed = 40, vehSpeed = 40 },
    ["Sinematik"] = { moveProfile = "sinematik", fov = 60, flySpeed = 60, vehSpeed = 60 },
    ["Performans"] = { perfMode = true, fpsShow = true },
}

function T.applyProfile(name, quiet)
    local p = T.PROFILES[name]
    if not p then notify("Profil yok: " .. tostring(name), "warn") return false end
    for _, k in ipairs(T.PKEYS) do setState(k, DEFAULTS[k]) end
    for k, v in pairs(p) do setState(k, v) end
    setState("profile", name)
    setFeature("perf", S.perfMode)
    applyFov()
    refreshControls()
    if not quiet then notify("Profil: " .. name, "ok") end
    return true
end

-- ---------- denetimler
function T.health()
    local p = {}
    if not (GUI and GUI.Parent) then table.insert(p, "GUI yok") end
    if not SHELL then table.insert(p, "SHELL yok (UI derlenmemiş)") end
    if not consoleList then table.insert(p, "konsol listesi yok") end
    for id, f in pairs(FEATURES) do
        local key = FEATURE_KEY[id]
        if key and S[key] ~= f.isRunning then table.insert(p, id .. ": durum senkron değil") end
        local ok, why = depsOk(f)
        if f.isRunning and not ok then table.insert(p, id .. ": bağımlılık eksik (" .. why .. ")") end
        if not f.start or not f.stop then table.insert(p, id .. ": modül eksik") end
    end
    if vehicle then
        if not mainPart then table.insert(p, "araç: ana parça yok") end
        if #vehParts == 0 then table.insert(p, "araç: parça listesi boş") end
        local dead = 0
        for _, x in ipairs(vehParts) do if not x.Parent then dead = dead + 1 end end
        if dead > 0 then table.insert(p, "araç: " .. dead .. " parça yok olmuş") end
    end
    if routeJob and not validRoute() then table.insert(p, "rota durumu bozuk") end
    for i, pt in ipairs(points) do
        if not isVec3(pt) then table.insert(p, "rota noktası " .. i .. " geçersiz") end
    end
    for k in pairs(DEFAULTS) do
        if S[k] == nil then table.insert(p, "eksik ayar: " .. k) end
    end
    return p
end

function T.copy(txt)
    local fn = setclipboard or toclipboard
    if type(fn) == "function" then return (pcall(fn, txt)) end
    return false
end

function T.report()
    local lines = {
        "RIPX " .. VERSION, "PlaceId: " .. tostring(game.PlaceId), "Zaman: " .. stamp(),
        "Dokunmatik: " .. tostring(IS_TOUCH), "Araç: " .. (vehicle and vehicle.Name or "yok"), "",
        "-- Özellikler --",
    }
    for id, f in pairs(FEATURES) do table.insert(lines, id .. " = " .. tostring(f.isRunning)) end
    table.insert(lines, "")
    table.insert(lines, "-- Durum denetimi --")
    local hp = T.health()
    if #hp == 0 then table.insert(lines, "sorun yok") end
    for _, s in ipairs(hp) do table.insert(lines, s) end
    table.insert(lines, "")
    table.insert(lines, "-- Hatalar (son 30) --")
    for i = 1, math.min(30, #ERRORS) do
        local e = ERRORS[i]
        table.insert(lines, string.format("[%s] %s — %s", e.t, e.src, e.msg))
    end
    return table.concat(lines, "\n")
end

T.UPDATE_URL = ""  -- örn. ham dosya adresi; içinde VERSION = "v4.1" geçmeli
function T.checkUpdate()
    if T.UPDATE_URL == "" then notify("Güncelleme adresi ayarlanmamış", "warn") return end
    task.spawn(function()
        local ok, body = pcall(function() return game:HttpGet(T.UPDATE_URL) end)
        if not ok or type(body) ~= "string" then notify("Güncelleme kontrolü başarısız", "err") return end
        local latest = body:match('VERSION%s*=%s*"(v[%d%.]+)"') or body:match("^%s*(v[%d%.]+)")
        if not latest then notify("Sürüm okunamadı", "warn") return end
        if latest ~= VERSION then notify("Yeni sürüm: " .. latest .. " (şu an " .. VERSION .. ")", "warn")
        else notify("Sürüm güncel", "ok") end
    end)
end

function T.cleanup()
    local n = 0
    for _, c in ipairs(GUI:GetChildren()) do
        if (c.Name == "RIPX_HL" or c.Name == "RIPX_TAG") and (not c.Adornee or not c.Adornee.Parent) then
            c:Destroy(); n = n + 1
        elseif c:IsA("Sound") and c ~= alarmSound and not c.IsPlaying then
            c:Destroy(); n = n + 1
        end
    end
    for pl in pairs(espCache) do
        if not pl.Parent then espClean(pl) end
    end
    pruneList(SCALED); pruneList(THEMED); pruneList(REPAINT); pruneList(LANG_ITEMS); pruneList(SEARCH)
    notify("Temizlik tamam", "ok")
    return n
end

function T.moduleLines()
    local out = {}
    for _, id in ipairs(T.MODULES) do
        local f = FEATURES[id]
        if f then
            local ok, why = depsOk(f)
            table.insert(out, string.format("%s %s — %s", f.isRunning and "●" or "○", id,
                f.isRunning and T.t("çalışıyor", "running") or (ok and T.t("durdu", "stopped") or why)))
        end
    end
    return out
end
T.MODULES = { "fly", "noclip", "spin", "fling", "freecam", "esp", "alarm", "perf", "antiafk" }

-- ---------- komut konsolu
function T.out(msg)
    pushConsole({ t = stamp(), src = "cmd", msg = tostring(msg) })
end

local function flag(a, cur)
    a = a and a:lower()
    if a == "on" or a == "1" or a == "aç" or a == "ac" or a == "true" then return true end
    if a == "off" or a == "0" or a == "kapat" or a == "false" then return false end
    return not cur
end

local function findPlayer(part)
    part = (part or ""):lower()
    if part == "" then return nil end
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and (pl.Name:lower():find(part, 1, true) or pl.DisplayName:lower():find(part, 1, true)) then return pl end
    end
end

local function numArg(a, name)
    local n = tonumber(a)
    if not n then T.out(name .. ": " .. T.t("sayı gerekli", "number required")) end
    return n
end

T.CMDS = {
    help = { "komut listesi", function()
        local n = {}
        for k in pairs(T.CMDS) do n[#n + 1] = k end
        table.sort(n)
        T.out(table.concat(n, ", "))
    end },
    fly = { "fly [on|off]", function(a) setFeature("fly", flag(a[1], S.fly)) end },
    noclip = { "noclip [on|off]", function(a) setFeature("noclip", flag(a[1], S.noclip)) end },
    spin = { "spin [on|off]", function(a) setFeature("spin", flag(a[1], S.spin)) end },
    freecam = { "freecam [on|off]", function(a) setFeature("freecam", flag(a[1], S.freecam)) end },
    perf = { "perf [on|off]", function(a) setFeature("perf", flag(a[1], S.perfMode)) end },
    esp = { "esp [on|off]", function(a) setFeature("esp", flag(a[1], S.esp)) end },
    alarm = { "alarm [on|off]", function(a) setFeature("alarm", flag(a[1], S.alarmOn)) end },
    fling = { "fling [burst|loop|stop|next|prev|clear|<oyuncu>]", function(a)
        local sub = (a[1] or "burst"):lower()
        if sub == "burst" then startFling()
        elseif sub == "loop" then setFeature("fling", flag(a[2], S.flingOn))
        elseif sub == "stop" then setFeature("fling", false); stopFling()
        elseif sub == "next" then cycleTarget(1)
        elseif sub == "prev" then cycleTarget(-1)
        elseif sub == "clear" then flingTarget = nil; T.out("hedef temizlendi")
        else
            local pl = findPlayer(sub)
            if pl then flingTarget = pl; T.out("hedef: " .. pl.Name) else T.out("oyuncu yok") end
        end
    end },
    speed = { "speed <n>", function(a) local n = numArg(a[1], "speed"); if n then setState("flySpeed", n); refreshControls() end end },
    vspeed = { "vspeed <n>", function(a) local n = numArg(a[1], "vspeed"); if n then setState("vehSpeed", n); refreshControls() end end },
    fov = { "fov <n>", function(a) local n = numArg(a[1], "fov"); if n then setState("fov", n); applyFov(); refreshControls() end end },
    jump = { "jump <n|off>", function(a)
        if a[1] == "off" then setState("jumpOn", false) else
            local n = numArg(a[1], "jump")
            if n then setState("jumpPower", n); setState("jumpOn", true) end
        end
        refreshControls()
    end },
    tp = { "tp <x> <y> <z>", function(a)
        local x, y, z = tonumber(a[1]), tonumber(a[2]), tonumber(a[3])
        if x and y and z then T.tp(Vector3.new(x, y, z)) else T.out("tp <x> <y> <z>") end
    end },
    goto = { "goto <oyuncu>", function(a)
        local pl = findPlayer(a[1])
        local r = pl and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
        if r then T.tp(r.Position) else T.out("oyuncu yok") end
    end },
    wp = { "wp [isim]", function(a) T.saveCoord(a[1]) end },
    wps = { "kayıtlı konumlar", function()
        for i, c in ipairs(T.coords) do T.out(string.format("%d. %s (%.0f, %.0f, %.0f)", i, c.name, c.pos.X, c.pos.Y, c.pos.Z)) end
        if #T.coords == 0 then T.out("kayıt yok") end
    end },
    tpwp = { "tpwp <n>", function(a)
        local c = T.coords[tonumber(a[1]) or 0]
        if c then T.tp(c.pos) else T.out("geçersiz numara") end
    end },
    wpdel = { "wpdel <n>", function(a)
        local i = tonumber(a[1]) or 0
        if T.coords[i] then table.remove(T.coords, i); T.refreshCoords(); T.rebuildWp() else T.out("geçersiz numara") end
    end },
    profile = { "profile <ad>", function(a)
        local want = (a[1] or ""):lower()
        for _, n in ipairs(T.PORDER) do if n:lower() == want then T.applyProfile(n) return end end
        T.out("profiller: " .. table.concat(T.PORDER, ", "))
    end },
    theme = { "theme klasik|varsayilan|gece|kontrast|ozel", function(a)
        if THEMES[a[1] or ""] then setState("theme", a[1]); refreshControls() else T.out("geçersiz tema") end
    end },
    lang = { "lang tr|en", function(a)
        if a[1] == "tr" or a[1] == "en" then setState("lang", a[1]); refreshControls() else T.out("lang tr|en") end
    end },
    scale = { "scale <0.7-1.3>", function(a) local n = numArg(a[1], "scale"); if n then setState("uiScale", n); refreshControls() end end },
    emergency = { "acil durdur", function() emergency() end },
    respawn = { "güvenli yeniden doğma", function() T.safeRespawn() end },
    clear = { "konsolu temizle", function()
        if consoleList then for _, c in ipairs(consoleList:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end end
    end },
    status = { "modül durumu", function() for _, l in ipairs(T.moduleLines()) do T.out(l) end end },
    check = { "durum denetimi", function()
        local p = T.health()
        if #p == 0 then T.out("sorun yok") end
        for _, s in ipairs(p) do T.out("! " .. s) end
    end },
    conflicts = { "çakışma denetimi", function()
        local p = T.findConflicts()
        if #p == 0 then T.out("çakışma yok") end
        for _, s in ipairs(p) do T.out("! " .. s) end
    end },
    update = { "güncelleme kontrolü", function() T.checkUpdate() end },
    report = { "hata raporu", function() T.doReport() end },
    lock = { "lock [on|off]", function(a) setState("menuLock", flag(a[1], S.menuLock)); refreshControls() end },
    mini = { "mini [on|off]", function(a) setState("miniMenu", flag(a[1], S.miniMenu)); refreshControls() end },
    cleanup = { "otomatik temizlik", function() T.cleanup() end },
}

function T.run(text)
    local parts = {}
    for w in tostring(text):gmatch("%S+") do parts[#parts + 1] = w end
    if #parts == 0 then return end
    local name = table.remove(parts, 1):lower()
    local c = T.CMDS[name]
    if not c then T.out("? " .. name .. " (help)") return end
    T.out("> " .. text)
    safe("cmd:" .. name, c[2], parts)
end

function T.doReport()
    local txt = T.report()
    if UIREF.report then UIREF.report.Text = txt end
    if T.copy(txt) then notify("Rapor panoya kopyalandı", "ok")
    else notify("Rapor hazır (aşağıdan kopyala)", "info") end
end

-- ---------- sekme düzenleyici
function T.refreshTabEditor()
    local list = UIREF.tabList
    if not (list and list.Parent and SHELL) then return end
    for _, c in ipairs(list:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
    for i, n in ipairs(SHELL.getOrder()) do
        local mark = (n == T.selTab) and "▶ " or " "
        W.addLine(list, mark .. L(SHELL.tabLabels[n] or n), "W", function()
            T.selTab = n
            T.refreshTabEditor()
        end, i)
    end
end

-- ---------- bildirim merkezi
T.nN = 0
notifPush = function(rec)
    local list = UIREF.notifList
    if not (list and list.Parent) then return end
    T.nN = T.nN + 1
    local col = (rec.kind == "err" and "ACC") or (rec.kind == "ok" and "OK") or (rec.kind == "warn" and "WARN") or "INFO"
    W.addLine(list, string.format("[%s] %s", rec.t, rec.msg), col, nil, -T.nN)
    local kids = list:GetChildren()
    if #kids > 130 then
        for _, k in ipairs(kids) do
            if k:IsA("TextLabel") then k:Destroy() break end
        end
    end
end

-- ---------- her kare / yavaş döngü
function T.extraStep(dt)
    T.sample()

    local now = os.clock()
    local pos = curPos()
    if pos and T.lastPos and T.lastT then
        local d = now - T.lastT
        if d > 0 then T.curSpeed = T.curSpeed + ((pos - T.lastPos).Magnitude / d - T.curSpeed) * 0.3 end
    end
    T.lastPos, T.lastT = pos, now

    -- sürekli fling: otomatik hedef değişimi
    if S.flingOn and S.flingAuto and now >= T.autoNext then
        T.autoNext = now + math.max(0.4, S.flingDur)
        cycleTarget(1, true)
    end

    if S.jumpOn or T.jpApplied then
        if T.every("jump", 0.25) then T.jumpStep() end
    end

    if T.every("hist", 1) then T.histStep() end

    if S.autoProfile and T.every("auto", 0.5) then
        local want = vehicle and "Araç" or "Yürüyüş"
        if T.autoLast ~= want then T.autoLast = want; T.applyProfile(want, true) end
    end

    if T.every("ui", 0.25) then
        if UIREF.hud then
            UIREF.hud.Visible = S.hudSpeed
            if S.hudSpeed then UIREF.hud.Text = string.format("%.0f st/s", T.curSpeed) end
        end
        if SHELL then
            if SHELL.mini then SHELL.mini.Visible = S.miniMenu end
            if SHELL.MAIN.Visible then
                if UIREF.info then UIREF.info.Text = T.infoText() end
                if UIREF.appear then UIREF.appear.Text = T.appearText() end
                if UIREF.vehLbl then UIREF.vehLbl.Text = T.t("Araç: ", "Vehicle: ") .. (vehicle and vehicle.Name or "—") end
                if UIREF.tgtLbl then UIREF.tgtLbl.Text = T.t("Hedef: ", "Target: ") .. (flingTarget and flingTarget.Name or "—") end
                if UIREF.profLbl then UIREF.profLbl.Text = T.t("Profil: ", "Profile: ") .. tostring(S.profile) end
            end
            pcall(SHELL.miniRefresh)
        end
    end
    if T.every("wp", 0.5) then T.wpLabels() end
    if T.every("hist2", 2) and SHELL and SHELL.MAIN.Visible then T.refreshHist() end
    if T.every("clean", 90) then T.cleanup() end
end

---------------------------------------------------------------- 23. CONFIG
local function configSnapshot()
    local t = { _ver = CONFIG_VER }
    for k, v in pairs(S) do
        if not TRANSIENT[k] then t[k] = v end
    end
    local b = {}
    for a, key in pairs(BINDS) do b[a] = key.Name end
    t._binds = b
    t._tabs = SHELL and SHELL.getOrder() or {}
    local cs = {}
    for _, c in ipairs(T.coords) do cs[#cs + 1] = { n = c.name, x = c.pos.X, y = c.pos.Y, z = c.pos.Z } end
    t._coords = cs
    t._pp = T.placeProfiles
    return t
end

local function syncAll()
    applyTheme(S.theme)
    applyScale()
    applyLang()
    applyFov()
    applyFullbright(S.fullbright)
    refreshCrosshair()
    applyEsp(false)
    for id, key in pairs(FEATURE_KEY) do setFeature(id, S[key]) end
    for _, r in pairs(W_KB_RENDER) do pcall(r) end
    T.rebuildWp()
    T.refreshCoords()
    T.refreshTabEditor()
    refreshControls()
end

local function mergeConfig(data)
    if type(data) ~= "table" then return false, "kök tablo değil" end
    if data._ver and tonumber(data._ver) ~= CONFIG_VER then
        notify("Config sürümü " .. tostring(data._ver) .. " -> " .. CONFIG_VER, "warn")
    end
    local applied = 0
    for k, def in pairs(DEFAULTS) do
        local v = data[k]
        if not TRANSIENT[k] and v ~= nil and type(v) == type(def) then
            setState(k, v)
            applied = applied + 1
        end
    end
    if type(data._binds) == "table" then
        for a, name in pairs(data._binds) do
            if type(name) == "string" then
                local ok, kc = pcall(function() return Enum.KeyCode:FromName(name) end)
                if ok and kc then BINDS[a] = kc end
            end
        end
    end
    if type(data._tabs) == "table" and SHELL then SHELL.setOrder(data._tabs) end
    if type(data._coords) == "table" then
        table.clear(T.coords)
        for _, c in ipairs(data._coords) do
            if type(c) == "table" and tonumber(c.x) and tonumber(c.y) and tonumber(c.z) then
                table.insert(T.coords, { name = tostring(c.n or "K"), pos = Vector3.new(c.x, c.y, c.z) })
            end
        end
    end
    if type(data._pp) == "table" then T.placeProfiles = data._pp end
    return true, applied
end

local function saveConfig()
    if type(writefile) ~= "function" then notify("writefile yok", "err") return end
    local ok, err = pcall(function() writefile(CONFIG_FILE, Http:JSONEncode(configSnapshot())) end)
    if ok then notify("Config kaydedildi", "ok") else logErr("saveConfig", err) notify("Kayıt hatası", "err") end
end

local function loadConfig()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return false end
    local okF, exists = pcall(isfile, CONFIG_FILE)
    if not okF or not exists then return false end
    local ok, raw = pcall(readfile, CONFIG_FILE)
    if not ok or not raw then notify("Config okunamadı", "err") return false end
    local dok, data = pcall(function() return Http:JSONDecode(raw) end)
    if not dok then
        notify("Config bozuk, varsayılana dönülüyor", "err")
        resetConfig()
        return false
    end
    local mok, res = mergeConfig(data)
    if not mok then resetConfig() return false end
    syncAll()
    notify("Config yüklendi (" .. tostring(res) .. " alan)", "ok")
    return true
end

resetConfig = function()
    for k, v in pairs(DEFAULTS) do setState(k, v) end
    defaultBinds()
    syncAll()
    notify("Varsayılanlara dönüldü", "info")
end

---------------------------------------------------------------- 24. UI DERLEME
local function buildUI()
    SHELL = buildShell()
    local P = {}
    for _, d in ipairs({
        { "Ana", "Ana" }, { "Hareket", "Hareket" }, { "Fling", "Fling" }, { "Rota", "Rota" },
        { "Arac", "Araç" }, { "Karakter", "Karakter" }, { "Gorsel", "Görsel" }, { "Perf", "Performans" },
        { "Sistem", "Sistem" }, { "Modul", "Modül" }, { "Bildirim", "Bildirim" }, { "Ayarlar", "Ayarlar" },
    }) do P[d[1]] = SHELL.addTab(d[1], d[2]) end

    -- ANA
    currentPage = P.Ana
    W.header("DURUM")
    UIREF.vehLbl = W.label("Araç: —", "G")
    UIREF.tgtLbl = W.label("Hedef: —", "G")
    UIREF.profLbl = W.label("Profil: ", "G")
    W.button("Hedef Seç (en yakın)", pickTarget)
    W.button("ACİL DURDURMA", function() emergency() end)
    W.header("HIZLI")
    W.toggle("fly", "Fly", function(v) setFeature("fly", v) end)
    W.toggle("noclip", "Noclip", function(v) setFeature("noclip", v) end)
    W.toggle("spin", "Spin", function(v) setFeature("spin", v) end)
    W.toggle("flingOn", "Sürekli fling", function(v) setFeature("fling", v) end)
    W.toggle("freecam", "Freecam", function(v) setFeature("freecam", v) end)
    W.toggle("antiAfk", "Anti-AFK", function(v) setFeature("antiafk", v) end)
    W.header("PROFİL")
    W.select("profile", "Profil", T.PORDER, function(v) T.applyProfile(v) end)
    W.toggle("autoProfile", "Otomatik profil")
    W.button("Bu oyun için kaydet", function()
        T.placeProfiles[tostring(game.PlaceId)] = S.profile
        notify("Profil bu oyuna bağlandı: " .. tostring(S.profile), "ok")
    end)

    -- HAREKET
    currentPage = P.Hareket
    W.header("HIZ")
    W.slider("flySpeed", "Karakter hızı", 5)
    W.slider("vehSpeed", "Araç hızı", 5)
    W.toggle("vehStab", "Araç stabilizasyonu")
    W.toggle("vehAlign", "Araç yönü takip")
    W.slider("spinPower", "Spin gücü", 25)
    W.header("HAREKET PROFİLİ")
    W.select("moveProfile", "Hareket profili", { "normal", "hassas", "sinematik" })
    W.header("ZIPLAMA")
    W.toggle("jumpOn", "Zıplama kontrolü")
    W.slider("jumpPower", "Zıplama gücü", 5)
    W.header("KAMERA")
    W.slider("freecamSpeed", "Freecam hızı", 5)
    W.header("ROTA")
    W.slider("dwell", "Nokta bekleme", 0.1)
    W.label("Rota aktifken manuel hareket devre dışı kalır.", "WARN")

    -- FLING
    currentPage = P.Fling
    W.header("MOD")
    W.select("flingMode", "Fling modu", { "vehicle", "char" })
    W.header("GÜÇ")
    W.slider("flingPower", "Güç", 25)
    W.button("Düşük güç", function() setState("flingPower", 400); refreshControls() end)
    W.button("Orta güç", function() setState("flingPower", 900); refreshControls() end)
    W.button("Yüksek güç", function() setState("flingPower", 1800); refreshControls() end)
    W.slider("flingDur", "Süre", 0.1)
    W.slider("flingOffset", "Sapma", 0.5)
    W.toggle("flingRamp", "Rampa (yumuşak başlangıç)")
    W.toggle("flingReturn", "Bitince geri dön")
    W.header("HEDEF")
    W.toggle("flingAuto", "Otomatik hedef değiştir")
    W.toggle("clickFling", "Tıklayarak hedef seç")
    W.button("Önceki Hedef", function() cycleTarget(-1) end)
    W.button("Sonraki Hedef", function() cycleTarget(1) end)
    W.button("En Yakın Hedef", pickTarget)
    W.button("Hedefi Temizle", function() flingTarget = nil end)
    W.header("KONTROL")
    W.toggle("flingOn", "Sürekli fling", function(v) setFeature("fling", v) end)
    W.button("Fling Başlat", function() startFling() end)
    W.button("Fling Durdur", function() setFeature("fling", false); stopFling() end)

    -- ROTA
    currentPage = P.Rota
    W.header("NOKTALAR")
    local listLbl = W.label("Kayıtlı nokta: 0", "W")
    local function updPts() listLbl.Text = L("Kayıtlı nokta: ") .. #points end
    W.button("Mevcut Konumu Ekle", function()
        local base = curPos()
        if not base then notify("Konum yok", "warn") return end
        table.insert(points, base)
        updPts()
        notify("Nokta eklendi (" .. #points .. ")", "ok")
    end)
    W.button("Koordinatları Rotaya Aktar", function()
        for _, c in ipairs(T.coords) do table.insert(points, c.pos) end
        updPts()
    end)
    W.button("Son Noktayı Sil", function() table.remove(points); updPts() end)
    W.button("Listeyi Temizle", function() table.clear(points); updPts(); abortRoute(nil) end)
    W.button("Rotayı Başlat", function() startRoute(false) end)
    W.button("Döngülü Başlat", function() startRoute(true) end)
    W.button("Rotayı Durdur", function() abortRoute("manuel") end)

    -- ARAÇ
    currentPage = P.Arac
    W.header("ARAÇ")
    W.button("Aracı Buraya Getir", function()
        if not vehicle then notify("Araç yok", "warn") return end
        local r = hrp()
        if r then vehicle:PivotTo(CFrame.new(r.Position + Vector3.new(0, 3, 0))); zeroVel() end
    end)
    W.button("Parça Listesini Yenile", function()
        refreshVehParts()
        notify("Parça listesi yenilendi (" .. #vehParts .. ")", "info")
    end)
    W.header("ALARM")
    W.toggle("alarmOn", "Yakınlık alarmı", function(v) setFeature("alarm", v) end)
    W.slider("alarmVol", "Ses", 0.5)
    W.slider("fireRadius", "Yarıçap", 5)

    -- KARAKTER
    currentPage = P.Karakter
    W.header("BİLGİ")
    UIREF.info = W.label("—", "W")
    UIREF.appear = W.label("—", "G")
    W.toggle("hudSpeed", "Hız göstergesi (ekran)")
    W.header("KOORDİNATLAR")
    UIREF.coordList = W.area(120)
    W.button("Konumu Kaydet", function() T.saveCoord() end)
    W.button("Son Konumu Sil", function() table.remove(T.coords); T.refreshCoords(); T.rebuildWp() end)
    W.button("Tüm Konumları Sil", function() table.clear(T.coords); T.refreshCoords(); T.rebuildWp() end)
    W.toggle("waypointShow", "Waypoint işaretleri")
    W.header("GEÇMİŞ")
    UIREF.histList = W.area(120)
    W.button("Geçmişi Yenile", T.refreshHist)
    W.button("Güvenli Yeniden Doğma", T.safeRespawn)

    -- GÖRSEL
    currentPage = P.Gorsel
    W.header("GÖRÜŞ")
    W.toggle("fullbright", "Fullbright")
    W.toggle("crosshair", "Crosshair")
    W.toggle("infZoom", "InfZoom")
    W.slider("fov", "FOV", 1)
    W.header("ESP")
    W.toggle("esp", "ESP", function(v) setFeature("esp", v) end)
    W.toggle("espHl", "Highlight")
    W.toggle("espTag", "İsim")
    W.toggle("espDist", "Mesafe")

    -- PERFORMANS
    currentPage = P.Perf
    W.header("GRAFİKLER")
    UIREF.gFps = W.graph("FPS", "OK")
    UIREF.gPing = W.graph("Ping", "INFO")
    W.header("BELLEK")
    UIREF.mem = W.label("—", "W")
    W.header("BAĞLANTI")
    UIREF.net = W.label("—", "W")
    W.header("KAYNAK")
    UIREF.res = W.label("—", "G")
    W.header("PERFORMANS MODU")
    W.toggle("perfMode", "Performans modu", function(v) setFeature("perf", v) end)
    W.toggle("lowFpsWarn", "Düşük FPS uyarısı")
    W.slider("lowFpsLimit", "Uyarı sınırı", 1)
    W.header("TELEMETRİ")
    W.toggle("fpsShow", "FPS")
    W.toggle("pingShow", "Ping")

    -- SİSTEM
    currentPage = P.Sistem
    W.header("KONSOL")
    local cWrap = mk("Frame", { Size = UDim2.new(1, 0, 0, 180), BackgroundTransparency = 1 })
    consoleList = mk("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0), ScrollBarThickness = 2, AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0), BorderSizePixel = 0,
    }, cWrap)
    bindTheme(consoleList, "BackgroundColor3", "PANEL")
    stroke(consoleList)
    local cl2 = Instance.new("UIListLayout", consoleList)
    cl2.Padding = UDim.new(0, 2); cl2.SortOrder = Enum.SortOrder.LayoutOrder
    for i = #ERRORS, 1, -1 do pushConsole(ERRORS[i]) end
    reg(cWrap, "")
    W.header("KOMUT")
    local cmdBox
    cmdBox = W.input("Komut yaz (help)", function(txt)
        T.run(txt)
        cmdBox.Text = ""
    end)
    W.header("ARAÇLAR")
    W.button("Konsolu Temizle", function() T.CMDS.clear[2]() end)
    W.button("Self-Test Çalıştır", function()
        local ok, total, res = selfTest()
        for _, r in ipairs(res) do pushConsole({ t = stamp(), src = "test", msg = r }) end
        notify(string.format("Test: %d/%d", ok, total), ok == total and "ok" or "err")
    end)
    W.button("Durum Denetimi", function()
        local p = T.health()
        if #p == 0 then notify("Sorun bulunamadı", "ok") end
        for _, s in ipairs(p) do pushConsole({ t = stamp(), src = "health", msg = s }) end
        if #p > 0 then notify(#p .. " sorun — konsola bak", "warn") end
    end)
    W.button("Çakışma Denetimi", function()
        local p = T.findConflicts()
        if #p == 0 then notify("Çakışma yok", "ok") end
        for _, s in ipairs(p) do pushConsole({ t = stamp(), src = "conflict", msg = s }) end
    end)
    W.button("Otomatik Temizlik", function() T.cleanup() end)
    W.button("Güncellemeyi Kontrol Et", T.checkUpdate)
    W.header("RAPOR")
    W.button("Hata Raporu Oluştur", T.doReport)
    UIREF.report = W.input("Rapor burada görünür (kopyalanamazsa elle seç)", nil, 120)

    -- MODÜL
    currentPage = P.Modul
    W.header("MODÜLLER")
    local modLbl = W.label("—", "G")
    for _, id in ipairs(T.MODULES) do
        local key = FEATURE_KEY[id]
        local names = { fly = "Fly", noclip = "Noclip", spin = "Spin", fling = "Sürekli fling", freecam = "Freecam",
            esp = "ESP", alarm = "Yakınlık alarmı", perf = "Performans modu", antiafk = "Anti-AFK" }
        W.toggle(key, names[id], function(v) setFeature(id, v) end)
    end
    W.button("Modül Durumunu Yaz", function()
        local lines = T.moduleLines()
        modLbl.Text = table.concat(lines, "\n")
        for _, l in ipairs(lines) do pushConsole({ t = stamp(), src = "modül", msg = l }) end
    end)
    W.button("Hepsini Kapat", function() killAllFeatures({ antiafk = true }); refreshControls() end)

    -- BİLDİRİM
    currentPage = P.Bildirim
    W.header("BİLDİRİMLER")
    UIREF.notifList = W.area(300)
    for i = #NOTIFS, 1, -1 do notifPush(NOTIFS[i]) end
    W.button("Bildirimleri Temizle", function()
        table.clear(NOTIFS)
        for _, c in ipairs(UIREF.notifList:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end
    end)

    -- AYARLAR
    currentPage = P.Ayarlar
    W.header("ARAYÜZ")
    W.slider("uiScale", "Ölçek", 0.05)
    W.button("Otomatik Ölçek", function()
        local c = cam()
        local w = c and c.ViewportSize.X or 800
        setState("uiScale", w < 700 and 0.8 or (w < 1200 and 0.9 or 1))
        refreshControls()
    end)
    W.slider("uiTransp", "Saydamlık", 0.05)
    W.slider("uiAnim", "Animasyon süresi", 0.02)
    W.slider("uiCorner", "Köşe yuvarlaklığı", 0.1)
    W.header("TEMA")
    W.select("theme", "Tema", { "klasik", "varsayilan", "gece", "kontrast", "ozel" })
    W.slider("accHue", "Özel tema rengi", 0.02)
    W.select("lang", "Dil", { "tr", "en" })
    W.toggle("soundOn", "Ses efektleri")
    W.header("GÜVENLİK")
    W.toggle("menuLock", "Menü kilidi")
    W.toggle("miniMenu", "Mini menü")
    W.header("SEKME DÜZENİ")
    UIREF.tabList = W.area(130)
    W.button("Sekmeyi Yukarı", function() if T.selTab then SHELL.moveTab(T.selTab, -1); T.refreshTabEditor() end end)
    W.button("Sekmeyi Aşağı", function() if T.selTab then SHELL.moveTab(T.selTab, 1); T.refreshTabEditor() end end)
    W.header("TUŞLAR")
    for _, a in ipairs({ "fly", "noclip", "spin", "fling", "flingLoop", "freecam", "emergency", "menu", "target", "nextTarget", "route" }) do
        W.keybind(a, ACTION_LABELS[a])
    end
    W.header("CONFIG")
    W.button("Kaydet", saveConfig)
    W.button("Yükle", function() if not loadConfig() then notify("Yüklenecek config yok", "warn") end end)
    W.button("Varsayılanlara Dön", function() resetConfig() end)
    W.label("Config: " .. CONFIG_FILE .. " (v" .. CONFIG_VER .. ")", "G")

    T.refreshTabEditor()
    T.refreshCoords()
    SHELL.openPage("Ana")
    currentPage = nil
end

---------------------------------------------------------------- 25. ÖZELLİKLER
local afkConn

regFeature("fly", function()
    if not alive() then error("karakter yok") end
    T.flyVel = Vector3.zero
    notify("Fly açık", "ok")
end, function()
    notify("Fly kapalı", "info")
end, { "char" })

regFeature("noclip", function() end, function() end)

regFeature("spin", function() end, function() end, { "vehicle" })

regFeature("antiafk", function()
    if afkConn then afkConn:Disconnect() end
    afkConn = LP.Idled:Connect(function()
        pcall(function()
            local VU = game:GetService("VirtualUser")
            VU:CaptureController()
            VU:ClickButton2(Vector2.zero)
        end)
    end)
end, function()
    if afkConn then afkConn:Disconnect(); afkConn = nil end
end)

regFeature("esp", function() end, function() applyEsp(false) end)

regFeature("alarm", function() end, function()
    if alarmSound then alarmSound:Stop() end
end, { "vehicle" })

regFeature("fling", function()
    if not alive() then error("karakter yok") end
    if S.flingMode == "vehicle" and not vehicle then error("araç gerekli") end
    if S.flingReturn and not flingHome then saveHome() end
    saveVel()
    T.flingT0 = os.clock()
    T.autoNext = os.clock() + S.flingDur
    S.flingOn = true
    if not flingTarget then flingTarget = nearestPlayer() end
    notify(flingTarget and ("Fling -> " .. flingTarget.Name) or "Fling (hedefsiz)", "ok")
end, function()
    S.flingOn = false
    stopFling()
end, { "char" })

regFeature("freecam", function() T.freecamStart() end, function() T.freecamStop() end)

regFeature("perf", function() T.perf(true); notify("Performans modu açık", "ok") end,
    function() T.perf(false); notify("Performans modu kapalı", "info") end)

---------------------------------------------------------------- 26. ANA DÖNGÜ
local alarmAcc, espAcc, vehAcc = 0, 0, 0
local wasFling = false

local function mainStep(dt)
    dt = math.min(dt or 0, 1 / 20)

    vehAcc = vehAcc + dt
    if vehAcc >= 0.1 then
        vehAcc = 0
        detectVehicle()
    end

    if flingTarget and (not flingTarget.Parent or not flingTarget.Character) then flingTarget = nil end

    local activeFling = S.flingOn or os.clock() < burstUntil
    if activeFling then
        wasFling = true
        if S.flingReturn and not flingHome then saveHome() end
        flingTick()
    else
        if burstUntil ~= 0 and os.clock() >= burstUntil then
            burstUntil = 0
            stopFling()
        end
        if wasFling then
            wasFling = false
            -- karakter modunda fling sonrası kalan hızı temizle
            local r = hrp()
            if r and not vehicle then
                r.AssemblyLinearVelocity = Vector3.zero
                r.AssemblyAngularVelocity = Vector3.zero
            end
        end
        moveTick(dt)
    end

    -- araç çarpışması: noclip/fly/fling'den herhangi biri istiyorsa kapalı
    if vehicle then
        setVehNoCollide(S.noclip or S.fly or activeFling)
    end

    if S.esp then
        espAcc = espAcc + dt
        if espAcc >= 0.25 then
            espAcc = 0
            for _, pl in ipairs(Players:GetPlayers()) do
                if pl ~= LP then espFor(pl) end
            end
        end
    end

    if S.alarmOn then
        alarmAcc = alarmAcc + dt
        if alarmAcc >= 0.5 then alarmAcc = 0; alarmTick() end
    end

    T.extraStep(dt)
end

conn(function() return RunService.Heartbeat:Connect(function(dt)
    safe("loop", mainStep, dt)
end) end)

-- karakter noclip (humanoid parçaları her kare geri açtığı için Stepped'de)
conn(function() return RunService.Stepped:Connect(function()
    if (S.noclip or S.fly) and not vehicle then
        local c = LP.Character
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end
    end
end) end)

---------------------------------------------------------------- 27. GİRDİ / KAMERA
conn(function() return UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    local k = i.KeyCode
    if k == Enum.KeyCode.W then DIRS.f = true
    elseif k == Enum.KeyCode.S then DIRS.b = true
    elseif k == Enum.KeyCode.A then DIRS.l = true
    elseif k == Enum.KeyCode.D then DIRS.r = true
    elseif k == Enum.KeyCode.Space then DIRS.u = true
    elseif k == Enum.KeyCode.LeftControl then DIRS.d = true
    elseif k == Enum.KeyCode.Escape then
        if SHELL and SHELL.MAIN.Visible then SHELL.toggleMenu() end
    end
    if S.clickFling and i.UserInputType == Enum.UserInputType.MouseButton1 then
        local c = cam()
        if c then
            local m = UIS:GetMouseLocation()
            local ray = c:ViewportPointToRay(m.X, m.Y)
            local rp = RaycastParams.new()
            rp.FilterType = Enum.RaycastFilterType.Exclude
            local ex = { GUI }
            if LP.Character then table.insert(ex, LP.Character) end
            rp.FilterDescendantsInstances = ex
            local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, rp)
            if hit and hit.Instance then
                local mdl = hit.Instance:FindFirstAncestorOfClass("Model")
                local pl = mdl and Players:GetPlayerFromCharacter(mdl)
                if pl and pl ~= LP then flingTarget = pl; notify("Hedef: " .. pl.Name, "ok") end
            end
        end
    end
end) end)

conn(function() return UIS.InputEnded:Connect(function(i)
    local k = i.KeyCode
    if k == Enum.KeyCode.W then DIRS.f = false
    elseif k == Enum.KeyCode.S then DIRS.b = false
    elseif k == Enum.KeyCode.A then DIRS.l = false
    elseif k == Enum.KeyCode.D then DIRS.r = false
    elseif k == Enum.KeyCode.Space then DIRS.u = false
    elseif k == Enum.KeyCode.LeftControl then DIRS.d = false
    end
end) end)

conn(function() return workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(applyFov) end)
conn(function() return UIS:GetPropertyChangedSignal("KeyboardEnabled"):Connect(function()
    refreshEnv(); applyScale()
end) end)
conn(function() return LP.CharacterAdded:Connect(onCharacter) end)
conn(function() return Players.PlayerRemoving:Connect(espClean) end)
conn(function() return game:GetService("GuiService").MenuOpened:Connect(function() table.clear(DIRS) end) end)

-- kamera her karede tazelensin diye FOV'u da döngüde koru
conn(function() return RunService.RenderStepped:Connect(function()
    local c = cam()
    if c then
        local want = S.infZoom and 25 or S.fov
        if c.FieldOfView ~= want then c.FieldOfView = want end
    end
end) end)

---------------------------------------------------------------- 28. BAŞLATMA
do
    defaultBinds()
    refreshEnv()
    applyTheme(S.theme)
    applyScale()

    local uiOk, uiErr = pcall(buildUI)
    if not uiOk then
        GUI_OK = false
        logErr("buildUI", uiErr)
    end

    local joystickOk, joystickErr = pcall(buildJoystick)
    if not joystickOk then logErr("joystick", joystickErr) end

    local xh = Instance.new("Frame", GUI)
    xh.Name = "Crosshair"
    xh.Size = UDim2.fromOffset(6, 6)
    xh.Position = UDim2.new(0.5, -3, 0.5, -3)
    xh.BackgroundColor3 = Color3.new(1, 1, 1)
    xh.BorderSizePixel = 0
    xh.Visible = false
    xh.ZIndex = 600
    Instance.new("UICorner", xh).CornerRadius = UDim.new(1, 0)
    crosshair = xh

    pcall(T.buildHud)
    T.hookInput()

    STATE_WATCHERS.crosshair = refreshCrosshair
    STATE_WATCHERS.uiTransp = function(v)
        if SHELL then SHELL.MAIN.BackgroundTransparency = v end
    end
    STATE_WATCHERS.theme = applyTheme
    STATE_WATCHERS.accHue = function() if S.theme == "ozel" then applyTheme("ozel") end end
    STATE_WATCHERS.uiScale = applyScale
    STATE_WATCHERS.uiCorner = applyScale
    STATE_WATCHERS.fov = applyFov
    STATE_WATCHERS.infZoom = applyFov
    STATE_WATCHERS.fullbright = applyFullbright
    STATE_WATCHERS.waypointShow = function() T.rebuildWp() end
    STATE_WATCHERS.lang = function()
        applyLang()
        refreshControls()
        T.refreshTabEditor()
        if SHELL and SHELL.doSearch then SHELL.doSearch() end
    end
    STATE_WATCHERS.espHl = function() if S.esp then applyEsp(false) end end
    STATE_WATCHERS.espTag = STATE_WATCHERS.espHl
    STATE_WATCHERS.espDist = STATE_WATCHERS.espHl

    KB_HANDLERS.menu = function() if SHELL then SHELL.toggleMenu() end end
    KB_HANDLERS.emergency = function() emergency() end
    KB_HANDLERS.target = pickTarget
    KB_HANDLERS.nextTarget = function() cycleTarget(1) end
    KB_HANDLERS.fling = function() startFling() end
    KB_HANDLERS.flingLoop = function() setFeature("fling", not S.flingOn) end
    KB_HANDLERS.fly = function() setFeature("fly", not S.fly) end
    KB_HANDLERS.noclip = function() setFeature("noclip", not S.noclip) end
    KB_HANDLERS.spin = function() setFeature("spin", not S.spin) end
    KB_HANDLERS.freecam = function() setFeature("freecam", not S.freecam) end
    KB_HANDLERS.route = function() if routeJob then abortRoute("manuel") else startRoute(false) end end

    safe("loadConfig", loadConfig)

    -- bu oyuna bağlı profil
    local pp = T.placeProfiles[tostring(game.PlaceId)]
    if pp and T.PROFILES[pp] then T.applyProfile(pp, true) end

    if S.antiAfk then setFeature("antiafk", true) end
    if S.fly then setFeature("fly", true) end
    if S.noclip then setFeature("noclip", true) end
    if S.esp then setFeature("esp", true) end
    if S.alarmOn then setFeature("alarm", true) end
    if S.perfMode then setFeature("perf", true) end
    if S.freecam then setState("freecam", false) end
    T.rebuildWp()
    applyFov()
    applyLang()

    notify("RIP X " .. VERSION .. " yüklendi", "ok")
    if not GUI_OK then notify("UI derlemesi kısmen başarısız — Sistem > Konsol", "err") end
end

---------------------------------------------------------------- 29. TEMİZLİK
_G.RIPX_CLEANUP = function()
    pcall(killAllFeatures)
    pcall(function() abortRoute(nil) end)
    pcall(function() setVehNoCollide(false) end)
    pcall(restorePlat)
    pcall(function() applyEsp(false) end)
    pcall(function() applyFullbright(false) end)
    pcall(function() T.perf(false) end)
    pcall(function() if T.wp then T.wp:Destroy() end end)
    pcall(function() UIS.MouseBehavior = Enum.MouseBehavior.Default end)
    pcall(function()
        local c = cam()
        if c and c.CameraType == Enum.CameraType.Scriptable then c.CameraType = Enum.CameraType.Custom end
    end)
    for _, c in ipairs(vehWatchers) do pcall(function() c:Disconnect() end) end
    if afkConn then pcall(function() afkConn:Disconnect() end) end
    disconnectAll()
    if GUI then pcall(function() GUI:Destroy() end) end
end
