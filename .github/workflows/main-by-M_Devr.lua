--[[
================================================================================
  NEON UI FRAMEWORK  ::  Advanced Futuristic Neon Interface  ::  v2.6.0
================================================================================
  Arquivo único (LocalScript) — Roblox / Luau
  Tema padrão: Cyber Neon  |  Título padrão: titlemodify

  COMO USAR
  ----------
  1. No Roblox Studio, crie um LocalScript dentro de StarterPlayer > StarterPlayerScripts
     (ou StarterGui) e cole TODO o conteúdo deste arquivo.
  2. Pressione Play. A tela de carregamento aparece e depois o dashboard.
  3. Para personalizar, edite apenas a seção 1 (CONFIG) e, se quiser, os temas
     da seção 4 (THEME SYSTEM). Todo o resto se adapta automaticamente.

  ORGANIZAÇÃO DO ARQUIVO (17 seções)
  ----------------------------------
   1. CONFIGURATION .......... configuração central (título, tema, loading, abas...)
   2. SERVICES ............... serviços do Roblox
   3. GLOBAL VARIABLES ....... estado, registros e referências da interface
   4. THEME SYSTEM ........... paletas, SetTheme() e vínculos de cor
   5. UTILITY FUNCTIONS ...... funções auxiliares (New, Connect, grid responsivo...)
   6. ANIMATION ENGINE ....... tweens, animadores numéricos, loop ambiente e efeitos
   7. COMPONENT LIBRARY ...... CreateButton, CreateCard, CreateSlider, etc.
   8. LOADING SCREEN ......... tela de carregamento simulada em 6 estágios
   9. MAIN DASHBOARD ......... estrutura principal (header, busca, conteúdo)
  10. SIDEBAR ................ navegação lateral com 5 abas
  11. TAB SYSTEM ............. troca de abas com transições e criação preguiçosa
  12. TAB CONTENT ............ conteúdo funcional de cada aba (Tab1 ... Tab5)
  13. MARKDOWN RENDERER ...... parser Markdown leve baseado em RichText
  14. NOTIFICATION SYSTEM .... notificações animadas (Notify)
  15. SETTINGS SYSTEM ........ configurações funcionais + restaurar padrões
  16. CLEANUP SYSTEM ......... encerramento seguro (tweens, conexões, GUI)
  17. INITIALIZATION ......... inicialização, layout responsivo e API pública

  OBSERVAÇÃO IMPORTANTE SOBRE O CARREGAMENTO
  ------------------------------------------
  O carregamento é uma SIMULAÇÃO VISUAL. O script não carrega recursos externos
  nem sistemas indisponíveis: ele apenas anima a barra, as porcentagens e as
  dicas enquanto a interface real já foi construída na memória.
================================================================================
]]

--================================================================================
-- 1. CONFIGURATION  (CONFIGURAÇÃO CENTRAL)
--================================================================================
--[[
  Tudo o que você precisa para personalizar o framework está aqui.

  • TROCAR O TÍTULO PRINCIPAL:
      Title = "Meu Painel Neon"
    (o cabeçalho do dashboard é atualizado automaticamente; em tempo de
     execução use NeonUI.SetTitle("Meu Painel Neon")).

  • TROCAR O TEMA:
      Theme = "Cyber Neon" | "Arctic Blue" | "Crimson Cyber"
    ou, em tempo de execução:  NeonUI.SetTheme("Crimson Cyber")

  • RENOMEAR AS ABAS:
      Tabs[1].Name = "Início"   (o Id deve continuar "Tab1" para manter o conteúdo)

  • ADICIONAR UMA "Tab6":
      1) Adicione uma entrada em CONFIG.Tabs:
           { Id = "Tab6", Name = "Tab6", Icon = "dot", Build = "MinhaTab6" }
      2) Registre o construtor de conteúdo (seção 12):
           Builders.MinhaTab6 = function(page) ... end
      Pronto: a sidebar, o layout e a troca de abas cuidam do resto.

  • ALTERAR DURAÇÕES DO LOADING:
      Loading.Stages[i].Duration = segundos
      Loading.MinimumDuration / MaximumDuration = limites globais (5s .. 12s).
      A soma das durações dos estágios é ajustada proporcionalmente para caber
      dentro de [MinimumDuration, MaximumDuration].

  • DESLIGAR O LOADING:
      Loading.Enabled = false

  • BUSCA / SIDEBAR / MOBILE:
      Interface.ShowSearch, Interface.ShowSidebar, Interface.MobileSupport
]]

local CONFIG = {
    -- Título exibido no cabeçalho do dashboard.
    Title = "titlemodify",
    -- Subtítulo técnico exibido abaixo do título (decoração HUD).
    Subtitle = "NEON UI FRAMEWORK // PAINEL DE CONTROLE",
    -- Versão exibida em microtextos decorativos.
    Version = "2.6.0",
    -- Tema inicial: "Cyber Neon", "Arctic Blue" ou "Crimson Cyber".
    Theme = "Cyber Neon",

    ----------------------------------------------------------------------------
    -- TELA DE CARREGAMENTO (seção 8)
    ----------------------------------------------------------------------------
    Loading = {
        Enabled = true,              -- false = pula o loading e abre o dashboard
        MinimumDuration = 5,         -- duração mínima total (segundos)
        MaximumDuration = 12,        -- duração máxima total (segundos)
        ShowPercentage = true,       -- mostra "72%" ao lado da barra
        ShowTips = true,             -- mostra a caixa de dicas rotativas
        TipInterval = 2.4,           -- tempo (s) entre trocas de dica
        HoldOnComplete = 0.9,        -- pausa (s) em "Loaded Successfully"
        Title = "Loading...",        -- título no chip acima do painel
        SuccessText = "Loaded Successfully", -- texto ao atingir 100%
        -- Dicas rotativas (adicione/remova à vontade).
        Tips = {
            "DICA: USE OS ATALHOS PARA NAVEGAR MAIS RÁPIDO.",
            "DICA: PERSONALIZE O TEMA NA ABA DE CONFIGURAÇÕES.",
            "DICA: TODOS OS COMPONENTES SÃO REUTILIZÁVEIS.",
            "DICA: ATIVE OU DESATIVE ANIMAÇÕES A QUALQUER MOMENTO.",
        },
        -- Estágios da simulação de carregamento. Cada um tem duração própria.
        -- (Os nomes segue o padrão solicitado; traduza se preferir.)
        Stages = {
            { Name = "Initializing Interface...",      Duration = 1.0 },
            { Name = "Loading Visual Components...",   Duration = 1.4 },
            { Name = "Preparing Dashboard...",         Duration = 1.2 },
            { Name = "Initializing Animations...",     Duration = 1.0 },
            { Name = "Loading UI Elements...",         Duration = 1.2 },
            { Name = "Finalizing Interface...",        Duration = 0.8 },
        },
    },

    ----------------------------------------------------------------------------
    -- ANIMAÇÕES (seção 6 e 15)
    ----------------------------------------------------------------------------
    Animations = {
        Enabled = true,   -- liga/desliga todas as animações (tweens viram cortes secos)
        Speed = 1,        -- multiplicador de velocidade (2 = 2x mais rápido)
        Glow = true,      -- efeitos de brilho neon (auras, pulsos, faíscas)
        Particles = true, -- partículas holográficas de fundo
    },

    ----------------------------------------------------------------------------
    -- INTERFACE (seção 9 e 10)
    ----------------------------------------------------------------------------
    Interface = {
        ShowSearch = true,                    -- campo de busca no canto superior direito
        ShowSidebar = true,                   -- barra lateral de navegação
        MobileSupport = true,                 -- adapta o layout para telas pequenas
        SearchPlaceholder = "SEARCH...",      -- texto do campo de busca
        SearchHint = "Pesquisar...",          -- dica usada no retorno da busca
        -- Larguras/limites do dashboard (em pixels, em telas largas).
        MaxWidth = 1520,
        MaxHeight = 920,
        SidebarWidth = 224,                   -- largura da sidebar em modo wide
        SidebarCompactWidth = 72,             -- largura da sidebar em modo compact
        MobileBarHeight = 66,                 -- altura da barra inferior em mobile
    },

    ----------------------------------------------------------------------------
    -- APARÊNCIA AJUSTÁVEL (seção 15 — pode ser alterada em tempo real)
    ----------------------------------------------------------------------------
    Settings = {
        PanelTransparency = 0.12, -- 0 = painéis opacos, 0.6 = bem translúcidos
        GlowIntensity = 1.0,      -- 0 = sem brilho, 2 = brilho máximo
    },

    ----------------------------------------------------------------------------
    -- MARCA / LOGO DA SIDEBAR
    ----------------------------------------------------------------------------
    Sidebar = {
        LogoText = "GUI",     -- texto ao lado do ícone da marca
        LogoIcon = "diamond", -- ícone procedural (veja CreateIcon na seção 7)
    },

    ----------------------------------------------------------------------------
    -- ABAS DA SIDEBAR (exatamente 5 por padrão)
    ----------------------------------------------------------------------------
    -- Id   : identificador interno (usado por Builders e por SelectTab)
    -- Name : texto exibido na sidebar (renomeie livremente)
    -- Icon : "dashboard" | "components" | "typography" | "slides" | "settings"
    --        ou uma imagem: "rbxassetid://123456"
    -- Build: nome do construtor registrado em Builders (seção 12)
    Tabs = {
        { Id = "Tab1", Name = "Tab1", Icon = "dashboard",  Build = "Dashboard"  },
        { Id = "Tab2", Name = "Tab2", Icon = "components", Build = "Components" },
        { Id = "Tab3", Name = "Tab3", Icon = "typography", Build = "Typography" },
        { Id = "Tab4", Name = "Tab4", Icon = "slides",     Build = "Slides"     },
        { Id = "Tab5", Name = "Tab5", Icon = "settings",   Build = "Settings"   },
    },

    ----------------------------------------------------------------------------
    -- NOTIFICAÇÕES (seção 14)
    ----------------------------------------------------------------------------
    Notifications = {
        MaxVisible = 5,       -- máximo de notificações simultâneas
        DefaultDuration = 4,  -- duração padrão em segundos
        Width = 332,          -- largura do cartão
        Height = 86,          -- altura do cartão
        Gap = 10,             -- espaçamento entre cartões
    },

    ----------------------------------------------------------------------------
    -- PARTÍCULAS HOLOGRÁFICAS DE FUNDO
    ----------------------------------------------------------------------------
    Particles = {
        Count = 22,         -- quantidade de partículas (performance: 12 .. 30)
        Speed = 1,          -- multiplicador de velocidade
        Size = 3,           -- tamanho base em pixels
    },

    -- Sombras/auras: padding (px) e transparência base das auras de brilho.
    Glow = {
        PanelPadding = 7,
        PanelTransparency = 0.86,
    },
}

-- Cópia profunda simples (usada por "Restaurar padrões" na seção 15).
local function DeepCopy(value)
    if type(value) ~= "table" then
        return value
    end
    local copy = {}
    for k, v in pairs(value) do
        copy[k] = DeepCopy(v)
    end
    return copy
end

-- Valores padrão de fábrica para restauração (snapshot feito na inicialização).
local FACTORY_DEFAULTS = {
    Theme = CONFIG.Theme,
    Animations = DeepCopy(CONFIG.Animations),
    Settings = DeepCopy(CONFIG.Settings),
}

--================================================================================
-- 2. SERVICES  (SERVIÇOS DO ROBLOX)
--================================================================================
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer and LocalPlayer:WaitForChild("PlayerGui")

--[[
  TextService é usado para medir textos e dimensionar chips com precisão
  (por exemplo, o chip "Loading..." da tela de carregamento e o título HUD).
]]
local function MeasureText(text, fontSize, fontEnum)
    local ok, size = pcall(function()
        return TextService:GetTextSize(text, fontSize, fontEnum, Vector2.new(10000, 10000))
    end)
    if ok and size then
        return size
    end
    -- Fallback aproximado caso o TextService falhe.
    return Vector2.new(#tostring(text) * fontSize * 0.56, fontSize + 4)
end

--================================================================================
-- 3. GLOBAL VARIABLES  (VARIÁVEIS GLOBAIS, REGISTROS E REFERÊNCIAS)
--================================================================================
-- Encaminhamentos (funções definidas em seções posteriores e usadas antes).
local Notify                 -- seção 14
local RenderMarkdown         -- seção 13
local CloseAllDropdowns      -- seção 7
local UpdateLayout           -- seção 9
local RefreshLook            -- seção 15
local SelectTab              -- seção 11
local BuildTabView           -- seção 11
local PlayDashboardEntrance  -- seção 9
local DestroyUI              -- seção 16

-- Estado geral da aplicação.
local State = {
    Alive = true,        -- false após DestroyUI()
    Loaded = false,      -- true quando o carregamento terminou
    Loading = false,     -- true enquanto a tela de carregamento está ativa
    Ready = false,       -- true quando o dashboard já está visível
    LayoutMode = "wide", -- "wide" | "compact" | "mobile"
    Viewport = Vector2.new(1280, 720),
    ActiveTab = nil,     -- Id da aba selecionada
    LastNotificationCount = 0,
}

-- Registros de limpeza e vínculos dinâmicos.
local Connections = {}      -- todas as RBXScriptConnections criadas por Connect()
local ActiveTweens = {}     -- tweens em andamento (para Cancel no cleanup)
local ActiveAnimators = {}  -- animadores numéricos ativos (Heartbeat)
local ThemeBindings = {}    -- { instance, prop, key } — cores ligadas ao tema
local ThemeUpdaters = {}    -- funções chamadas em SetTheme()
local PanelRegistry = {}    -- painéis afetados por "transparência dos painéis"
local GlowRegistry = {}     -- brilhos afetados por "intensidade do brilho"
local LayoutListeners = {}  -- callbacks chamados quando o layout muda de modo
local AmbientUpdaters = {}  -- funções(dt, t) do loop ambiente (seção 6)
local Builders = {}         -- construtores de conteúdo das abas (seção 12)
local TabControls = {}      -- controles das abas da sidebar (Id -> controle)
local TabViews = {}         -- views de conteúdo criadas (Id -> Table)
local CleanupCallbacks = {} -- funções extras chamadas em DestroyUI()

-- Referências principais da interface (preenchidas nas seções 8 a 11).
local Gui                -- ScreenGui raiz
local RootLayer          -- Frame raiz (fundo + dashboard + loading + overlay)
local BackgroundLayer    -- camada de fundo (gradiente, grid, partículas)
local ParticleLayer      -- camada de partículas holográficas
local OverlayLayer       -- camada de overlays (dropdowns)
local NotificationLayer  -- camada de notificações (dentro do dashboard)
local Dashboard          -- CanvasGroup principal
local DashboardScale     -- UIScale do dashboard
local Header             -- cabeçalho
local HeaderTitle        -- TextLabel do título
local HeaderSubtitle     -- TextLabel do subtítulo
local SearchBox          -- controle do campo de busca
local Sidebar            -- barra lateral
local SidebarTabs        -- contêiner dos botões de aba
local ContentArea        -- área de conteúdo das abas
local LoadingRoot        -- tela de carregamento
local ScanLine           -- linha de varredura do dashboard

--================================================================================
-- 4. THEME SYSTEM  (SISTEMA DE TEMAS)
--================================================================================
--[[
  Todas as cores vivem AQUI. Nenhum componente usa cor fixa: os componentes
  chamam BindTheme(instancia, "Propriedade", "ChaveDoTema") e o SetTheme()
  atualiza tudo automaticamente, sem recriar o dashboard.

  COMO CRIAR UM NOVO TEMA
  -----------------------
  1. Copie o bloco de "Cyber Neon" dentro de Themes.
  2. Dê um nome novo, por exemplo ["Sunset Neon"] = { ... }.
  3. Ajuste as 18 chaves de cor (todas obrigatórias).
  4. Use CONFIG.Theme = "Sunset Neon" ou NeonUI.SetTheme("Sunset Neon").
  O dropdown de temas da aba Configurações é gerado a partir de GetThemeNames().
]]

-- Converte "#RRGGBB" em Color3.
local function Hex(hex)
    hex = string.gsub(tostring(hex), "#", "")
    local r = tonumber(string.sub(hex, 1, 2), 16) or 255
    local g = tonumber(string.sub(hex, 3, 4), 16) or 255
    local b = tonumber(string.sub(hex, 5, 6), 16) or 255
    return Color3.fromRGB(r, g, b)
end

-- Mistura duas Color3 (t = 0 retorna a, t = 1 retorna b).
local function Mix(a, b, t)
    t = math.clamp(t or 0.5, 0, 1)
    return Color3.new(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t)
end

-- Paletas centralizadas. Chaves usadas pelo framework:
-- Background, Background2, Panel, PanelHighlight, Elevated, Primary, Secondary,
-- Electric, Deep, Accent, Text, TextSecondary, TextMuted, Border, Success,
-- Warning, Error, Info.
local Themes = {
    ["Cyber Neon"] = {
        Background    = Hex("#060B16"),
        Background2   = Hex("#091323"),
        Panel         = Hex("#0B1525"),
        PanelHighlight= Hex("#111F33"),
        Elevated      = Hex("#17263B"),
        Primary       = Hex("#00E5FF"),
        Secondary     = Hex("#00BFD6"),
        Electric      = Hex("#168BFF"),
        Deep          = Hex("#174B89"),
        Accent        = Hex("#FF2D75"),
        Text          = Hex("#E6F7FF"),
        TextSecondary = Hex("#8195AA"),
        TextMuted     = Hex("#52677F"),
        Border        = Hex("#263C52"),
        Success       = Hex("#20E69A"),
        Warning       = Hex("#FFAA45"),
        Error         = Hex("#FF4565"),
        Info          = Hex("#38BDF8"),
    },
    ["Arctic Blue"] = {
        Background    = Hex("#050D1A"),
        Background2   = Hex("#08182B"),
        Panel         = Hex("#0B1D33"),
        PanelHighlight= Hex("#12294A"),
        Elevated      = Hex("#1A3A61"),
        Primary       = Hex("#7FE3FF"),
        Secondary     = Hex("#38B6E8"),
        Electric      = Hex("#2F7BFF"),
        Deep          = Hex("#1B4C8C"),
        Accent        = Hex("#9BD7FF"),
        Text          = Hex("#F0F9FF"),
        TextSecondary = Hex("#8FB0CC"),
        TextMuted     = Hex("#5C7C99"),
        Border        = Hex("#2A4A6B"),
        Success       = Hex("#34E3B0"),
        Warning       = Hex("#FFC266"),
        Error         = Hex("#FF5D7A"),
        Info          = Hex("#67C7FF"),
    },
    ["Crimson Cyber"] = {
        Background    = Hex("#0D0609"),
        Background2   = Hex("#14090E"),
        Panel         = Hex("#170B12"),
        PanelHighlight= Hex("#241019"),
        Elevated      = Hex("#301624"),
        Primary       = Hex("#FF3B6B"),
        Secondary     = Hex("#E0245A"),
        Electric      = Hex("#FF6B3D"),
        Deep          = Hex("#7A1F3D"),
        Accent        = Hex("#FFB020"),
        Text          = Hex("#FFE9EF"),
        TextSecondary = Hex("#C79BA9"),
        TextMuted     = Hex("#8A6270"),
        Border        = Hex("#4A2333"),
        Success       = Hex("#2BE6A0"),
        Warning       = Hex("#FFB347"),
        Error         = Hex("#FF4D6D"),
        Info          = Hex("#FF7A9C"),
    },
}

local CurrentThemeName = Themes[CONFIG.Theme] and CONFIG.Theme or "Cyber Neon"
local CurrentTheme = Themes[CurrentThemeName]

-- Retorna a Color3 atual de uma chave do tema ativo.
-- Exemplo: T("Primary") -> Color3 do ciano neon (ou da cor do tema atual).
local function T(key)
    return CurrentTheme[key] or Color3.new(1, 1, 1)
end

-- Lista ordenada com os nomes dos temas (usada pelo dropdown da Tab5).
local function GetThemeNames()
    local names = {}
    for name in pairs(Themes) do
        table.insert(names, name)
    end
    table.sort(names)
    return names
end

--[[
  BindTheme(instancia, propriedade, chaveDoTema)
  Liga uma propriedade de cor ao tema atual. Exemplo:
      BindTheme(label, "TextColor3", "Primary")
      BindTheme(frame, "BackgroundColor3", "Panel")
  A cor é aplicada imediatamente e reaplicada em toda troca de tema.
]]
local function BindTheme(instance, prop, key)
    table.insert(ThemeBindings, { instance = instance, prop = prop, key = key })
    instance[prop] = T(key)
end

--[[
  AddThemeUpdater(funcao)
  Registra uma função chamada sempre que o tema mudar. Use quando a cor
  depende de lógica extra (gradientes, estados de hover, marcadores, etc.).
      AddThemeUpdater(function() grad.Color = ColorSequence.new(T("Primary"), T("Accent")) end)
]]
local function AddThemeUpdater(fn)
    table.insert(ThemeUpdaters, fn)
end

--[[
  SetTheme(themeName) -> boolean
  Troca o tema de TODA a interface sem recriar o dashboard:
    1. Atualiza todos os vínculos criados com BindTheme.
    2. Reexecuta os atualizadores (gradientes, ícones, gráficos...).
    3. Atualiza o registro PanelRegistry? Não é necessário (transparências).
  Retorna true se o tema existir, false caso contrário.
]]
local function SetTheme(themeName)
    if not Themes[themeName] then
        warn("[NeonUI] Tema inexistente: " .. tostring(themeName))
        return false
    end
    CurrentThemeName = themeName
    CurrentTheme = Themes[themeName]
    CONFIG.Theme = themeName

    for _, binding in ipairs(ThemeBindings) do
        binding.instance[binding.prop] = T(binding.key)
    end
    for _, update in ipairs(ThemeUpdaters) do
        local ok, err = pcall(update, themeName)
        if not ok then
            warn("[NeonUI] Erro em atualizador de tema: " .. tostring(err))
        end
    end
    return true
end

-- Retorna o nome do tema ativo.
local function GetTheme()
    return CurrentThemeName
end

--================================================================================
-- 5. UTILITY FUNCTIONS  (FUNÇÕES AUXILIARES)
--================================================================================
local function Clamp(v, minV, maxV)
    return math.clamp(v, minV, maxV)
end

local function Lerp(a, b, t)
    return a + (b - a) * t
end

local function Round(v)
    return math.floor(v + 0.5)
end

-- Formata inteiros com separador de milhar brasileiro: 1284 -> "1.284".
local function FormatInt(n)
    local s = tostring(math.floor(n + 0.5))
    local formatted = s
    while true do
        local k
        formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1.%2")
        if k == 0 then
            break
        end
    end
    return formatted
end

-- Formata porcentagem: FormatPct(72.4, 0) -> "72%".
local function FormatPct(v, decimals)
    local fmt = "%." .. tostring(decimals or 0) .. "f%%"
    return string.format(fmt, v)
end

--[[
  Connect(signal, fn) -> RBXScriptConnection
  Único ponto de criação de conexões de eventos. Tudo é guardado em Connections
  para ser desconectado no DestroyUI() — evita vazamentos de memória.
]]
local function Connect(signal, fn)
    local conn = signal:Connect(fn)
    table.insert(Connections, conn)
    return conn
end

--[[
  New(className, props, children) -> Instance
  Fábrica de instâncias. "Parent" é aplicado por último (para evitar layout
  desnecessário) e "children" é uma lista opcional de filhos já criados.
      New("Frame", { Name = "Caixa", Size = UDim2.fromScale(1, 1), Parent = pai })
]]
local function New(className, props, children)
    local inst = Instance.new(className)
    if props then
        for k, v in pairs(props) do
            if k ~= "Parent" then
                inst[k] = v
            end
        end
    end
    if children then
        for _, child in ipairs(children) do
            child.Parent = inst
        end
    end
    if props and props.Parent then
        inst.Parent = props.Parent
    end
    return inst
end

-- Adiciona UICorner e retorna o objeto criado.
local function AddCorner(inst, radius)
    return New("UICorner", { CornerRadius = UDim.new(0, radius or 8), Parent = inst })
end

-- Adiciona UIPadding e retorna o objeto criado.
local function AddPadding(inst, top, right, bottom, left)
    right = right or top
    bottom = bottom or top
    left = left or top
    return New("UIPadding", {
        PaddingTop = UDim.new(0, top),
        PaddingRight = UDim.new(0, right),
        PaddingBottom = UDim.new(0, bottom),
        PaddingLeft = UDim.new(0, left),
        Parent = inst,
    })
end

--[[
  StyleStroke(parent, colorKey, thickness, transparency, opts) -> UIStroke
  Cria um UIStroke com cor ligada ao tema. Se opts.Glow for true, o stroke é
  registrado em GlowRegistry (controlado por CONFIG.Animations.Glow e
  CONFIG.Settings.GlowIntensity). Retorna o UIStroke.
      -- Exemplo: borda ciano de 1.5px com brilho moderado
      StyleStroke(panel, "Primary", 1.5, 0.35, { Glow = true })
]]
local function StyleStroke(parent, colorKey, thickness, transparency, opts)
    opts = opts or {}
    local stroke = New("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        LineJoinMode = Enum.LineJoinMode.Round,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        Parent = parent,
    })
    BindTheme(stroke, "Color", colorKey or "Border")
    if opts.Glow then
        table.insert(GlowRegistry, {
            stroke = stroke,
            baseTransparency = transparency or 0,
            baseThickness = thickness or 1,
        })
    end
    return stroke
end

--[[
  ApplyGradient(inst, keyA, keyB, rotation, transparencySequence) -> UIGradient
  Cria/atualiza um UIGradient cujas cores acompanham o tema. O frame dono do
  gradiente deve ter BackgroundColor3 = branco puro para não tingir as cores.
  "transparencySequence" é opcional (NumberSequence) para efeito de fade.
]]
local function ApplyGradient(inst, keyA, keyB, rotation, transparencySequence)
    local grad = inst:FindFirstChildOfClass("UIGradient")
    if not grad then
        grad = New("UIGradient", { Parent = inst })
    end
    inst.BackgroundColor3 = Color3.new(1, 1, 1)
    grad.Rotation = rotation or 0
    if transparencySequence then
        grad.Transparency = transparencySequence
    end
    local function update()
        grad.Color = ColorSequence.new(T(keyA), T(keyB))
    end
    update()
    AddThemeUpdater(update)
    return grad
end

--[[
  RegisterPanel(frame, baseTransparency) -> frame
  Registra um painel para participar do ajuste global de transparência
  (CONFIG.Settings.PanelTransparency). O valor final é:
      transparência = baseTransparency + CONFIG.Settings.PanelTransparency
  (limitado entre 0 e 1). O RefreshLook() (seção 15) aplica em todos.
]]
local function RegisterPanel(frame, baseTransparency)
    table.insert(PanelRegistry, { frame = frame, base = baseTransparency or 0 })
    return frame
end

--[[
  AttachAura(target, colorKey, padding, baseTransparency, thickness) -> Frame?
  Cria uma "aura" de brilho atrás de um frame (irmão com ZIndex menor, mesma
  geometria + padding). É a forma de simular glow externo no Roblox, já que
  apenas um UIStroke é renderizado por objeto.
  Requisitos: target já deve ter Parent; funciona melhor com AnchorPoint 0.5,0.5.
  A aura acompanha Size/Position do alvo e é destruída junto com ele.
]]
local function AttachAura(target, colorKey, padding, baseTransparency, thickness)
    local parent = target.Parent
    if not parent then
        return nil
    end
    padding = padding or CONFIG.Glow.PanelPadding
    baseTransparency = baseTransparency or CONFIG.Glow.PanelTransparency
    local ap = target.AnchorPoint

    local aura = New("Frame", {
        Name = "Aura_" .. tostring(target.Name),
        BackgroundTransparency = 1,
        AnchorPoint = ap,
        Position = target.Position + UDim2.fromOffset(padding * (2 * ap.X - 1), padding * (2 * ap.Y - 1)),
        Size = target.Size + UDim2.fromOffset(padding * 2, padding * 2),
        ZIndex = target.ZIndex - 1,
        Parent = parent,
    })
    AddCorner(aura, 16)

    local stroke = New("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        LineJoinMode = Enum.LineJoinMode.Round,
        Thickness = thickness or 2,
        Transparency = baseTransparency,
        Parent = aura,
    })
    BindTheme(stroke, "Color", colorKey or "Primary")
    table.insert(GlowRegistry, {
        stroke = stroke,
        baseTransparency = baseTransparency,
        baseThickness = thickness or 2,
    })

    -- Mantém a aura sincronizada com o alvo.
    local function sync()
        if not aura.Parent then
            return
        end
        local a = target.AnchorPoint
        aura.AnchorPoint = a
        aura.Position = target.Position + UDim2.fromOffset(padding * (2 * a.X - 1), padding * (2 * a.Y - 1))
        aura.Size = target.Size + UDim2.fromOffset(padding * 2, padding * 2)
        aura.ZIndex = target.ZIndex - 1
    end
    Connect(target:GetPropertyChangedSignal("Size"), sync)
    Connect(target:GetPropertyChangedSignal("Position"), sync)
    Connect(target:GetPropertyChangedSignal("AnchorPoint"), sync)
    Connect(target.Destroying, function()
        if aura then
            aura:Destroy()
        end
    end)
    return aura
end

--[[
  CreateGrid(parent, opts) -> holder, addItem
  Grade responsiva baseada em UIGridLayout. Colunas e altura das células mudam
  conforme o modo de layout ("wide" | "compact" | "mobile").
      opts = {
          Columns = { wide = 4, compact = 2, mobile = 1 },
          CellHeight = { wide = 168, compact = 158, mobile = 148 }, -- ou número único
          Gap = 14,
      }
  Uso:
      local grid, add = CreateGrid(parent, { Columns = {wide=3, compact=2, mobile=1}, CellHeight = 210 })
      add(card1); add(card2); add(card3)
]]
local function CreateGrid(parent, opts)
    local gap = opts.Gap or 14
    local holder = New("Frame", {
        Name = opts.Name or "Grid",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        Parent = parent,
    })
    local layout = New("UIGridLayout", {
        Name = "GridLayout",
        CellPadding = UDim2.fromOffset(gap, gap),
        FillDirection = Enum.FillDirection.Horizontal,
        FillDirectionMaxCells = 3,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = holder,
    })

    local items = {}

    local function update()
        if not holder.Parent then
            return
        end
        local mode = State.LayoutMode
        local cols = (opts.Columns and opts.Columns[mode]) or 1
        cols = math.max(1, math.min(cols, math.max(1, #items)))
        local cellH
        if type(opts.CellHeight) == "table" then
            cellH = opts.CellHeight[mode] or opts.CellHeight.wide or 120
        else
            cellH = opts.CellHeight or 120
        end
        layout.FillDirectionMaxCells = cols
        layout.CellSize = UDim2.new(1 / cols, -(gap * (cols - 1)) / cols, 0, cellH)
        local count = #items
        local rows = math.max(1, math.ceil(count / cols))
        holder.Size = UDim2.new(1, 0, 0, rows * cellH + math.max(0, rows - 1) * gap)
    end

    local function addItem(item)
        table.insert(items, item)
        item.LayoutOrder = #items
        item.Parent = holder
        update()
        return item
    end

    table.insert(LayoutListeners, update)
    update()
    return holder, addItem
end

--[[
  Helpers de ponteiro/input para sliders (seção 7) e dropdowns.
  Um único conjunto de conexões globais (InputChanged / InputEnded) alimenta o
  controle que estiver sendo arrastado no momento — evita dezenas de conexões.
]]
local ActiveSlider = nil

--================================================================================
-- 6. ANIMATION ENGINE  (MOTOR DE ANIMAÇÃO)
--================================================================================
--[[
  Três pilares:
   A) Tween(inst, duracao, props, estilo, direcao) — wrapper do TweenService.
      Respeita CONFIG.Animations.Enabled (desligado = aplica na hora) e
      CONFIG.Animations.Speed (divide a duração). Tweens ativos são rastreados
      em ActiveTweens para serem cancelados no cleanup.
   B) AnimateNumber(duracao, de, para, onUpdate, onDone, easing) — anima um
      número via Heartbeat (uma conexão temporária que se desconecta ao final).
      Usado em contadores, barras de progresso, indicadores circulares e loading.
   C) Loop ambiente (AmbientAdd + Heartbeat único) — partículas, gradientes,
      pulsos, anéis giratórios, scanline e linhas decorativas. Um único
      Heartbeat para TODOS os efeitos contínuos; pausa quando animações estão
      desligadas (dt = 0) e é desconectado no cleanup.
]]

-- Funções de easing (usadas por AnimateNumber).
local function EaseLinear(t)
    return t
end

local function EaseOutCubic(t)
    local u = 1 - t
    return 1 - u * u * u
end

local function EaseInOutQuad(t)
    if t < 0.5 then
        return 2 * t * t
    end
    return 1 - ((-2 * t + 2) ^ 2) / 2
end

--[[
  Tween(inst, duration, props, style, direction) -> Tween?
  Exemplo:
      Tween(btn, 0.12, { BackgroundColor3 = T("Primary") }, Enum.EasingStyle.Quad)
  Retorna nil quando animações estão desligadas (os valores são aplicados na hora).
]]
local function Tween(inst, duration, props, style, direction)
    if not State.Alive or not inst then
        return nil
    end
    local speed = math.max(0.1, CONFIG.Animations.Speed or 1)
    local dur = math.max(0, (duration or 0.25) / speed)
    if (not CONFIG.Animations.Enabled) or dur <= 0.001 then
        for k, v in pairs(props) do
            inst[k] = v
        end
        return nil
    end
    local info = TweenInfo.new(dur, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out)
    local tween = TweenService:Create(inst, info, props)
    local conn
    conn = tween.Completed:Connect(function()
        ActiveTweens[tween] = nil
        if conn then
            conn:Disconnect()
        end
    end)
    ActiveTweens[tween] = conn
    tween:Play()
    return tween
end

--[[
  AnimateNumber(duration, from, to, onUpdate, onDone, easing) -> handle
  Anima um número de "from" até "to". Retorna um handle com :Cancel().
      local anim = AnimateNumber(1.2, 0, 72, function(v) label.Text = FormatPct(v) end)
      -- Para cancelar: anim:Cancel()
]]
local function AnimateNumber(duration, from, to, onUpdate, onDone, easing)
    local handle = { Cancelled = false, Connection = nil }

    local function cancel()
        if handle.Cancelled then
            return
        end
        handle.Cancelled = true
        ActiveAnimators[handle] = nil
        if handle.Connection then
            handle.Connection:Disconnect()
            handle.Connection = nil
        end
    end
    handle.Cancel = cancel

    if not State.Alive then
        return handle
    end
    local speed = math.max(0.1, CONFIG.Animations.Speed or 1)
    local dur = math.max(0, (duration or 0.5) / speed)
    if (not CONFIG.Animations.Enabled) or dur <= 0.001 or from == to then
        onUpdate(to)
        if onDone then
            onDone()
        end
        return handle
    end

    local ease = easing or EaseOutCubic
    local elapsed = 0
    ActiveAnimators[handle] = true
    handle.Connection = RunService.Heartbeat:Connect(function(dt)
        if handle.Cancelled or not State.Alive then
            cancel()
            return
        end
        elapsed = elapsed + dt
        local t = math.clamp(elapsed / dur, 0, 1)
        onUpdate(from + (to - from) * ease(t))
        if t >= 1 then
            handle.Cancelled = true
            ActiveAnimators[handle] = nil
            if handle.Connection then
                handle.Connection:Disconnect()
                handle.Connection = nil
            end
            onUpdate(to)
            if onDone then
                onDone()
            end
        end
    end)
    return handle
end

--[[
  Loop ambiente: um único Heartbeat atualiza todos os efeitos contínuos.
  Cada atualizador recebe (dtEfetivo, tempoAmbiente) e pode retornar false
  para se remover. Quando animações estão desligadas, dtEfetivo = 0
  (os efeitos congelam, sem gastar trabalho).
]]
local Ambient = {
    Connection = nil,
    Time = 0,
}

local function AmbientAdd(fn)
    table.insert(AmbientUpdaters, fn)
end

local function AmbientStep(dtReal)
    local enabled = CONFIG.Animations.Enabled
    local speed = math.max(0.05, CONFIG.Animations.Speed or 1)
    local dt = enabled and (dtReal * speed) or 0
    Ambient.Time = Ambient.Time + dt
    local time = Ambient.Time
    for i = #AmbientUpdaters, 1, -1 do
        local fn = AmbientUpdaters[i]
        local ok, keep = pcall(fn, dt, time)
        if not ok then
            warn("[NeonUI] Erro no loop ambiente: " .. tostring(keep))
            keep = false
        end
        if keep == false then
            table.remove(AmbientUpdaters, i)
        end
    end
end

local function StartAmbient()
    if Ambient.Connection or not State.Alive then
        return
    end
    Ambient.Connection = Connect(RunService.Heartbeat, AmbientStep)
end

--[[
  AddPulse(inst, propriedade, base, amplitude, periodo, fase) -> nil
  Pulso senoidal em uma propriedade numérica (geralmente Transparency).
  Respeita o botão de brilho: se CONFIG.Animations.Glow estiver desligado
  ou GlowIntensity = 0, o valor volta para "base".
      -- Exemplo: linha HUD pulsando entre 0.45 e 0.85 de transparência
      AddPulse(line, "BackgroundTransparency", 0.45, 0.40, 2.6, 0)
]]
local function AddPulse(inst, prop, base, amplitude, period, phase)
    AmbientAdd(function(_, time)
        if not inst or not inst.Parent then
            return false
        end
        local glowOn = CONFIG.Animations.Glow and (CONFIG.Settings.GlowIntensity or 0) > 0.01
        if not glowOn or not CONFIG.Animations.Enabled then
            inst[prop] = base
            return true
        end
        local wave = 0.5 + 0.5 * math.sin(((time / math.max(0.05, period)) * math.pi * 2) + (phase or 0))
        local value = base + amplitude * wave * math.min(1.25, CONFIG.Settings.GlowIntensity)
        inst[prop] = Clamp(value, 0, 1)
        return true
    end)
end

--[[
  AddAmbientRotation(inst, grausPorSegundo) -> nil
  Gira um objeto continuamente (anéis HUD, arcos, ornamentos circulares).
  Usa o loop ambiente (sem tweens infinitos).
]]
local function AddAmbientRotation(inst, degreesPerSecond, initial)
    local base = initial or 0
    AmbientAdd(function(dt)
        if not inst or not inst.Parent then
            return false
        end
        base = (base + degreesPerSecond * dt) % 360
        inst.Rotation = base
        return true
    end)
end

--[[
  CreateRotatingHUD(parent, size, colorKey) -> Frame
  Ornamento circular de HUD: anel fino + arcos giratórios. Usado nos cantos
  decorativos e nos indicadores circulares.
]]
local function CreateRotatingHUD(parent, size, colorKey, speed)
    local holder = New("Frame", {
        Name = "RotatingHUD",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(size, size),
        Parent = parent,
    })
    -- Anel externo tracejado: 8 pequenos arcos posicionados em círculo.
    local segCount = 8
    local radius = size / 2 - 3
    for i = 1, segCount do
        local angle = (i - 1) / segCount * math.pi * 2
        local arc = New("Frame", {
            Name = "Arc" .. i,
            BackgroundTransparency = (i % 2 == 0) and 0.35 or 0.1,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, math.cos(angle) * radius, 0.5, math.sin(angle) * radius),
            Size = UDim2.fromOffset(i % 2 == 0 and 2 or 4, i % 2 == 0 and 2 or 7),
            Rotation = math.deg(angle) + 90,
            BorderSizePixel = 0,
            Parent = holder,
        })
        AddCorner(arc, 2)
        BindTheme(arc, "BackgroundColor3", colorKey or "Primary")
    end
    AddAmbientRotation(holder, speed or 18)
    return holder
end

--================================================================================
-- 6.1 CONEXÕES GLOBAIS DE INPUT (SLIDERS)
--================================================================================
--[[
  Arrastar sliders com mouse ou toque:
  - InputBegan no "hit area" do slider define ActiveSlider.
  - InputChanged atualiza o valor enquanto o botão/toque estiver pressionado.
  - InputEnded finaliza o arrasto.
  O cálculo usa a posição absoluta da trilha, então funciona em qualquer layout.
]]
Connect(UserInputService.InputChanged, function(input)
    if not ActiveSlider then
        return
    end
    local it = input.UserInputType
    if it == Enum.UserInputType.MouseMovement or it == Enum.UserInputType.Touch then
        ActiveSlider._dragUpdate(input.Position.X)
    end
end)

Connect(UserInputService.InputEnded, function(input)
    if not ActiveSlider then
        return
    end
    local it = input.UserInputType
    if it == Enum.UserInputType.MouseButton1 or it == Enum.UserInputType.Touch then
        local slider = ActiveSlider
        ActiveSlider = nil
        slider._dragEnd()
    end
end)

--================================================================================
-- 7. COMPONENT LIBRARY  (BIBLIOTECA DE COMPONENTES REUTILIZÁVEIS)
--================================================================================
--[[
  Todos os componentes são funções Lua que criam e RETORNAM instâncias/controles.
  Nenhum usa cor fixa: as cores vêm do tema ativo via BindTheme/AddThemeUpdater.

  ÍNDICE
    CreateIcon ............... ícones procedurais (ou rbxassetid://...)
    CreateText ............... TextLabel estilizado (H1, H2, H3, Body, Small, Code)
    CreateLabel .............. rótulo com variantes Plain / Pill / Tag
    CreateDivider ............ linha divisória com fade (opcionalmente com texto)
    CreateCard ............... painel de vidro com título, acento neon e ticks
    CreateSection ............ seção com cabeçalho e corpo em UIListLayout
    CreateButton ............. botão com variantes, hover, press e clique
    CreateProgressBar ........ barra de progresso animada
    CreateCircularIndicator .. indicador circular (ticks + anel HUD giratório)
    CreateBarChart ........... gráfico de barras animado
    CreateSlider ............. slider arrastável (mouse e toque)
    CreateToggle ............. chave liga/desliga animada
    CreateCheckbox ........... caixa de seleção animada
    CreateDropdown ........... menu suspenso com overlay (não é cortado por scroll)
    CreateNotification ....... cartão de notificação (usado por Notify)
    CreateTab ................ item de navegação da sidebar

  EXEMPLO RÁPIDO DE USO (dentro de qualquer aba):
      local card, content = CreateCard({ Parent = body, Title = "Meu Painel", Height = 120 })
      CreateButton({
          Parent = content,
          Name = "Exemplo",
          Description = "Exemplo de descrição",
          Text = "Clique aqui",
          Variant = "Primary",
          Callback = function() Notify({ Title = "Ok", Description = "Clicou!", Type = "Success" }) end,
      })
]]

--[[
  CreateIcon(iconName, size, colorKey, parent?) -> Frame
  Ícones vetoriais construídos com Frames (não dependem de assets externos).
  Nomes disponíveis: dashboard, components, typography, slides, settings,
  diamond, shield, search, chevron, check, close, plus, dot, pulse.
  Também aceita uma imagem: CreateIcon("rbxassetid://123456", 20, "Primary").
]]
local function CreateIcon(iconName, size, colorKey, parent)
    colorKey = colorKey or "Primary"
    local icon = New("Frame", {
        Name = "Icon",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(size, size),
        Parent = parent,
    })

    -- Suporte a imagens personalizadas (rbxassetid://... ou URL http).
    if type(iconName) == "string" and (string.find(iconName, "rbxassetid://", 1, true) or string.find(iconName, "http", 1, true)) then
        local img = New("ImageLabel", {
            Name = "Image",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Image = iconName,
            Parent = icon,
        })
        BindTheme(img, "ImageColor3", colorKey)
        return icon
    end

    -- Preenchimento (quadrado/barra arredondada) ligado ao tema.
    local function fill(x, y, w, h, alpha, radius, rotation, key)
        local p = New("Frame", {
            BackgroundTransparency = alpha or 0,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(x, y),
            Size = UDim2.fromScale(w, h),
            Rotation = rotation or 0,
            BorderSizePixel = 0,
            Parent = icon,
        })
        AddCorner(p, radius or 2)
        BindTheme(p, "BackgroundColor3", key or colorKey)
        return p
    end

    -- Anel (contorno circular) ligado ao tema.
    local function ring(x, y, d, thickness, alpha, rotation)
        local p = New("Frame", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(x, y),
            Size = UDim2.fromScale(d, d),
            Rotation = rotation or 0,
            Parent = icon,
        })
        AddCorner(p, 999)
        local s = New("UIStroke", { Thickness = thickness or 1.5, Transparency = alpha or 0, Parent = p })
        BindTheme(s, "Color", colorKey)
        return p
    end

    local painters = {
        dashboard = function()
            fill(0.27, 0.27, 0.34, 0.34, 0, 3)
            fill(0.73, 0.27, 0.34, 0.34, 0.45, 3)
            fill(0.27, 0.73, 0.34, 0.34, 0.45, 3)
            fill(0.73, 0.73, 0.34, 0.34, 0, 3)
        end,
        components = function()
            for i = 1, 3 do
                local y = 0.22 + (i - 1) * 0.28
                fill(0.5, y, 0.82, 0.11, 0.72, 99)
            end
            fill(0.28, 0.22, 0.2, 0.2, 0, 99)
            fill(0.68, 0.50, 0.2, 0.2, 0, 99)
            fill(0.44, 0.78, 0.2, 0.2, 0, 99)
        end,
        typography = function()
            local label = New("TextLabel", {
                Name = "Glyph",
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = "Aa",
                Font = Enum.Font.GothamBold,
                TextScaled = true,
                Parent = icon,
            })
            BindTheme(label, "TextColor3", colorKey)
        end,
        slides = function()
            fill(0.44, 0.24, 0.78, 0.22, 0.25, 3)
            fill(0.34, 0.52, 0.58, 0.22, 0, 3)
            fill(0.44, 0.80, 0.78, 0.22, 0.45, 3)
            fill(0.84, 0.52, 0.16, 0.16, 0, 99, 0, "Text")
        end,
        settings = function()
            ring(0.5, 0.5, 0.62, 2, 0)
            fill(0.5, 0.5, 0.22, 0.22, 0, 99)
            fill(0.5, 0.07, 0.16, 0.14, 0, 2)
            fill(0.5, 0.93, 0.16, 0.14, 0, 2)
            fill(0.07, 0.5, 0.14, 0.16, 0, 2)
            fill(0.93, 0.5, 0.14, 0.16, 0, 2)
        end,
        diamond = function()
            ring(0.5, 0.5, 0.66, 1.8, 0, 45)
            fill(0.5, 0.5, 0.26, 0.26, 0, 2, 45)
            fill(0.5, 0.5, 0.16, 0.16, 0, 2, 45, "Panel")
        end,
        shield = function()
            ring(0.5, 0.48, 0.66, 1.8, 0, 45)
            fill(0.5, 0.5, 0.2, 0.2, 0.2, 2, 45)
        end,
        search = function()
            ring(0.42, 0.42, 0.5, 2, 0)
            fill(0.77, 0.77, 0.26, 0.11, 0, 99, 45)
        end,
        chevron = function()
            fill(0.36, 0.5, 0.24, 0.12, 0, 99, 45)
            fill(0.64, 0.5, 0.24, 0.12, 0, 99, -45)
        end,
        check = function()
            fill(0.33, 0.56, 0.24, 0.12, 0, 99, 45, "Panel")
            fill(0.62, 0.46, 0.46, 0.12, 0, 99, -45, "Panel")
        end,
        close = function()
            fill(0.5, 0.5, 0.5, 0.12, 0, 99, 45)
            fill(0.5, 0.5, 0.5, 0.12, 0, 99, -45)
        end,
        plus = function()
            fill(0.5, 0.5, 0.54, 0.12, 0, 99)
            fill(0.5, 0.5, 0.12, 0.54, 0, 99)
        end,
        pulse = function()
            fill(0.22, 0.62, 0.12, 0.32, 0.5, 99)
            fill(0.5, 0.46, 0.12, 0.64, 0, 99)
            fill(0.78, 0.56, 0.12, 0.44, 0.5, 99)
        end,
        dot = function()
            fill(0.5, 0.5, 0.44, 0.44, 0, 999)
        end,
    }

    local painter = painters[iconName] or painters.dot
    painter()
    return icon
end

-- Estilos tipográficos padrão (tamanho, fonte e chave de cor do tema).
local TEXT_STYLES = {
    H1      = { Size = 26, Font = Enum.Font.GothamBold,   Color = "Text" },
    H2      = { Size = 20, Font = Enum.Font.GothamBold,   Color = "Text" },
    H3      = { Size = 16, Font = Enum.Font.GothamMedium, Color = "Text" },
    Body    = { Size = 15, Font = Enum.Font.Gotham,       Color = "Text" },
    Small   = { Size = 13, Font = Enum.Font.Gotham,       Color = "TextSecondary" },
    Caption = { Size = 11, Font = Enum.Font.Gotham,       Color = "TextMuted" },
    Code    = { Size = 13, Font = Enum.Font.RobotoMono,   Color = "Primary" },
}

--[[
  CreateText(opts) -> TextLabel
  Cria um texto estilizado. Opções:
    Parent, Text, Style ("H1"|"H2"|"H3"|"Body"|"Small"|"Caption"|"Code"),
    Color (chave do tema, sobrepõe o estilo), Bold, Italic, RichText,
    Size (UDim2), Position, AnchorPoint, Wrapped (padrão true), Auto (padrão = Wrapped),
    Align ("Left"|"Center"|"Right"), Font, TextSize, LayoutOrder, ZIndex, Transparency, Name.

  Exemplos:
    CreateText({ Parent = body, Text = "Olá", Style = "H1" })
    CreateText({ Parent = body, Text = "Nota", Style = "Small", Wrapped = false })
]]
local function CreateText(opts)
    opts = opts or {}
    local style = TEXT_STYLES[opts.Style or "Body"] or TEXT_STYLES.Body
    local wrapped = opts.Wrapped
    if wrapped == nil then
        wrapped = true
    end
    local font = opts.Font or style.Font
    if opts.Bold then
        font = Enum.Font.GothamBold
    end
    local size = opts.Size
    if not size then
        if wrapped then
            size = UDim2.new(1, 0, 0, 0)
        else
            size = UDim2.new(0, 0, 0, (opts.TextSize or style.Size) + 8)
        end
    end
    local auto = opts.Auto
    if auto == nil then
        if wrapped then
            auto = Enum.AutomaticSize.Y
        else
            auto = Enum.AutomaticSize.X
        end
    end
    local alignMap = {
        Left = Enum.TextXAlignment.Left,
        Center = Enum.TextXAlignment.Center,
        Right = Enum.TextXAlignment.Right,
    }
    local label = New("TextLabel", {
        Name = opts.Name or "Text",
        BackgroundTransparency = 1,
        Size = size,
        Position = opts.Position or UDim2.new(0, 0, 0, 0),
        AnchorPoint = opts.AnchorPoint or Vector2.new(0, 0),
        AutomaticSize = opts.AutoSize or auto,
        Text = opts.Text or "",
        Font = font,
        TextSize = opts.TextSize or style.Size,
        TextWrapped = wrapped,
        TextXAlignment = alignMap[opts.Align or "Left"] or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextTruncate = Enum.TextTruncate.None,
        RichText = opts.RichText or false,
        TextTransparency = opts.Transparency or 0,
        LayoutOrder = opts.LayoutOrder or 0,
        ZIndex = opts.ZIndex or 1,
        Parent = opts.Parent,
    })
    -- Itálico: o Roblox não tem "Italic" em Enum.Font; usamos RichText (<i>).
    if opts.Italic and not opts.RichText then
        label.RichText = true
        label.Text = "<i>" .. tostring(opts.Text or "") .. "</i>"
    end
    BindTheme(label, "TextColor3", opts.Color or style.Color)
    return label
end

--[[
  CreateLabel(opts) -> Frame, TextLabel
  Rótulo com três variantes visuais:
    "Plain" (padrão): apenas texto pequeno.
    "Pill": etiqueta arredondada com borda colorida (ótima para status).
    "Tag":  texto com barrinha lateral de acento.
  Opções: Parent, Text, Color ("TextSecondary"), Variant, Dot (bool),
          DotColor, LayoutOrder, Uppercase (bool), Auto (default true p/ Plain/Pill).

  Exemplo:
    local badge = CreateLabel({ Parent = card, Text = "Online", Variant = "Pill",
                                Color = "Success", Dot = true, Uppercase = true })
]]
local function CreateLabel(opts)
    opts = opts or {}
    local variant = opts.Variant or "Plain"
    local colorKey = opts.Color or "TextSecondary"
    local text = opts.Text or ""
    if opts.Uppercase then
        text = string.upper(text)
    end

    if variant == "Plain" then
        local holder = New("Frame", {
            Name = opts.Name or "Label",
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 0, 0, 18),
            AutomaticSize = Enum.AutomaticSize.X,
            LayoutOrder = opts.LayoutOrder or 0,
            Parent = opts.Parent,
        })
        local label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = text,
            Font = Enum.Font.GothamMedium,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = holder,
        })
        BindTheme(label, "TextColor3", colorKey)
        return holder, label
    end

    if variant == "Tag" then
        local holder = New("Frame", {
            Name = opts.Name or "Label",
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 0, 0, 18),
            AutomaticSize = Enum.AutomaticSize.X,
            LayoutOrder = opts.LayoutOrder or 0,
            Parent = opts.Parent,
        })
        local bar = New("Frame", {
            BackgroundTransparency = 0,
            Size = UDim2.new(0, 3, 0, 12),
            Position = UDim2.new(0, 0, 0.5, -6),
            BorderSizePixel = 0,
            Parent = holder,
        })
        AddCorner(bar, 2)
        BindTheme(bar, "BackgroundColor3", colorKey)
        local label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 0, 1, 0),
            Position = UDim2.new(0, 9, 0, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = text,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = holder,
        })
        BindTheme(label, "TextColor3", colorKey)
        return holder, label
    end

    -- Variante "Pill": etiqueta arredondada com fundo elevado e borda colorida.
    local holder = New("Frame", {
        Name = opts.Name or "Label",
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 0, 0, 24),
        AutomaticSize = Enum.AutomaticSize.X,
        LayoutOrder = opts.LayoutOrder or 0,
        Parent = opts.Parent,
    })
    local bg = New("Frame", {
        Name = "Bg",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0,
        Parent = holder,
    })
    AddCorner(bg, 999)
    BindTheme(bg, "BackgroundColor3", "Elevated")
    RegisterPanel(bg, 0.25)
    local stroke = StyleStroke(bg, colorKey, 1, 0.55)
    stroke.Color = T(colorKey)

    -- Conteúdo interno (ponto opcional + texto) com padding simétrico.
    AddPadding(holder, 0, 11, 0, 11)
    local row = New("Frame", {
        Name = "Row",
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        Parent = holder,
    })
    local hasDot = opts.Dot
    local label = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 0, 1, 0),
        Position = UDim2.new(0, hasDot and 12 or 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = text,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row,
    })
    BindTheme(label, "TextColor3", colorKey)

    if hasDot then
        local dot = New("Frame", {
            Name = "Dot",
            Size = UDim2.fromOffset(6, 6),
            Position = UDim2.new(0, 1, 0.5, -3),
            BorderSizePixel = 0,
            Parent = row,
        })
        AddCorner(dot, 999)
        BindTheme(dot, "BackgroundColor3", opts.DotColor or colorKey)
        AddPulse(dot, "BackgroundTransparency", 0, 0.55, 1.8, 0)
    end
    return holder, label
end

--[[
  AddCornerTicks(parent, colorKey, transparency) -> nil
  Pequenos "L" decorativos no canto superior direito (estilo HUD).
]]
local function AddCornerTicks(parent, colorKey, transparency)
    local holder = New("Frame", {
        Name = "CornerTicks",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -8, 0, 8),
        Size = UDim2.fromOffset(12, 12),
        Parent = parent,
    })
    local h = New("Frame", {
        BackgroundTransparency = transparency or 0.35,
        Position = UDim2.new(1, 0, 0, 0),
        AnchorPoint = Vector2.new(1, 0),
        Size = UDim2.fromOffset(12, 2),
        BorderSizePixel = 0,
        Parent = holder,
    })
    local v = New("Frame", {
        BackgroundTransparency = transparency or 0.35,
        Position = UDim2.new(1, -2, 0, 0),
        AnchorPoint = Vector2.new(1, 0),
        Size = UDim2.fromOffset(2, 12),
        BorderSizePixel = 0,
        Parent = holder,
    })
    BindTheme(h, "BackgroundColor3", colorKey or "Primary")
    BindTheme(v, "BackgroundColor3", colorKey or "Primary")
    return holder
end

--[[
  CreateDivider(opts) -> Frame
  Linha horizontal com fade nas pontas. Se opts.Text for informado, exibe um
  texto centralizado entre duas linhas (ex.: "OU").
]]
local function CreateDivider(opts)
    opts = opts or {}
    local holder = New("Frame", {
        Name = opts.Name or "Divider",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, opts.Text and 20 or 9),
        LayoutOrder = opts.LayoutOrder or 0,
        Parent = opts.Parent,
    })
    local fadeSeq = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0),
        NumberSequenceKeypoint.new(1, 1),
    })
    local function makeLine()
        local line = New("Frame", {
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Parent = holder,
        })
        ApplyGradient(line, opts.Color or "Border", opts.Color or "Border", 0, fadeSeq)
        return line
    end

    if opts.Text then
        local left = makeLine()
        left.AnchorPoint = Vector2.new(0, 0.5)
        left.Position = UDim2.new(0, 0, 0.5, 0)
        left.Size = UDim2.new(0.36, 0, 0, 1)
        local right = makeLine()
        right.AnchorPoint = Vector2.new(1, 0.5)
        right.Position = UDim2.new(1, 0, 0.5, 0)
        right.Size = UDim2.new(0.36, 0, 0, 1)
        local label = CreateText({
            Parent = holder,
            Text = opts.Text,
            Style = "Caption",
            Align = "Center",
            Wrapped = false,
            Auto = false,
            AutoSize = Enum.AutomaticSize.None,
            Size = UDim2.new(0.24, 0, 1, 0),
            Position = UDim2.new(0.38, 0, 0, 0),
            TextSize = 11,
            Name = "DividerText",
        })
        label.TextYAlignment = Enum.TextYAlignment.Center
    else
        local line = makeLine()
        line.AnchorPoint = Vector2.new(0, 0.5)
        line.Position = UDim2.new(0, 0, 0.5, 0)
        line.Size = UDim2.new(1, 0, 0, 1)
    end
    return holder
end

--[[
  CreateCard(opts) -> Frame, ContentFrame
  Painel de vidro com:
    • fundo translúcido + gradiente de vidro (glassmorphism)
    • borda fina iluminada
    • barra de acento neon à esquerda (gradiente Primary -> Accent)
    • ticks de canto HUD
    • título (opcional) e subtítulo (opcional)
    • área "Content" onde você adiciona seus componentes

  Opções: Parent, Title, Subtitle, Height, Width (padrão 100%), LayoutOrder,
          Padding (14), Accent (true), TitleColor, AccentKeys { "Primary", "Accent" },
          Background ("Panel"), AutoHeight (false), Name, ZIndex.

  Exemplo:
    local card, content = CreateCard({ Parent = body, Title = "Status", Height = 180 })
    CreateText({ Parent = content, Text = "Tudo operacional.", Style = "Small" })
]]
local function CreateCard(opts)
    opts = opts or {}
    local padding = opts.Padding or 14
    local hasTitle = opts.Title ~= nil
    local hasAccent = opts.Accent ~= false

    local card = New("Frame", {
        Name = opts.Name or "Card",
        BackgroundTransparency = 0,
        Size = opts.Size or UDim2.new(1, 0, 0, opts.Height or 120),
        LayoutOrder = opts.LayoutOrder or 0,
        BorderSizePixel = 0,
        ZIndex = opts.ZIndex or 1,
        Parent = opts.Parent,
    })
    AddCorner(card, 10)
    BindTheme(card, "BackgroundColor3", opts.Background or "Panel")
    RegisterPanel(card, 0.06)

    -- Borda fina iluminada (com suporte a brilho).
    local baseStroke = StyleStroke(card, "Border", 1, 0.2, { Glow = opts.Glow == true })

    -- Véu de vidro: gradiente sutil de cima para baixo.
    local sheen = New("Frame", {
        Name = "Sheen",
        BackgroundTransparency = 0,
        Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0,
        Active = false,
        ZIndex = 1,
        Parent = card,
    })
    AddCorner(sheen, 10)
    ApplyGradient(
        sheen,
        "PanelHighlight",
        "Panel",
        90,
        NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.55),
            NumberSequenceKeypoint.new(0.45, 0.86),
            NumberSequenceKeypoint.new(1, 0.96),
        })
    )

    -- Brilho superior (fio de luz) para reforçar o vidro.
    local topLine = New("Frame", {
        Name = "TopLight",
        BackgroundTransparency = 0.55,
        Position = UDim2.new(0, 14, 0, 0),
        Size = UDim2.new(1, -28, 0, 1),
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = card,
    })
    local topFade = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0),
        NumberSequenceKeypoint.new(1, 1),
    })
    ApplyGradient(topLine, "Primary", "Primary", 0, topFade)

    -- Barra de acento neon à esquerda.
    if hasAccent then
        local accent = New("Frame", {
            Name = "Accent",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.new(0, 3, 1, -22),
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = card,
        })
        AddCorner(accent, 2)
        local keys = opts.AccentKeys or { "Primary", "Accent" }
        ApplyGradient(accent, keys[1], keys[2], 90)
    end

    local ticks = AddCornerTicks(card, opts.TickColor or "Primary", 0.4)
    ticks.ZIndex = 3

    local leftInset = padding + (hasAccent and 7 or 0)
    local contentTop = padding

    -- Cabeçalho do cartão.
    if hasTitle then
        local title = CreateText({
            Parent = card,
            Name = "Title",
            Text = opts.Title,
            Style = "H3",
            Color = opts.TitleColor or "Text",
            Wrapped = false,
            AutoSize = Enum.AutomaticSize.None,
            Size = UDim2.new(1, -(leftInset + 26), 0, 22),
            Position = UDim2.new(0, leftInset, 0, padding - 2),
            ZIndex = 3,
        })
        title.TextYAlignment = Enum.TextYAlignment.Center

        if opts.Subtitle then
            local sub = CreateText({
                Parent = card,
                Name = "Subtitle",
                Text = opts.Subtitle,
                Style = "Caption",
                Color = "TextMuted",
                Align = "Right",
                Wrapped = false,
                Auto = false,
                AutoSize = Enum.AutomaticSize.None,
                Size = UDim2.new(0.45, 0, 0, 22),
                Position = UDim2.new(1, -24, 0, padding - 2),
                AnchorPoint = Vector2.new(1, 0),
                ZIndex = 3,
            })
            sub.TextYAlignment = Enum.TextYAlignment.Center
        end
        contentTop = padding + 28
    end

    -- Área de conteúdo.
    local content = New("Frame", {
        Name = "Content",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, leftInset, 0, contentTop),
        Size = UDim2.new(1, -(leftInset + padding), 1, -(contentTop + padding)),
        ZIndex = 3,
        Parent = card,
    })

    -- Altura automática (útil para conteúdo dinâmico, como Markdown):
    -- o cartão cresce conforme o Content; o padding inferior é somado pelo UIPadding.
    if opts.AutoHeight then
        card.AutomaticSize = Enum.AutomaticSize.Y
        content.Size = UDim2.new(1, -(leftInset + padding), 0, 0)
        content.AutomaticSize = Enum.AutomaticSize.Y
        AddPadding(card, 0, 0, padding, 0)
    end

    -- Realce da borda ao passar o mouse (feedback sutil de cartão interativo).
    if opts.Hover ~= false then
        Connect(card.MouseEnter, function()
            if not card.Parent then return end
            Tween(baseStroke, 0.18, { Transparency = 0.05, Color = T("Primary") })
        end)
        Connect(card.MouseLeave, function()
            if not card.Parent then return end
            Tween(baseStroke, 0.25, { Transparency = 0.2, Color = T("Border") })
        end)
    end

    return card, content
end

--[[
  CreateSection(opts) -> CanvasGroup, body, add
  Seção de página com título opcional, subtítulo à direita e corpo organizado
  em UIListLayout vertical. Retorna:
    section : CanvasGroup (usado para animação de entrada em fade)
    body    : Frame com UIListLayout onde os componentes são adicionados
    add     : função(child) que define LayoutOrder e parenteia no body

  Opções: Parent, Title, Subtitle, Icon (nome do ícone), Gap (12),
          LayoutOrder, Height? (não necessário: altura automática).

  Exemplo:
    local section, body, add = CreateSection({ Parent = page, Title = "Botões", Subtitle = "Ações" })
    add(CreateButton({ Text = "Salvar", Callback = function() end }))
]]
local function CreateSection(opts)
    opts = opts or {}
    local section = New("CanvasGroup", {
        Name = "Section_" .. tostring(opts.Title or "Conteudo"),
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ClipsDescendants = false,
        GroupTransparency = 0,
        LayoutOrder = opts.LayoutOrder or 0,
        Parent = opts.Parent,
    })
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 10),
        Parent = section,
    })

    if opts.Title then
        local head = New("Frame", {
            Name = "Header",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 26),
            LayoutOrder = 1,
            Parent = section,
        })
        local bar = New("Frame", {
            Name = "Bar",
            BackgroundTransparency = 0,
            Position = UDim2.new(0, 0, 0.5, -8),
            Size = UDim2.fromOffset(4, 16),
            BorderSizePixel = 0,
            Parent = head,
        })
        AddCorner(bar, 2)
        BindTheme(bar, "BackgroundColor3", "Primary")

        local title = CreateText({
            Parent = head,
            Text = opts.Title,
            Style = "H2",
            TextSize = 17,
            Wrapped = false,
            Auto = false,
            AutoSize = Enum.AutomaticSize.None,
            Size = UDim2.new(0.65, -14, 1, 0),
            Position = UDim2.new(0, 13, 0, 0),
            Name = "SectionTitle",
        })
        title.TextYAlignment = Enum.TextYAlignment.Center

        if opts.Subtitle then
            local sub = CreateText({
                Parent = head,
                Text = opts.Subtitle,
                Style = "Caption",
                Color = "TextMuted",
                Align = "Right",
                Wrapped = false,
                Auto = false,
                AutoSize = Enum.AutomaticSize.None,
                Size = UDim2.new(0.5, 0, 1, 0),
                Position = UDim2.new(0.5, 0, 0, 0),
                Name = "SectionSubtitle",
            })
            sub.TextYAlignment = Enum.TextYAlignment.Center
        end
    end

    local body = New("Frame", {
        Name = "Body",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = 2,
        Parent = section,
    })
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, opts.Gap or 12),
        Parent = body,
    })

    local add = function(child)
        child.LayoutOrder = #body:GetChildren() + 1
        child.Parent = body
        return child
    end

    return section, body, add
end

--[[
  Variantes visuais de botão (inspiradas nos botões do dashboard de referência:
  fundo escuro translúcido + cantos coloridos + texto claro).

  COMO CRIAR UM BOTÃO:
      CreateButton({
          Parent = content,
          Name = "Salvar",
          Description = "Salva as alterações",      -- metadado (attribute)
          Text = "Salvar",
          Variant = "Primary",   -- Primary | Secondary | Ghost | Danger | Success | Outline
          Width = 170,           -- opcional (padrão 170)
          Height = 40,           -- opcional (padrão 40)
          Icon = "check",        -- opcional (nome de ícone ou rbxassetid://)
          Callback = function() print("Salvo!") end,
      })
  O Callback é executado com proteção (pcall): erros viram warn, nunca travam a UI.
]]
local BUTTON_VARIANTS = {
    Primary   = { Accent = "Primary",   Text = "Text",          HoverText = "Text",    Mix = 0.16, HoverMix = 0.30, Stroke = "Primary",   StrokeAlpha = 0.35 },
    Secondary = { Accent = "Secondary", Text = "TextSecondary", HoverText = "Text",    Mix = 0.10, HoverMix = 0.26, Stroke = "Border",    StrokeAlpha = 0.20 },
    Ghost     = { Accent = "Primary",   Text = "TextSecondary", HoverText = "Primary", Mix = 0.00, HoverMix = 0.18, Stroke = nil,         StrokeAlpha = 1.00 },
    Danger    = { Accent = "Error",     Text = "Text",          HoverText = "Text",    Mix = 0.16, HoverMix = 0.30, Stroke = "Error",     StrokeAlpha = 0.40 },
    Success   = { Accent = "Success",   Text = "Text",          HoverText = "Text",    Mix = 0.16, HoverMix = 0.30, Stroke = "Success",   StrokeAlpha = 0.40 },
    Outline   = { Accent = "Primary",   Text = "Primary",       HoverText = "Text",    Mix = 0.00, HoverMix = 0.12, Stroke = "Primary",   StrokeAlpha = 0.15 },
}

--[[
  CreateButton(opts) -> Frame
  Botão funcional com hover animado, efeito de pressão (UIScale), flash de
  clique, cantos de acento neon e Callback. Funciona com mouse e toque
  (evento Activated).
]]
local function CreateButton(opts)
    opts = opts or {}
    local variant = opts.Variant or "Primary"
    local v = BUTTON_VARIANTS[variant] or BUTTON_VARIANTS.Primary
    local width = opts.Width or 170
    local height = opts.Height or 40
    local text = opts.Text or opts.Name or "Button"

    local btn = New("Frame", {
        Name = opts.Name or ("Button_" .. text),
        BackgroundTransparency = 0,
        Size = opts.Size or UDim2.new(0, width, 0, height),
        LayoutOrder = opts.LayoutOrder or 0,
        BorderSizePixel = 0,
        Active = true,
        ClipsDescendants = false,
        ZIndex = opts.ZIndex or 2,
        Parent = opts.Parent,
    })
    AddCorner(btn, 8)
    btn:SetAttribute("NeonKind", "Button")
    btn:SetAttribute("Text", text)
    btn:SetAttribute("Description", opts.Description or "")

    -- Escala para animação de hover/pressão.
    local uiScale = New("UIScale", { Scale = 1, Parent = btn })

    -- Flash de clique (frame branco que some).
    local flash = New("Frame", {
        Name = "Flash",
        BackgroundColor3 = T(v.Accent),
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0,
        Active = false,
        ZIndex = 3,
        Parent = btn,
    })
    AddCorner(flash, 8)

    -- Cantos de acento em "L" (topo-esquerda e baixo-direita), como na referência.
    local ticks = {}
    local function cornerTick(ax, ay)
        local posX = ax == 0 and 6 or -6
        local posY = ay == 0 and 6 or -6
        local h = New("Frame", {
            BackgroundTransparency = 0, BorderSizePixel = 0,
            AnchorPoint = Vector2.new(ax, ay),
            Position = UDim2.new(ax, posX, ay, posY),
            Size = UDim2.fromOffset(8, 2), ZIndex = 4, Parent = btn,
        })
        local w = New("Frame", {
            BackgroundTransparency = 0, BorderSizePixel = 0,
            AnchorPoint = Vector2.new(ax, ay),
            Position = UDim2.new(ax, posX, ay, posY),
            Size = UDim2.fromOffset(2, 8), ZIndex = 4, Parent = btn,
        })
        table.insert(ticks, h)
        table.insert(ticks, w)
    end
    cornerTick(0, 0)
    cornerTick(1, 1)

    -- Ícone opcional.
    if opts.Icon then
        local icon = CreateIcon(opts.Icon, 16, v.Accent, btn)
        icon.Position = UDim2.new(0, 10, 0.5, 0)
        icon.AnchorPoint = Vector2.new(0, 0.5)
        icon.ZIndex = 4
    end

    local label = New("TextLabel", {
        Name = "Label",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Text = text,
        Font = Enum.Font.GothamMedium,
        TextSize = opts.FontSize or 14,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 4,
        Parent = btn,
    })
    if opts.Icon then
        AddPadding(label, 0, 8, 0, 22)
    end

    -- Borda (quando a variante tem).
    local stroke = nil
    if v.Stroke then
        stroke = StyleStroke(btn, v.Stroke, 1, v.StrokeAlpha, { Glow = opts.Glow == true })
    end

    local hovered = false
    local disabled = opts.Disabled == true
    local colorTweens = {}

    local function cancelColorTweens()
        for _, tw in ipairs(colorTweens) do
            if tw then tw:Cancel() end
        end
        table.clear(colorTweens)
    end

    -- Aplica as cores de acordo com o estado (normal / hover) e o tema atual.
    local function applyColors(instant)
        local accent = T(v.Accent)
        local bgTarget = Mix(T("Panel"), accent, hovered and v.HoverMix or v.Mix)
        local textTarget = hovered and T(v.HoverText) or T(v.Text)
        local tickTarget = accent
        if disabled then
            bgTarget = T("Panel")
            textTarget = T("TextMuted")
            tickTarget = T("TextMuted")
        end
        if instant or not CONFIG.Animations.Enabled then
            cancelColorTweens()
            btn.BackgroundColor3 = bgTarget
            label.TextColor3 = textTarget
            flash.BackgroundColor3 = accent
            for _, t in ipairs(ticks) do t.BackgroundColor3 = tickTarget end
            if stroke then
                stroke.Color = T(v.Stroke)
            end
        else
            cancelColorTweens()
            table.insert(colorTweens, Tween(btn, 0.16, { BackgroundColor3 = bgTarget }))
            table.insert(colorTweens, Tween(label, 0.16, { TextColor3 = textTarget }))
        end
    end

    local function setHover(state)
        if disabled then
            return
        end
        hovered = state
        applyColors(false)
        Tween(uiScale, 0.16, { Scale = state and 1.025 or 1 })
    end

    Connect(btn.MouseEnter, function() setHover(true) end)
    Connect(btn.MouseLeave, function()
        hovered = false
        applyColors(false)
        Tween(uiScale, 0.16, { Scale = 1 })
    end)

    Connect(btn.Activated, function()
        if disabled or not State.Alive then
            return
        end
        -- Efeito de pressão: encolhe e volta.
        uiScale.Scale = 0.955
        Tween(uiScale, 0.2, { Scale = hovered and 1.025 or 1 }, Enum.EasingStyle.Back)
        -- Flash rápido do acento.
        flash.BackgroundTransparency = 0.72
        Tween(flash, 0.4, { BackgroundTransparency = 1 })
        if opts.Callback then
            local ok, err = pcall(opts.Callback, btn)
            if not ok then
                warn("[NeonUI] Erro no Callback do botão '" .. text .. "': " .. tostring(err))
            end
        end
    end)

    AddThemeUpdater(function()
        applyColors(true)
    end)
    applyColors(true)

    -- API mínima anexada ao frame (útil para habilitar/desabilitar em runtime).
    btn.SetEnabled = function(enabled)
        disabled = not enabled
        hovered = false
        applyColors(true)
    end
    btn.SetText = function(newText)
        text = newText
        label.Text = newText
        btn:SetAttribute("Text", newText)
    end

    return btn
end

--[[
  CreateProgressBar(opts) -> control
  Barra de progresso animada com rótulo e valor opcionais.
  Opções: Parent, Label, Value (0..100), Thickness (8), ShowValue (true),
          ColorKey ("Primary"), ColorKey2 ("Electric"), LayoutOrder, Name,
          Animated (true).
  Control: { Root, Fill, Set(value, animate?), Get(), Value }
  Exemplo:
      local bar = CreateProgressBar({ Parent = body, Label = "Desempenho", Value = 0 })
      bar.Set(84, true)
]]
local function CreateProgressBar(opts)
    opts = opts or {}
    local thickness = opts.Thickness or 8
    local hasHeader = (opts.Label ~= nil) or (opts.ShowValue ~= false)
    local rowHeight = hasHeader and ((opts.Label and opts.SubLabel) and 62 or 44) or thickness
    local root = New("Frame", {
        Name = opts.Name or "ProgressBar",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, opts.Height or rowHeight),
        LayoutOrder = opts.LayoutOrder or 0,
        Parent = opts.Parent,
    })

    local label, valueLabel
    local trackTop = 0
    if hasHeader then
        trackTop = 24
        label = CreateText({
            Parent = root, Text = opts.Label or "", Style = "Small", Color = "TextSecondary",
            Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
            Size = UDim2.new(0.7, 0, 0, 20), Position = UDim2.new(0, 0, 0, 0), Name = "BarLabel",
        })
        label.TextYAlignment = Enum.TextYAlignment.Center
        if opts.SubLabel then
            label.Position = UDim2.new(0, 0, 0, 0)
            local sub = CreateText({
                Parent = root, Text = opts.SubLabel, Style = "Caption", Color = "TextMuted",
                Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
                Size = UDim2.new(0.7, 0, 0, 16), Position = UDim2.new(0, 0, 0, 20), Name = "BarSubLabel",
            })
            sub.TextYAlignment = Enum.TextYAlignment.Center
            trackTop = 42
        end
        valueLabel = CreateText({
            Parent = root, Text = opts.ShowValue == false and "" or "0%", Style = "Small",
            Color = opts.ColorKey or "Primary", Align = "Right", Wrapped = false, Auto = false,
            AutoSize = Enum.AutomaticSize.None, Size = UDim2.new(0.3, 0, 1, 0),
            Position = UDim2.new(0.7, 0, 0, 0), Name = "BarValue",
        })
        valueLabel.Font = Enum.Font.GothamMedium
        valueLabel.TextYAlignment = Enum.TextYAlignment.Center
        if opts.SubLabel then
            valueLabel.Size = UDim2.new(0.3, 0, 0, 42)
        end
    end

    local track = New("Frame", {
        Name = "Track",
        BackgroundTransparency = 0,
        Position = UDim2.new(0, 0, 0, trackTop),
        Size = UDim2.new(1, 0, 0, thickness),
        BorderSizePixel = 0,
        Parent = root,
    })
    AddCorner(track, thickness)
    BindTheme(track, "BackgroundColor3", "Elevated")
    RegisterPanel(track, 0.15)
    StyleStroke(track, "Border", 1, 0.55)

    local fill = New("Frame", {
        Name = "Fill",
        BackgroundTransparency = 0,
        Size = UDim2.new(0, 0, 1, 0),
        BorderSizePixel = 0,
        Parent = track,
    })
    AddCorner(fill, thickness)
    ApplyGradient(fill, opts.ColorKey or "Primary", opts.ColorKey2 or "Electric", 0)

    -- Brilho na ponta da barra.
    local tip = New("Frame", {
        Name = "Tip",
        BackgroundTransparency = 0.15,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -1, 0.5, 0),
        Size = UDim2.new(0, 3, 1, -2),
        BorderSizePixel = 0,
        Parent = fill,
    })
    AddCorner(tip, 2)
    BindTheme(tip, "BackgroundColor3", "Text")

    local control = { Root = root, Fill = fill, Value = 0, Shown = 0 }
    local numberHandle = nil

    local function updateValueLabel(v)
        if valueLabel then
            if opts.ShowValue == false then
                valueLabel.Text = ""
            else
                valueLabel.Text = FormatPct(v)
            end
        end
    end

    --[[ control.Set(value, animate?) — define o progresso (0..100). ]]
    function control.Set(value, animate)
        value = Clamp(tonumber(value) or 0, 0, 100)
        local from = control.Shown
        control.Value = value
        if numberHandle then
            numberHandle:Cancel()
            numberHandle = nil
        end
        local ratio = value / 100
        if animate == false or not CONFIG.Animations.Enabled then
            fill.Size = UDim2.new(ratio, 0, 1, 0)
            control.Shown = value
            updateValueLabel(value)
            return
        end
        Tween(fill, 0.7, { Size = UDim2.new(ratio, 0, 1, 0) }, Enum.EasingStyle.Quart)
        numberHandle = AnimateNumber(0.7, from, value, function(v)
            control.Shown = v
            updateValueLabel(v)
        end, nil, EaseOutCubic)
    end

    function control.Get()
        return control.Value
    end

    control.Set(opts.Value or 0, false)
    return control
end

--[[
  CreateCircularIndicator(opts) -> control
  Indicador circular tecnológico: anel de ticks que acendem conforme o valor,
  anel HUD externo giratório e porcentagem central. 100% procedural.
  Opções: Parent, Title, Value (0..100), Size (124), ColorKey ("Primary"),
          TickCount (40), ShowValue (true), LayoutOrder, Name.
  Control: { Root, Set(value, animate?), Get() }
  Exemplo:
      local cpu = CreateCircularIndicator({ Parent = body, Title = "CPU", Value = 72 })
      cpu.Set(90)
]]
local function CreateCircularIndicator(opts)
    opts = opts or {}
    local size = opts.Size or 124
    local tickCount = opts.TickCount or 40
    local colorKey = opts.ColorKey or "Primary"
    local hasTitle = opts.Title ~= nil
    local root = New("Frame", {
        Name = opts.Name or ("Circular_" .. tostring(opts.Title or "Indicator")),
        BackgroundTransparency = 1,
        Size = UDim2.new(0, size, 0, size + (hasTitle and 24 or 0)),
        LayoutOrder = opts.LayoutOrder or 0,
        Parent = opts.Parent,
    })
    local wheel = New("Frame", {
        Name = "Wheel",
        BackgroundTransparency = 1,
        Size = UDim2.new(0, size, 0, size),
        Position = UDim2.new(0.5, 0, 0, 0),
        AnchorPoint = Vector2.new(0.5, 0),
        Parent = root,
    })

    -- Anéis decorativos fixos.
    local outerRing = New("Frame", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.96, 0.96), Parent = wheel,
    })
    AddCorner(outerRing, 999)
    StyleStroke(outerRing, "Border", 1, 0.45)

    local innerRing = New("Frame", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.56, 0.56), Parent = wheel,
    })
    AddCorner(innerRing, 999)
    StyleStroke(innerRing, colorKey, 1, 0.65)

    -- Anel HUD giratório (fora dos ticks de valor).
    local rotSize = math.floor(size * 0.92)
    local rotating = CreateRotatingHUD(wheel, rotSize, colorKey, 10)

    -- Ticks de valor.
    local ticks = {}
    local tickRadius = size * 0.37
    for i = 1, tickCount do
        local angle = ((i - 1) / tickCount) * math.pi * 2 - math.pi / 2
        local major = (i % 5 == 0)
        local tick = New("Frame", {
            Name = "Tick" .. i,
            BackgroundTransparency = 0,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, math.cos(angle) * tickRadius, 0.5, math.sin(angle) * tickRadius),
            Size = UDim2.fromOffset(major and 3 or 2, major and 10 or 6),
            Rotation = math.deg(angle) + 90,
            BorderSizePixel = 0,
            Parent = wheel,
        })
        AddCorner(tick, 1)
        ticks[i] = tick
    end

    local valueLabel
    if opts.ShowValue ~= false then
        valueLabel = CreateText({
            Parent = wheel,
            Text = "0%",
            Style = "H1",
            Color = "Text",
            Align = "Center",
            Wrapped = false,
            Auto = false,
            AutoSize = Enum.AutomaticSize.None,
            Size = UDim2.new(0.8, 0, 0, size * 0.24),
            Position = UDim2.new(0.1, 0, 0.5, -size * 0.15),
            TextSize = math.max(16, math.floor(size * 0.19)),
            Name = "Value",
        })
        valueLabel.TextYAlignment = Enum.TextYAlignment.Center
        local sub = CreateText({
            Parent = wheel,
            Text = "PERCENT",
            Style = "Caption",
            Color = "TextMuted",
            Align = "Center",
            Wrapped = false,
            Auto = false,
            AutoSize = Enum.AutomaticSize.None,
            Size = UDim2.new(0.8, 0, 0, 14),
            Position = UDim2.new(0.1, 0, 0.5, size * 0.09),
            TextSize = 10,
            Name = "Sub",
        })
        sub.TextYAlignment = Enum.TextYAlignment.Center
    end

    if hasTitle then
        local title = CreateText({
            Parent = root,
            Text = opts.Title,
            Style = "Small",
            Color = "TextSecondary",
            Align = "Center",
            Wrapped = false,
            Auto = false,
            AutoSize = Enum.AutomaticSize.None,
            Size = UDim2.new(1, 0, 0, 20),
            Position = UDim2.new(0, 0, 0, size + 2),
            Name = "Title",
        })
        title.TextYAlignment = Enum.TextYAlignment.Center
    end

    local control = { Root = root, Value = 0, Shown = 0 }
    local handle = nil

    -- Pinta os ticks: os N primeiros ficam acesos, o resto apagado.
    local function paint(value, force)
        local activeCount = math.floor((Clamp(value, 0, 100) / 100) * tickCount + 0.5)
        if force then
            for i = 1, tickCount do
                ticks[i].BackgroundColor3 = (i <= activeCount) and T(colorKey) or T("Border")
            end
        else
            if activeCount > (control.ActiveCount or 0) then
                for i = (control.ActiveCount or 0) + 1, activeCount do
                    ticks[i].BackgroundColor3 = T(colorKey)
                end
            elseif activeCount < (control.ActiveCount or 0) then
                for i = activeCount + 1, (control.ActiveCount or 0) do
                    ticks[i].BackgroundColor3 = T("Border")
                end
            end
        end
        control.ActiveCount = activeCount
        if valueLabel then
            valueLabel.Text = FormatPct(value)
        end
    end

    --[[ control.Set(value, animate?) — anima o indicador até o valor (0..100). ]]
    function control.Set(value, animate)
        value = Clamp(tonumber(value) or 0, 0, 100)
        local from = control.Shown
        control.Value = value
        if handle then
            handle:Cancel()
            handle = nil
        end
        if animate == false or not CONFIG.Animations.Enabled then
            control.Shown = value
            paint(value, true)
            return
        end
        handle = AnimateNumber(0.9, from, value, function(v)
            control.Shown = v
            paint(v, false)
        end, nil, EaseOutCubic)
    end

    function control.Get()
        return control.Value
    end

    -- Atualiza as cores dos ticks quando o tema muda.
    AddThemeUpdater(function()
        paint(control.Shown, true)
    end)

    control.Set(opts.Value or 0, false)
    return control
end

--[[
  CreateBarChart(opts) -> control
  Gráfico de barras animado (dados fictícios de demonstração).
  Opções: Parent, Values (lista 0..100), Labels (opcional), Height (160),
          HighlightIndex (barra em destaque com a cor Accent),
          ColorKey ("Primary"), ColorKey2 ("Electric"), LayoutOrder, Name.
  Control: { Root, SetValues(values, animate?), Animate(), SetHighlight(index) }
  Exemplo:
      local chart = CreateBarChart({ Parent = body, Values = {42, 68, 55, 81, 64, 93}, HighlightIndex = 6 })
      chart.Animate()
]]
local function CreateBarChart(opts)
    opts = opts or {}
    local height = opts.Height or 160
    local values = opts.Values or { 42, 68, 55, 81, 64, 93, 71, 88 }
    local colorKey = opts.ColorKey or "Primary"
    local colorKey2 = opts.ColorKey2 or "Electric"
    local labelHeight = 18

    local root = New("Frame", {
        Name = opts.Name or "BarChart",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, height),
        LayoutOrder = opts.LayoutOrder or 0,
        Parent = opts.Parent,
    })

    local area = New("Frame", {
        Name = "BarsArea",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, -labelHeight),
        Parent = root,
    })

    -- Linhas de grade horizontais.
    for i = 1, 4 do
        local line = New("Frame", {
            Name = "GridLine" .. i,
            BackgroundTransparency = 0.72,
            Position = UDim2.new(0, 0, i / 5, 0),
            Size = UDim2.new(1, 0, 0, 1),
            BorderSizePixel = 0,
            ZIndex = 0,
            Parent = area,
        })
        BindTheme(line, "BackgroundColor3", "Border")
    end

    local bars = {}
    local labels = {}
    local barWidthScale = 0.56

    local control = {
        Root = root,
        HighlightIndex = opts.HighlightIndex,
        Values = {},
    }

    local function styleBar(index)
        local bar = bars[index]
        if not bar then
            return
        end
        local highlight = (index == control.HighlightIndex)
        local grad = bar:FindFirstChildOfClass("UIGradient")
        if grad then
            if highlight then
                grad.Color = ColorSequence.new(T("Accent"), T("Accent"))
            else
                grad.Color = ColorSequence.new(T(colorKey), T(colorKey2))
            end
        end
    end

    -- Cria as barras e os rótulos do eixo X.
    for i, value in ipairs(values) do
        local bar = New("Frame", {
            Name = "Bar" .. i,
            BackgroundTransparency = 0,
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new((i - 0.5) / #values, 0, 1, 0),
            Size = UDim2.new(barWidthScale / #values, 0, 0, 0),
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = area,
        })
        AddCorner(bar, 3)
        ApplyGradient(bar, colorKey, colorKey2, 90, NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(1, 0.25),
        }))
        bars[i] = bar
        control.Values[i] = value

        local caption = opts.Labels and opts.Labels[i] or string.format("%02d", i)
        local lbl = CreateText({
            Parent = root,
            Text = tostring(caption),
            Style = "Caption",
            Color = "TextMuted",
            Align = "Center",
            Wrapped = false,
            Auto = false,
            AutoSize = Enum.AutomaticSize.None,
            TextSize = 10,
            Size = UDim2.new(1 / #values, 0, 0, labelHeight - 2),
            Position = UDim2.new((i - 0.5) / #values, 0, 1, -labelHeight + 2),
            ZIndex = 3,
            Name = "Label" .. i,
        })
        lbl.TextYAlignment = Enum.TextYAlignment.Center
        labels[i] = lbl
        styleBar(i)
    end

    -- Atualiza o destaque quando o tema muda.
    AddThemeUpdater(function()
        for i = 1, #bars do
            styleBar(i)
        end
    end)

    --[[ control.SetValues(novosValores, animate?) — troca os dados do gráfico. ]]
    function control.SetValues(newValues, animate)
        for i, bar in ipairs(bars) do
            local v = Clamp(newValues[i] or 0, 0, 100)
            control.Values[i] = v
            local target = UDim2.new(bar.Size.X.Scale, 0, v / 100, 0)
            if animate == false or not CONFIG.Animations.Enabled then
                bar.Size = target
            else
                local delay = (i - 1) * 0.04
                if delay <= 0 then
                    Tween(bar, 0.55, { Size = target }, Enum.EasingStyle.Quart)
                else
                    task.delay(delay, function()
                        if State.Alive and bar.Parent then
                            Tween(bar, 0.55, { Size = target }, Enum.EasingStyle.Quart)
                        end
                    end)
                end
            end
        end
    end

    --[[ control.Animate() — anima todas as barras de 0 até os valores atuais. ]]
    function control.Animate()
        if CONFIG.Animations.Enabled then
            for i, bar in ipairs(bars) do
                bar.Size = UDim2.new(bar.Size.X.Scale, 0, 0, 0)
            end
        end
        control.SetValues(control.Values, true)
    end

    --[[ control.SetHighlight(index) — destaca uma barra com a cor Accent. ]]
    function control.SetHighlight(index)
        control.HighlightIndex = index
        for i = 1, #bars do
            styleBar(i)
        end
    end

    return control
end

--[[
  CreateSlider(opts) -> control
  Slider arrastável (mouse e toque) com rótulo, descrição e valor opcionais.
  Opções: Parent, Label, Description, Min (0), Max (100), Value (50),
          Step (nil = contínuo; ex.: 1, 5, 0.05), Unit ("%"), Format (função),
          Width? (Size), Height?, ShowMinMax (false), Callback(value),
          LayoutOrder, Name.
  Control: { Root, Set(value, silent?), Get(), Value, Callback }
  Exemplo:
      local s = CreateSlider({ Parent = body, Label = "Volume", Value = 64,
                               Callback = function(v) print(v) end })
      s.Set(80)  -- atualiza e dispara o Callback
]]
local function CreateSlider(opts)
    opts = opts or {}
    local minV = opts.Min or 0
    local maxV = opts.Max or 100
    if maxV <= minV then
        maxV = minV + 1
    end
    local step = opts.Step
    local unit = opts.Unit or ""
    local knobSize = 18
    local pad = knobSize / 2
    local trackAreaH = 26
    local hasHeader = opts.Label ~= nil
    local hasDesc = opts.Description ~= nil
    local headerH = hasHeader and (hasDesc and 38 or 20) or 0
    local totalH = opts.Height or (headerH + trackAreaH + (opts.ShowMinMax and 14 or 0))

    local root = New("Frame", {
        Name = opts.Name or ("Slider_" .. tostring(opts.Label or "Valor")),
        BackgroundTransparency = 1,
        Size = opts.Size or UDim2.new(1, 0, 0, totalH),
        LayoutOrder = opts.LayoutOrder or 0,
        Parent = opts.Parent,
    })
    root:SetAttribute("NeonKind", "Slider")

    local labelText, valueLabel
    if hasHeader then
        labelText = CreateText({
            Parent = root, Text = opts.Label, Style = "Body", Color = "Text",
            Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
            Size = UDim2.new(0.72, 0, 0, 20), Position = UDim2.new(0, 0, 0, 0), Name = "SliderLabel",
        })
        labelText.TextYAlignment = Enum.TextYAlignment.Center
        if hasDesc then
            local desc = CreateText({
                Parent = root, Text = opts.Description, Style = "Caption", Color = "TextMuted",
                Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
                Size = UDim2.new(0.72, 0, 0, 16), Position = UDim2.new(0, 0, 0, 20), Name = "SliderDesc",
            })
            desc.TextYAlignment = Enum.TextYAlignment.Center
        end
        valueLabel = CreateText({
            Parent = root, Text = "", Style = "Small", Color = "Primary", Align = "Right",
            Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
            Size = UDim2.new(0.28, 0, 0, 20), Position = UDim2.new(0.72, 0, 0, 0), Name = "SliderValue",
        })
        valueLabel.Font = Enum.Font.GothamMedium
        valueLabel.TextYAlignment = Enum.TextYAlignment.Center
    end

    -- Área de interação (maior que a trilha para facilitar o toque).
    local trackArea = New("Frame", {
        Name = "TrackArea",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 0, 0, headerH),
        Size = UDim2.new(1, 0, 0, trackAreaH),
        Active = true,
        Parent = root,
    })

    local trackH = opts.TrackHeight or 6
    local track = New("Frame", {
        Name = "Track",
        BackgroundTransparency = 0,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, pad, 0.5, 0),
        Size = UDim2.new(1, -pad * 2, 0, trackH),
        BorderSizePixel = 0,
        Parent = trackArea,
    })
    AddCorner(track, trackH)
    BindTheme(track, "BackgroundColor3", "Elevated")
    RegisterPanel(track, 0.1)
    StyleStroke(track, "Border", 1, 0.6)

    local fill = New("Frame", {
        Name = "Fill",
        BackgroundTransparency = 0,
        Size = UDim2.new(0, 0, 1, 0),
        BorderSizePixel = 0,
        Parent = track,
    })
    AddCorner(fill, trackH)
    ApplyGradient(fill, "Primary", "Electric", 0)

    local knob = New("Frame", {
        Name = "Knob",
        BackgroundTransparency = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, pad, 0.5, 0),
        Size = UDim2.fromOffset(knobSize, knobSize),
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = trackArea,
    })
    AddCorner(knob, 999)
    BindTheme(knob, "BackgroundColor3", "Primary")
    StyleStroke(knob, "Panel", 2, 0.05)
    local knobScale = New("UIScale", { Scale = 1, Parent = knob })

    -- Rótulos de mínimo/máximo (opcional), logo abaixo da trilha.
    if opts.ShowMinMax then
        CreateText({
            Parent = root, Text = tostring(minV) .. unit, Style = "Caption", Color = "TextMuted",
            Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
            Size = UDim2.new(0.4, 0, 0, 14), Position = UDim2.new(0, 4, 0, headerH + trackAreaH - 2), TextSize = 10,
        })
        CreateText({
            Parent = root, Text = tostring(maxV) .. unit, Style = "Caption", Color = "TextMuted", Align = "Right",
            Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
            Size = UDim2.new(0.4, 0, 0, 14), Position = UDim2.new(0.6, -4, 0, headerH + trackAreaH - 2), TextSize = 10,
        })
    end

    local control = { Root = root, Value = minV, Callback = opts.Callback, Min = minV, Max = maxV, Step = step }
    local dragging = false

    local function formatValue(v)
        if opts.Format then
            return opts.Format(v)
        end
        if step and step < 1 then
            return string.format("%.2f", v):gsub("0+$", ""):gsub("%.$", "") .. unit
        end
        return tostring(Round(v)) .. unit
    end

    local function paint(value)
        local t = Clamp((value - minV) / (maxV - minV), 0, 1)
        fill.Size = UDim2.new(t, 0, 1, 0)
        knob.Position = UDim2.new(t, pad * (1 - 2 * t), 0.5, 0)
        if valueLabel then
            valueLabel.Text = formatValue(value)
        end
    end

    local function normalize(raw)
        raw = Clamp(raw, minV, maxV)
        if step and step > 0 then
            raw = minV + math.floor((raw - minV) / step + 0.5) * step
            raw = Clamp(raw, minV, maxV)
        end
        return raw
    end

    --[[ control.Set(value, silent?) — define o valor; silencioso não chama Callback. ]]
    function control.Set(value, silent)
        local normalized = normalize(tonumber(value) or minV)
        local changed = normalized ~= control.Value
        control.Value = normalized
        paint(normalized)
        if changed and not silent and control.Callback then
            local ok, err = pcall(control.Callback, normalized)
            if not ok then
                warn("[NeonUI] Erro no Callback do slider: " .. tostring(err))
            end
        end
        return control
    end

    function control.Get()
        return control.Value
    end

    -- Converte posição X absoluta em valor.
    local function applyFromX(x)
        local absPos = trackArea.AbsolutePosition.X
        local usable = trackArea.AbsoluteSize.X - pad * 2
        local t = usable > 0 and Clamp((x - absPos - pad) / usable, 0, 1) or 0
        control.Set(minV + (maxV - minV) * t, false)
    end

    -- Ganchos usados pelas conexões globais de input (seção 6.1).
    control._dragUpdate = function(x)
        if dragging then
            applyFromX(x)
        end
    end
    control._dragEnd = function()
        dragging = false
        Tween(knobScale, 0.15, { Scale = 1 })
    end

    Connect(trackArea.InputBegan, function(input)
        local it = input.UserInputType
        if it == Enum.UserInputType.MouseButton1 or it == Enum.UserInputType.Touch then
            dragging = true
            ActiveSlider = control
            Tween(knobScale, 0.15, { Scale = 1.18 })
            applyFromX(input.Position.X)
        end
    end)

    -- Hover sutil na trilha.
    Connect(trackArea.MouseEnter, function()
        if not dragging then
            Tween(knobScale, 0.15, { Scale = 1.08 })
        end
    end)
    Connect(trackArea.MouseLeave, function()
        if not dragging then
            Tween(knobScale, 0.15, { Scale = 1 })
        end
    end)

    control.Value = normalize(opts.Value ~= nil and opts.Value or minV)
    paint(control.Value)
    return control
end

--[[
  CreateToggle(opts) -> control
  Chave liga/desliga animada. Clicar em qualquer lugar da linha alterna.
  Opções: Parent, Text, Description, Default (false), Callback(value),
          Size?, LayoutOrder, Name.
  Control: { Root, Set(value, silent?), Get(), Value }
  Exemplo:
      local tg = CreateToggle({ Parent = body, Text = "Animações", Default = true,
                                Callback = function(on) print(on) end })
]]
local function CreateToggle(opts)
    opts = opts or {}
    local hasText = opts.Text ~= nil
    local hasDesc = opts.Description ~= nil
    local root = New("Frame", {
        Name = opts.Name or ("Toggle_" .. tostring(opts.Text or "Opcao")),
        BackgroundTransparency = 1,
        Size = opts.Size or UDim2.new(1, 0, 0, hasDesc and 46 or 40),
        Active = true,
        LayoutOrder = opts.LayoutOrder or 0,
        Parent = opts.Parent,
    })
    root:SetAttribute("NeonKind", "Toggle")
    root:SetAttribute("Text", opts.Text or "")

    if hasText then
        local label = CreateText({
            Parent = root, Text = opts.Text, Style = "Body", Color = "Text",
            Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
            Size = UDim2.new(1, -64, 0, 20), Position = UDim2.new(0, 0, 0, hasDesc and 0 or 10), Name = "ToggleLabel",
        })
        label.TextYAlignment = Enum.TextYAlignment.Center
        if hasDesc then
            local desc = CreateText({
                Parent = root, Text = opts.Description, Style = "Caption", Color = "TextMuted",
                Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
                Size = UDim2.new(1, -64, 0, 16), Position = UDim2.new(0, 0, 0, 21), Name = "ToggleDesc",
            })
            desc.TextYAlignment = Enum.TextYAlignment.Center
        end
    end

    local switchW, switchH, knobSize = 46, 24, 20
    local switch = New("Frame", {
        Name = "Switch",
        BackgroundTransparency = 0,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(switchW, switchH),
        BorderSizePixel = 0,
        Parent = root,
    })
    AddCorner(switch, 999)
    local switchStroke = StyleStroke(switch, "Border", 1, 0.3)

    local knob = New("Frame", {
        Name = "Knob",
        BackgroundTransparency = 0,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 2, 0.5, 0),
        Size = UDim2.fromOffset(knobSize, knobSize),
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = switch,
    })
    AddCorner(knob, 999)

    local control = { Root = root, Value = false, Callback = opts.Callback }
    local tweens = {}

    local function cancelTweens()
        for _, tw in ipairs(tweens) do
            if tw then tw:Cancel() end
        end
        table.clear(tweens)
    end

    local function applyColors(instant, animate)
        cancelTweens()
        local on = control.Value
        local trackColor = on and T("Primary") or T("Elevated")
        local strokeColor = on and T("Primary") or T("Border")
        local knobColor = on and T("Background") or T("TextSecondary")
        if instant or not CONFIG.Animations.Enabled then
            switch.BackgroundColor3 = trackColor
            switchStroke.Color = strokeColor
            knob.BackgroundColor3 = knobColor
        else
            table.insert(tweens, Tween(switch, 0.18, { BackgroundColor3 = trackColor }))
            table.insert(tweens, Tween(switchStroke, 0.18, { Color = strokeColor }))
            table.insert(tweens, Tween(knob, 0.18, { BackgroundColor3 = knobColor }))
        end
        if animate == false then
            knob.Position = UDim2.new(0, on and (switchW - knobSize - 2) or 2, 0.5, 0)
        else
            Tween(knob, 0.2, { Position = UDim2.new(0, on and (switchW - knobSize - 2) or 2, 0.5, 0) }, Enum.EasingStyle.Back)
        end
    end

    --[[ control.Set(value, silent?) — liga/desliga com animação. ]]
    function control.Set(value, silent)
        value = value == true
        local changed = value ~= control.Value
        control.Value = value
        applyColors(false, true)
        if changed and not silent and control.Callback then
            local ok, err = pcall(control.Callback, value)
            if not ok then
                warn("[NeonUI] Erro no Callback do toggle: " .. tostring(err))
            end
        end
        return control
    end

    function control.Get()
        return control.Value
    end

    Connect(root.Activated, function()
        if State.Alive then
            control.Set(not control.Value, false)
        end
    end)

    AddThemeUpdater(function()
        applyColors(true, false)
    end)

    control.Value = opts.Default == true
    applyColors(true, false)
    return control
end

--[[
  CreateCheckbox(opts) -> control
  Caixa de seleção animada (marca aparece com escala + cor de acento).
  Opções: Parent, Text, Description, Default (false), Callback(value),
          Size?, LayoutOrder, Name.
  Control: { Root, Set(value, silent?), Get(), Value }
]]
local function CreateCheckbox(opts)
    opts = opts or {}
    local hasDesc = opts.Description ~= nil
    local root = New("Frame", {
        Name = opts.Name or ("Checkbox_" .. tostring(opts.Text or "Opcao")),
        BackgroundTransparency = 1,
        Size = opts.Size or UDim2.new(1, 0, 0, hasDesc and 46 or 38),
        Active = true,
        LayoutOrder = opts.LayoutOrder or 0,
        Parent = opts.Parent,
    })
    root:SetAttribute("NeonKind", "Checkbox")
    root:SetAttribute("Text", opts.Text or "")

    local box = New("Frame", {
        Name = "Box",
        BackgroundTransparency = 0,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(20, 20),
        BorderSizePixel = 0,
        Parent = root,
    })
    AddCorner(box, 5)
    local boxStroke = StyleStroke(box, "Border", 1.4, 0.25)
    local checkHolder = New("Frame", {
        Name = "CheckHolder",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Parent = box,
    })
    local checkIcon = CreateIcon("check", 14, "Background", checkHolder)
    checkIcon.Position = UDim2.fromScale(0.5, 0.5)
    checkIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    local checkScale = New("UIScale", { Scale = 0, Parent = checkHolder })

    if opts.Text then
        local label = CreateText({
            Parent = root, Text = opts.Text, Style = "Body", Color = "Text",
            Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
            Size = UDim2.new(1, -32, 0, 20), Position = UDim2.new(0, 32, 0, hasDesc and 2 or 9), Name = "CheckLabel",
        })
        label.TextYAlignment = Enum.TextYAlignment.Center
        if hasDesc then
            local desc = CreateText({
                Parent = root, Text = opts.Description, Style = "Caption", Color = "TextMuted",
                Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
                Size = UDim2.new(1, -32, 0, 16), Position = UDim2.new(0, 32, 0, 22), Name = "CheckDesc",
            })
            desc.TextYAlignment = Enum.TextYAlignment.Center
        end
    end

    local control = { Root = root, Value = false, Callback = opts.Callback }

    local function apply(instant)
        local on = control.Value
        local bg = on and T("Primary") or T("PanelHighlight")
        local stroke = on and T("Primary") or T("Border")
        if instant or not CONFIG.Animations.Enabled then
            box.BackgroundColor3 = bg
            boxStroke.Color = stroke
            checkHolder.Visible = on
            checkScale.Scale = on and 1 or 0
        else
            Tween(box, 0.16, { BackgroundColor3 = bg })
            Tween(boxStroke, 0.16, { Color = stroke })
            if on then
                checkHolder.Visible = true
                Tween(checkScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
            else
                Tween(checkScale, 0.14, { Scale = 0 })
                task.delay(0.14 / math.max(0.1, CONFIG.Animations.Speed), function()
                    if not control.Value then
                        checkHolder.Visible = false
                    end
                end)
            end
        end
    end

    --[[ control.Set(value, silent?) — marca/desmarca. ]]
    function control.Set(value, silent)
        value = value == true
        local changed = value ~= control.Value
        control.Value = value
        apply(false)
        if changed and not silent and control.Callback then
            local ok, err = pcall(control.Callback, value)
            if not ok then
                warn("[NeonUI] Erro no Callback do checkbox: " .. tostring(err))
            end
        end
        return control
    end

    function control.Get()
        return control.Value
    end

    Connect(root.Activated, function()
        if State.Alive then
            control.Set(not control.Value, false)
        end
    end)

    AddThemeUpdater(function()
        apply(true)
    end)

    control.Value = opts.Default == true
    apply(true)
    return control
end

--[[
  DROPDOWN — menu suspenso com overlay
  O painel de opções é criado em OverlayLayer (camada acima do dashboard),
  então nunca é cortado por ScrollingFrame/CanvasGroup. Um "catcher" invisível
  em tela cheia fecha o menu ao clicar/tocar fora. Fechar ao trocar de aba ou
  de layout é feito por CloseAllDropdowns().

  CreateDropdown(opts) -> control
  Opções: Parent, Options (lista de strings), Selected (valor ou índice inicial),
          Placeholder ("Selecione..."), Callback(value, index), Size?, MaxVisible (6),
          OptionHeight (36), LayoutOrder, Name.
  Control: { Root, Set(valueOrIndex, silent?), Get(), Value, Open(), Close() }
  Exemplo:
      local dd = CreateDropdown({ Parent = body, Options = GetThemeNames(),
                                  Selected = GetTheme(),
                                  Callback = function(v) SetTheme(v) end })
]]
local OpenDropdowns = {}

function CloseAllDropdowns()
    for control in pairs(OpenDropdowns) do
        if control.Close then
            control.Close()
        end
    end
end

local function CreateDropdown(opts)
    opts = opts or {}
    local options = opts.Options or {}
    local maxVisible = opts.MaxVisible or 6
    local optionHeight = opts.OptionHeight or 36
    local placeholder = opts.Placeholder or "Selecione..."

    local root = New("Frame", {
        Name = opts.Name or "Dropdown",
        BackgroundTransparency = 0,
        Size = opts.Size or UDim2.new(1, 0, 0, 42),
        BorderSizePixel = 0,
        Active = true,
        LayoutOrder = opts.LayoutOrder or 0,
        Parent = opts.Parent,
    })
    AddCorner(root, 8)
    BindTheme(root, "BackgroundColor3", "Panel")
    RegisterPanel(root, 0.1)
    local rootStroke = StyleStroke(root, "Border", 1, 0.25)
    root:SetAttribute("NeonKind", "Dropdown")

    local valueLabel = CreateText({
        Parent = root, Text = placeholder, Style = "Body", Color = "TextMuted",
        Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
        Size = UDim2.new(1, -46, 1, 0), Position = UDim2.new(0, 12, 0, 0), Name = "Value",
    })
    valueLabel.TextYAlignment = Enum.TextYAlignment.Center
    valueLabel.TextTruncate = Enum.TextTruncate.AtEnd

    local chevronHolder = New("Frame", {
        Name = "Chevron",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(16, 16),
        Parent = root,
    })
    local chevron = CreateIcon("chevron", 14, "TextSecondary", chevronHolder)
    chevron.Position = UDim2.fromScale(0.5, 0.5)
    chevron.AnchorPoint = Vector2.new(0.5, 0.5)

    local control = {
        Root = root,
        Value = nil,
        SelectedIndex = nil,
        Callback = opts.Callback,
        Options = options,
        _isOpen = false,
    }
    local overlay = nil
    local overlayConns = {}
    local optionRows = {}
    local hoveredIndex = nil

    local function localConnect(signal, fn)
        local c = signal:Connect(fn)
        table.insert(overlayConns, c)
        return c
    end

    local function applyRootColors(instant, hover)
        local bgTarget = hover and T("PanelHighlight") or T("Panel")
        local strokeTarget = (hover or control._isOpen) and T("Primary") or T("Border")
        if instant or not CONFIG.Animations.Enabled then
            root.BackgroundColor3 = bgTarget
            rootStroke.Color = strokeTarget
        else
            Tween(root, 0.15, { BackgroundColor3 = bgTarget })
            Tween(rootStroke, 0.15, { Color = strokeTarget })
        end
        if control.SelectedIndex then
            valueLabel.TextColor3 = T("Text")
        else
            valueLabel.TextColor3 = T("TextMuted")
        end
    end

    local function refreshOptionStyles()
        for i, row in ipairs(optionRows) do
            if row.Parent then
                local selected = (i == control.SelectedIndex)
                row.TextLabel.TextColor3 = selected and T("Primary") or (i == hoveredIndex and T("Text") or T("TextSecondary"))
                row.Bg.BackgroundTransparency = (i == hoveredIndex) and 0.45 or 1
                row.Bg.BackgroundColor3 = T("Elevated")
                row.Bar.BackgroundTransparency = selected and 0 or 1
                row.Bar.BackgroundColor3 = T("Primary")
            end
        end
    end

    local function close()
        if not control._isOpen then
            return
        end
        control._isOpen = false
        OpenDropdowns[control] = nil
        for _, c in ipairs(overlayConns) do
            c:Disconnect()
        end
        table.clear(overlayConns)
        table.clear(optionRows)
        if overlay then
            overlay:Destroy()
            overlay = nil
        end
        hoveredIndex = nil
        Tween(chevronHolder, 0.2, { Rotation = 0 })
        applyRootColors(false, false)
    end

    --[[ control.Set(valueOrIndex, silent?) — seleciona por valor (string) ou índice. ]]
    function control.Set(valueOrIndex, silent)
        local index = nil
        if type(valueOrIndex) == "number" then
            if options[valueOrIndex] ~= nil then
                index = valueOrIndex
            end
        elseif valueOrIndex ~= nil then
            for i, option in ipairs(options) do
                if option == valueOrIndex then
                    index = i
                    break
                end
            end
        end
        local changed = index ~= control.SelectedIndex
        control.SelectedIndex = index
        control.Value = index and options[index] or nil
        valueLabel.Text = control.Value or placeholder
        applyRootColors(true, false)
        refreshOptionStyles()
        if changed and index and not silent and control.Callback then
            local ok, err = pcall(control.Callback, control.Value, index)
            if not ok then
                warn("[NeonUI] Erro no Callback do dropdown: " .. tostring(err))
            end
        end
        return control
    end

    function control.Get()
        return control.Value, control.SelectedIndex
    end

    function control.Close()
        close()
    end

    --[[ control.Open() — abre o menu de opções no OverlayLayer. ]]
    function control.Open()
        if control._isOpen or not OverlayLayer or not State.Alive then
            return
        end
        CloseAllDropdowns()
        control._isOpen = true
        OpenDropdowns[control] = true
        Tween(chevronHolder, 0.2, { Rotation = 180 })
        applyRootColors(false, false)
        rootStroke.Color = T("Primary")

        local absPos = root.AbsolutePosition
        local absSize = root.AbsoluteSize
        local visibleCount = math.min(#options, maxVisible)
        local panelHeight = math.max(1, visibleCount) * optionHeight + 8

        overlay = New("Frame", {
            Name = "DropdownOverlay",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 60,
            Parent = OverlayLayer,
        })
        -- Catcher invisível: clique/toque fora fecha o menu.
        local catcher = New("TextButton", {
            Name = "Catcher",
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 60,
            Parent = overlay,
        })
        localConnect(catcher.Activated, function()
            close()
        end)

        local targetPos = UDim2.fromOffset(absPos.X, absPos.Y + absSize.Y + 6)
        local panel = New("ScrollingFrame", {
            Name = "Options",
            BackgroundTransparency = 0,
            Position = targetPos + UDim2.fromOffset(0, -6),
            Size = UDim2.fromOffset(absSize.X, panelHeight),
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ScrollBarThickness = 3,
            ScrollBarImageTransparency = 0.2,
            ClipsDescendants = true,
            ZIndex = 61,
            Parent = overlay,
        })
        AddCorner(panel, 8)
        BindTheme(panel, "BackgroundColor3", "PanelHighlight")
        BindTheme(panel, "ScrollBarImageColor3", "Primary")
        local panelStroke = StyleStroke(panel, "Primary", 1, 0.35)
        AddPadding(panel, 4, 0, 4, 0)
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 0),
            Parent = panel,
        })

        for i, option in ipairs(options) do
            local row = New("Frame", {
                Name = "Option" .. i,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, optionHeight),
                LayoutOrder = i,
                Active = true,
                ZIndex = 62,
                Parent = panel,
            })
            local bg = New("Frame", {
                Name = "Bg",
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                BorderSizePixel = 0,
                ZIndex = 62,
                Parent = row,
            })
            AddCorner(bg, 6)
            local bar = New("Frame", {
                Name = "Bar",
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 2, 0.5, 0),
                Size = UDim2.new(0, 3, 0, 16),
                BorderSizePixel = 0,
                ZIndex = 63,
                Parent = row,
            })
            AddCorner(bar, 2)
            local optLabel = CreateText({
                Parent = row, Text = tostring(option), Style = "Body", Color = "TextSecondary",
                Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
                Size = UDim2.new(1, -24, 1, 0), Position = UDim2.new(0, 12, 0, 0), ZIndex = 63, Name = "Label",
            })
            optLabel.TextYAlignment = Enum.TextYAlignment.Center
            optionRows[i] = { Frame = row, Bg = bg, Bar = bar, TextLabel = optLabel }

            localConnect(row.MouseEnter, function()
                hoveredIndex = i
                refreshOptionStyles()
            end)
            localConnect(row.MouseLeave, function()
                if hoveredIndex == i then
                    hoveredIndex = nil
                    refreshOptionStyles()
                end
            end)
            localConnect(row.Activated, function()
                local chosen = option
                local chosenIndex = i
                control.SelectedIndex = chosenIndex
                control.Value = chosen
                valueLabel.Text = chosen
                -- Dispara o Callback depois de fechar, para manter a ordem previsível.
                close()
                applyRootColors(true, false)
                if control.Callback then
                    local ok, err = pcall(control.Callback, chosen, chosenIndex)
                    if not ok then
                        warn("[NeonUI] Erro no Callback do dropdown: " .. tostring(err))
                    end
                end
            end)
        end
        refreshOptionStyles()
        -- Animação de abertura: desliza 6px para baixo.
        Tween(panel, 0.16, { Position = targetPos })
    end

    Connect(root.Activated, function()
        if not State.Alive then
            return
        end
        if control._isOpen then
            close()
        else
            control.Open()
        end
    end)
    Connect(root.MouseEnter, function()
        if not control._isOpen then
            applyRootColors(false, true)
        end
    end)
    Connect(root.MouseLeave, function()
        if not control._isOpen then
            applyRootColors(false, false)
        end
    end)

    AddThemeUpdater(function()
        applyRootColors(true, false)
        rootStroke.Color = control._isOpen and T("Primary") or T("Border")
        refreshOptionStyles()
    end)

    if opts.Selected ~= nil then
        control.Set(opts.Selected, true)
    else
        applyRootColors(true, false)
    end
    return control
end

--[[
  CreateNotification(opts) -> control
  Constrói o CARTÃO visual de uma notificação (sem agendar nada). Quem controla
  entrada, pilha e tempo é o Notify() da seção 14.
  Opções: Title ("Sistema"), Description (""), Type ("Information" | "Success" |
          "Warning" | "Error"), Width, Height.
  Control: { Root, AccentKey, CloseButton, OnClose, SetProgress(ratio) }
]]
local NOTIFICATION_TYPES = {
    Success     = { Key = "Success", Glyph = nil,     Label = "Success" },
    Warning     = { Key = "Warning", Glyph = "!",     Label = "Warning" },
    Error       = { Key = "Error",   Glyph = "×",     Label = "Error" },
    Information = { Key = "Info",    Glyph = "i",     Label = "Information" },
    -- Aliases em português (aceitos por conveniência):
    Sucesso     = { Key = "Success", Glyph = nil,     Label = "Success" },
    Aviso       = { Key = "Warning", Glyph = "!",     Label = "Warning" },
    Erro        = { Key = "Error",   Glyph = "×",     Label = "Error" },
    Informacao  = { Key = "Info",    Glyph = "i",     Label = "Information" },
    ["Informação"] = { Key = "Info",  Glyph = "i",     Label = "Information" },
}

local function CreateNotification(opts)
    opts = opts or {}
    local typeInfo = NOTIFICATION_TYPES[opts.Type or "Information"] or NOTIFICATION_TYPES.Information
    local accentKey = typeInfo.Key
    local width = opts.Width or CONFIG.Notifications.Width
    local height = opts.Height or CONFIG.Notifications.Height

    local root = New("Frame", {
        Name = "Notification",
        BackgroundTransparency = 0,
        Size = UDim2.fromOffset(width, height),
        BorderSizePixel = 0,
        Parent = opts.Parent,
    })
    AddCorner(root, 10)
    BindTheme(root, "BackgroundColor3", "Panel")
    RegisterPanel(root, 0.03)
    StyleStroke(root, accentKey, 1, 0.42, { Glow = true })

    -- Barra de acento à esquerda (cor do tipo).
    local accent = New("Frame", {
        Name = "Accent",
        BackgroundTransparency = 0,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.new(0, 3, 1, -20),
        BorderSizePixel = 0,
        Parent = root,
    })
    AddCorner(accent, 2)
    BindTheme(accent, "BackgroundColor3", accentKey)

    -- Selo do ícone (quadrado arredondado com a cor do tipo).
    local badge = New("Frame", {
        Name = "Badge",
        BackgroundTransparency = 0,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 18, 0.5, 0),
        Size = UDim2.fromOffset(32, 32),
        BorderSizePixel = 0,
        Parent = root,
    })
    AddCorner(badge, 8)
    BindTheme(badge, "BackgroundColor3", "Elevated")
    StyleStroke(badge, accentKey, 1.2, 0.35)

    if typeInfo.Glyph == nil then
        -- Sucesso: "check" procedural centralizado.
        local check = CreateIcon("check", 18, accentKey, badge)
        check.AnchorPoint = Vector2.new(0.5, 0.5)
        check.Position = UDim2.fromScale(0.56, 0.5)
    else
        local glyph = CreateText({
            Parent = badge, Text = typeInfo.Glyph, Style = "H2", Color = accentKey,
            Align = "Center", Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
            Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0, 0), Name = "Glyph",
        })
        glyph.TextYAlignment = Enum.TextYAlignment.Center
    end

    -- Título e descrição.
    local title = CreateText({
        Parent = root, Text = opts.Title or "System", Style = "H3", Color = "Text",
        Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
        Size = UDim2.new(1, -92, 0, 20), Position = UDim2.new(0, 60, 0, 13), Name = "Title",
    })
    title.TextYAlignment = Enum.TextYAlignment.Center
    title.TextTruncate = Enum.TextTruncate.AtEnd

    local desc = CreateText({
        Parent = root, Text = opts.Description or "", Style = "Small", Color = "TextSecondary",
        Wrapped = true, Auto = false, AutoSize = Enum.AutomaticSize.None,
        Size = UDim2.new(1, -76, 0, 34), Position = UDim2.new(0, 60, 0, 35), Name = "Description",
    })
    desc.TextTruncate = Enum.TextTruncate.AtEnd
    desc.TextYAlignment = Enum.TextYAlignment.Top

    local typeTag = CreateText({
        Parent = root, Text = string.upper(typeInfo.Label), Style = "Caption", Color = accentKey,
        Align = "Right", Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
        Size = UDim2.new(0, 70, 0, 20), Position = UDim2.new(1, -40, 0, 13), TextSize = 10, Name = "TypeTag",
    })
    typeTag.TextYAlignment = Enum.TextYAlignment.Center

    -- Botão fechar (X).
    local closeBtn = New("Frame", {
        Name = "Close",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -8, 0, 8),
        Size = UDim2.fromOffset(22, 22),
        Active = true,
        ZIndex = 3,
        Parent = root,
    })
    local closeBg = New("Frame", {
        Name = "CloseBg", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0, Parent = closeBtn,
    })
    AddCorner(closeBg, 6)
    BindTheme(closeBg, "BackgroundColor3", "Elevated")
    local closeIcon = CreateIcon("close", 10, "TextSecondary", closeBg)
    closeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    closeIcon.Position = UDim2.fromScale(0.5, 0.5)

    -- Barra de tempo restante (encolhe durante a exibição).
    local progress = New("Frame", {
        Name = "Timer",
        BackgroundTransparency = 0,
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 12, 1, -4),
        Size = UDim2.new(1, -24, 0, 2),
        BorderSizePixel = 0,
        Parent = root,
    })
    AddCorner(progress, 2)
    ApplyGradient(progress, accentKey, "Accent", 0)

    local control = {
        Root = root,
        AccentKey = accentKey,
        CloseButton = closeBtn,
        OnClose = nil,
    }

    function control.SetProgress(ratio)
        ratio = Clamp(ratio, 0, 1)
        progress.Size = UDim2.new(ratio, -24 * ratio, 0, 2)
        progress.BackgroundTransparency = ratio <= 0.001 and 1 or 0
        progress.Visible = ratio > 0.001
    end

    Connect(closeBtn.MouseEnter, function()
        Tween(closeBg, 0.12, { BackgroundTransparency = 0.45 })
    end)
    Connect(closeBtn.MouseLeave, function()
        Tween(closeBg, 0.12, { BackgroundTransparency = 1 })
    end)
    Connect(closeBtn.Activated, function()
        if control.OnClose then
            control.OnClose()
        end
    end)

    return control
end

--[[
  CreateTab(opts) -> control
  Item de navegação da sidebar com ícone, rótulo, indicador neon, hover e
  estados selecionado/normal adaptáveis ao modo de layout.
  Opções: Parent, Tab (entrada de CONFIG.Tabs), Index, OnSelect(tabId).
  Control: { Root, SetSelected(bool, instant?), ApplyMode(mode), Id }
]]
local function CreateTab(opts)
    local tab = opts.Tab
    local control = { Id = tab.Id, Selected = false, Hovered = false }
    local height = 48

    local root = New("Frame", {
        Name = "Tab_" .. tab.Id,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, height),
        Active = true,
        Parent = opts.Parent,
    })
    root:SetAttribute("NeonKind", "Tab")
    root:SetAttribute("NeonId", tab.Id)
    root:SetAttribute("Text", tab.Name)

    local pressScale = New("UIScale", { Scale = 1, Parent = root })

    -- Fundo de seleção: gradiente ciano que entra/sai em fade (CanvasGroup).
    local selectedBg = New("CanvasGroup", {
        Name = "SelectedBg",
        BackgroundTransparency = 0,
        BackgroundColor3 = Color3.new(1, 1, 1),
        Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0,
        GroupTransparency = 1,
        Parent = root,
    })
    AddCorner(selectedBg, 8)
    ApplyGradient(selectedBg, "Primary", "Primary", 0, NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.80),
        NumberSequenceKeypoint.new(0.55, 0.93),
        NumberSequenceKeypoint.new(1, 1),
    }))

    -- Fundo de hover separado.
    local hoverBg = New("Frame", {
        Name = "HoverBg",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0,
        Parent = root,
    })
    AddCorner(hoverBg, 8)
    BindTheme(hoverBg, "BackgroundColor3", "PanelHighlight")

    -- Indicador neon (barra lateral em wide/compact; barra inferior em mobile).
    local indicator = New("Frame", {
        Name = "Indicator",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.new(0, 3, 0, 24),
        BorderSizePixel = 0,
        Parent = root,
    })
    AddCorner(indicator, 2)
    BindTheme(indicator, "BackgroundColor3", "Primary")

    local indicatorGlow = New("Frame", {
        Name = "IndicatorGlow",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.new(0, 16, 0, 36),
        BorderSizePixel = 0,
        Parent = root,
    })
    ApplyGradient(indicatorGlow, "Primary", "Primary", 0, NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.55),
        NumberSequenceKeypoint.new(1, 1),
    }))

    -- Ícones em camadas (idle x ativo) para alternar cor com fade.
    local iconHolder = New("Frame", {
        Name = "IconHolder",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 17, 0.5, 0),
        Size = UDim2.fromOffset(22, 22),
        Parent = root,
    })
    local iconIdle = New("CanvasGroup", {
        Name = "IconIdle", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
        GroupTransparency = 0, Parent = iconHolder,
    })
    local idleIcon = CreateIcon(tab.Icon, 22, "TextSecondary", iconIdle)
    idleIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    idleIcon.Position = UDim2.fromScale(0.5, 0.5)

    local iconActive = New("CanvasGroup", {
        Name = "IconActive", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
        GroupTransparency = 1, Parent = iconHolder,
    })
    local activeIcon = CreateIcon(tab.Icon, 22, "Primary", iconActive)
    activeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    activeIcon.Position = UDim2.fromScale(0.5, 0.5)

    -- Rótulo da aba.
    local label = New("TextLabel", {
        Name = "Label",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -54, 1, 0),
        Position = UDim2.new(0, 46, 0, 0),
        Text = tab.Name,
        Font = Enum.Font.GothamMedium,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = root,
    })

    local mode = "wide"

    -- Cores e transparências de acordo com o estado atual.
    local function applyState(instant)
        local selected = control.Selected
        local hovered = control.Hovered and not selected
        local function set(obj, prop, value)
            if instant or not CONFIG.Animations.Enabled then
                obj[prop] = value
            else
                Tween(obj, 0.2, { [prop] = value })
            end
        end
        set(selectedBg, "GroupTransparency", selected and 0 or 1)
        set(hoverBg, "BackgroundTransparency", hovered and 0.5 or 1)
        set(indicator, "BackgroundTransparency", selected and 0 or 1)
        indicatorGlow.Visible = selected and mode ~= "mobile"
        set(indicatorGlow, "BackgroundTransparency", selected and 0 or 1)
        set(iconIdle, "GroupTransparency", selected and 1 or (hovered and 0.35 or 0))
        set(iconActive, "GroupTransparency", selected and 0 or (hovered and 0.45 or 1))
        local textColor = selected and T("Primary") or T("TextSecondary")
        if instant or not CONFIG.Animations.Enabled then
            label.TextColor3 = textColor
        else
            Tween(label, 0.2, { TextColor3 = textColor })
        end
        label.Font = selected and Enum.Font.GothamBold or Enum.Font.GothamMedium
    end

    --[[ control.ApplyMode(mode) — reposiciona ícone/rótulo/indicador. ]]
    function control.ApplyMode(newMode)
        mode = newMode
        if mode == "wide" then
            iconHolder.AnchorPoint = Vector2.new(0, 0.5)
            iconHolder.Position = UDim2.new(0, 15, 0.5, 0)
            iconHolder.Size = UDim2.fromOffset(22, 22)
            label.Visible = true
            label.Size = UDim2.new(1, -54, 1, 0)
            label.Position = UDim2.new(0, 46, 0, 0)
            label.TextSize = 15
            indicator.AnchorPoint = Vector2.new(0, 0.5)
            indicator.Position = UDim2.new(0, 0, 0.5, 0)
            indicator.Size = UDim2.new(0, 3, 0, 24)
            indicatorGlow.AnchorPoint = Vector2.new(0, 0.5)
            indicatorGlow.Position = UDim2.new(0, 0, 0.5, 0)
            indicatorGlow.Size = UDim2.new(0, 16, 0, 36)
        elseif mode == "compact" then
            iconHolder.AnchorPoint = Vector2.new(0.5, 0.5)
            iconHolder.Position = UDim2.fromScale(0.5, 0.5)
            iconHolder.Size = UDim2.fromOffset(22, 22)
            label.Visible = false
            indicator.AnchorPoint = Vector2.new(0, 0.5)
            indicator.Position = UDim2.new(0, 0, 0.5, 0)
            indicator.Size = UDim2.new(0, 3, 0, 24)
            indicatorGlow.AnchorPoint = Vector2.new(0, 0.5)
            indicatorGlow.Position = UDim2.new(0, 0, 0.5, 0)
            indicatorGlow.Size = UDim2.new(0, 14, 0, 34)
        else -- mobile: barra inferior, ícone em cima e rótulo pequeno embaixo
            local iconSize = 18
            iconHolder.AnchorPoint = Vector2.new(0.5, 0)
            iconHolder.Position = UDim2.new(0.5, 0, 0, 9)
            iconHolder.Size = UDim2.fromOffset(iconSize, iconSize)
            idleIcon.Size = UDim2.fromOffset(iconSize, iconSize)
            activeIcon.Size = UDim2.fromOffset(iconSize, iconSize)
            label.Visible = true
            label.Size = UDim2.new(1, -4, 0, 14)
            label.Position = UDim2.new(0, 2, 0, 31)
            label.TextSize = 11
            label.TextXAlignment = Enum.TextXAlignment.Center
            indicator.AnchorPoint = Vector2.new(0.5, 1)
            indicator.Position = UDim2.new(0.5, 0, 1, -2)
            indicator.Size = UDim2.new(0, 26, 0, 3)
            indicatorGlow.Visible = false
        end
        if mode ~= "mobile" then
            label.TextXAlignment = Enum.TextXAlignment.Left
            idleIcon.Size = UDim2.fromOffset(22, 22)
            activeIcon.Size = UDim2.fromOffset(22, 22)
        end
        applyState(true)
    end

    --[[ control.SetSelected(selected, instant?) ]]
    function control.SetSelected(selected, instant)
        control.Selected = selected == true
        applyState(instant == true)
    end

    Connect(root.MouseEnter, function()
        if not control.Hovered then
            control.Hovered = true
            applyState(false)
        end
    end)
    Connect(root.MouseLeave, function()
        if control.Hovered then
            control.Hovered = false
            applyState(false)
        end
    end)
    Connect(root.Activated, function()
        if not State.Alive or control.Selected then
            return
        end
        -- Pequeno "press" visual antes de avisar a sidebar.
        pressScale.Scale = 0.97
        Tween(pressScale, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
        if opts.OnSelect then
            opts.OnSelect(tab.Id)
        end
    end)

    AddThemeUpdater(function()
        applyState(true)
    end)

    control.Root = root
    control.Label = label
    control.Indicator = indicator
    return control
end

--================================================================================
-- 8. LOADING SCREEN  (TELA DE CARREGAMENTO SIMULADA)
--================================================================================
--[[
  Recria a estética da imagem de referência 3:
    • fundo escuro com brilhos suaves, feixes de luz diagonais e partículas
    • chip "Loading..." centralizado acima do painel
    • painel de vidro translúcido com borda ciano dupla + aura
    • barra de progresso em pílula com preenchimento neon animado (TweenService)
    • porcentagem dinâmica ao lado da barra
    • estágio atual acima da barra
    • caixa de dicas rotativas com cantos HUD
    • ao chegar a 100%: "Loaded Successfully", pausa curta, fade cinematográfico
      e entrada animada do dashboard

  IMPORTANTE: é uma SIMULAÇÃO VISUAL. O script NÃO carrega recursos externos;
  a interface real já está pronta por baixo — o loading só apresenta o progresso.

  CONFIGURAÇÃO: veja CONFIG.Loading na seção 1 (durações, textos, dicas...).
]]

local Loading = {
    Root = nil,
    Panel = nil,
    PanelScale = nil,
    Chip = nil,
    ChipLabel = nil,
    BarTrack = nil,
    BarFill = nil,
    BarRow = nil,
    PercentLabel = nil,
    StageLabel = nil,
    StageDot = nil,
    TipBox = nil,
    TipLabel = nil,
    Active = false,
    Progress = 0,
    StageElapsedPulse = 0,
}

--[[
  ComputeStagePlan() -> plan, totalDuration
  Lê CONFIG.Loading.Stages, aplica os limites MinimumDuration / MaximumDuration
  (ajustando proporcionalmente todas as durações) e devolve a linha do tempo:
      plan[i] = { Name, Duration, From (%), To (%) }
]]
local function ComputeStagePlan()
    local stages = CONFIG.Loading.Stages or {}
    local raw = {}
    local rawTotal = 0
    for _, stage in ipairs(stages) do
        local d = math.max(0.05, tonumber(stage.Duration) or 1)
        table.insert(raw, { Name = stage.Name or "Loading...", Duration = d })
        rawTotal = rawTotal + d
    end
    if #raw == 0 then
        raw = { { Name = "Loading...", Duration = 1 } }
        rawTotal = 1
    end

    local minDur = math.max(0.2, tonumber(CONFIG.Loading.MinimumDuration) or 1)
    local maxDur = math.max(minDur, tonumber(CONFIG.Loading.MaximumDuration) or minDur)
    local total = Clamp(rawTotal, minDur, maxDur)
    local scale = total / rawTotal

    local plan = {}
    local cursor = 0
    for _, stage in ipairs(raw) do
        local d = stage.Duration * scale
        local from = (cursor / total) * 100
        cursor = cursor + d
        local to = (cursor / total) * 100
        table.insert(plan, { Name = stage.Name, Duration = d, From = from, To = to })
    end
    return plan, total
end

--[[ UpdateLoadingProgress(pct) — atualiza a barra e a porcentagem (sem tween:
  a suavidade vem do loop de estágios, que calcula o valor quadro a quadro). ]]
local function UpdateLoadingProgress(pct)
    pct = Clamp(pct, 0, 100)
    Loading.Progress = pct
    if Loading.BarFill then
        Loading.BarFill.Size = UDim2.new(pct / 100, 0, 1, -4)
    end
    if Loading.PercentLabel then
        local shown = math.floor(pct + 0.0001)
        if shown > 100 then
            shown = 100
        end
        Loading.PercentLabel.Text = tostring(shown) .. "%"
    end
end

--[[ SetLoadingStage(texto, chaveDeCor?) — troca o texto do estágio atual. ]]
local function SetLoadingStage(text, colorKey)
    if not Loading.StageLabel then
        return
    end
    Loading.StageLabel.Text = text
    Loading.StageLabel.TextColor3 = T(colorKey or "TextSecondary")
    Loading.StageLabel.TextTransparency = 0.25
    Tween(Loading.StageLabel, 0.25, { TextTransparency = 0 })
end

--[[ LayoutLoading() — dimensiona painel, chip e alça de acordo com a tela. ]]
local function LayoutLoading()
    if not Loading.Root or not Loading.Panel then
        return
    end
    local vp = State.Viewport
    local panelW = math.floor(Clamp(vp.X * 0.56, 280, 760))
    local panelH = math.floor(Clamp(vp.Y * 0.46, 248, 360))
    Loading.Panel.Size = UDim2.fromOffset(panelW, panelH)
    Loading.PanelScale.Scale = 1
    Loading.Chip.Position = UDim2.new(0.5, 0, 0.5, -(panelH / 2 + 42))
    Loading.ChipLabel.TextSize = vp.X < 520 and 20 or 24
    if Loading.TipBox then
        Loading.TipBox.Size = UDim2.new(1, vp.X < 520 and -56 or -140, 0, 66)
    end
    if Loading.BarRow then
        Loading.BarRow.Size = UDim2.new(1, vp.X < 520 and -44 or -104, 0, 34)
    end
end

--[[ Construção da tela de carregamento (chamada por ShowLoadingScreen). ]]
local function BuildLoadingScreen()
    local loadCfg = CONFIG.Loading

    -- CanvasGroup raiz: permite o fade-out de TUDO com um único tween.
    local root = New("CanvasGroup", {
        Name = "LoadingRoot",
        BackgroundTransparency = 0,
        BackgroundColor3 = Color3.new(1, 1, 1),
        Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0,
        GroupTransparency = 0,
        ZIndex = 50,
        Parent = RootLayer,
    })
    ApplyGradient(root, "Background", "Background2", 90)
    Loading.Root = root

    -- Brilhos suaves de fundo ("blur" simulado).
    local blobs = {
        { x = 0.14, y = 0.18, d = 460, key = "Electric", alpha = 0.94, period = 5.0, phase = 0 },
        { x = 0.86, y = 0.78, d = 520, key = "Primary",  alpha = 0.95, period = 6.4, phase = 1.2 },
        { x = 0.78, y = 0.12, d = 320, key = "Accent",   alpha = 0.965, period = 7.2, phase = 2.4 },
        { x = 0.10, y = 0.88, d = 360, key = "Deep",     alpha = 0.9,  period = 5.8, phase = 0.6 },
    }
    for i, b in ipairs(blobs) do
        local blob = New("Frame", {
            Name = "Blob" .. i,
            BackgroundTransparency = b.alpha,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(b.x, b.y),
            Size = UDim2.fromOffset(b.d, b.d),
            BorderSizePixel = 0,
            Parent = root,
        })
        AddCorner(blob, 999)
        BindTheme(blob, "BackgroundColor3", b.key)
        AddPulse(blob, "BackgroundTransparency", b.alpha - 0.03, 0.04, b.period, b.phase)
    end

    -- Feixes de luz diagonais que cruzam a tela lentamente.
    local beams = {}
    for i = 1, 2 do
        local beam = New("Frame", {
            Name = "Beam" .. i,
            BackgroundTransparency = 0,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(-0.3 + i * 0.4, 0.5),
            Size = UDim2.new(0, i == 1 and 2 or 1, 1.7, 0),
            Rotation = 24,
            BorderSizePixel = 0,
            Parent = root,
        })
        ApplyGradient(beam, i == 1 and "Primary" or "Electric", i == 1 and "Primary" or "Electric", 90, NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0.72),
            NumberSequenceKeypoint.new(1, 1),
        }))
        beams[i] = beam
    end
    AmbientAdd(function(dt, time)
        if not root.Parent then
            return false
        end
        beams[1].Position = UDim2.fromScale(-0.25 + ((time * 0.035) % 0.9), 0.5)
        beams[2].Position = UDim2.fromScale(1.1 - ((time * 0.024 + 0.4) % 1.1), 0.5)
        return true
    end)

    -- Partículas flutuantes.
    local loadParticles = {}
    for i = 1, 12 do
        local dot = New("Frame", {
            Name = "LoadParticle" .. i,
            BackgroundTransparency = 0.35,
            Size = UDim2.fromOffset(i % 3 == 0 and 3 or 2, i % 3 == 0 and 3 or 2),
            BorderSizePixel = 0,
            Parent = root,
        })
        AddCorner(dot, 999)
        BindTheme(dot, "BackgroundColor3", i % 4 == 0 and "Accent" or "Primary")
        loadParticles[i] = {
            frame = dot,
            x = ((i * 0.61803) % 1),
            y = ((i * 0.371) % 1),
            speed = 0.012 + (i % 5) * 0.004,
            drift = ((i % 3) - 1) * 0.006,
        }
    end
    AmbientAdd(function(dt, time)
        if not root.Parent then
            return false
        end
        for _, p in ipairs(loadParticles) do
            p.y = (p.y + p.speed * dt) % 1
            local x = (p.x + math.sin(time * 0.6 + p.x * 12) * 0.01 + p.drift * time * 0.05) % 1
            p.frame.Position = UDim2.fromScale(x, 1 - p.y)
            p.frame.BackgroundTransparency = 0.3 + 0.35 * (0.5 + 0.5 * math.sin(time * 1.4 + p.x * 20))
        end
        return true
    end)

    -- Chip "Loading..." acima do painel.
    local titleText = loadCfg.Title or "Loading..."
    local textW = MeasureText(titleText, 24, Enum.Font.GothamMedium).X
    local chipW = math.max(170, math.floor(textW + 64))
    local chip = New("Frame", {
        Name = "LoadingChip",
        BackgroundTransparency = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, -220),
        Size = UDim2.fromOffset(chipW, 44),
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = root,
    })
    AddCorner(chip, 9)
    BindTheme(chip, "BackgroundColor3", "Panel")
    RegisterPanel(chip, 0.12)
    StyleStroke(chip, "Primary", 1, 0.45, { Glow = true })
    local chipLabel = CreateText({
        Parent = chip, Text = titleText, Style = "H1", Color = "Primary", Align = "Center",
        Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
        Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0, 0), TextSize = 24, Name = "ChipLabel",
    })
    chipLabel.TextYAlignment = Enum.TextYAlignment.Center
    chipLabel.Font = Enum.Font.GothamMedium
    chipLabel.TextColor3 = Mix(T("Text"), T("Primary"), 0.55)
    AddThemeUpdater(function()
        chipLabel.TextColor3 = Mix(T("Text"), T("Primary"), 0.55)
    end)
    AddPulse(chipLabel, "TextTransparency", 0, 0.25, 2.2, 0)
    Loading.Chip = chip
    Loading.ChipLabel = chipLabel

    -- Painel de vidro translúcido.
    local panel = New("Frame", {
        Name = "LoadingPanel",
        BackgroundTransparency = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(640, 300),
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = root,
    })
    AddCorner(panel, 12)
    BindTheme(panel, "BackgroundColor3", "Panel")
    RegisterPanel(panel, 0.1)
    local panelStroke = StyleStroke(panel, "Secondary", 1.2, 0.15, { Glow = true })
    panelStroke.Transparency = 0.15

    -- Véu de vidro (gradiente vertical suave).
    local panelSheen = New("Frame", {
        Name = "Sheen", BackgroundTransparency = 0, Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0, Active = false, ZIndex = 2, Parent = panel,
    })
    AddCorner(panelSheen, 12)
    ApplyGradient(panelSheen, "PanelHighlight", "Background2", 90, NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.82),
        NumberSequenceKeypoint.new(0.5, 0.92),
        NumberSequenceKeypoint.new(1, 0.86),
    }))

    -- Borda interna (borda dupla como na referência).
    local innerBorder = New("Frame", {
        Name = "InnerBorder", BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 1, -16),
        ZIndex = 3, Parent = panel,
    })
    AddCorner(innerBorder, 8)
    StyleStroke(innerBorder, "Secondary", 1, 0.55)

    -- Aura externa do painel (criada depois de parentear, pois é irmã do painel).
    AttachAura(panel, "Primary", 9, 0.87, 2)
    local panelScale = New("UIScale", { Scale = 1, Parent = panel })
    Loading.Panel = panel
    Loading.PanelScale = panelScale

    -- Linha do estágio atual (acima da barra).
    local stageRow = New("Frame", {
        Name = "StageRow", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, -66), Size = UDim2.new(1, -104, 0, 20),
        ZIndex = 4, Parent = panel,
    })
    local stageDot = New("Frame", {
        Name = "StageDot", BackgroundTransparency = 0, Size = UDim2.fromOffset(6, 6),
        Position = UDim2.new(0, 2, 0.5, -3), BorderSizePixel = 0, ZIndex = 4, Parent = stageRow,
    })
    AddCorner(stageDot, 999)
    BindTheme(stageDot, "BackgroundColor3", "Primary")
    AddPulse(stageDot, "BackgroundTransparency", 0, 0.6, 1.3, 0)
    local stageLabel = CreateText({
        Parent = stageRow, Text = "Initializing Interface...", Style = "Small", Color = "TextSecondary",
        Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
        Size = UDim2.new(1, -18, 1, 0), Position = UDim2.new(0, 16, 0, 0), ZIndex = 4, Name = "StageLabel",
    })
    stageLabel.TextYAlignment = Enum.TextYAlignment.Center
    stageLabel.TextTruncate = Enum.TextTruncate.AtEnd
    Loading.StageLabel = stageLabel
    Loading.StageDot = stageDot

    -- Linha da barra: trilha + preenchimento + porcentagem.
    local barRow = New("Frame", {
        Name = "BarRow", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, -28), Size = UDim2.new(1, -104, 0, 36),
        ZIndex = 4, Parent = panel,
    })
    local barTrack = New("Frame", {
        Name = "BarTrack", BackgroundTransparency = 0, AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, loadCfg.ShowPercentage and -86 or 0, 0, 20),
        BorderSizePixel = 0, ZIndex = 4, Parent = barRow,
    })
    AddCorner(barTrack, 10)
    BindTheme(barTrack, "BackgroundColor3", "Background2")
    RegisterPanel(barTrack, 0.02)
    StyleStroke(barTrack, "Secondary", 1, 0.3, { Glow = true })
    AttachAura(barTrack, "Primary", 4, 0.88, 2)
    Loading.BarTrack = barTrack

    local barFill = New("Frame", {
        Name = "BarFill", BackgroundTransparency = 0, AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.new(0, 0, 1, -4),
        BorderSizePixel = 0, ZIndex = 5, Parent = barTrack,
    })
    AddCorner(barFill, 8)
    local fillGradient = ApplyGradient(barFill, "Primary", "Primary", 0)
    -- Gradiente mais rico: Secondary -> Primary -> (Primary clareado).
    fillGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, T("Secondary")),
        ColorSequenceKeypoint.new(0.55, T("Primary")),
        ColorSequenceKeypoint.new(1, Mix(T("Primary"), Color3.new(1, 1, 1), 0.35)),
    })
    AddThemeUpdater(function()
        fillGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, T("Secondary")),
            ColorSequenceKeypoint.new(0.55, T("Primary")),
            ColorSequenceKeypoint.new(1, Mix(T("Primary"), Color3.new(1, 1, 1), 0.35)),
        })
    end)
    local fillStroke = StyleStroke(barFill, "Primary", 1.5, 0.25, { Glow = true })
    fillStroke.Transparency = 0.25
    Loading.BarFill = barFill

    local pctLabel = CreateText({
        Parent = barRow, Text = "0%", Style = "H1", Color = "Primary", Align = "Right",
        Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
        Size = UDim2.new(0, 78, 1, 0), Position = UDim2.new(1, 0, 0, 0), ZIndex = 4, Name = "Percent",
    })
    pctLabel.AnchorPoint = Vector2.new(1, 0.5)
    pctLabel.Position = UDim2.new(1, 0, 0.5, 0)
    pctLabel.TextYAlignment = Enum.TextYAlignment.Center
    pctLabel.Font = Enum.Font.GothamMedium
    pctLabel.TextSize = 30
    pctLabel.Visible = loadCfg.ShowPercentage ~= false
    Loading.PercentLabel = pctLabel
    Loading.BarRow = barRow

    -- Caixa de dicas (abaixo da barra) com cantos HUD.
    local tipBox = New("Frame", {
        Name = "TipBox", BackgroundTransparency = 0, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 62), Size = UDim2.new(1, -140, 0, 66),
        BorderSizePixel = 0, ZIndex = 4, Parent = panel,
    })
    AddCorner(tipBox, 8)
    BindTheme(tipBox, "BackgroundColor3", "PanelHighlight")
    RegisterPanel(tipBox, 0.16)
    StyleStroke(tipBox, "Border", 1, 0.4)

    -- Cantos em "L" da caixa de dicas.
    local function tipCorner(ax, ay)
        local h = New("Frame", {
            BackgroundTransparency = 0, BorderSizePixel = 0,
            AnchorPoint = Vector2.new(ax, ay),
            Position = UDim2.new(ax, ax == 0 and 4 or -4, ay, ay == 0 and 4 or -4),
            Size = UDim2.fromOffset(9, 2), ZIndex = 5, Parent = tipBox,
        })
        local v = New("Frame", {
            BackgroundTransparency = 0, BorderSizePixel = 0,
            AnchorPoint = Vector2.new(ax, ay),
            Position = UDim2.new(ax, ax == 0 and 4 or -4, ay, ay == 0 and 4 or -4),
            Size = UDim2.fromOffset(2, 9), ZIndex = 5, Parent = tipBox,
        })
        BindTheme(h, "BackgroundColor3", "Primary")
        BindTheme(v, "BackgroundColor3", "Primary")
    end
    tipCorner(0, 0)
    tipCorner(1, 0)
    tipCorner(0, 1)
    tipCorner(1, 1)

    local tipLabel = CreateText({
        Parent = tipBox, Text = (loadCfg.Tips and loadCfg.Tips[1]) or "", Style = "Small",
        Color = "TextSecondary", Align = "Center", Wrapped = true, Auto = false,
        AutoSize = Enum.AutomaticSize.None, Size = UDim2.new(1, -28, 1, -12),
        Position = UDim2.new(0, 14, 0, 6), ZIndex = 5, Name = "TipLabel",
    })
    tipLabel.TextYAlignment = Enum.TextYAlignment.Center
    tipLabel.TextSize = 12
    Loading.TipBox = tipBox
    Loading.TipLabel = tipLabel
    tipBox.Visible = loadCfg.ShowTips ~= false

    -- Microtexto decorativo.
    local micro = CreateText({
        Parent = panel, Text = "NEON UI FRAMEWORK // v" .. tostring(CONFIG.Version) .. " // SIMULAÇÃO VISUAL",
        Style = "Caption", Color = "TextMuted", Align = "Right", Wrapped = false, Auto = false,
        AutoSize = Enum.AutomaticSize.None, Size = UDim2.new(0.7, 0, 0, 14),
        Position = UDim2.new(0.28, 0, 1, -22), ZIndex = 4, TextSize = 10, Name = "Micro",
    })
    micro.TextYAlignment = Enum.TextYAlignment.Center

    LayoutLoading()
end

--[[
  RunLoadingSequence() — corrotina que executa a simulação de carregamento.
  Usa um único laço com task.wait(); o progresso de cada estágio é calculado
  por interpolação com easing (suave), e a barra/porcentagem são atualizadas
  quadro a quadro. As dicas trocam a cada CONFIG.Loading.TipInterval segundos.
]]
local function RunLoadingSequence()
    local loadCfg = CONFIG.Loading
    local plan = ComputeStagePlan()
    local totalTip = loadCfg.Tips and #loadCfg.Tips or 0
    local tipIndex = 1
    local tipTimer = 0
    local tipFading = false

    -- Atraso mínimo para o primeiro quadro do painel aparecer antes de animar.
    task.wait(0.15)
    if not State.Alive then return end

    -- Animação de entrada do painel de carregamento.
    Loading.PanelScale.Scale = 0.96
    Tween(Loading.PanelScale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)

    for _, stage in ipairs(plan) do
        if not State.Alive then return end
        SetLoadingStage(stage.Name, "TextSecondary")
        local elapsed = 0
        while elapsed < stage.Duration do
            if not State.Alive then return end
            local dt = task.wait()
            if not State.Alive then return end
            if not Loading.Root or not Loading.Root.Parent then return end
            elapsed = elapsed + dt

            -- Progresso suave do estágio (easeInOutQuad).
            local t = Clamp(elapsed / stage.Duration, 0, 1)
            local eased = EaseInOutQuad(t)
            UpdateLoadingProgress(stage.From + (stage.To - stage.From) * eased)

            -- Rotação das dicas.
            if totalTip > 1 and loadCfg.ShowTips ~= false then
                tipTimer = tipTimer + dt
                if tipTimer >= (loadCfg.TipInterval or 2.5) and not tipFading then
                    tipTimer = 0
                    tipFading = true
                    local nextIndex = (tipIndex % totalTip) + 1
                    Tween(Loading.TipLabel, 0.22, { TextTransparency = 1 })
                    task.delay(math.max(0.05, 0.24 / math.max(0.1, CONFIG.Animations.Speed)), function()
                        if not State.Alive or not Loading.TipLabel then return end
                        tipIndex = nextIndex
                        Loading.TipLabel.Text = loadCfg.Tips[tipIndex]
                        Tween(Loading.TipLabel, 0.26, { TextTransparency = 0 })
                        tipFading = false
                    end)
                end
            end
        end
        UpdateLoadingProgress(stage.To)
    end

    if not State.Alive then return end

    -- 100%: mostra "Loaded Successfully".
    UpdateLoadingProgress(100)
    if Loading.StageLabel then
        Loading.StageLabel.TextColor3 = T("Success")
        Tween(Loading.StageLabel, 0.2, { TextColor3 = T("Primary") })
    end
    SetLoadingStage(loadCfg.SuccessText or "Loaded Successfully", "Primary")
    if Loading.StageDot then
        Loading.StageDot.BackgroundColor3 = T("Success")
    end
    if Loading.PercentLabel then
        Loading.PercentLabel.TextColor3 = T("Success")
    end

    -- Pausa curta para o jogador ler "Loaded Successfully".
    task.wait(math.max(0.1, loadCfg.HoldOnComplete or 0.9))
    if not State.Alive then return end

    -- Transição cinematográfica: dashboard entra enquanto o loading some.
    State.Loaded = true
    PlayDashboardEntrance()
    Tween(Loading.Root, 0.55, { GroupTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    Tween(Loading.PanelScale, 0.6, { Scale = 1.045 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    task.wait(0.62 / math.max(0.1, CONFIG.Animations.Speed))
    if Loading.Root then
        Loading.Root:Destroy()
    end
    Loading.Root = nil
    Loading.Panel = nil
    Loading.Active = false
    State.Loading = false
    State.Ready = true

    -- Boas-vindas discreta.
    task.wait(0.25)
    if State.Alive then
        Notify({
            Title = "Sistema",
            Description = "Interface carregada com sucesso. Bem-vindo ao " .. CONFIG.Title .. ".",
            Duration = 4,
            Type = "Success",
        })
    end
end

--[[
  ShowLoadingScreen() — monta e inicia a tela de carregamento.
  Se CONFIG.Loading.Enabled == false, pula direto para o dashboard.
]]
local function ShowLoadingScreen()
    if not CONFIG.Loading.Enabled then
        State.Loaded = true
        State.Ready = true
        PlayDashboardEntrance()
        task.delay(0.5, function()
            if State.Alive then
                Notify({
                    Title = "Sistema",
                    Description = "Dashboard pronto. Loading desativado na configuração.",
                    Duration = 3.5,
                    Type = "Information",
                })
            end
        end)
        return
    end
    if Loading.Root then
        return
    end
    State.Loading = true
    BuildLoadingScreen()
    task.spawn(RunLoadingSequence)
end

--================================================================================
-- 9. MAIN DASHBOARD  (ESTRUTURA PRINCIPAL)
--================================================================================
--[[
  Composição (inspirada na imagem de referência 2):
    • Fundo escuro com gradiente animado, grade sutil, brilhos e partículas
    • Dashboard central de vidro (CanvasGroup + UICorner + UIStroke + aura)
    • Sidebar à esquerda (seção 10) com logo e 5 abas
    • Header com título personalizável, subtítulo HUD, linha decorativa animada
      e campo de busca no canto superior direito
    • Área de conteúdo (seção 11) com as abas
    • Linha de varredura (scanline) e camada de notificações
]]

-- Referências internas adicionais do dashboard.
local DashboardStroke = nil
local HeaderDeco = nil
local HeaderLinePulse = nil
local HeaderLinePulse2 = nil
local SidebarDivider = nil
local DashboardEntrancePlayed = false

-- Encaminhamentos internos (definidos na seção 10).
local BuildSidebar
local ApplySidebarLayout
local AnimateSidebarEntrance

--[[
  CreateSearchBox(parent) -> control
  Campo de busca do header: ícone de lupa, TextBox, borda que acende ao focar
  e linha de foco animada. Ao pressionar Enter, dispara o Callback (padrão:
  notificação informativa — troque por sua lógica de busca real).

  Para integrar com uma busca de verdade, edite SearchBox.OnSubmit:
      SearchBox.OnSubmit = function(texto) MinhaBusca(texto) end
]]
local function CreateSearchBox(parent)
    local root = New("Frame", {
        Name = "SearchBox",
        BackgroundTransparency = 0,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -26, 0, 24),
        Size = UDim2.fromOffset(300, 44),
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = parent,
    })
    AddCorner(root, 9)
    BindTheme(root, "BackgroundColor3", "Background2")
    RegisterPanel(root, 0.05)
    local stroke = StyleStroke(root, "Border", 1.2, 0.2)

    local icon = CreateIcon("search", 18, "Primary", root)
    icon.AnchorPoint = Vector2.new(0, 0.5)
    icon.Position = UDim2.new(0, 13, 0.5, 0)
    icon.ZIndex = 6

    local input = New("TextBox", {
        Name = "Input",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 40, 0, 0),
        Size = UDim2.new(1, -52, 1, 0),
        Text = "",
        PlaceholderText = CONFIG.Interface.SearchPlaceholder or "SEARCH...",
        PlaceholderColor3 = T("TextMuted"),
        Font = Enum.Font.Gotham,
        TextSize = 14,
        TextColor3 = T("Text"),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ClearTextOnFocus = false,
        ClipsDescendants = true,
        Selectable = true,
        ZIndex = 6,
        Parent = root,
    })
    BindTheme(input, "PlaceholderColor3", "TextMuted")
    BindTheme(input, "TextColor3", "Text")

    -- Linha de foco animada (cresce da esquerda para a direita).
    local focusLine = New("Frame", {
        Name = "FocusLine",
        BackgroundTransparency = 0,
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 12, 1, -2),
        Size = UDim2.new(0, 0, 0, 2),
        BorderSizePixel = 0,
        ZIndex = 7,
        Parent = root,
    })
    AddCorner(focusLine, 2)
    ApplyGradient(focusLine, "Primary", "Electric", 0)

    local control = { Root = root, Input = input, Stroke = stroke, FocusLine = focusLine, Focused = false }
    control.OnSubmit = function(text)
        Notify({
            Title = "Busca",
            Description = text ~= "" and ("Pesquisando por: " .. text) or "Digite algo para pesquisar.",
            Duration = 3,
            Type = "Information",
        })
    end

    local function setFocused(focused)
        if control.Focused == focused then
            return
        end
        control.Focused = focused
        Tween(stroke, 0.2, {
            Color = focused and T("Primary") or T("Border"),
            Transparency = focused and 0 or 0.2,
        })
        Tween(focusLine, 0.28, {
            Size = focused and UDim2.new(1, -24, 0, 2) or UDim2.new(0, 0, 0, 2),
        }, Enum.EasingStyle.Quart)
        Tween(root, 0.2, {
            BackgroundColor3 = focused and Mix(T("Background2"), T("Primary"), 0.08) or T("Background2"),
        })
    end

    Connect(input.Focused, function()
        setFocused(true)
    end)
    Connect(input.FocusLost, function(enterPressed)
        setFocused(false)
        if enterPressed then
            local text = string.gsub(input.Text or "", "^%s*(.-)%s*$", "%1")
            if control.OnSubmit then
                local ok, err = pcall(control.OnSubmit, text)
                if not ok then
                    warn("[NeonUI] Erro no OnSubmit da busca: " .. tostring(err))
                end
            end
        end
    end)
    AddThemeUpdater(function()
        root.BackgroundColor3 = control.Focused and Mix(T("Background2"), T("Primary"), 0.08) or T("Background2")
        stroke.Color = control.Focused and T("Primary") or T("Border")
    end)

    return control
end

--[[ BuildBackground() — fundo animado: gradiente, grade em deriva, brilhos,
  partículas holográficas e linha de varredura global. ]]
local function BuildBackground()
    BackgroundLayer = New("Frame", {
        Name = "Background",
        BackgroundTransparency = 0,
        Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 1,
        Parent = RootLayer,
    })
    ApplyGradient(BackgroundLayer, "Background", "Background2", 125)

    -- Brilhos grandes e suaves (dão profundidade ao fundo).
    local blobs = {
        { x = 0.12, y = 0.16, d = 520, key = "Deep",     alpha = 0.9,  period = 7.0, phase = 0.0 },
        { x = 0.9,  y = 0.84, d = 560, key = "Electric", alpha = 0.93, period = 8.5, phase = 1.1 },
        { x = 0.86, y = 0.12, d = 380, key = "Accent",   alpha = 0.955, period = 9.5, phase = 2.0 },
        { x = 0.18, y = 0.9,  d = 420, key = "Primary",  alpha = 0.94, period = 7.8, phase = 0.7 },
    }
    for i, b in ipairs(blobs) do
        local blob = New("Frame", {
            Name = "BgBlob" .. i,
            BackgroundTransparency = b.alpha,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(b.x, b.y),
            Size = UDim2.fromOffset(b.d, b.d),
            BorderSizePixel = 0,
            Parent = BackgroundLayer,
        })
        AddCorner(blob, 999)
        BindTheme(blob, "BackgroundColor3", b.key)
        AddPulse(blob, "BackgroundTransparency", b.alpha - 0.025, 0.04, b.period, b.phase)
    end

    -- Grade sutil em movimento lento (linhas em escala + deriva senoidal).
    local gridHolder = New("Frame", {
        Name = "BackgroundGrid",
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(-0.04, -0.04),
        Size = UDim2.fromScale(1.08, 1.08),
        Parent = BackgroundLayer,
    })
    local gridTransparency = 0.93
    for i = 1, 11 do
        local v = New("Frame", {
            Name = "GridV" .. i, BackgroundTransparency = gridTransparency,
            Position = UDim2.fromScale(i / 12, 0), Size = UDim2.new(0, 1, 1, 0),
            BorderSizePixel = 0, Parent = gridHolder,
        })
        BindTheme(v, "BackgroundColor3", "Border")
    end
    for i = 1, 7 do
        local h = New("Frame", {
            Name = "GridH" .. i, BackgroundTransparency = gridTransparency,
            Position = UDim2.fromScale(0, i / 8), Size = UDim2.new(1, 0, 0, 1),
            BorderSizePixel = 0, Parent = gridHolder,
        })
        BindTheme(h, "BackgroundColor3", "Border")
    end
    AmbientAdd(function(dt, time)
        if not gridHolder.Parent then
            return false
        end
        gridHolder.Position = UDim2.fromScale(
            -0.04 + 0.028 * math.sin(time * 0.22),
            -0.04 + 0.022 * math.cos(time * 0.17)
        )
        return true
    end)

    -- Partículas holográficas.
    ParticleLayer = New("Frame", {
        Name = "Particles",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Parent = BackgroundLayer,
    })
    local count = math.clamp(CONFIG.Particles.Count or 20, 0, 40)
    local particleKeys = { "Primary", "Primary", "Secondary", "Electric", "Primary", "Accent", "Info" }
    local particles = {}
    local baseSpeed = CONFIG.Particles.Speed or 1
    for i = 1, count do
        local size = (CONFIG.Particles.Size or 3) + (i % 3 == 0 and 1 or 0)
        local dot = New("Frame", {
            Name = "Particle" .. i,
            BackgroundTransparency = 0.4,
            Size = UDim2.fromOffset(size, size),
            BorderSizePixel = 0,
            Parent = ParticleLayer,
        })
        AddCorner(dot, 999)
        BindTheme(dot, "BackgroundColor3", particleKeys[(i - 1) % #particleKeys + 1])
        particles[i] = {
            frame = dot,
            x = ((i * 0.6180339887) % 1),
            y = ((i * 0.3819660113) % 1),
            speed = (0.018 + (i % 5) * 0.006) * baseSpeed,
            sway = 0.008 + (i % 4) * 0.004,
            phase = i * 1.37,
        }
    end
    AmbientAdd(function(dt, time)
        if not ParticleLayer or not ParticleLayer.Parent then
            return false
        end
        local visible = CONFIG.Animations.Particles and CONFIG.Animations.Enabled
        if ParticleLayer.Visible ~= visible then
            ParticleLayer.Visible = visible
        end
        if not visible then
            return true
        end
        for _, p in ipairs(particles) do
            p.y = (p.y + p.speed * dt) % 1
            local x = (p.x + math.sin(time * 0.5 + p.phase) * p.sway + 1) % 1
            p.frame.Position = UDim2.fromScale(x, 1 - p.y)
            p.frame.BackgroundTransparency = 0.35 + 0.4 * (0.5 + 0.5 * math.sin(time * 1.3 + p.phase))
        end
        return true
    end)
end

--[[ BuildHeader() — cabeçalho do dashboard: título, subtítulo, linha
  decorativa HUD animada e campo de busca. ]]
local function BuildHeader()
    Header = New("Frame", {
        Name = "Header",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -224, 0, 112),
        Position = UDim2.new(0, 224, 0, 0),
        ZIndex = 3,
        Parent = Dashboard,
    })

    HeaderTitle = New("TextLabel", {
        Name = "HeaderTitle",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 26, 0, 22),
        Size = UDim2.new(1, -52, 0, 38),
        Text = CONFIG.Title,
        Font = Enum.Font.GothamMedium,
        TextSize = 30,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = Header,
    })
    BindTheme(HeaderTitle, "TextColor3", "Text")

    HeaderSubtitle = New("TextLabel", {
        Name = "HeaderSubtitle",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 28, 0, 60),
        Size = UDim2.new(1, -56, 0, 16),
        Text = string.upper(CONFIG.Subtitle or "NEON UI FRAMEWORK"),
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = Header,
    })
    BindTheme(HeaderSubtitle, "TextColor3", "TextMuted")

    -- Linha decorativa HUD (com pulso de luz deslizante e ticks).
    local headerLine = New("Frame", {
        Name = "HeaderLine",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 26, 1, -6),
        Size = UDim2.new(1, -52, 0, 16),
        ZIndex = 3,
        Parent = Header,
    })
    HeaderDeco = headerLine
    local fadeSeq = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.08, 0.25),
        NumberSequenceKeypoint.new(0.92, 0.25),
        NumberSequenceKeypoint.new(1, 1),
    })
    local line = New("Frame", {
        BackgroundTransparency = 0, AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, 0, 0, 1),
        BorderSizePixel = 0, ZIndex = 3, Parent = headerLine,
    })
    ApplyGradient(line, "Border", "Border", 0, fadeSeq)

    -- Pulso 1 (ciano) e pulso 2 (azul), deslizando em direções opostas.
    local function makePulse(keyA, keyB)
        local pulse = New("Frame", {
            BackgroundTransparency = 0, AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(0.12, 0, 0, 2),
            BorderSizePixel = 0, ZIndex = 4, Parent = headerLine,
        })
        AddCorner(pulse, 1)
        ApplyGradient(pulse, keyA, keyB, 0, NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0.1),
            NumberSequenceKeypoint.new(1, 1),
        }))
        return pulse
    end
    HeaderLinePulse = makePulse("Primary", "Electric")
    HeaderLinePulse2 = makePulse("Accent", "Accent")
    HeaderLinePulse2.Size = UDim2.new(0.05, 0, 0, 2)
    AmbientAdd(function(dt, time)
        if not headerLine.Parent then
            return false
        end
        local glowOn = CONFIG.Animations.Glow and CONFIG.Animations.Enabled
        HeaderLinePulse.Visible = glowOn
        HeaderLinePulse2.Visible = glowOn
        if not glowOn then
            return true
        end
        local p1 = ((time * 0.085) % 1.25) - 0.125
        local p2 = 1.125 - ((time * 0.05 + 0.3) % 1.25)
        HeaderLinePulse.Position = UDim2.fromScale(p1, 0.5)
        HeaderLinePulse2.Position = UDim2.fromScale(p2, 0.5)
        return true
    end)

    -- Ticks e losango na linha.
    for i = 1, 10 do
        local tick = New("Frame", {
            BackgroundTransparency = 0.55, BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(i / 11, 0.5),
            Size = UDim2.fromOffset(1, 6), ZIndex = 4, Parent = headerLine,
        })
        BindTheme(tick, "BackgroundColor3", "Border")
    end
    local gem = New("Frame", {
        BackgroundTransparency = 0, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5),
        Size = UDim2.fromOffset(7, 7), Rotation = 45, ZIndex = 4, Parent = headerLine,
    })
    BindTheme(gem, "BackgroundColor3", "Primary")

    -- Campo de busca (canto superior direito).
    if CONFIG.Interface.ShowSearch ~= false then
        SearchBox = CreateSearchBox(Header)
    end
end

--[[ BuildDashboard() — cria o CanvasGroup central, aura, scanline, header,
  área de conteúdo, sidebar e camada de notificações. ]]
local function BuildDashboard()
    Dashboard = New("CanvasGroup", {
        Name = "Dashboard",
        BackgroundTransparency = 0,
        BackgroundColor3 = Color3.new(1, 1, 1),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(0.9, 0, 0.88, 0),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        GroupTransparency = 1, -- invisível até a entrada (PlayDashboardEntrance)
        ZIndex = 10,
        Parent = RootLayer,
    })
    AddCorner(Dashboard, 16)
    -- Base de vidro: gradiente de painel escuro semitransparente.
    local baseGrad = ApplyGradient(Dashboard, "Panel", "Background2", 115)
    baseGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.04),
        NumberSequenceKeypoint.new(1, 0.1),
    })

    -- Borda iluminada + aura neon externa.
    DashboardStroke = StyleStroke(Dashboard, "Border", 1.2, 0.15)
    AttachAura(Dashboard, "Primary", 8, 0.9, 2)

    DashboardScale = New("UIScale", { Scale = 1, Parent = Dashboard })

    -- Realce de vidro no topo (fio de luz superior).
    local glassLight = New("Frame", {
        Name = "GlassLight", BackgroundTransparency = 0.6,
        Position = UDim2.new(0, 60, 0, 0), Size = UDim2.new(1, -120, 0, 1),
        BorderSizePixel = 0, ZIndex = 2, Parent = Dashboard,
    })
    ApplyGradient(glassLight, "Primary", "Primary", 0, NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0),
        NumberSequenceKeypoint.new(1, 1),
    }))

    -- Linha de varredura (desce lentamente sobre o dashboard).
    ScanLine = New("Frame", {
        Name = "ScanLine",
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(0, -0.05),
        Size = UDim2.new(1, 0, 0, 52),
        BorderSizePixel = 0,
        ZIndex = 32,
        Parent = Dashboard,
    })
    local scanTail = New("Frame", {
        BackgroundTransparency = 0, Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, Parent = ScanLine,
    })
    ApplyGradient(scanTail, "Primary", "Primary", 90, NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.82, 0.94),
        NumberSequenceKeypoint.new(1, 0.78),
    }))
    local scanEdge = New("Frame", {
        BackgroundTransparency = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 2), BorderSizePixel = 0, Parent = ScanLine,
    })
    ApplyGradient(scanEdge, "Primary", "Electric", 0, NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.3),
        NumberSequenceKeypoint.new(1, 1),
    }))
    AmbientAdd(function(dt, time)
        if not ScanLine or not ScanLine.Parent then
            return false
        end
        local show = CONFIG.Animations.Glow and CONFIG.Animations.Enabled
        ScanLine.Visible = show
        if not show then
            return true
        end
        local p = ((time * 0.045) % 1.12) - 0.06
        ScanLine.Position = UDim2.fromScale(0, p)
        return true
    end)

    -- Cabeçalho, sidebar, conteúdo e notificações.
    BuildHeader()
    BuildSidebar()
    ContentArea = New("Frame", {
        Name = "ContentArea",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 224, 0, 112),
        Size = UDim2.new(1, -224, 1, -128),
        ZIndex = 3,
        Parent = Dashboard,
    })

    NotificationLayer = New("Frame", {
        Name = "NotificationLayer",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -14, 0, 118),
        Size = UDim2.fromOffset(0, 0),
        ZIndex = 45,
        Parent = Dashboard,
    })
end

--[[
  UpdateLayout() — recalcula o modo de layout ("wide" | "compact" | "mobile")
  e reposiciona dashboard, sidebar, header, busca, conteúdo e loading.
  É chamado na inicialização, ao redimensionar a janela e ao abrir/fechar abas.
  Também notifica todos os LayoutListeners (grades responsivas etc.).
]]
function UpdateLayout()
    if not State.Alive or not Dashboard then
        return
    end
    local vp = State.Viewport
    local oldMode = State.LayoutMode
    local allowMobile = CONFIG.Interface.MobileSupport ~= false
    local mode = "wide"
    if allowMobile then
        if vp.X < 640 then
            mode = "mobile"
        elseif vp.X < 1060 then
            mode = "compact"
        end
    end
    State.LayoutMode = mode
    State.ModeChanged = (oldMode ~= mode)

    local ui = CONFIG.Interface
    local hasSidebar = ui.ShowSidebar ~= false and #CONFIG.Tabs > 0
    local sidebarW = 0
    if hasSidebar then
        if mode == "wide" then
            sidebarW = ui.SidebarWidth or 224
        elseif mode == "compact" then
            sidebarW = ui.SidebarCompactWidth or 72
        end
    end

    -- Dimensões do dashboard (limitadas por MaxWidth / MaxHeight).
    local margin = mode == "wide" and 24 or (mode == "compact" and 16 or 8)
    local dw = math.min(ui.MaxWidth or 1520, vp.X - margin * 2)
    local dh = math.min(ui.MaxHeight or 920, vp.Y - margin * 2)
    Dashboard.Size = UDim2.fromOffset(dw, dh)
    Dashboard.Position = UDim2.fromScale(0.5, 0.5)

    -- Sidebar: coluna à esquerda (wide/compact) ou barra inferior (mobile).
    if Sidebar then
        local barH = ui.MobileBarHeight or 66
        if mode == "mobile" and hasSidebar then
            Sidebar.Visible = true
            Sidebar.AnchorPoint = Vector2.new(0, 1)
            Sidebar.Position = UDim2.new(0, 0, 1, 0)
            Sidebar.Size = UDim2.new(1, 0, 0, barH)
        elseif hasSidebar then
            Sidebar.Visible = true
            Sidebar.AnchorPoint = Vector2.new(0, 0)
            Sidebar.Position = UDim2.fromScale(0, 0)
            Sidebar.Size = UDim2.new(0, sidebarW, 1, 0)
        else
            Sidebar.Visible = false
        end
    end

    -- Header e área de conteúdo.
    local headerH = mode == "wide" and 112 or (mode == "compact" and 104 or 126)
    local padX = mode == "wide" and 26 or (mode == "compact" and 20 or 16)
    Header.Position = UDim2.new(0, sidebarW, 0, 0)
    Header.Size = UDim2.new(1, -sidebarW, 0, headerH)

    HeaderTitle.Position = UDim2.new(0, padX, 0, mode == "mobile" and 14 or 22)
    HeaderTitle.TextSize = mode == "wide" and 30 or (mode == "compact" and 25 or 22)
    HeaderTitle.Size = UDim2.new(1, -(padX * 2), 0, mode == "mobile" and 30 or 38)
    HeaderSubtitle.Position = UDim2.new(0, padX + 2, 0, mode == "mobile" and 44 or 61)
    HeaderSubtitle.Visible = true
    HeaderDeco.Position = UDim2.new(0, padX, 1, -6)
    HeaderDeco.Size = UDim2.new(1, -padX * 2, 0, 16)

    if SearchBox then
        local sb = SearchBox.Root
        sb.Visible = ui.ShowSearch ~= false
        if mode == "mobile" then
            sb.AnchorPoint = Vector2.new(0, 0)
            sb.Position = UDim2.new(0, padX, 0, 70)
            sb.Size = UDim2.new(1, -padX * 2, 0, 38)
        else
            sb.AnchorPoint = Vector2.new(1, 0)
            sb.Position = UDim2.new(1, -padX, 0, mode == "wide" and 24 or 18)
            sb.Size = UDim2.fromOffset(mode == "wide" and 300 or 210, mode == "wide" and 44 or 40)
        end
    end

    local bottomPad = (mode == "mobile" and hasSidebar) and ((ui.MobileBarHeight or 66) + 6) or 14
    ContentArea.Position = UDim2.new(0, sidebarW, 0, headerH)
    ContentArea.Size = UDim2.new(1, -sidebarW, 1, -(headerH + bottomPad))

    if NotificationLayer then
        NotificationLayer.Position = UDim2.new(1, -14, 0, headerH + 2)
    end

    -- Sidebar e abas.
    if ApplySidebarLayout then
        ApplySidebarLayout(mode, hasSidebar)
    end

    -- Loading e overlays.
    LayoutLoading()
    CloseAllDropdowns()

    -- Notifica ouvintes (grades responsivas, por exemplo).
    for _, fn in ipairs(LayoutListeners) do
        local ok, err = pcall(fn, mode, oldMode)
        if not ok then
            warn("[NeonUI] Erro em LayoutListener: " .. tostring(err))
        end
    end
end

--[[
  PlayDashboardEntrance() — animação de entrada do dashboard (chamada no fim
  do carregamento ou imediatamente se o loading estiver desligado).
  Efeito: fade geral + escala 0.965 -> 1 + abas deslizando em cascata.
]]
function PlayDashboardEntrance()
    if not Dashboard or DashboardEntrancePlayed then
        return
    end
    DashboardEntrancePlayed = true
    if not CONFIG.Animations.Enabled then
        Dashboard.GroupTransparency = 0
        DashboardScale.Scale = 1
        if AnimateSidebarEntrance then
            AnimateSidebarEntrance(false)
        end
    else
        Dashboard.GroupTransparency = 1
        DashboardScale.Scale = 0.965
        Tween(Dashboard, 0.55, { GroupTransparency = 0 }, Enum.EasingStyle.Quad)
        Tween(DashboardScale, 0.7, { Scale = 1 }, Enum.EasingStyle.Quart)
        if AnimateSidebarEntrance then
            AnimateSidebarEntrance(true)
        end
    end
    -- Reexibe a aba ativa: cascata das seções + animações de dados adiadas
    -- (OnFirstShow), agora visíveis com o dashboard revelado.
    if SelectTab and State.ActiveTab then
        SelectTab(State.ActiveTab, true)
    end
end

--================================================================================
-- 10. SIDEBAR  (NAVEGAÇÃO LATERAL)
--================================================================================
--[[
  A sidebar segue a referência 2: painel escuro translúcido à esquerda, marca
  no topo ("GUI" + ícone) e itens de navegação com ícone + rótulo, indicador
  neon no item ativo (barra ciano + brilho + fundo em gradiente).

  Modos de layout:
    wide    : coluna de 224px com ícone + rótulo.
    compact : trilho de 72px somente com ícones.
    mobile  : barra inferior horizontal com ícone + rótulo pequeno.

  COMO ADICIONAR UMA "Tab6":
    1. Em CONFIG.Tabs adicione:
         { Id = "Tab6", Name = "Tab6", Icon = "dot", Build = "MinhaTab6" }
    2. Registre o conteúdo (seção 12):
         Builders.MinhaTab6 = function(page, ctx) ... end
    A sidebar reposiciona tudo sozinha (a largura dos itens no modo mobile é
    dividida igualmente entre as abas).
]]

local SidebarLogo = nil
local LogoIconHolder = nil
local LogoLabel = nil
local LogoUnderline = nil
local SidebarDividerGradient = nil
local SidebarEntranceToken = 0
local TabOrder = {}

--[[ BuildSidebar() — cria a estrutura da sidebar e os botões de aba. ]]
function BuildSidebar()
    Sidebar = New("Frame", {
        Name = "Sidebar",
        BackgroundTransparency = 0,
        Size = UDim2.new(0, CONFIG.Interface.SidebarWidth or 224, 1, 0),
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = Dashboard,
    })
    BindTheme(Sidebar, "BackgroundColor3", "Background2")

    -- Véu de vidro vertical (dá o tom de painel translúcido).
    local sheen = New("Frame", {
        Name = "Sheen", BackgroundTransparency = 0, Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0, Active = false, ZIndex = 5, Parent = Sidebar,
    })
    ApplyGradient(sheen, "PanelHighlight", "Panel", 90, NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.5),
        NumberSequenceKeypoint.new(0.5, 0.78),
        NumberSequenceKeypoint.new(1, 0.9),
    }))

    -- Divisor luminoso entre a sidebar e o conteúdo.
    SidebarDivider = New("Frame", {
        Name = "Divider",
        BackgroundTransparency = 0,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.new(0, 1, 0.94, 0),
        BorderSizePixel = 0,
        ZIndex = 7,
        Parent = Sidebar,
    })
    SidebarDividerGradient = ApplyGradient(SidebarDivider, "Border", "Border", 90, NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.15),
        NumberSequenceKeypoint.new(1, 1),
    }))

    -- Marca (logo) no topo.
    SidebarLogo = New("Frame", {
        Name = "Logo",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 72),
        ZIndex = 6,
        Parent = Sidebar,
    })
    LogoIconHolder = New("Frame", {
        Name = "LogoIconHolder",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 20, 0, 38),
        Size = UDim2.fromOffset(28, 28),
        ZIndex = 6,
        Parent = SidebarLogo,
    })
    local logoIcon = CreateIcon(CONFIG.Sidebar.LogoIcon or "diamond", 26, "Primary", LogoIconHolder)
    logoIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    logoIcon.Position = UDim2.fromScale(0.5, 0.5)

    LogoLabel = New("TextLabel", {
        Name = "LogoLabel",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 58, 0, 0),
        Size = UDim2.new(1, -68, 1, 0),
        Text = CONFIG.Sidebar.LogoText or "GUI",
        Font = Enum.Font.GothamMedium,
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 6,
        Parent = SidebarLogo,
    })
    BindTheme(LogoLabel, "TextColor3", "Text")

    -- Linha decorativa sob a marca (com pulso neon).
    LogoUnderline = New("Frame", {
        Name = "LogoUnderline",
        BackgroundTransparency = 0,
        Position = UDim2.new(0, 18, 1, -6),
        Size = UDim2.new(1, -36, 0, 2),
        BorderSizePixel = 0,
        ZIndex = 6,
        Parent = SidebarLogo,
    })
    AddCorner(LogoUnderline, 1)
    ApplyGradient(LogoUnderline, "Primary", "Accent", 0, NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(0.5, 0.35),
        NumberSequenceKeypoint.new(1, 1),
    }))
    AddPulse(LogoUnderline, "BackgroundTransparency", 0, 0.3, 3.2, 0)

    -- Contêiner dos botões de aba.
    SidebarTabs = New("Frame", {
        Name = "Tabs",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 0, 0, 72),
        Size = UDim2.new(1, 0, 1, -72),
        ZIndex = 6,
        Parent = Sidebar,
    })

    for i, tab in ipairs(CONFIG.Tabs) do
        local ctrl = CreateTab({
            Parent = SidebarTabs,
            Tab = tab,
            Index = i,
            OnSelect = function(tabId)
                SelectTab(tabId)
            end,
        })
        TabControls[tab.Id] = ctrl
        table.insert(TabOrder, ctrl)
    end
end

--[[ ApplySidebarLayout(mode, hasSidebar) — posiciona logo, abas e divisor. ]]
function ApplySidebarLayout(mode, hasSidebar)
    if not Sidebar or not SidebarLogo then
        return
    end
    SidebarEntranceToken = SidebarEntranceToken + 1
    local wide = mode == "wide"
    local mobile = mode == "mobile"

    -- Logo.
    SidebarLogo.Visible = not mobile
    if mobile then
        SidebarTabs.Position = UDim2.fromScale(0, 0)
        SidebarTabs.Size = UDim2.fromScale(1, 1)
        local n = math.max(1, #TabOrder)
        for i, ctrl in ipairs(TabOrder) do
            ctrl.Root.Size = UDim2.new(1 / n, 0, 0, 58)
            ctrl.Root.Position = UDim2.new((i - 1) / n, 0, 0, 4)
        end
        SidebarDivider.AnchorPoint = Vector2.new(0.5, 0)
        SidebarDivider.Position = UDim2.new(0.5, 0, 0, 0)
        SidebarDivider.Size = UDim2.new(0.94, 0, 0, 1)
        SidebarDividerGradient.Rotation = 0
    else
        SidebarLogo.Size = UDim2.new(1, 0, 0, 72)
        if wide then
            LogoIconHolder.AnchorPoint = Vector2.new(0, 0.5)
            LogoIconHolder.Position = UDim2.new(0, 20, 0, 38)
            LogoLabel.Visible = true
            LogoLabel.Position = UDim2.new(0, 58, 0, 0)
            LogoLabel.Size = UDim2.new(1, -68, 1, 0)
            LogoLabel.TextXAlignment = Enum.TextXAlignment.Left
            LogoUnderline.Visible = true
        else
            LogoIconHolder.AnchorPoint = Vector2.new(0.5, 0.5)
            LogoIconHolder.Position = UDim2.fromScale(0.5, 0.5)
            LogoLabel.Visible = false
            LogoUnderline.Visible = false
        end
        SidebarTabs.Position = UDim2.new(0, 0, 0, 72)
        SidebarTabs.Size = UDim2.new(1, 0, 1, -72)
        for i, ctrl in ipairs(TabOrder) do
            ctrl.Root.Size = UDim2.new(1, -16, 0, 48)
            ctrl.Root.Position = UDim2.new(0, 8, 0, 6 + (i - 1) * 54)
        end
        SidebarDivider.AnchorPoint = Vector2.new(1, 0.5)
        SidebarDivider.Position = UDim2.new(1, 0, 0.5, 0)
        SidebarDivider.Size = UDim2.new(0, 1, 0.94, 0)
        SidebarDividerGradient.Rotation = 90
    end

    for _, ctrl in ipairs(TabOrder) do
        ctrl.ApplyMode(mode)
    end
end

--[[
  AnimateSidebarEntrance(animated) — animação em cascata dos itens da sidebar.
  Cada aba desliza da esquerda (ou de baixo, no modo mobile) até a posição
  definida pelo layout atual.
]]
function AnimateSidebarEntrance(animated)
    if not SidebarTabs then
        return
    end
    local token = SidebarEntranceToken
    local mobile = State.LayoutMode == "mobile"
    local speed = math.max(0.1, CONFIG.Animations.Speed or 1)
    for i, ctrl in ipairs(TabOrder) do
        local root = ctrl.Root
        local target = root.Position + UDim2.fromOffset(0, 0)
        if not animated or not CONFIG.Animations.Enabled then
            root.Position = target
        else
            local offset = mobile and UDim2.fromOffset(0, 18) or UDim2.fromOffset(-20, 0)
            root.Position = target + offset
            local delay = (0.06 + (i - 1) * 0.055) / speed
            task.delay(delay, function()
                if not State.Alive or not root.Parent then
                    return
                end
                if SidebarEntranceToken ~= token then
                    return -- o layout mudou durante a animação; não sobrescrever
                end
                Tween(root, 0.36, { Position = target }, Enum.EasingStyle.Quart)
            end)
        end
    end
end

--================================================================================
-- 11. TAB SYSTEM  (SISTEMA DE ABAS)
--================================================================================
--[[
  Cada aba possui uma "view" (CanvasGroup dentro de ContentArea) criada de
  forma PREGUIÇOSA (somente na primeira vez que é aberta). A view contém:
      CanvasGroup (View)  -> animação de transição (fade + slide)
        └─ ScrollingFrame (Scroll) -> rolagem vertical com barra neon
             └─ Frame (Page) + UIListLayout -> seções da aba
  Ao abrir uma aba, as seções entram em cascata (fade por CanvasGroup).

  Para trocar de aba em código:  NeonUI.SelectTab("Tab3")
]]

--[[ BuildTabView(tabId) — constrói (uma única vez) o conteúdo de uma aba. ]]
function BuildTabView(tabId)
    local view = TabViews[tabId]
    if not view or view.Built then
        return view
    end
    local tabDef = nil
    for _, def in ipairs(CONFIG.Tabs) do
        if def.Id == tabId then
            tabDef = def
            break
        end
    end
    if not tabDef then
        return view
    end

    view.Built = true
    local scroll = New("ScrollingFrame", {
        Name = "Scroll_" .. tabId,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Position = UDim2.fromScale(0, 0),
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollBarThickness = 4,
        ScrollBarImageTransparency = 0.4,
        ClipsDescendants = true,
        Active = true,
        ZIndex = 3,
        Parent = view.Root,
    })
    BindTheme(scroll, "ScrollBarImageColor3", "Primary")
    AddPadding(scroll, 2, 16, 34, 4)

    local page = New("Frame", {
        Name = "Page",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ZIndex = 3,
        Parent = scroll,
    })
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 18),
        Parent = page,
    })
    view.Scroll = scroll
    view.Page = page
    view.Sections = {}

    local nextOrder = 0
    view.FirstShowHooks = {}
    local ctx = { View = view, Tab = tabDef }
    --[[ ctx.OnFirstShow(fn) — registra uma função chamada na PRIMEIRA vez que
      a aba é exibida (ex.: animar gráficos e contadores). ]]
    ctx.OnFirstShow = function(fn)
        table.insert(view.FirstShowHooks, fn)
    end
    --[[ ctx.Section(opts) -> section, body, add
      Cria uma seção já parenteada na página, com LayoutOrder automático e
      rastreada para a animação de entrada em cascata. ]]
    ctx.Section = function(o)
        o = o or {}
        o.Parent = page
        nextOrder = nextOrder + 1
        o.LayoutOrder = o.LayoutOrder or nextOrder
        local section, body, add = CreateSection(o)
        table.insert(view.Sections, section)
        return section, body, add
    end

    local builder = Builders[tabDef.Build]
    if builder then
        local ok, err = pcall(builder, page, ctx)
        if not ok then
            warn("[NeonUI] Erro ao construir a aba '" .. tostring(tabDef.Id) .. "': " .. tostring(err))
            local errLabel = CreateText({
                Parent = page, Style = "Small", Color = "Error", Wrapped = true,
                Text = "Falha ao construir esta aba: " .. tostring(err),
            })
            errLabel.LayoutOrder = 99
        end
    else
        local missing = CreateText({
            Parent = page, Style = "Small", Color = "TextMuted", Wrapped = true,
            Text = "Nenhum construtor registrado em Builders['" .. tostring(tabDef.Build) .. "'].",
        })
        missing.LayoutOrder = 1
    end

    -- Painéis criados pelo construtor entram com a transparência configurada.
    if RefreshLook then
        RefreshLook()
    end

    --[[ view.OnShown() — entrada em cascata das seções (chamada a cada abertura). ]]
    view.OnShown = function()
        if not CONFIG.Animations.Enabled then
            for _, section in ipairs(view.Sections) do
                section.GroupTransparency = 0
            end
            return
        end
        local speed = math.max(0.1, CONFIG.Animations.Speed or 1)
        for i, section in ipairs(view.Sections) do
            section.GroupTransparency = 1
            local delay = ((i - 1) * 0.05) / speed
            if delay <= 0 then
                Tween(section, 0.34, { GroupTransparency = 0 }, Enum.EasingStyle.Quad)
            else
                task.delay(delay, function()
                    if not State.Alive or not section.Parent then
                        return
                    end
                    if State.ActiveTab ~= tabId or not view.Root.Visible then
                        section.GroupTransparency = 0
                        return
                    end
                    Tween(section, 0.34, { GroupTransparency = 0 }, Enum.EasingStyle.Quad)
                end)
            end
        end
    end

    return view
end

--[[
  SelectTab(tabId, instant?) — seleciona uma aba:
    1. Fecha dropdowns abertos.
    2. Atualiza o estado visual dos botões da sidebar.
    3. Oculta as outras views e exibe a view escolhida.
    4. Executa a transição (fade + slide) e a entrada em cascata das seções.
]]
function SelectTab(tabId, instant)
    if not State.Alive then
        return
    end
    if not TabControls[tabId] then
        warn("[NeonUI] Aba inexistente: " .. tostring(tabId))
        return
    end
    local previous = State.ActiveTab
    State.ActiveTab = tabId
    CloseAllDropdowns()

    for id, ctrl in pairs(TabControls) do
        ctrl.SetSelected(id == tabId, instant == true or previous == nil)
    end

    local view = TabViews[tabId]
    if not view then
        return
    end
    if not view.Built then
        BuildTabView(tabId)
    end

    -- Oculta imediatamente as outras abas (evita sobreposição durante o slide).
    for id, other in pairs(TabViews) do
        if id ~= tabId then
            other.Root.Visible = false
        end
    end
    view.Root.Visible = true

    if instant or not CONFIG.Animations.Enabled or previous == tabId then
        view.Root.GroupTransparency = 0
        view.Root.Position = UDim2.fromOffset(0, 0)
        if view.OnShown then
            view.OnShown()
        end
    else
        -- Transição entre abas: fade + deslize horizontal suave.
        view.Root.GroupTransparency = 1
        view.Root.Position = UDim2.fromOffset(20, 0)
        Tween(view.Root, 0.28, { GroupTransparency = 0 }, Enum.EasingStyle.Quad)
        Tween(view.Root, 0.34, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quart)
        if view.OnShown then
            view.OnShown()
        end
    end

    -- Ganchos de primeira exibição (animações de dados, por exemplo).
    -- Enquanto o loading cobre o dashboard (State.Loaded == false), os ganchos
    -- ficam adiados para que as animações sejam vistas quando o dashboard
    -- aparecer (PlayDashboardEntrance chama SelectTab novamente).
    if not view.FirstShown and (State.Loaded or not CONFIG.Loading.Enabled) then
        view.FirstShown = true
        if view.FirstShowHooks then
            for _, hook in ipairs(view.FirstShowHooks) do
                local ok, err = pcall(hook)
                if not ok then
                    warn("[NeonUI] Erro em OnFirstShow: " .. tostring(err))
                end
            end
        end
    end
end

--[[ BuildTabSystem() — cria as views (vazias) de todas as abas registradas. ]]
local function BuildTabSystem()
    for _, tabDef in ipairs(CONFIG.Tabs) do
        local root = New("CanvasGroup", {
            Name = "View_" .. tabDef.Id,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Position = UDim2.fromOffset(0, 0),
            BorderSizePixel = 0,
            ClipsDescendants = false,
            GroupTransparency = 1,
            Visible = false,
            ZIndex = 3,
            Parent = ContentArea,
        })
        TabViews[tabDef.Id] = {
            Root = root,
            Built = false,
            Sections = {},
            OnShown = nil,
            TabId = tabDef.Id,
        }
    end
end

--================================================================================
-- 12. TAB CONTENT  (CONTEÚDO FUNCIONAL DAS ABAS)
--================================================================================
--[[
  Cada construtor abaixo recebe (page, ctx):
    page : Frame com UIListLayout vertical (a "página" rolável da aba)
    ctx  : { View, Tab, Section(opts), OnFirstShow(fn) }

  REGRAS DE OURO PARA CRIAR/MODIFICAR CONTEÚDO
  --------------------------------------------
  • Crie seções com ctx.Section({ Title = "...", Subtitle = "..." }) e adicione
    componentes com add(componente).
  • Para grades responsivas use CreateGrid(body, { Columns = {wide=.., compact=..,
    mobile=..}, CellHeight = {wide=.., compact=.., mobile=..}, Gap = 14 }).
  • Animações de dados (contadores, gráficos) entram em ctx.OnFirstShow(function()
    ... end) para tocarem na primeira vez que a aba é aberta.
  • Os dados abaixo são FICTÍCIOS, apenas para demonstração visual.

  COMO TROCAR O CONTEÚDO DE UMA ABA:
    Edite a função Builders correspondente (ex.: Builders.Dashboard) ou crie
    outra e aponte CONFIG.Tabs[i].Build para o novo nome.

  COMO ADICIONAR UM BOTÃO / SLIDER / TOGGLE / NOTIFICAÇÃO:
    Veja os exemplos prontos nas abas Tab2 (componentes), Tab4 (sliders) e
    Tab5 (configurações) — todos seguem os mesmos padrões de chamada.
]]

-- Dados fictícios da aba Dashboard (fáceis de alterar).
local DASHBOARD_STATS = {
    { Title = "Usuários Ativos",  Value = 1284,  Kind = "int", Delta = "+12,4%", DeltaColor = "Success", Icon = "pulse",      AccentKey = "Primary",  Progress = 78 },
    { Title = "Sessões Abertas",  Value = 342,   Kind = "int", Delta = "+4,1%",  DeltaColor = "Success", Icon = "dashboard",  AccentKey = "Electric", Progress = 56 },
    { Title = "Latência Média",   Value = 24,    Kind = "ms",  Delta = "-8,0%",  DeltaColor = "Info",    Icon = "components", AccentKey = "Info",     Progress = 32 },
    { Title = "Disponibilidade",  Value = 99.98, Kind = "pct", Delta = "ESTÁVEL", DeltaColor = "Warning", Icon = "diamond",  AccentKey = "Accent",   Progress = 99 },
}

local DASHBOARD_CHART = { 38, 54, 47, 66, 59, 78, 71, 88, 64, 93, 76, 84 }

local DASHBOARD_INDICATORS = {
    { Title = "CPU",     Value = 72, ColorKey = "Primary"  },
    { Title = "Memória", Value = 58, ColorKey = "Electric" },
    { Title = "Rede",    Value = 86, ColorKey = "Accent"   },
}

local DASHBOARD_BARS = {
    { Label = "Desempenho",   Value = 84, ColorKey = "Primary"  },
    { Label = "Estabilidade", Value = 92, ColorKey = "Success"  },
    { Label = "Eficiência",   Value = 76, ColorKey = "Electric" },
}

local DASHBOARD_ACTIVITY = {
    { Title = "Sincronização concluída",   Time = "há 2 min",  ColorKey = "Success" },
    { Title = "Novo módulo conectado",     Time = "há 8 min",  ColorKey = "Info"    },
    { Title = "Pico de tráfego detectado", Time = "há 14 min", ColorKey = "Warning" },
    { Title = "Backup automático gerado",  Time = "há 26 min", ColorKey = "Primary" },
}

local function FormatStatValue(kind, v)
    if kind == "ms" then
        return tostring(Round(v)) .. " ms"
    elseif kind == "pct" then
        return string.format("%.2f%%", v)
    end
    return FormatInt(v)
end

--[[
  TAB1 — DASHBOARD
  Cartões de informação com contadores animados, gráfico de barras animado,
  indicadores circulares, barras de progresso e registro de atividades.
]]
Builders.Dashboard = function(page, ctx)
    --------------------------------------------------------------------------
    -- 1) Cartões de informação
    --------------------------------------------------------------------------
    local _, body1, add1 = ctx.Section({
        Title = "Visão Geral",
        Subtitle = "DADOS FICTÍCIOS DE DEMONSTRAÇÃO",
    })
    local statsGrid, addStat = CreateGrid(body1, {
        Columns = { wide = 4, compact = 2, mobile = 1 },
        CellHeight = { wide = 132, compact = 124, mobile = 112 },
        Gap = 14,
    })
    add1(statsGrid)

    local statControls = {}
    for _, def in ipairs(DASHBOARD_STATS) do
        local card, content = CreateCard({
            Parent = statsGrid,
            Title = def.Title,
            AccentKeys = { def.AccentKey, "Accent" },
            Padding = 14,
        })
        addStat(card)

        local valueLabel = CreateText({
            Parent = content, Text = "0", Style = "H1", Color = "Text", Wrapped = false,
            Auto = false, AutoSize = Enum.AutomaticSize.None,
            Size = UDim2.new(0.68, 0, 0, 34), Position = UDim2.new(0, 0, 0, 0), Name = "Value",
        })
        valueLabel.Font = Enum.Font.GothamBold
        valueLabel.TextSize = 27
        valueLabel.TextYAlignment = Enum.TextYAlignment.Center

        local delta = CreateText({
            Parent = content, Text = def.Delta, Style = "Caption", Color = def.DeltaColor,
            Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
            Size = UDim2.new(0.6, 0, 0, 16), Position = UDim2.new(0, 1, 0, 36), TextSize = 11, Name = "Delta",
        })
        delta.Font = Enum.Font.GothamBold
        delta.TextYAlignment = Enum.TextYAlignment.Center

        local icon = CreateIcon(def.Icon, 24, def.AccentKey, content)
        icon.AnchorPoint = Vector2.new(1, 0)
        icon.Position = UDim2.new(1, 0, 0, 4)

        local bar = CreateProgressBar({
            Parent = content, ShowValue = false, Thickness = 5, Value = 0,
            ColorKey = def.AccentKey, ColorKey2 = "Accent",
        })
        bar.Root.AnchorPoint = Vector2.new(0, 1)
        bar.Root.Position = UDim2.new(0, 0, 1, 0)
        bar.Root.Size = UDim2.new(1, 0, 0, 5)
        bar.Root.ZIndex = 4

        table.insert(statControls, { Def = def, ValueLabel = valueLabel, Bar = bar })
    end

    --------------------------------------------------------------------------
    -- 2) Gráfico de barras + indicadores circulares
    --------------------------------------------------------------------------
    local _, body2, add2 = ctx.Section({
        Title = "Monitoramento",
        Subtitle = "ATIVIDADE E INDICADORES",
    })
    local monitorGrid, addMonitor = CreateGrid(body2, {
        Columns = { wide = 2, compact = 2, mobile = 1 },
        CellHeight = { wide = 306, compact = 314, mobile = 356 },
        Gap = 14,
    })
    add2(monitorGrid)

    -- Cartão do gráfico.
    local chartCard, chartContent = CreateCard({
        Parent = monitorGrid, Title = "Atividade do Sistema", Subtitle = "ÚLTIMAS 12 HORAS",
    })
    addMonitor(chartCard)
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 6),
        Parent = chartContent,
    })
    local legend = New("Frame", {
        Name = "Legend", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 1, Parent = chartContent,
    })
    local legendDot = New("Frame", {
        Name = "Dot", BackgroundTransparency = 0, Size = UDim2.fromOffset(8, 8),
        Position = UDim2.new(0, 2, 0.5, -4), BorderSizePixel = 0, Parent = legend,
    })
    AddCorner(legendDot, 2)
    ApplyGradient(legendDot, "Primary", "Electric", 45)
    local legendText = CreateText({
        Parent = legend, Text = "TRÁFEGO DE DADOS (UNIDADES ARBITRÁRIAS)", Style = "Caption",
        Color = "TextMuted", Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
        Size = UDim2.new(1, -20, 1, 0), Position = UDim2.new(0, 16, 0, 0), TextSize = 10,
    })
    legendText.TextYAlignment = Enum.TextYAlignment.Center

    local chart = CreateBarChart({
        Parent = chartContent, Values = DASHBOARD_CHART, Height = 186, HighlightIndex = 10,
    })
    chart.Root.LayoutOrder = 2

    local chartNote = CreateText({
        Parent = chartContent, Text = "* Valores fictícios gerados apenas para demonstração visual.",
        Style = "Caption", Color = "TextMuted", Wrapped = true, Auto = false,
        AutoSize = Enum.AutomaticSize.None, Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 3, TextSize = 10,
    })
    chartNote.TextTruncate = Enum.TextTruncate.AtEnd

    -- Cartão dos indicadores circulares.
    local indCard, indContent = CreateCard({
        Parent = monitorGrid, Title = "Indicadores", Subtitle = "TEMPO REAL (SIMULADO)",
    })
    addMonitor(indCard)

    local ringSize = 112
    local indicatorControls = {}
    for i, def in ipairs(DASHBOARD_INDICATORS) do
        local holder = New("Frame", {
            Name = "Holder" .. i, BackgroundTransparency = 1,
            Position = UDim2.new((i - 1) / 3, 0, 0, 2),
            Size = UDim2.new(1 / 3, 0, 0, ringSize + 26),
            Parent = indContent,
        })
        local ctrl = CreateCircularIndicator({
            Parent = holder, Title = def.Title, Value = 0, Size = ringSize,
            ColorKey = def.ColorKey, TickCount = 36,
        })
        ctrl.Root.AnchorPoint = Vector2.new(0.5, 0)
        ctrl.Root.Position = UDim2.new(0.5, 0, 0, 0)
        table.insert(indicatorControls, { Ctrl = ctrl, Def = def })
    end

    -- Selos de status abaixo dos indicadores.
    local pills = {
        { Text = "ONLINE", Color = "Success" },
        { Text = "ESTÁVEL", Color = "Info" },
        { Text = "SEGURO", Color = "Primary" },
    }
    for i, pill in ipairs(pills) do
        local holder = New("Frame", {
            Name = "PillHolder" .. i, BackgroundTransparency = 1,
            Position = UDim2.new((i - 1) / 3, 0, 0, ringSize + 40),
            Size = UDim2.new(1 / 3, 0, 0, 26),
            Parent = indContent,
        })
        local lbl = CreateLabel({
            Parent = holder, Text = pill.Text, Variant = "Pill", Color = pill.Color,
            Dot = true, Uppercase = true,
        })
        lbl.AnchorPoint = Vector2.new(0.5, 0.5)
        lbl.Position = UDim2.fromScale(0.5, 0.5)
    end

    --------------------------------------------------------------------------
    -- 3) Estatísticas (barras de progresso) + Registro de atividades
    --------------------------------------------------------------------------
    local _, body3, add3 = ctx.Section({
        Title = "Estatísticas e Atividades",
        Subtitle = "RESUMO OPERACIONAL",
    })
    local bottomGrid, addBottom = CreateGrid(body3, {
        Columns = { wide = 2, compact = 2, mobile = 1 },
        CellHeight = { wide = 324, compact = 332, mobile = 352 },
        Gap = 14,
    })
    add3(bottomGrid)

    local statCard, statContent = CreateCard({
        Parent = bottomGrid, Title = "Estatísticas", Subtitle = "METAS DE DESEMPENHO",
    })
    addBottom(statCard)
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 12),
        Parent = statContent,
    })
    local statBars = {}
    for i, def in ipairs(DASHBOARD_BARS) do
        local pb = CreateProgressBar({
            Parent = statContent, Label = def.Label, Value = 0, Thickness = 8,
            ColorKey = def.ColorKey, ColorKey2 = "Accent", LayoutOrder = i,
        })
        table.insert(statBars, { Ctrl = pb, Def = def })
    end
    local divider = CreateDivider({ Parent = statContent, Text = "RESUMO", LayoutOrder = 10 })
    local summary = CreateText({
        Parent = statContent, Style = "Small", Color = "TextSecondary", Wrapped = true,
        Text = "Todos os módulos operando dentro dos parâmetros esperados. Os valores acima são fictícios e servem apenas para demonstrar os componentes.",
        LayoutOrder = 11,
    })
    summary.TextSize = 12

    local actCard, actContent = CreateCard({
        Parent = bottomGrid, Title = "Registro de Atividade", Subtitle = "EVENTOS RECENTES",
    })
    addBottom(actCard)
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 7),
        Parent = actContent,
    })
    for i, item in ipairs(DASHBOARD_ACTIVITY) do
        local row = New("Frame", {
            Name = "Activity" .. i, BackgroundTransparency = 0.35, Size = UDim2.new(1, 0, 0, 42),
            BorderSizePixel = 0, LayoutOrder = i, Parent = actContent,
        })
        AddCorner(row, 7)
        BindTheme(row, "BackgroundColor3", "PanelHighlight")
        local rowStroke = StyleStroke(row, "Border", 1, 0.75)

        local dot = New("Frame", {
            Name = "Dot", BackgroundTransparency = 0, Size = UDim2.fromOffset(8, 8),
            Position = UDim2.new(0, 12, 0.5, -4), BorderSizePixel = 0, Parent = row,
        })
        AddCorner(dot, 999)
        BindTheme(dot, "BackgroundColor3", item.ColorKey)
        AddPulse(dot, "BackgroundTransparency", 0, 0.55, 1.9, i * 0.4)

        local title = CreateText({
            Parent = row, Text = item.Title, Style = "Small", Color = "Text", Wrapped = false,
            Auto = false, AutoSize = Enum.AutomaticSize.None, TextSize = 13,
            Size = UDim2.new(1, -110, 1, 0), Position = UDim2.new(0, 28, 0, 0),
        })
        title.TextYAlignment = Enum.TextYAlignment.Center
        title.TextTruncate = Enum.TextTruncate.AtEnd

        local time = CreateText({
            Parent = row, Text = item.Time, Style = "Caption", Color = "TextMuted", Align = "Right",
            Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None, TextSize = 11,
            Size = UDim2.new(0, 74, 1, 0), Position = UDim2.new(1, -12, 0, 0),
        })
        time.AnchorPoint = Vector2.new(1, 0)
        time.Position = UDim2.new(1, -12, 0, 0)
        time.TextYAlignment = Enum.TextYAlignment.Center
        BindTheme(time, "TextColor3", item.ColorKey)
    end

    --------------------------------------------------------------------------
    -- Animações na primeira exibição da aba
    --------------------------------------------------------------------------
    ctx.OnFirstShow(function()
        for i, item in ipairs(statControls) do
            local def = item.Def
            local delay = (i - 1) * 0.08
            task.delay(delay, function()
                if not State.Alive or not item.ValueLabel.Parent then return end
                AnimateNumber(1.1, 0, def.Value, function(v)
                    item.ValueLabel.Text = FormatStatValue(def.Kind, v)
                end)
                item.Bar.Set(def.Progress, true)
            end)
        end
        chart.Animate()
        for i, item in ipairs(indicatorControls) do
            task.delay(0.15 + (i - 1) * 0.1, function()
                if State.Alive and item.Ctrl.Root.Parent then
                    item.Ctrl.Set(item.Def.Value, true)
                end
            end)
        end
        for i, item in ipairs(statBars) do
            task.delay(0.2 + (i - 1) * 0.1, function()
                if State.Alive and item.Ctrl.Root.Parent then
                    item.Ctrl.Set(item.Def.Value, true)
                end
            end)
        end
    end)
end

--[[
  Cria um "cartão de vitrine" para a aba Componentes: título + descrição curta
  + espaço de conteúdo. Retorna card, content (altura controlada pela grade).
]]
local function ShowcaseCard(grid, addItem, title, description)
    local card, content = CreateCard({ Parent = grid, Title = title, Padding = 12, Accent = false })
    addItem(card)
    card.Parent = grid
    local desc = CreateText({
        Parent = content, Text = description, Style = "Caption", Color = "TextMuted",
        Wrapped = true, Auto = false, AutoSize = Enum.AutomaticSize.None, TextSize = 11,
        Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 0, 0), Name = "ShowcaseDesc",
    })
    desc.TextTruncate = Enum.TextTruncate.AtEnd
    return card, content
end

--[[
  TAB2 — COMPONENTS
  Vitrine interativa dos componentes reutilizáveis: botões, toggles, checkboxes,
  sliders, dropdown, barras de progresso e notificações. Tudo funciona de verdade.
]]
Builders.Components = function(page, ctx)
    --------------------------------------------------------------------------
    -- 1) Botões
    --------------------------------------------------------------------------
    local _, body1, add1 = ctx.Section({
        Title = "Botões",
        Subtitle = "VARIANTES E CALLBACKS",
    })
    local btnGrid, addBtn = CreateGrid(body1, {
        Columns = { wide = 3, compact = 2, mobile = 1 },
        CellHeight = 104, Gap = 14,
    })
    add1(btnGrid)

    local buttonDefs = {
        { Title = "Primary", Desc = "Ação principal — variante Primary", Variant = "Primary", Text = "Confirmar", Type = "Success", Msg = "Ação principal executada." },
        { Title = "Secondary", Desc = "Ação secundária — variante Secondary", Variant = "Secondary", Text = "Opções", Type = "Information", Msg = "Painel de opções aberto (simulado)." },
        { Title = "Danger", Desc = "Ação destrutiva — variante Danger", Variant = "Danger", Text = "Excluir", Type = "Error", Msg = "Ação destrutiva simulada — nada foi apagado." },
        { Title = "Success", Desc = "Confirmação — variante Success", Variant = "Success", Text = "Aprovar", Type = "Success", Msg = "Solicitação aprovada com sucesso." },
        { Title = "Outline", Desc = "Contorno neon — variante Outline", Variant = "Outline", Text = "Detalhes", Type = "Information", Msg = "Detalhes exibidos em modo de demonstração." },
        { Title = "Ghost", Desc = "Discreto com ícone — variante Ghost", Variant = "Ghost", Icon = "plus", Text = "Adicionar", Type = "Information", Msg = "Novo item adicionado (demonstração)." },
    }
    for _, def in ipairs(buttonDefs) do
        local card, content = ShowcaseCard(btnGrid, addBtn, def.Title, def.Desc)
        local btn = CreateButton({
            Parent = content, Text = def.Text, Variant = def.Variant, Icon = def.Icon,
            Size = UDim2.new(1, 0, 0, 32), FontSize = 13, Name = "Btn_" .. def.Title,
            Callback = function()
                Notify({ Title = "Botão " .. def.Title, Description = def.Msg, Duration = 3, Type = def.Type })
            end,
        })
        btn.AnchorPoint = Vector2.new(0, 1)
        btn.Position = UDim2.new(0, 0, 1, 0)
        card:SetAttribute("Showcase", true)
    end

    --------------------------------------------------------------------------
    -- 2) Seleção: toggles e checkboxes
    --------------------------------------------------------------------------
    local _, body2, add2 = ctx.Section({
        Title = "Seleção",
        Subtitle = "TOGGLES E CHECKBOXES",
    })
    local selGrid, addSel = CreateGrid(body2, {
        Columns = { wide = 2, compact = 2, mobile = 1 },
        CellHeight = 206, Gap = 14,
    })
    add2(selGrid)

    local tgCard, tgContent = CreateCard({ Parent = selGrid, Title = "Toggles", Subtitle = "CHAVES ANIMADAS" })
    addSel(tgCard)
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8), Parent = tgContent,
    })
    local toggleDefs = {
        { Text = "Notificações", Default = true },
        { Text = "Sons da interface", Default = false },
        { Text = "Modo turista", Default = false },
    }
    for i, def in ipairs(toggleDefs) do
        CreateToggle({
            Parent = tgContent, Text = def.Text, Default = def.Default, LayoutOrder = i,
            Callback = function(on)
                Notify({
                    Title = "Toggle: " .. def.Text,
                    Description = on and "Estado alterado para ATIVADO." or "Estado alterado para DESATIVADO.",
                    Duration = 2.6, Type = on and "Success" or "Information",
                })
            end,
        })
    end

    local cbCard, cbContent = CreateCard({ Parent = selGrid, Title = "Checkboxes", Subtitle = "SELEÇÃO MÚLTIPLA" })
    addSel(cbCard)
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 10), Parent = cbContent,
    })
    local checkDefs = {
        { Text = "Aceitar os termos de uso", Default = true },
        { Text = "Receber atualizações", Default = true },
        { Text = "Compartilhar dados anônimos", Default = false },
    }
    for i, def in ipairs(checkDefs) do
        CreateCheckbox({
            Parent = cbContent, Text = def.Text, Default = def.Default, LayoutOrder = i,
            Callback = function(on)
                Notify({
                    Title = "Checkbox",
                    Description = (on and "Marcado: " or "Desmarcado: ") .. def.Text,
                    Duration = 2.4, Type = on and "Success" or "Information",
                })
            end,
        })
    end

    --------------------------------------------------------------------------
    -- 3) Sliders e barras de progresso
    --------------------------------------------------------------------------
    local _, body3, add3 = ctx.Section({
        Title = "Sliders e Progresso",
        Subtitle = "VALORES EM TEMPO REAL",
    })
    local slGrid, addSl = CreateGrid(body3, {
        Columns = { wide = 2, compact = 2, mobile = 1 },
        CellHeight = 214, Gap = 14,
    })
    add3(slGrid)

    local slCard, slContent = CreateCard({ Parent = slGrid, Title = "Slider Vinculado", Subtitle = "MOVE A BARRA ABAIXO" })
    addSl(slCard)
    local linkBar = CreateProgressBar({
        Parent = slContent, Label = "Valor espelhado", Value = 0, Thickness = 9,
        ColorKey = "Primary", ColorKey2 = "Accent",
    })
    linkBar.Root.AnchorPoint = Vector2.new(0, 1)
    linkBar.Root.Position = UDim2.new(0, 0, 1, 0)
    linkBar.Root.Size = UDim2.new(1, 0, 0, 44)
    CreateSlider({
        Parent = slContent, Label = "Nível de energia", Description = "Arraste para ajustar (0 a 100)",
        Min = 0, Max = 100, Value = 42, Step = 1, Unit = "%", LayoutOrder = 1,
        Callback = function(v)
            linkBar.Set(v, true)
        end,
    })
    linkBar.Set(42, false)

    local pbCard, pbContent = CreateCard({ Parent = slGrid, Title = "Barras de Progresso", Subtitle = "ANIMADAS" })
    addSl(pbCard)
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8), Parent = pbContent,
    })
    local pb1 = CreateProgressBar({ Parent = pbContent, Label = "Carregamento", Value = 0, LayoutOrder = 1 })
    local pb2 = CreateProgressBar({ Parent = pbContent, Label = "Sincronização", Value = 0, ColorKey = "Success", ColorKey2 = "Info", LayoutOrder = 2 })
    local pb3 = CreateProgressBar({ Parent = pbContent, Label = "Processamento", Value = 0, ColorKey = "Accent", ColorKey2 = "Electric", LayoutOrder = 3 })
    ctx.OnFirstShow(function()
        pb1.Set(72, true)
        task.delay(0.15, function() if State.Alive and pb2.Root.Parent then pb2.Set(45, true) end end)
        task.delay(0.3, function() if State.Alive and pb3.Root.Parent then pb3.Set(91, true) end end)
    end)

    --------------------------------------------------------------------------
    -- 4) Dropdown
    --------------------------------------------------------------------------
    local _, body4, add4 = ctx.Section({
        Title = "Dropdown",
        Subtitle = "MENU SUSPENSO COM OVERLAY",
    })
    local ddCard, ddContent = CreateCard({ Parent = body4, Title = "Seletor de Opções", Subtitle = "NÃO É CORTADO PELO SCROLL" })
    ddCard.Size = UDim2.new(1, 0, 0, 168)
    add4(ddCard)
    local ddValue = CreateText({
        Parent = ddContent, Style = "Caption", Color = "TextMuted", Wrapped = false, Auto = false,
        AutoSize = Enum.AutomaticSize.None, Size = UDim2.new(1, 0, 0, 18), Position = UDim2.new(0, 0, 0, 46), Name = "SelectedValue",
    })
    ddValue.TextYAlignment = Enum.TextYAlignment.Center
    local ddOptions = { "Opção Alpha", "Opção Beta", "Opção Gama", "Opção Delta", "Opção Épsilon", "Opção Zeta", "Opção Eta" }
    local dd = CreateDropdown({
        Parent = ddContent, Options = ddOptions, Selected = 1, MaxVisible = 5,
        Callback = function(value, index)
            ddValue.Text = string.format("Selecionado: %s (índice %d)", tostring(value), index or 0)
            Notify({ Title = "Dropdown", Description = "Você selecionou: " .. tostring(value), Duration = 2.6, Type = "Information" })
        end,
    })
    dd.Content = ddContent
    ddValue.Text = "Selecionado: " .. ddOptions[1] .. " (índice 1)"

    --------------------------------------------------------------------------
    -- 5) Notificações
    --------------------------------------------------------------------------
    local _, body5, add5 = ctx.Section({
        Title = "Notificações",
        Subtitle = "CLIQUE PARA DISPARAR",
    })
    local ntCard, ntContent = CreateCard({ Parent = body5, Title = "Notify()", Subtitle = "4 TIPOS SUPORTADOS" })
    ntCard.Size = UDim2.new(1, 0, 0, 140)
    add5(ntCard)
    local ntGrid, addNt = CreateGrid(ntContent, {
        Columns = { wide = 4, compact = 2, mobile = 2 }, CellHeight = 34, Gap = 10,
    })
    ntGrid.AnchorPoint = Vector2.new(0, 1)
    ntGrid.Position = UDim2.new(0, 0, 1, 0)
    local notifyDefs = {
        { Text = "Sucesso", Variant = "Success", Type = "Success", Title = "Tudo certo", Msg = "Operação concluída com sucesso." },
        { Text = "Aviso", Variant = "Outline", Type = "Warning", Title = "Atenção", Msg = "Verifique os dados antes de continuar." },
        { Text = "Erro", Variant = "Danger", Type = "Error", Title = "Falha simulada", Msg = "Não foi possível concluir a ação." },
        { Text = "Info", Variant = "Secondary", Type = "Information", Title = "Informação", Msg = "Este é um aviso informativo do sistema." },
    }
    for _, def in ipairs(notifyDefs) do
        local btn = CreateButton({
            Parent = ntGrid, Text = def.Text, Variant = def.Variant, Height = 34, Width = 120,
            Size = UDim2.new(1, 0, 0, 34), FontSize = 13,
            Callback = function()
                Notify({ Title = def.Title, Description = def.Msg, Duration = 3.2, Type = def.Type })
            end,
        })
        addNt(btn)
    end
end

-- Encaminhamentos para a seção 15 (SETTINGS SYSTEM), usados pelas abas 4 e 5.
local ApplySetting
local RegisterSettingControl
local BuildSettingsTabContent

--[[
  Texto de demonstração do renderizador Markdown (aba Tipografia).
  Mostra todos os recursos suportados: títulos, ênfases, código inline,
  listas, linha divisória, parágrafos e bloco de código.
]]
local MARKDOWN_DEMO = [[
# Título Markdown H1
## Título Markdown H2
### Título Markdown H3

Parágrafo comum com **texto em negrito**, *texto em itálico*, ***negrito e itálico*** e `código inline` no meio da frase. O parser converte cada marcação em RichText dentro de um TextLabel próprio.

### Lista com marcadores
- Item de lista simples
- Outro item com **negrito** no meio
- Item com `código inline` e *ênfase*

### Lista numerada
1. Primeiro passo da configuração
2. Segundo passo com **destaque**
3. Terceiro passo final

---

Parágrafo após a linha divisória. Linhas em branco separam blocos; linhas consecutivas formam um único parágrafo.

```lua
-- Bloco de código (opcional): linhas entre três crases
local botao = CreateButton({
    Text = "Executar",
    Variant = "Primary",
    Callback = function() Notify({ Title = "Olá!", Type = "Success" }) end,
})
```
]]

--[[
  Texto de documentação do Markdown (também renderizado pelo próprio parser,
  provando que a documentação e a implementação andam juntas).
]]
local MARKDOWN_DOC = [[
### Sintaxe suportada
- `# Título`, `## Título`, `### Título` viram cabeçalhos H1, H2 e H3
- `**texto**` deixa o trecho em **negrito**
- `*texto*` deixa o trecho em *itálico*
- `***texto***` combina **negrito e itálico**
- `` `código` `` cria código inline com fonte monoespaçada
- `- item` ou `* item` criam uma lista com marcadores
- `1. item` cria uma lista numerada (o número escrito é preservado)
- `---` sozinho na linha cria uma linha divisória
- Três crases (cercas) abrem e fecham um bloco de código
- Linhas em branco separam parágrafos

### Limitações
- Não há suporte a links, imagens, tabelas nem citações.
- Listas aninhadas não são interpretadas (apenas um nível).
- Itálico verdadeiro só existe via RichText; a fonte não muda para itálico real.
- Código inline não tem fundo colorido (RichText não aceita fundo por trecho); usamos fonte monoespaçada e cor primária.
- Markdown dentro de blocos de código não é interpretado (é exibido literalmente).
- Caracteres <, > e & são escapados automaticamente antes das tags RichText.
]]

--[[
  TAB3 — TYPOGRAPHY
  Escala tipográfica, estilos, texto destacado e Markdown renderizado.
]]
Builders.Typography = function(page, ctx)
    --------------------------------------------------------------------------
    -- 1) Escala tipográfica
    --------------------------------------------------------------------------
    local _, body1, add1 = ctx.Section({
        Title = "Escala Tipográfica",
        Subtitle = "HIERARQUIA DE TEXTOS",
    })
    local typeCard, typeContent = CreateCard({
        Parent = body1, Title = "Estilos de Texto", Subtitle = "GOTHAM / ROBOTO MONO", Height = 304,
    })
    add1(typeCard)
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8), Parent = typeContent,
    })
    local typeRows = {
        { Text = "Título Principal", Style = "H1", Meta = "H1 // 26PX // GOTHAM BOLD", RowH = 38, TextSize = 26 },
        { Text = "Título Secundário", Style = "H2", Meta = "H2 // 20PX // GOTHAM BOLD", RowH = 32, TextSize = 20 },
        { Text = "Subtítulo de Seção", Style = "H3", Meta = "H3 // 16PX // GOTHAM MEDIUM", RowH = 28, TextSize = 16 },
        { Text = "Texto normal do corpo — legível e confortável para leitura.", Style = "Body", Meta = "BODY // 15PX // GOTHAM", RowH = 26, TextSize = 15 },
        { Text = "Texto auxiliar menor para descrições e legendas.", Style = "Small", Meta = "SMALL // 13PX // GOTHAM", RowH = 24, TextSize = 13 },
        { Text = "MICROTEXTO // HUD // 11PX", Style = "Caption", Meta = "CAPTION // 11PX // GOTHAM", RowH = 20, TextSize = 11 },
        { Text = "local neon = CreateButton({ Text = \"OK\" })", Style = "Code", Meta = "CODE // 13PX // ROBOTO MONO", RowH = 24, TextSize = 13 },
    }
    for i, def in ipairs(typeRows) do
        local row = New("Frame", {
            Name = "TypeRow" .. i, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, def.RowH),
            LayoutOrder = i, Parent = typeContent,
        })
        local sample = CreateText({
            Parent = row, Text = def.Text, Style = def.Style, TextSize = def.TextSize,
            Color = def.Style == "Code" and "Primary" or (def.Style == "Caption" and "TextMuted" or (def.Style == "Small" and "TextSecondary" or "Text")),
            Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
            Size = UDim2.new(0.68, 0, 1, 0), Position = UDim2.new(0, 0, 0, 0), Name = "Sample",
        })
        sample.TextYAlignment = Enum.TextYAlignment.Center
        sample.TextTruncate = Enum.TextTruncate.AtEnd
        local meta = CreateText({
            Parent = row, Text = def.Meta, Style = "Caption", Color = "TextMuted", Align = "Right",
            Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None, TextSize = 10,
            Size = UDim2.new(0.3, 0, 1, 0), Position = UDim2.new(0.7, 0, 0, 0), Name = "Meta",
        })
        meta.TextYAlignment = Enum.TextYAlignment.Center
    end

    --------------------------------------------------------------------------
    -- 2) Cores, estilos e destaque
    --------------------------------------------------------------------------
    local _, body2, add2 = ctx.Section({
        Title = "Cores e Estilos",
        Subtitle = "CORES DO TEMA E ÊNFASES",
    })
    local colorCard, colorContent = CreateCard({
        Parent = body2, Title = "Cores e Ênfases", Subtitle = "ATUALIZA COM O TEMA", AutoHeight = true,
    })
    add2(colorCard)
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 10), Parent = colorContent,
    })

    -- Grade de cores do tema (atualiza sozinha ao trocar o tema).
    local paletteGrid, addPalette = CreateGrid(colorContent, {
        Columns = { wide = 4, compact = 4, mobile = 2 }, CellHeight = 24, Gap = 8,
    })
    paletteGrid.LayoutOrder = 1
    local paletteKeys = {
        { Key = "Primary", Name = "Primary" }, { Key = "Accent", Name = "Accent" },
        { Key = "Success", Name = "Success" }, { Key = "Warning", Name = "Warning" },
        { Key = "Error", Name = "Error" }, { Key = "Info", Name = "Info" },
        { Key = "Text", Name = "Text" }, { Key = "TextMuted", Name = "Muted" },
    }
    for _, item in ipairs(paletteKeys) do
        local holder = New("Frame", { Name = "Swatch_" .. item.Name, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0) })
        local dot = New("Frame", {
            Name = "Dot", BackgroundTransparency = 0, Size = UDim2.fromOffset(10, 10),
            Position = UDim2.new(0, 0, 0.5, -5), BorderSizePixel = 0, Parent = holder,
        })
        AddCorner(dot, 999)
        BindTheme(dot, "BackgroundColor3", item.Key)
        local lbl = CreateText({
            Parent = holder, Text = item.Name, Style = "Caption", Color = item.Key, Wrapped = false,
            Auto = false, AutoSize = Enum.AutomaticSize.None, TextSize = 12,
            Size = UDim2.new(1, -18, 1, 0), Position = UDim2.new(0, 18, 0, 0),
        })
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextYAlignment = Enum.TextYAlignment.Center
        addPalette(holder)
    end

    -- Grade de ênfases.
    local styleGrid, addStyle = CreateGrid(colorContent, {
        Columns = { wide = 4, compact = 4, mobile = 2 }, CellHeight = 24, Gap = 8,
    })
    styleGrid.LayoutOrder = 2
    addStyle(CreateText({ Text = "Negrito", Style = "Body", Bold = true, Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None, Size = UDim2.new(1, 0, 1, 0) }))
    addStyle(CreateText({ Text = "Itálico", Style = "Body", Italic = true, Color = "TextSecondary", Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None, Size = UDim2.new(1, 0, 1, 0) }))
    addStyle(CreateText({ Text = "codigo_inline()", Style = "Code", Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None, Size = UDim2.new(1, 0, 1, 0) }))
    addStyle(CreateText({ Text = "RichText: <b>Bold</b> + <i>Italic</i>", Style = "Small", RichText = true, Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None, Size = UDim2.new(1, 0, 1, 0) }))
    for _, child in ipairs(styleGrid:GetChildren()) do
        if child:IsA("TextLabel") then
            child.TextYAlignment = Enum.TextYAlignment.Center
        end
    end

    -- Texto destacado (fundo elevado + barra de acento).
    local highlight = New("Frame", {
        Name = "Highlight", BackgroundTransparency = 0, Size = UDim2.new(1, 0, 0, 38),
        BorderSizePixel = 0, LayoutOrder = 3, Parent = colorContent,
    })
    AddCorner(highlight, 8)
    local function paintHighlight()
        highlight.BackgroundColor3 = Mix(T("PanelHighlight"), T("Primary"), 0.16)
    end
    paintHighlight()
    AddThemeUpdater(paintHighlight)
    StyleStroke(highlight, "Primary", 1, 0.55)
    local hlBar = New("Frame", {
        BackgroundTransparency = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.new(0, 3, 1, -14), BorderSizePixel = 0, Parent = highlight,
    })
    AddCorner(hlBar, 2)
    BindTheme(hlBar, "BackgroundColor3", "Primary")
    local hlLabel = CreateText({
        Parent = highlight, Text = "Texto destacado — combina fundo elevado, barra de acento e cor primária.",
        Style = "Small", Color = "Text", Wrapped = false, Auto = false, AutoSize = Enum.AutomaticSize.None,
        Size = UDim2.new(1, -26, 1, 0), Position = UDim2.new(0, 16, 0, 0),
    })
    hlLabel.TextYAlignment = Enum.TextYAlignment.Center
    hlLabel.TextTruncate = Enum.TextTruncate.AtEnd

    --------------------------------------------------------------------------
    -- 3) Markdown renderizado
    --------------------------------------------------------------------------
    local _, body3, add3 = ctx.Section({
        Title = "Markdown",
        Subtitle = "PARSER LEVE BASEADO EM RICHTEXT",
    })
    local mdCard, mdContent = CreateCard({
        Parent = body3, Title = "Demonstração de Markdown", Subtitle = "SAÍDA RENDERIZADA", AutoHeight = true,
    })
    add3(mdCard)
    RenderMarkdown(mdContent, MARKDOWN_DEMO)

    --------------------------------------------------------------------------
    -- 4) Documentação: sintaxe e limitações
    --------------------------------------------------------------------------
    local _, body4, add4 = ctx.Section({
        Title = "Documentação do Parser",
        Subtitle = "SINTAXE SUPORTADA E LIMITAÇÕES",
    })
    local docCard, docContent = CreateCard({
        Parent = body4, Title = "Sintaxe e Limitações", Subtitle = "LEIA ANTES DE EDITAR", AutoHeight = true,
    })
    add4(docCard)
    RenderMarkdown(docContent, MARKDOWN_DOC)
end

--[[
  TAB4 — SLIDES
  Controles interativos com valores em tempo real: slider numérico com atalhos,
  volume com equalizador, intensidade neon (vinculada ao tema), progresso
  controlado e uma vitrine de slides horizontais animada.
]]
Builders.Slides = function(page, ctx)
    --------------------------------------------------------------------------
    -- 1) Controles numéricos
    --------------------------------------------------------------------------
    local _, body1, add1 = ctx.Section({
        Title = "Controles Numéricos",
        Subtitle = "VALORES ATUALIZAM EM TEMPO REAL",
    })
    local ctrlGrid, addCtrl = CreateGrid(body1, {
        Columns = { wide = 2, compact = 2, mobile = 1 },
        CellHeight = 212, Gap = 14,
    })
    add1(ctrlGrid)

    -- (A) Slider numérico com valor grande e botões de atalho.
    local numCard, numContent = CreateCard({ Parent = ctrlGrid, Title = "Slider Numérico", Subtitle = "0 — 100" })
    addCtrl(numCard)
    local bigValue = CreateText({
        Parent = numContent, Text = "50", Style = "H1", Color = "Primary", Wrapped = false,
        Auto = false, AutoSize = Enum.AutomaticSize.None, Size = UDim2.new(1, 0, 0, 40),
        Position = UDim2.new(0, 0, 0, 0), Name = "BigValue",
    })
    bigValue.Font = Enum.Font.GothamBold
    bigValue.TextSize = 32
    bigValue.TextYAlignment = Enum.TextYAlignment.Center
    local numSlider = CreateSlider({
        Parent = numContent, Min = 0, Max = 100, Value = 50, Step = 1, Unit = "%",
        Position = UDim2.new(0, 0, 0, 46),
        Callback = function(v)
            bigValue.Text = tostring(Round(v))
        end,
    })
    numSlider.Root.Position = UDim2.new(0, 0, 0, 46)
    numSlider.Root.Size = UDim2.new(1, 0, 0, 26)
    local quickGrid, addQuick = CreateGrid(numContent, {
        Columns = { wide = 4, compact = 4, mobile = 4 }, CellHeight = 30, Gap = 8,
    })
    quickGrid.Position = UDim2.new(0, 0, 0, 82)
    for _, preset in ipairs({ 25, 50, 75, 100 }) do
        addQuick(CreateButton({
            Text = tostring(preset), Variant = "Secondary", Size = UDim2.new(1, 0, 0, 30),
            FontSize = 12, Width = 50, Height = 30,
            Callback = function()
                numSlider.Set(preset, false)
            end,
        }))
    end
    local numCaption = CreateText({
        Parent = numContent, Text = "Use os atalhos ou arraste o slider — o valor acima acompanha em tempo real.",
        Style = "Caption", Color = "TextMuted", Wrapped = true, Auto = false,
        AutoSize = Enum.AutomaticSize.None, Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 0, 120), TextSize = 10,
    })
    numCaption.TextTruncate = Enum.TextTruncate.AtEnd

    -- (B) Volume com equalizador visual.
    local volCard, volContent = CreateCard({ Parent = ctrlGrid, Title = "Volume", Subtitle = "DEMONSTRAÇÃO" })
    addCtrl(volCard)
    local eqHolder = New("Frame", {
        Name = "Equalizer", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 70),
        Position = UDim2.new(0, 0, 0, 0), Parent = volContent,
    })
    local eqFactors = { 0.55, 0.8, 1.0, 0.7, 0.92, 0.6, 0.96, 0.74, 0.52, 0.66 }
    local eqBars = {}
    for i, factor in ipairs(eqFactors) do
        local bar = New("Frame", {
            Name = "EqBar" .. i, BackgroundTransparency = 0, AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new((i - 0.5) / #eqFactors, 0, 1, 0),
            Size = UDim2.new(0.055, 0, 0.1, 0), BorderSizePixel = 0, Parent = eqHolder,
        })
        AddCorner(bar, 2)
        ApplyGradient(bar, "Primary", "Electric", 90)
        eqBars[i] = { Bar = bar, Factor = factor }
    end
    local function setVolume(value)
        local ratio = Clamp(value / 100, 0, 1)
        for _, item in ipairs(eqBars) do
            local target = Clamp(0.05 + ratio * item.Factor, 0.05, 1)
            Tween(item.Bar, 0.25, { Size = UDim2.new(0.055, 0, target, 0) }, Enum.EasingStyle.Quart)
        end
    end
    local volSlider = CreateSlider({
        Parent = volContent, Label = "Volume", Description = "Arraste para ajustar o equalizador",
        Min = 0, Max = 100, Value = 64, Step = 1, Unit = "%",
        Callback = function(v)
            setVolume(v)
        end,
    })
    volSlider.Root.Position = UDim2.new(0, 0, 0, 78)
    setVolume(64)

    -- (C) Intensidade neon (vinculada à configuração de brilho do tema).
    local glowCard, glowContent = CreateCard({ Parent = ctrlGrid, Title = "Intensidade Neon", Subtitle = "VINCULADO AO TEMA" })
    addCtrl(glowCard)
    local glowValue = CreateText({
        Parent = glowContent, Text = "100%", Style = "H1", Color = "Primary", Wrapped = false,
        Auto = false, AutoSize = Enum.AutomaticSize.None, Size = UDim2.new(1, 0, 0, 40),
        Position = UDim2.new(0, 0, 0, 0), Name = "GlowValue",
    })
    glowValue.Font = Enum.Font.GothamBold
    glowValue.TextSize = 30
    glowValue.TextYAlignment = Enum.TextYAlignment.Center
    local glowSlider = CreateSlider({
        Parent = glowContent, Label = "Brilho dos efeitos neon", Description = "0% a 200% — altera auras, pulsos e scanline",
        Min = 0, Max = 200, Value = Round((CONFIG.Settings.GlowIntensity or 1) * 100), Step = 5, Unit = "%",
        Callback = function(v)
            glowValue.Text = tostring(Round(v)) .. "%"
            if ApplySetting then
                ApplySetting("GlowIntensity", v / 100)
            end
        end,
    })
    glowSlider.Root.Position = UDim2.new(0, 0, 0, 46)
    if RegisterSettingControl then
        RegisterSettingControl("GlowIntensity", {
            Set = function(v)
                glowSlider.Set(Round(v * 100), true)
                glowValue.Text = tostring(Round(v * 100)) .. "%"
            end,
        })
    end
    local glowNote = CreateText({
        Parent = glowContent, Text = "As mudanças afetam bordas, auras e pulsos de toda a interface imediatamente.",
        Style = "Caption", Color = "TextMuted", Wrapped = true, Auto = false,
        AutoSize = Enum.AutomaticSize.None, Size = UDim2.new(1, 0, 0, 26), Position = UDim2.new(0, 0, 0, 122), TextSize = 10,
    })
    glowNote.TextTruncate = Enum.TextTruncate.AtEnd

    -- (D) Progresso controlado por slider.
    local progCard, progContent = CreateCard({ Parent = ctrlGrid, Title = "Progresso Controlado", Subtitle = "SLIDER + BARRA" })
    addCtrl(progCard)
    local progValue = CreateText({
        Parent = progContent, Text = "35%", Style = "H1", Color = "Success", Wrapped = false,
        Auto = false, AutoSize = Enum.AutomaticSize.None, Size = UDim2.new(1, 0, 0, 40),
        Position = UDim2.new(0, 0, 0, 0), Name = "ProgressValue",
    })
    progValue.Font = Enum.Font.GothamBold
    progValue.TextSize = 30
    progValue.TextYAlignment = Enum.TextYAlignment.Center
    local progBar = CreateProgressBar({
        Parent = progContent, Value = 0, Thickness = 12, ShowValue = false,
        ColorKey = "Success", ColorKey2 = "Primary",
    })
    progBar.Root.Position = UDim2.new(0, 0, 0, 98)
    progBar.Root.Size = UDim2.new(1, 0, 0, 12)
    local progSlider = CreateSlider({
        Parent = progContent, Min = 0, Max = 100, Value = 35, Step = 1, Unit = "%",
        Callback = function(v)
            progValue.Text = tostring(Round(v)) .. "%"
            progBar.Set(v, true)
        end,
    })
    progSlider.Root.Position = UDim2.new(0, 0, 0, 46)
    progSlider.Root.Size = UDim2.new(1, 0, 0, 26)
    progBar.Set(35, false)
    local progCaption = CreateText({
        Parent = progContent, Text = "O slider controla a barra de progresso animada em tempo real.",
        Style = "Caption", Color = "TextMuted", Wrapped = true, Auto = false,
        AutoSize = Enum.AutomaticSize.None, Size = UDim2.new(1, 0, 0, 26), Position = UDim2.new(0, 0, 0, 120), TextSize = 10,
    })
    progCaption.TextTruncate = Enum.TextTruncate.AtEnd

    --------------------------------------------------------------------------
    -- 2) Slides horizontais animados
    --------------------------------------------------------------------------
    local _, body2, add2 = ctx.Section({
        Title = "Slides Horizontais",
        Subtitle = "ELEMENTOS DESLIZANTES",
    })
    local slideCard, slideContent = CreateCard({
        Parent = body2, Title = "Vitrine de Slides", Subtitle = "ARRASTE OU USE O SLIDER", Height = 342,
    })
    add2(slideCard)

    local viewport = New("Frame", {
        Name = "Viewport", BackgroundTransparency = 0, Size = UDim2.new(1, 0, 0, 116),
        BorderSizePixel = 0, ClipsDescendants = true, Parent = slideContent,
    })
    AddCorner(viewport, 10)
    BindTheme(viewport, "BackgroundColor3", "Background2")
    RegisterPanel(viewport, 0.02)
    StyleStroke(viewport, "Border", 1, 0.4)

    local track = New("Frame", {
        Name = "Track", BackgroundTransparency = 1, Size = UDim2.new(3, 0, 1, 0),
        Position = UDim2.new(0, 0, 0, 0), Parent = viewport,
    })
    local slideDefs = {
        { Num = "01", Title = "Módulo Alpha", Desc = "Painel de visão geral com cartões animados e indicadores circulares.", Key = "Primary" },
        { Num = "02", Title = "Módulo Beta", Desc = "Componentes interativos: botões, toggles, sliders e dropdowns.", Key = "Electric" },
        { Num = "03", Title = "Módulo Gamma", Desc = "Configurações ao vivo: tema, brilho, transparência e desempenho.", Key = "Accent" },
    }
    for i, def in ipairs(slideDefs) do
        local tile = New("Frame", {
            Name = "Slide" .. i, BackgroundTransparency = 0, AnchorPoint = Vector2.new(0, 0),
            Position = UDim2.new((i - 1) / 3, 5, 0, 5), Size = UDim2.new(1 / 3, -10, 1, -10),
            BorderSizePixel = 0, Parent = track,
        })
        AddCorner(tile, 8)
        local tileGrad = ApplyGradient(tile, "PanelHighlight", "Panel", 115)
        tileGrad.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.1),
            NumberSequenceKeypoint.new(1, 0.35),
        })
        StyleStroke(tile, def.Key, 1, 0.5)

        local num = CreateText({
            Parent = tile, Text = def.Num, Style = "H1", Color = def.Key, Wrapped = false,
            Auto = false, AutoSize = Enum.AutomaticSize.None, Size = UDim2.new(0, 54, 1, 0),
            Position = UDim2.new(0, 16, 0, 0), TextSize = 32, Name = "Number",
        })
        num.Font = Enum.Font.GothamBold
        num.TextYAlignment = Enum.TextYAlignment.Center
        local title = CreateText({
            Parent = tile, Text = def.Title, Style = "H3", Color = "Text", Wrapped = false,
            Auto = false, AutoSize = Enum.AutomaticSize.None, Size = UDim2.new(1, -90, 0, 22),
            Position = UDim2.new(0, 78, 0, 22), TextSize = 16, Name = "Title",
        })
        title.TextYAlignment = Enum.TextYAlignment.Center
        local desc = CreateText({
            Parent = tile, Text = def.Desc, Style = "Small", Color = "TextSecondary", Wrapped = true,
            Auto = false, AutoSize = Enum.AutomaticSize.None, Size = UDim2.new(1, -94, 0, 44),
            Position = UDim2.new(0, 78, 0, 48), TextSize = 12, Name = "Desc",
        })
        desc.TextTruncate = Enum.TextTruncate.AtEnd
    end

    local slideSlider = CreateSlider({
        Parent = slideContent, Label = "Posição do Slide", Description = "Desloca os painéis horizontalmente (0% a 100%)",
        Min = 0, Max = 100, Value = 0, Step = 1, Unit = "%",
        Callback = function(v)
            track.Position = UDim2.new(-2 * (v / 100), 0, 0, 0)
        end,
    })
    slideSlider.Root.Position = UDim2.new(0, 0, 0, 122)

    local autoPlay = true
    local slidePosition = 0
    local autoToggle = CreateToggle({
        Parent = slideContent, Text = "Reprodução automática", Description = "Avança o slide continuamente",
        Default = true,
        Callback = function(on)
            autoPlay = on
        end,
    })
    autoToggle.Root.Position = UDim2.new(0, 0, 0, 190)
    slideCard:SetAttribute("SlidePlay", true)

    local slideNote = CreateText({
        Parent = slideContent, Text = "Três painéis deslizam horizontalmente conforme o slider — ou automaticamente com a reprodução ligada.",
        Style = "Caption", Color = "TextMuted", Wrapped = true, Auto = false,
        AutoSize = Enum.AutomaticSize.None, Size = UDim2.new(1, 0, 0, 28), Position = UDim2.new(0, 0, 0, 242), TextSize = 10,
    })
    slideNote.TextTruncate = Enum.TextTruncate.AtEnd

    -- Loop ambiente do auto-play (um único atualizador registrado por aba).
    AmbientAdd(function(dt, _time)
        if not slideCard.Parent then
            return false
        end
        if not autoPlay or not ctx.View.Root.Visible or not CONFIG.Animations.Enabled then
            return true
        end
        slidePosition = (slidePosition + dt * 24) % 100
        track.Position = UDim2.new(-2 * (slidePosition / 100), 0, 0, 0)
        slideSlider.Set(slidePosition, true)
        return true
    end)
end

--[[
  TAB5 — SETTINGS
  O conteúdo é construído pela seção 15 (BuildSettingsTabContent), que usa o
  sistema de configurações (ApplySetting, RegisterSettingControl, etc.).
]]
Builders.Settings = function(page, ctx)
    return BuildSettingsTabContent(page, ctx)
end

--================================================================================
-- 13. MARKDOWN RENDERER  (PARSER MARKDOWN LEVE BASEADO EM RICHTEXT)
--================================================================================
--[[
  RenderMarkdown(parent, markdown) -> Frame (contêiner com UIListLayout)

  Suporta:
    # H1   /  ## H2  /  ### H3        cabeçalhos
    **negrito**                       RichText <b>
    *itálico*                         RichText <i>
    ***negrito e itálico***           RichText <b><i>
    `código inline`                   fonte monoespaçada colorida (Primary)
    - item  /  * item                 lista com marcadores (um nível)
    1. item                           lista numerada (o número é preservado)
    ---                               linha divisória
    ``` ... ```                       bloco de código (conteúdo literal)
    linhas em branco                  separam parágrafos
    linhas consecutivas               viram um único parágrafo

  Limitações conhecidas (documentadas também na aba Tipografia):
    • Sem links, imagens, tabelas, citações ou listas aninhadas.
    • Itálico é simulado com a tag <i> do RichText (não há fonte itálica real).
    • Código inline não possui fundo próprio (RichText não estiliza fundo por
      trecho); usamos fonte monoespaçada + cor primária.
    • Caracteres &, < e > são escapados automaticamente antes das tags.

  Exemplo:
      local card, content = CreateCard({ Parent = body, Title = "Notas", AutoHeight = true })
      RenderMarkdown(content, "# Olá\nTexto com **negrito** e `código`.")
]]

function RenderMarkdown(parent, markdown)
    local container = New("Frame", {
        Name = "Markdown",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = 0,
        Parent = parent,
    })
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8),
        Parent = container,
    })

    if type(markdown) ~= "string" then
        return container
    end

    local order = 0
    local function nextOrder()
        order = order + 1
        return order
    end

    -- Escapa caracteres especiais para uso seguro dentro de RichText.
    local function escapeRich(text)
        local out = tostring(text)
        out = string.gsub(out, "&", "&amp;")
        out = string.gsub(out, "<", "&lt;")
        out = string.gsub(out, ">", "&gt;")
        return out
    end

    -- Converte Color3 em "#RRGGBB" (para o atributo color do RichText).
    local function colorToHex(color)
        local r = math.floor(Clamp(color.R, 0, 1) * 255 + 0.5)
        local g = math.floor(Clamp(color.G, 0, 1) * 255 + 0.5)
        local b = math.floor(Clamp(color.B, 0, 1) * 255 + 0.5)
        return string.format("#%02X%02X%02X", r, g, b)
    end

    --[[ formatInline(texto) -> string RichText
      Varredura manual (Lua não tem regex com alternância). Reconhece, nesta
      ordem: `código`, ***negrito+itálico***, **negrito** e *itálico*. Trechos
      sem fechamento são exibidos literalmente. ]]
    local formatInline
    formatInline = function(text)
        local out = {}
        local i, n = 1, #text
        local codeOpen = '<font face="RobotoMono" color="' .. colorToHex(T("Primary")) .. '">'
        while i <= n do
            local ch = string.sub(text, i, i)
            if ch == "`" then
                local close = string.find(text, "`", i + 1, true)
                if close then
                    local inner = string.sub(text, i + 1, close - 1)
                    table.insert(out, codeOpen .. escapeRich(inner) .. "</font>")
                    i = close + 1
                else
                    table.insert(out, "`")
                    i = i + 1
                end
            elseif ch == "*" then
                local isTriple = string.sub(text, i, i + 2) == "***"
                local isDouble = (not isTriple) and string.sub(text, i, i + 1) == "**"
                if isTriple then
                    local s = string.find(text, "***", i + 3, true)
                    if s and s > i + 3 then
                        table.insert(out, "<b><i>" .. formatInline(string.sub(text, i + 3, s - 1)) .. "</i></b>")
                        i = s + 3
                    else
                        table.insert(out, "***")
                        i = i + 3
                    end
                elseif isDouble then
                    local s = string.find(text, "**", i + 2, true)
                    if s and s > i + 2 then
                        table.insert(out, "<b>" .. formatInline(string.sub(text, i + 2, s - 1)) .. "</b>")
                        i = s + 2
                    else
                        table.insert(out, "**")
                        i = i + 2
                    end
                else
                    -- Itálico simples: procura o próximo '*' isolado, pulando
                    -- eventuais blocos **negrito** pelo caminho.
                    local found = nil
                    local scan = i + 1
                    while scan <= n do
                        local p = string.find(text, "*", scan, true)
                        if not p then
                            break
                        end
                        if string.sub(text, p, p + 1) == "**" then
                            local e = string.find(text, "**", p + 2, true)
                            if e then
                                scan = e + 2
                            else
                                break
                            end
                        elseif string.sub(text, p - 1, p - 1) ~= "*" then
                            found = p
                            break
                        else
                            scan = p + 1
                        end
                    end
                    if found and found > i + 1 then
                        table.insert(out, "<i>" .. formatInline(string.sub(text, i + 1, found - 1)) .. "</i>")
                        i = found + 1
                    else
                        table.insert(out, "*")
                        i = i + 1
                    end
                end
            else
                -- Texto comum: acumula até o próximo marcador.
                local j = i
                while j <= n do
                    local c = string.sub(text, j, j)
                    if c == "`" or c == "*" then
                        break
                    end
                    j = j + 1
                end
                table.insert(out, escapeRich(string.sub(text, i, j - 1)))
                i = j
            end
        end
        return table.concat(out)
    end

    --------------------------------------------------------------------------
    -- Construtores de blocos
    --------------------------------------------------------------------------
    local function addHeading(level, raw)
        local textSize, font, colorKey
        if level == 1 then
            textSize, font, colorKey = 24, Enum.Font.GothamBold, "Text"
        elseif level == 2 then
            textSize, font, colorKey = 19, Enum.Font.GothamBold, "Text"
        else
            textSize, font, colorKey = 16, Enum.Font.GothamMedium, "Primary"
        end
        local label = CreateText({
            Parent = container,
            Name = "H" .. tostring(level),
            Text = formatInline(raw),
            Style = level == 1 and "H1" or (level == 2 and "H2" or "H3"),
            Color = colorKey,
            RichText = true,
            Wrapped = true,
            TextSize = textSize,
            LayoutOrder = nextOrder(),
        })
        label.Font = font
        return label
    end

    local function addParagraph(raw)
        local label = CreateText({
            Parent = container,
            Name = "Paragraph",
            Text = formatInline(raw),
            Style = "Body",
            Color = "TextSecondary",
            RichText = true,
            Wrapped = true,
            TextSize = 14,
            LayoutOrder = nextOrder(),
        })
        return label
    end

    local function addListItem(marker, raw, isNumber)
        local row = New("Frame", {
            Name = isNumber and "OrderedItem" or "BulletItem",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = nextOrder(),
            Parent = container,
        })
        if isNumber then
            local numLabel = CreateText({
                Parent = row,
                Name = "Number",
                Text = marker,
                Style = "Body",
                Color = "Primary",
                Wrapped = false,
                Auto = false,
                AutoSize = Enum.AutomaticSize.None,
                Size = UDim2.new(0, 28, 0, 20),
                Position = UDim2.new(0, 2, 0, 0),
                TextSize = 13,
            })
            numLabel.Font = Enum.Font.GothamBold
            numLabel.TextYAlignment = Enum.TextYAlignment.Center
            CreateText({
                Parent = row,
                Name = "Content",
                Text = formatInline(raw),
                Style = "Body",
                Color = "TextSecondary",
                RichText = true,
                Wrapped = true,
                TextSize = 14,
                Size = UDim2.new(1, -34, 0, 0),
                Position = UDim2.new(0, 34, 0, 0),
            })
        else
            local dot = New("Frame", {
                Name = "Bullet",
                BackgroundTransparency = 0,
                Size = UDim2.fromOffset(5, 5),
                Position = UDim2.new(0, 7, 0, 8),
                BorderSizePixel = 0,
                Parent = row,
            })
            AddCorner(dot, 999)
            BindTheme(dot, "BackgroundColor3", "Primary")
            CreateText({
                Parent = row,
                Name = "Content",
                Text = formatInline(raw),
                Style = "Body",
                Color = "TextSecondary",
                RichText = true,
                Wrapped = true,
                TextSize = 14,
                Size = UDim2.new(1, -20, 0, 0),
                Position = UDim2.new(0, 20, 0, 0),
            })
        end
        return row
    end

    local function addDivider()
        local holder = CreateDivider({ Parent = container, LayoutOrder = nextOrder(), Name = "MdDivider" })
        return holder
    end

    local function addCodeBlock(lines)
        local box = New("Frame", {
            Name = "CodeBlock",
            BackgroundTransparency = 0,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BorderSizePixel = 0,
            LayoutOrder = nextOrder(),
            Parent = container,
        })
        AddCorner(box, 8)
        BindTheme(box, "BackgroundColor3", "Background2")
        RegisterPanel(box, 0.05)
        StyleStroke(box, "Border", 1, 0.45)
        AddPadding(box, 10, 12, 10, 12)
        local body = table.concat(lines, "\n")
        if body == "" then
            body = " "
        end
        local code = New("TextLabel", {
            Name = "Code",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = body,
            Font = Enum.Font.RobotoMono,
            TextSize = 12,
            TextWrapped = true,
            RichText = false,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            ZIndex = 2,
            Parent = box,
        })
        BindTheme(code, "TextColor3", "TextSecondary")
        return box
    end

    --------------------------------------------------------------------------
    -- Análise linha a linha
    --------------------------------------------------------------------------
    local paragraph = {}
    local function flushParagraph()
        if #paragraph == 0 then
            return
        end
        addParagraph(table.concat(paragraph, " "))
        paragraph = {}
    end

    local source = string.gsub(markdown, "\r\n", "\n")
    source = string.gsub(source, "\r", "\n")

    local inCode = false
    local codeLines = nil

    for line in string.gmatch(source .. "\n", "([^\n]*)\n") do
        local trimmed = string.match(line, "^%s*(.-)%s*$")
        if inCode then
            if string.sub(trimmed, 1, 3) == "```" then
                addCodeBlock(codeLines or {})
                codeLines = nil
                inCode = false
            else
                table.insert(codeLines, line)
            end
        elseif string.sub(trimmed, 1, 3) == "```" then
            flushParagraph()
            inCode = true
            codeLines = {}
        elseif trimmed == "" then
            flushParagraph()
        elseif string.match(trimmed, "^%-%-%-+$") or string.match(trimmed, "^%*%*%*+$") or string.match(trimmed, "^___+$") then
            flushParagraph()
            addDivider()
        else
            local h3 = string.match(trimmed, "^###%s+(.+)$")
            local h2 = (not h3) and string.match(trimmed, "^##%s+(.+)$") or nil
            local h1 = (not h3 and not h2) and string.match(trimmed, "^#%s+(.+)$") or nil
            local bullet = (not h1 and not h2 and not h3) and string.match(trimmed, "^[%-%*]%s+(.+)$") or nil
            local num, numText = nil, nil
            if not h1 and not h2 and not h3 and not bullet then
                num, numText = string.match(trimmed, "^(%d+)%.%s+(.+)$")
            end
            if h1 or h2 or h3 then
                flushParagraph()
                addHeading(h1 and 1 or (h2 and 2 or 3), h1 or h2 or h3)
            elseif bullet then
                flushParagraph()
                addListItem(nil, bullet, false)
            elseif numText then
                flushParagraph()
                addListItem(tostring(num) .. ".", numText, true)
            else
                table.insert(paragraph, trimmed)
            end
        end
    end
    flushParagraph()
    if inCode and codeLines then
        addCodeBlock(codeLines)
    end

    return container
end

--================================================================================
-- 14. NOTIFICATION SYSTEM  (NOTIFICAÇÕES ANIMADAS)
--================================================================================
--[[
  Notify({ Title, Description, Duration, Type }) -> controle? (ou nil)
    Title       : título em destaque (padrão "Sistema")
    Description : texto de apoio
    Duration    : segundos até fechar sozinha (padrão CONFIG.Notifications.DefaultDuration)
    Type        : "Success" | "Warning" | "Error" | "Information"
                  (também aceita apelidos em português: Sucesso, Aviso, Erro, Informação)

  Comportamento:
    • Entra deslizando da direita com leve escala (TweenService).
    • Barra de tempo restante que encolhe em tempo real.
    • Passar o mouse por cima PAUSA o tempo (útil para ler com calma).
    • Fecha sozinha ao fim da duração ou pelo botão X.
    • Pilha vertical automática; ao fechar, as demais deslizam para cima.
    • Respeita CONFIG.Notifications.MaxVisible (as mais antigas dão lugar).
    • Respeita CONFIG.Animations.Enabled (sem animação: aparece/some na hora).

  Exemplo:
      Notify({
          Title = "Tudo certo",
          Description = "Operação concluída com sucesso.",
          Duration = 3.5,
          Type = "Success",
      })
]]

local ActiveNotifications = {}

function Notify(opts)
    if not State.Alive or not NotificationLayer or not NotificationLayer.Parent then
        return nil
    end
    if type(opts) ~= "table" then
        opts = { Description = tostring(opts) }
    end
    local cfg = CONFIG.Notifications or {}
    local maxVisible = math.max(1, cfg.MaxVisible or 5)
    local duration = tonumber(opts.Duration) or cfg.DefaultDuration or 4
    if duration < 0.5 then
        duration = 0.5
    end
    local gap = cfg.Gap or 10
    local width = cfg.Width or 332
    if State.LayoutMode == "mobile" then
        -- Em telas pequenas o cartão se adapta para não ser cortado.
        width = math.min(width, math.max(200, State.Viewport.X - 44))
    end

    -- Garante que no máximo MaxVisible notificações ficam abertas.
    local function countActive()
        local n = 0
        for _, item in ipairs(ActiveNotifications) do
            if not item.Closing then
                n = n + 1
            end
        end
        return n
    end
    while countActive() >= maxVisible do
        local oldest = nil
        for _, item in ipairs(ActiveNotifications) do
            if not item.Closing then
                oldest = item
                break
            end
        end
        if not oldest then
            break
        end
        oldest.Dismiss(true)
    end

    local control = CreateNotification({
        Parent = NotificationLayer,
        Title = opts.Title or "Sistema",
        Description = opts.Description or "",
        Type = opts.Type or "Information",
        Width = width,
    })
    local root = control.Root
    root.AnchorPoint = Vector2.new(1, 0)
    root:SetAttribute("NeonKind", "Notification")
    root:SetAttribute("NotificationType", tostring(opts.Type or "Information"))
    local height = root.Size.Y.Offset
    local scale = New("UIScale", { Scale = 0.96, Parent = root })

    -- Posição vertical inicial = abaixo das notificações já abertas.
    local startY = 0
    for _, item in ipairs(ActiveNotifications) do
        if not item.Closing then
            startY = startY + item.Height + gap
        end
    end

    local entry = {
        Control = control,
        Root = root,
        Height = height,
        Closing = false,
        Hovered = false,
        Connection = nil,
        Conns = {},
        Dismiss = nil,
    }
    table.insert(ActiveNotifications, entry)

    local function bind(signal, fn)
        local conn = signal:Connect(fn)
        table.insert(entry.Conns, conn)
        return conn
    end

    --[[ relayout(animated) — empilha as notificações ativas a partir do topo. ]]
    local function relayout(animated)
        local y = 0
        for _, item in ipairs(ActiveNotifications) do
            if not item.Closing and item.Root.Parent then
                local target = UDim2.new(1, 0, 0, y)
                if animated and CONFIG.Animations.Enabled then
                    Tween(item.Root, 0.26, { Position = target }, Enum.EasingStyle.Quart)
                else
                    item.Root.Position = target
                end
                y = y + item.Height + gap
            end
        end
    end

    --[[ dismiss(instant?) — remove a notificação da pilha e a destrói. ]]
    local function dismiss(instant)
        if entry.Closing then
            return
        end
        entry.Closing = true
        if entry.Connection then
            entry.Connection:Disconnect()
            entry.Connection = nil
        end
        for _, conn in ipairs(entry.Conns) do
            conn:Disconnect()
        end
        table.clear(entry.Conns)
        for i, item in ipairs(ActiveNotifications) do
            if item == entry then
                table.remove(ActiveNotifications, i)
                break
            end
        end
        relayout(true)
        if instant or not CONFIG.Animations.Enabled or not root.Parent then
            if root.Parent then
                root:Destroy()
            end
            return
        end
        local offY = root.Position.Y.Offset
        Tween(root, 0.2, { Position = UDim2.new(1, width + 44, 0, offY) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        Tween(scale, 0.2, { Scale = 0.96 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.26 / math.max(0.1, CONFIG.Animations.Speed or 1), function()
            if root.Parent then
                root:Destroy()
            end
        end)
    end
    entry.Dismiss = dismiss
    control.OnClose = function()
        dismiss(false)
    end

    -- Tempo restante + pausa ao passar o mouse.
    control.SetProgress(1)
    local elapsed = 0
    local heartbeat
    heartbeat = RunService.Heartbeat:Connect(function(dt)
        if not State.Alive or entry.Closing or not root.Parent then
            if heartbeat then
                heartbeat:Disconnect()
            end
            entry.Connection = nil
            return
        end
        if entry.Hovered then
            return
        end
        elapsed = elapsed + dt
        local remaining = Clamp(1 - elapsed / duration, 0, 1)
        control.SetProgress(remaining)
        if elapsed >= duration then
            if heartbeat then
                heartbeat:Disconnect()
            end
            entry.Connection = nil
            dismiss(false)
        end
    end)
    entry.Connection = heartbeat

    bind(root.MouseEnter, function()
        entry.Hovered = true
    end)
    bind(root.MouseLeave, function()
        entry.Hovered = false
    end)

    -- Entrada: desliza da direita + leve escala.
    root.Position = UDim2.new(1, width + 44, 0, startY)
    if CONFIG.Animations.Enabled then
        Tween(root, 0.36, { Position = UDim2.new(1, 0, 0, startY) }, Enum.EasingStyle.Quart)
        Tween(scale, 0.36, { Scale = 1 }, Enum.EasingStyle.Back)
    else
        root.Position = UDim2.new(1, 0, 0, startY)
        scale.Scale = 1
    end

    return control
end

--================================================================================
-- 15. SETTINGS SYSTEM  (CONFIGURAÇÕES EM TEMPO REAL + RESTAURAR PADRÕES)
--================================================================================
--[[
  As configurações vivem em CONFIG.Animations e CONFIG.Settings e podem ser
  alteradas de qualquer lugar do script. Para aplicar + sincronizar os
  controles das abas (Tab4 e Tab5), use ApplySetting(nome, valor):

    "AnimationsEnabled"  (bool)            liga/desliga todas as animações
    "GlowEnabled"        (bool)            liga/desliga o brilho neon
    "GlowIntensity"      (0 .. 2)          intensidade do brilho (1 = padrão)
    "PanelTransparency"  (0 .. 0.8)        transparência dos painéis de vidro
    "AnimationSpeed"     (0.25 .. 3)       velocidade das animações (1 = padrão)
    "Particles"          (bool)            partículas holográficas de fundo
    "Theme"              (string)          troca o tema via SetTheme()

  Como funciona:
    • Painéis criados com CreateCard/CreateNotification/etc. são registrados
      em PanelRegistry com transparência "base". RefreshLook() aplica
      base + PanelTransparency em todos de uma vez.
    • Brilhos (auras, bordas com Glow = true) são registrados em GlowRegistry.
      RefreshLook() calcula transparência/espessura conforme GlowIntensity e
      CONFIG.Animations.Glow. Com animações ou neon desligados, os brilhos
      ficam invisíveis (transparência 1).
    • Controles registrados com RegisterSettingControl são sincronizados
      sozinhos (ex.: o slider de brilho da Tab4 reflete o da Tab5 e vice-versa).
    • "Restaurar Padrões" usa FACTORY_DEFAULTS (snapshot da seção 1).
]]

local SettingControls = {}

--[[ RegisterSettingControl(nome, controle) — registra um controle com método
  Set(valor) para sincronização automática. Vários controles podem observar a
  mesma configuração (é o caso da intensidade do brilho nas abas 4 e 5). ]]
function RegisterSettingControl(name, control)
    local list = SettingControls[name]
    if not list then
        list = {}
        SettingControls[name] = list
    end
    table.insert(list, control)
end

-- Retorna o valor atual de uma configuração pelo nome.
local function GetSettingValue(name)
    if name == "AnimationsEnabled" then
        return CONFIG.Animations.Enabled == true
    elseif name == "GlowEnabled" then
        return CONFIG.Animations.Glow == true
    elseif name == "GlowIntensity" then
        return CONFIG.Settings.GlowIntensity or 1
    elseif name == "PanelTransparency" then
        return CONFIG.Settings.PanelTransparency or 0
    elseif name == "AnimationSpeed" then
        return CONFIG.Animations.Speed or 1
    elseif name == "Particles" then
        return CONFIG.Animations.Particles == true
    elseif name == "Theme" then
        return GetTheme()
    end
    return nil
end

--[[ SyncSettingControls() — repassa os valores atuais para todos os controles
  registrados (silenciosamente: os métodos Set registrados não chamam
  ApplySetting, apenas atualizam a aparência do controle). ]]
local function SyncSettingControls()
    for name, list in pairs(SettingControls) do
        local value = GetSettingValue(name)
        if value ~= nil then
            for _, control in ipairs(list) do
                if control and control.Set then
                    local ok, err = pcall(control.Set, value)
                    if not ok then
                        warn("[NeonUI] Erro ao sincronizar controle '" .. tostring(name) .. "': " .. tostring(err))
                    end
                end
            end
        end
    end
end

--[[
  RefreshLook() — reaplica a aparência configurável:
    1. PanelRegistry  : BackgroundTransparency = base + CONFIG.Settings.PanelTransparency
    2. GlowRegistry   : transparência/espessura conforme GlowIntensity, Glow e Enabled
  Os efeitos contínuos (pulsos, partículas, scanline, anéis) leem CONFIG
  diretamente no loop ambiente, então reagem sozinhos.
]]
function RefreshLook()
    if not State.Alive then
        return
    end
    local panelAlpha = Clamp(tonumber(CONFIG.Settings.PanelTransparency) or 0, 0, 0.9)
    for _, entry in ipairs(PanelRegistry) do
        local frame = entry.frame
        if frame and frame.Parent then
            frame.BackgroundTransparency = Clamp((entry.base or 0) + panelAlpha, 0, 1)
        end
    end

    local glowOn = CONFIG.Animations.Glow and CONFIG.Animations.Enabled
    local intensity = Clamp(tonumber(CONFIG.Settings.GlowIntensity) or 1, 0, 2)
    local visible = glowOn and intensity > 0.01
    for _, glow in ipairs(GlowRegistry) do
        local stroke = glow.stroke
        if stroke and stroke.Parent then
            if visible then
                -- base 0.9 + intensidade 1 => 0.9 (mais visível quanto maior a intensidade)
                stroke.Transparency = Clamp(1 - (1 - (glow.baseTransparency or 0)) * intensity, 0, 1)
                stroke.Thickness = (glow.baseThickness or 1) * Clamp(0.6 + 0.4 * intensity, 0.5, 1.6)
            else
                stroke.Transparency = 1
            end
        end
    end
end

--[[
  ApplySetting(nome, valor) -> boolean
  Aplica uma configuração, atualiza a aparência (RefreshLook) e sincroniza os
  controles registrados. Retorna false para nomes desconhecidos.
]]
function ApplySetting(name, value)
    if name == "AnimationsEnabled" then
        CONFIG.Animations.Enabled = value == true
    elseif name == "GlowEnabled" then
        CONFIG.Animations.Glow = value == true
    elseif name == "GlowIntensity" then
        CONFIG.Settings.GlowIntensity = Clamp(tonumber(value) or 1, 0, 2)
    elseif name == "PanelTransparency" then
        CONFIG.Settings.PanelTransparency = Clamp(tonumber(value) or 0, 0, 0.8)
    elseif name == "AnimationSpeed" then
        CONFIG.Animations.Speed = Clamp(tonumber(value) or 1, 0.25, 3)
    elseif name == "Particles" then
        CONFIG.Animations.Particles = value == true
    elseif name == "Theme" then
        if not SetTheme(tostring(value)) then
            return false
        end
    else
        warn("[NeonUI] Configuração desconhecida: " .. tostring(name))
        return false
    end
    RefreshLook()
    SyncSettingControls()
    return true
end

--[[ RestoreDefaults() — volta tema, animações e ajustes visuais aos valores
  de fábrica (FACTORY_DEFAULTS) e ressincroniza os controles. ]]
local function RestoreDefaults()
    local defaultsTheme = FACTORY_DEFAULTS.Theme
    if type(defaultsTheme) == "string" then
        SetTheme(defaultsTheme)
    end
    local anim = FACTORY_DEFAULTS.Animations or {}
    CONFIG.Animations.Enabled = anim.Enabled ~= false
    CONFIG.Animations.Speed = anim.Speed or 1
    CONFIG.Animations.Glow = anim.Glow ~= false
    CONFIG.Animations.Particles = anim.Particles ~= false
    local settings = FACTORY_DEFAULTS.Settings or {}
    CONFIG.Settings.PanelTransparency = settings.PanelTransparency or 0
    CONFIG.Settings.GlowIntensity = settings.GlowIntensity or 1
    RefreshLook()
    SyncSettingControls()
end

--[[ SetTitle(titulo) — troca o título do cabeçalho em tempo real. ]]
local function SetTitle(title)
    if type(title) ~= "string" or title == "" then
        return CONFIG.Title
    end
    CONFIG.Title = title
    if HeaderTitle then
        HeaderTitle.Text = title
    end
    return title
end

--[[
  BuildSettingsTabContent(page, ctx) — conteúdo da aba Tab5 (Configurações).
  Tudo aqui tem efeito imediato: interruptores, tema, sliders de brilho,
  transparência e velocidade, além de ações (restaurar padrões, testar
  notificação e resumo das configurações atuais).
]]
function BuildSettingsTabContent(page, ctx)
    --------------------------------------------------------------------------
    -- 1) Aparência e comportamento
    --------------------------------------------------------------------------
    local _, body1, add1 = ctx.Section({
        Title = "Aparência e Comportamento",
        Subtitle = "EFEITO IMEDIATO",
    })
    local grid1, addGrid1 = CreateGrid(body1, {
        Columns = { wide = 2, compact = 2, mobile = 1 },
        CellHeight = 208,
        Gap = 14,
    })
    add1(grid1)

    -- Interruptores (toggles).
    local swCard, swContent = CreateCard({
        Parent = grid1, Title = "Interruptores", Subtitle = "LIGA / DESLIGA",
    })
    addGrid1(swCard)
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8),
        Parent = swContent,
    })
    local swDefs = {
        { Key = "AnimationsEnabled", Text = "Animações da interface", Default = CONFIG.Animations.Enabled },
        { Key = "GlowEnabled", Text = "Efeitos neon (glow)", Default = CONFIG.Animations.Glow },
        { Key = "Particles", Text = "Partículas de fundo", Default = CONFIG.Animations.Particles },
    }
    for i, def in ipairs(swDefs) do
        local tg = CreateToggle({
            Parent = swContent,
            Text = def.Text,
            Default = def.Default == true,
            LayoutOrder = i,
            Callback = function(on)
                ApplySetting(def.Key, on)
            end,
        })
        RegisterSettingControl(def.Key, {
            Set = function(v)
                tg.Set(v == true, true)
            end,
        })
    end

    -- Tema (dropdown) + amostra de cores.
    local themeCard, themeContent = CreateCard({
        Parent = grid1, Title = "Tema", Subtitle = "PALETA GLOBAL",
    })
    addGrid1(themeCard)
    local themeDropdown = CreateDropdown({
        Parent = themeContent,
        Options = GetThemeNames(),
        Selected = GetTheme(),
        Callback = function(value)
            ApplySetting("Theme", value)
            Notify({
                Title = "Tema alterado",
                Description = "Novo tema aplicado: " .. tostring(value) .. ".",
                Duration = 2.6,
                Type = "Success",
            })
        end,
    })
    RegisterSettingControl("Theme", {
        Set = function(v)
            themeDropdown.Set(v, true)
        end,
    })
    local themeNote = CreateText({
        Parent = themeContent,
        Style = "Caption",
        Color = "TextMuted",
        Wrapped = true,
        Auto = false,
        AutoSize = Enum.AutomaticSize.None,
        Size = UDim2.new(1, 0, 0, 30),
        Position = UDim2.new(0, 0, 0, 50),
        TextSize = 11,
        Text = "O tema troca todas as cores sem recriar o dashboard. Crie novos temas na seção 4 (THEME SYSTEM).",
    })
    themeNote.TextTruncate = Enum.TextTruncate.AtEnd
    local swatchRow = New("Frame", {
        Name = "Swatches",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 0, 0, 88),
        Size = UDim2.new(1, 0, 0, 24),
        Parent = themeContent,
    })
    local swatchKeys = { "Primary", "Secondary", "Electric", "Accent", "Success", "Info" }
    for i, key in ipairs(swatchKeys) do
        local chip = New("Frame", {
            Name = "Swatch_" .. key,
            BackgroundTransparency = 0,
            Position = UDim2.new((i - 1) / #swatchKeys, 0, 0, 0),
            Size = UDim2.new(1 / #swatchKeys, -6, 0, 22),
            BorderSizePixel = 0,
            Parent = swatchRow,
        })
        AddCorner(chip, 5)
        BindTheme(chip, "BackgroundColor3", key)
    end

    --------------------------------------------------------------------------
    -- 2) Ajustes visuais (sliders)
    --------------------------------------------------------------------------
    local _, body2, add2 = ctx.Section({
        Title = "Ajustes Visuais",
        Subtitle = "SLIDERS EM TEMPO REAL",
    })
    local grid2, addGrid2 = CreateGrid(body2, {
        Columns = { wide = 3, compact = 3, mobile = 1 },
        CellHeight = 186,
        Gap = 14,
    })
    add2(grid2)

    local function makeSliderCard(o)
        local card, content = CreateCard({ Parent = grid2, Title = o.Title, Subtitle = o.Subtitle })
        addGrid2(card)
        local slider = CreateSlider({
            Parent = content,
            Label = o.Label,
            Description = o.Description,
            Min = o.Min,
            Max = o.Max,
            Step = o.Step,
            Unit = "%",
            Value = Round((GetSettingValue(o.Key) or 0) * 100),
            Callback = function(v)
                ApplySetting(o.Key, v / 100)
            end,
        })
        RegisterSettingControl(o.Key, {
            Set = function(stored)
                slider.Set(Round((tonumber(stored) or 0) * 100), true)
            end,
        })
        local note = CreateText({
            Parent = content,
            Text = o.Note,
            Style = "Caption",
            Color = "TextMuted",
            Wrapped = true,
            Auto = false,
            AutoSize = Enum.AutomaticSize.None,
            Size = UDim2.new(1, 0, 0, 34),
            Position = UDim2.new(0, 0, 0, 68),
            TextSize = 11,
        })
        note.TextTruncate = Enum.TextTruncate.AtEnd
    end

    makeSliderCard({
        Title = "Intensidade do Glow",
        Subtitle = "BRILHO NEON",
        Key = "GlowIntensity",
        Label = "Brilho dos efeitos",
        Description = "Auras, bordas, pulsos e scanline",
        Min = 0, Max = 200, Step = 5,
        Note = "0% desliga o brilho; 100% é o padrão; até 200% intensifica.",
    })
    makeSliderCard({
        Title = "Transparência",
        Subtitle = "PAINÉIS DE VIDRO",
        Key = "PanelTransparency",
        Label = "Transparência dos painéis",
        Description = "0% opaco a 80% translúcido",
        Min = 0, Max = 80, Step = 2,
        Note = "Afeta cartões, notificações, dropdowns, busca e painéis registrados.",
    })
    makeSliderCard({
        Title = "Velocidade",
        Subtitle = "ANIMAÇÕES",
        Key = "AnimationSpeed",
        Label = "Velocidade das animações",
        Description = "25% (lento) a 300% (rápido)",
        Min = 25, Max = 300, Step = 5,
        Note = "Ajusta a duração de tweens, transições, contadores e efeitos.",
    })

    --------------------------------------------------------------------------
    -- 3) Ações rápidas
    --------------------------------------------------------------------------
    local _, body3, add3 = ctx.Section({
        Title = "Ações",
        Subtitle = "RESTAURAR E TESTAR",
    })
    local actionCard, actionContent = CreateCard({
        Parent = body3,
        Title = "Ações Rápidas",
        Subtitle = "APLICAÇÃO IMEDIATA",
        AutoHeight = true,
    })
    add3(actionCard)
    local actionGrid = CreateGrid(actionContent, {
        Columns = { wide = 3, compact = 3, mobile = 1 },
        CellHeight = 38,
        Gap = 10,
    })
    local addAction = function(item)
        item.Parent = actionGrid
        item.LayoutOrder = #actionGrid:GetChildren()
        return item
    end

    addAction(CreateButton({
        Text = "Restaurar Padrões",
        Variant = "Danger",
        Icon = "close",
        Size = UDim2.new(1, 0, 0, 38),
        FontSize = 13,
        Callback = function()
            RestoreDefaults()
            Notify({
                Title = "Padrões restaurados",
                Description = "Tema, animações, brilho, transparência e velocidade voltaram ao padrão de fábrica.",
                Duration = 3.6,
                Type = "Success",
            })
        end,
    }))
    addAction(CreateButton({
        Text = "Testar Notificação",
        Variant = "Success",
        Icon = "check",
        Size = UDim2.new(1, 0, 0, 38),
        FontSize = 13,
        Callback = function()
            Notify({
                Title = "Teste de Notificação",
                Description = "Tudo funcionando! Esta mensagem fecha sozinha em alguns segundos.",
                Duration = 3.2,
                Type = "Success",
            })
        end,
    }))
    addAction(CreateButton({
        Text = "Resumo Atual",
        Variant = "Outline",
        Icon = "components",
        Size = UDim2.new(1, 0, 0, 38),
        FontSize = 13,
        Callback = function()
            local function flag(v)
                return v and "ON" or "OFF"
            end
            Notify({
                Title = "Configurações Atuais",
                Description = string.format(
                    "Tema: %s | Animações: %s | Neon: %s | Brilho: %d%% | Partículas: %s",
                    GetTheme(),
                    flag(CONFIG.Animations.Enabled),
                    flag(CONFIG.Animations.Glow),
                    Round((CONFIG.Settings.GlowIntensity or 1) * 100),
                    flag(CONFIG.Animations.Particles)
                ),
                Duration = 4.5,
                Type = "Information",
            })
        end,
    }))

    --------------------------------------------------------------------------
    -- 4) Documentação rápida (renderizada pelo próprio Markdown)
    --------------------------------------------------------------------------
    local _, body4, add4 = ctx.Section({
        Title = "Controle por Código",
        Subtitle = "API PÚBLICA (_G.NeonUI)",
    })
    local apiCard, apiContent = CreateCard({
        Parent = body4,
        Title = "API Pública",
        Subtitle = "EXEMPLOS RÁPIDOS",
        AutoHeight = true,
    })
    add4(apiCard)
    RenderMarkdown(apiContent, [[
- `NeonUI.SetTheme("Crimson Cyber")` troca o tema da interface inteira
- `NeonUI.Notify({ Title = "Olá", Type = "Success" })` dispara uma notificação
- `NeonUI.SelectTab("Tab3")` abre uma aba pelo Id
- `NeonUI.SetTitle("Meu Painel")` altera o título do cabeçalho
- `NeonUI.ApplySetting("GlowIntensity", 1.5)` ajusta o brilho em tempo real
- `NeonUI.RefreshLook()` reaplica transparência e brilho
- `NeonUI.Destroy()` encerra tudo com limpeza de conexões e tweens]])

    --[==[
      DICA: para novos ajustes, adicione uma chave em CONFIG.Animations ou
      CONFIG.Settings, trate-a em ApplySetting/RefreshLook e registre o
      controle com RegisterSettingControl("MinhaChave", { Set = function(v) ... end }).
    ]==]
end

--================================================================================
-- 16. CLEANUP SYSTEM  (ENCERRAMENTO SEGURO)
--================================================================================
--[[
  DestroyUI() — encerra a interface por completo:
    1. Marca State.Alive = false (interrompe loops, tweens e animadores).
    2. Cancela todos os tweens ativos e animadores numéricos.
    3. Fecha dropdowns abertos e notificações.
    4. Desconecta TODAS as conexões (Connections, loop ambiente, notificações).
    5. Limpa todos os registros (temas, painéis, brilhos, layout, abas...).
    6. Destrói o ScreenGui e zera as referências globais + _G.NeonUI.

  Chame de qualquer lugar com:  NeonUI.Destroy()  (ou DestroyUI()).
  Após chamar, a interface não pode ser reutilizada; execute o LocalScript
  novamente (ou recarregue a cena) para recriá-la.
]]

function DestroyUI()
    if not State.Alive and not Gui then
        return
    end
    State.Alive = false
    State.Ready = false
    State.Loaded = false
    State.Loading = false
    State.ActiveTab = nil

    -- 1) Tweens ativos.
    for tween, conn in pairs(ActiveTweens) do
        if tween and tween.Cancel then
            pcall(function()
                tween:Cancel()
            end)
        end
        if conn and conn.Disconnect then
            pcall(conn.Disconnect, conn)
        end
    end
    table.clear(ActiveTweens)

    -- 2) Animadores numéricos (AnimateNumber).
    for handle in pairs(ActiveAnimators) do
        if type(handle) == "table" and handle.Cancel then
            pcall(handle.Cancel, handle)
        end
    end
    table.clear(ActiveAnimators)

    -- 3) Notificações (desconecta os Heartbeats temporários).
    for _, entry in ipairs(ActiveNotifications) do
        entry.Closing = true
        if entry.Connection then
            entry.Connection:Disconnect()
            entry.Connection = nil
        end
        for _, conn in ipairs(entry.Conns or {}) do
            conn:Disconnect()
        end
        table.clear(entry.Conns or {})
    end
    table.clear(ActiveNotifications)

    -- 4) Dropdowns abertos (fecha overlays e conexões locais).
    pcall(CloseAllDropdowns)

    -- 5) Callbacks extras de limpeza (uso externo).
    for _, fn in ipairs(CleanupCallbacks) do
        pcall(fn)
    end
    table.clear(CleanupCallbacks)

    -- 6) Loop ambiente e conexões de eventos.
    if Ambient.Connection then
        pcall(Ambient.Connection.Disconnect, Ambient.Connection)
        Ambient.Connection = nil
    end
    for _, conn in ipairs(Connections) do
        if conn and conn.Disconnect then
            pcall(conn.Disconnect, conn)
        end
    end
    table.clear(Connections)
    table.clear(AmbientUpdaters)

    -- 7) Registros internos.
    table.clear(ThemeBindings)
    table.clear(ThemeUpdaters)
    table.clear(PanelRegistry)
    table.clear(GlowRegistry)
    table.clear(LayoutListeners)
    table.clear(Builders)
    table.clear(TabControls)
    table.clear(TabViews)
    table.clear(OpenDropdowns)

    -- 8) Destruição do ScreenGui.
    if Gui then
        Gui:Destroy()
    end

    -- 9) Zera referências para liberar memória.
    Gui = nil
    RootLayer = nil
    BackgroundLayer = nil
    ParticleLayer = nil
    OverlayLayer = nil
    NotificationLayer = nil
    Dashboard = nil
    DashboardScale = nil
    Header = nil
    HeaderTitle = nil
    HeaderSubtitle = nil
    SearchBox = nil
    Sidebar = nil
    SidebarTabs = nil
    ContentArea = nil
    LoadingRoot = nil
    ScanLine = nil

    if Loading then
        Loading.Root = nil
        Loading.Panel = nil
    end

    if _G.NeonUI ~= nil then
        _G.NeonUI = nil
    end
end

--================================================================================
-- 17. INITIALIZATION  (INICIALIZAÇÃO, LAYOUT RESPONSIVO E API PÚBLICA)
--================================================================================
--[[
  Ordem de inicialização:
    1. Cria o ScreenGui e as camadas (RootLayer + OverlayLayer).
    2. Lê o ViewportSize da câmera e acompanha redimensionamentos.
    3. Constrói fundo, dashboard (header + sidebar + conteúdo) e views das abas.
    4. Registra ouvintes de layout (tela de carregamento inclusa).
    5. Calcula o layout inicial, aplica a aparência e abre a primeira aba.
    6. Inicia o loop ambiente e dispara a tela de carregamento (ou pula, se
       CONFIG.Loading.Enabled == false).
    7. Expõe a API pública em _G.NeonUI e a retorna.

  API PÚBLICA (_G.NeonUI):
    NeonUI.Version
    NeonUI.Config                         (tabela CONFIG)
    NeonUI.State                          (estado: Alive, Ready, ActiveTab...)
    NeonUI.Notify({ Title, Description, Duration, Type })
    NeonUI.SetTheme(nome) / GetTheme() / GetThemes()
    NeonUI.SetTitle(texto)
    NeonUI.SelectTab(id)
    NeonUI.ApplySetting(nome, valor) / RefreshLook()
    NeonUI.Destroy()
]]

local API = nil

local function Initialize()
    -- 1) ScreenGui raiz + camadas.
    Gui = New("ScreenGui", {
        Name = "NeonUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 100,
        Parent = PlayerGui,
    })
    Gui:SetAttribute("NeonFramework", tostring(CONFIG.Version or "1.0"))

    RootLayer = New("Frame", {
        Name = "RootLayer",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 1,
        Parent = Gui,
    })
    -- OverlayLayer fica acima de TUDO (inclusive loading e dashboard), pois é
    -- irmão do RootLayer no ScreenGui com ZIndex maior (ZIndexBehavior.Sibling).
    OverlayLayer = New("Frame", {
        Name = "OverlayLayer",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 90,
        Parent = Gui,
    })

    -- 2) Viewport inicial + redimensionamento.
    local camera = workspace.CurrentCamera
    if camera then
        local vs = camera.ViewportSize
        if vs and vs.X > 0 and vs.Y > 0 then
            State.Viewport = Vector2.new(vs.X, vs.Y)
        end
        Connect(camera:GetPropertyChangedSignal("ViewportSize"), function()
            if not State.Alive then
                return
            end
            local nvs = camera.ViewportSize
            if nvs and nvs.X > 0 and nvs.Y > 0 then
                State.Viewport = Vector2.new(nvs.X, nvs.Y)
                UpdateLayout()
            end
        end)
    end
    Connect(Gui:GetPropertyChangedSignal("AbsoluteSize"), function()
        if not State.Alive then
            return
        end
        local cameraOk = camera and camera.ViewportSize and camera.ViewportSize.X > 0
        local abs = Gui.AbsoluteSize
        if (not cameraOk) and abs and abs.X > 0 and abs.Y > 0 then
            if State.Viewport.X ~= abs.X or State.Viewport.Y ~= abs.Y then
                State.Viewport = Vector2.new(abs.X, abs.Y)
                UpdateLayout()
            end
        end
    end)

    -- 3) Construção das camadas.
    BuildBackground()
    BuildDashboard()
    BuildTabSystem()

    -- 4) Ouvintes de layout (a tela de carregamento também é responsiva).
    table.insert(LayoutListeners, LayoutLoading)

    -- 5) Layout inicial, aparência configurável e primeira aba.
    UpdateLayout()
    RefreshLook()
    local firstTab = CONFIG.Tabs[1]
    if firstTab then
        SelectTab(firstTab.Id, true)
    end

    -- 6) Loop ambiente + tela de carregamento.
    StartAmbient()
    ShowLoadingScreen()

    -- 7) API pública.
    API = {
        Version = CONFIG.Version,
        Config = CONFIG,
        State = State,
        Notify = Notify,
        SetTheme = SetTheme,
        GetTheme = GetTheme,
        GetThemes = GetThemeNames,
        SetTitle = SetTitle,
        SelectTab = SelectTab,
        ApplySetting = ApplySetting,
        RefreshLook = RefreshLook,
        Destroy = DestroyUI,
        DestroyUI = DestroyUI,
    }
    _G.NeonUI = API
    return API
end

if PlayerGui and State.Alive then
    Initialize()
end

return API
