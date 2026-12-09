local _, ONE = ...
-- Uebersetzung (ONE.T); ohne Sprachmodul bleibt der deutsche Text.
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end
local UI = { tabs={}, views={}, order={}, history={}, forwardHistory={},
    backHandlers={}, sidebarButtons={}, shareOptions={}, feeds={} }
ONE.UI=UI

-- Das feste Fenster ist 1010 UI-Einheiten breit. Der Inhalt liegt zwischen
-- x=251 und x=977, also 726 Einheiten. Alle Module benutzen dasselbe Raster.
-- Ein späteres Fenster-Resize muss diese Definition ebenfalls berücksichtigen.
local Layout = {width=ONE.Geometry.tokens.contentWidth, gutter=ONE.Geometry.tokens.columnGap}
UI.Layout = Layout

-- Keine mehrfachen, voneinander abweichenden Spalten-Berechnungen mehr.
function Layout:Columns(weights)
    return ONE.Geometry:Columns(self.width,weights,self.gutter)
end
function Layout:Actions(card,weights)
    return ONE.Geometry:Actions(card,weights)
end

local NAV_ORDER={home=1,guild=2,calendar=3,dungeons=4,groups=5,crafting=6,classes=7,quests=7.5,leveling=7.5,nav=8,legacy=8.5,options=9}
-- 0.4.4 nativer Look: Blizzard-Fenster (PortraitFrameTemplate) mit eingelassener
-- Innenflaeche und Reitern unten wie im Charakterfenster. Die Inhaltsflaeche
-- bleibt 726x437, damit alle Seiten unveraendert hineinpassen.
local WINDOW={width=774,height=548,insetX=12,insetTop=60,insetBottom=28,contentX=24,contentY=72}
UI.WINDOW=WINDOW
-- 0.6.8 (Nutzer-Wunsch 17.11.2026): im Blizzard-Aussehen Hauptbereiche als Symbolleiste
-- links (eigene Goldsymbole) statt Reiter unten, Seitenname gross in der Kopfzeile.
-- Die Inhaltsflaeche bleibt 726x437, nur das Fenster wird breiter. Das Buch behaelt
-- seine Masse (Buchbild ist auf 774x548 gezeichnet).
local NATIVE_WINDOW={width=858,height=533,insetX=96,insetRight=12,insetTop=60,insetBottom=12,
    contentX=108,contentY=72,sideX=10,sideWidth=80,navHeight=41,navGap=1}   -- 41/1: neun Reiter + Optionen passen (09.12.2026)
UI.NATIVE_WINDOW=NATIVE_WINDOW
-- Unterseiten markieren in der Leiste ihren Hauptbereich
local VIEW_PARENT={["guild-members"]="guild",today="home",alts="home"}
UI.VIEW_PARENT=VIEW_PARENT
local function BookActive() return false end
-- 0.7.1: Glas-Look (Glass.lua): drei Spalten, eigene runde Bereichsknoepfe
local function GlassActive() return ONE.Glass and ONE.Glass:Active() end
local ICONS="Interface\\AddOns\\ONE_Core\\Textures\\Common\\TabIcons"
local ICON_INDEX={home=0,guild=1,calendar=2,dungeons=3,groups=3,crafting=4,classes=5,quests=6,nav=7,options=8,leveling=10,legacy=11}
local NAV_LABEL={home="Startseite",guild="Gilde",calendar="Kalender",today="Heute",alts="Meine Figuren",
    dungeons=T("Dungeons"),groups=T("Gruppen"),crafting=T("Berufe"),classes=T("Klasse"),quests=T("Quests"),leveling=T("Leveln"),nav=T("Navi"),legacy=T("Klassisch"),options=T("Optionen")}

local function Label(parent,content,font,x,y,width,roleOverride)
    local obj=parent:CreateFontString(nil,"OVERLAY",font or "GTFont_GameFontNormal")
    obj:SetPoint("TOPLEFT",x,y)
    obj:SetWidth(width or 520)
    obj:SetJustifyH("LEFT")
    obj:SetText(T(content))
    local role="text"
    if font=="GTFont_GameFontHighlightSmall" then role="soft"
    elseif font=="GTFont_GameFontNormalSmall" or font=="GTFont_GameFontNormal" then role="accent" end
    if ONE.Themes and ONE.Themes.RegisterText then ONE.Themes:RegisterText(obj,roleOverride or role) end
    return obj
end
local function Button(parent,text,width,x,y,callback,variant)
    -- Bestehende Listenelemente und Optionen nutzen ebenfalls den zentralen
    -- Vertrag; explizite Breiten sind nur eine im Layout definierte Region.
    return ONE.Widgets:ActionButton(parent,text,{x=x,y=y,width=width},callback,variant,"fill")
end
local function Action(parent,text,region,callback,variant,profile,align)
    return ONE.Widgets:ActionButton(parent,text,region,callback,variant,profile,align)
end
local function Panel(parent,x,y,w,h)
    local panel=CreateFrame("Frame",nil,parent)
    panel:SetPoint("TOPLEFT",x,y)
    panel:SetSize(w,h)
    ONE.Themes:RegisterPanel(panel)
    return panel
end

-- Reiter unten am Fenster, sortiert nach NAV_ORDER.
-- Knopf der Symbolleiste: Goldsymbol oben, Name darunter, Auswahl mit goldener Kante links
function UI:SideButton(id,title)
    if GlassActive() then
        local idx=ICON_INDEX[id] or 9
        local col,row=idx%4,math.floor(idx/4)
        return ONE.Glass:NavButton(self.sidebar,id,T(NAV_LABEL[id] or title),ICONS,{col/4,(col+1)/4,row/4,(row+1)/4})
    end
    local parent=self.sidebar or self.frame
    local b=CreateFrame("Button","ProjectONEMainWindowTab"..id,parent)
    local W=NATIVE_WINDOW
    b:SetSize(W.sideWidth-8,W.navHeight)
    local sel=b:CreateTexture(nil,"BACKGROUND")
    sel:SetAllPoints(b)
    sel:SetColorTexture(1,.82,0,.13)
    local bar=b:CreateTexture(nil,"BORDER")
    bar:SetPoint("TOPLEFT",b,"TOPLEFT",0,0)
    bar:SetPoint("BOTTOMLEFT",b,"BOTTOMLEFT",0,0)
    bar:SetWidth(3)
    bar:SetColorTexture(1,.82,0,.95)
    local hover=b:CreateTexture(nil,"HIGHLIGHT")
    hover:SetAllPoints(b)
    hover:SetColorTexture(1,1,1,.07)
    local icon=b:CreateTexture(nil,"ARTWORK")
    icon:SetSize(24,24)
    icon:SetPoint("TOP",b,"TOP",0,-3)
    icon:SetTexture(ICONS)
    local idx=ICON_INDEX[id] or 9
    local col,row=idx%4,math.floor(idx/4)
    icon:SetTexCoord(col/4,(col+1)/4,row/4,(row+1)/4)
    local label=b:CreateFontString(nil,"OVERLAY","GTFont_GameFontNormalSmall")
    label:SetPoint("BOTTOM",b,"BOTTOM",0,4)
    label:SetWidth(W.sideWidth-8)
    label:SetJustifyH("CENTER")
    if ONE.Fit then ONE.Fit:Line(label,b) end
    -- Name immer im eigenen Schriftfeld (kein Vorlagen-Text)
    b.SetText=function(_,text) label:SetText(text) end
    b.GetText=function() return label:GetText() end
    b.__oneSide={sel=sel,bar=bar,icon=icon,label=label}
    b:SetText(T(NAV_LABEL[id] or title))
    return b
end
function UI:StyleSideButton(b,selected)
    if b and b.__oneGlassNav then ONE.Glass:StyleNav(b,selected) return end
    local r=b and b.__oneSide
    if not r then return end
    if selected then r.sel:Show() r.bar:Show() else r.sel:Hide() r.bar:Hide() end
    local k=selected and 1 or .72
    r.icon:SetVertexColor(k,k,k)
    if selected then r.label:SetTextColor(1,.82,0) else r.label:SetTextColor(.82,.76,.6) end
end
function UI:RelayoutNavigation()
    local keys={}
    for id in pairs(self.sidebarButtons) do keys[#keys+1]=id end
    table.sort(keys,function(a,b) return (NAV_ORDER[a] or 90)<(NAV_ORDER[b] or 90) end)
    local tabs={}
    local W=NATIVE_WINDOW
    local row=0
    for i,id in ipairs(keys) do
        local tab=self.sidebarButtons[id]
        if tab.SetID then tab:SetID(i) end
        if tab.ClearAllPoints then tab:ClearAllPoints() end
        if self.sidebar and GlassActive() then
            local G=ONE.Glass.WINDOW
            if id=="options" then tab:SetPoint("BOTTOMLEFT",self.sidebar,"BOTTOMLEFT",6,26)
            else tab:SetPoint("TOPLEFT",self.sidebar,"TOPLEFT",6,-56-row*(G.navH+G.navGap)) row=row+1 end
        elseif self.sidebar then
            -- Optionen unten in der Leiste, alles andere von oben
            if id=="options" then tab:SetPoint("BOTTOMLEFT",self.sidebar,"BOTTOMLEFT",4,22)
            else tab:SetPoint("TOPLEFT",self.sidebar,"TOPLEFT",4,-6-row*(W.navHeight+W.navGap)) row=row+1 end
        elseif i==1 then tab:SetPoint("TOPLEFT",self.frame,"BOTTOMLEFT",12,2)
        else tab:SetPoint("LEFT",tabs[i-1],"RIGHT",(false) and 2 or -14,0) end
        tabs[i]=tab
        tab.__oneSelected=(id==self.activeTab)
    end
    self.frame.Tabs=tabs
    self.tabIds=keys
    self:SelectNativeTab()
end
function UI:SelectNativeTab()
    if not self.tabIds then return end
    if self.sidebar then
        local active=VIEW_PARENT[self.activeTab] or self.activeTab
        for _,id in ipairs(self.tabIds) do self:StyleSideButton(self.sidebarButtons[id],id==active) end
        return
    end
    local selected
    for i,id in ipairs(self.tabIds) do if id==self.activeTab then selected=i end end
    if type(PanelTemplates_SetNumTabs)=="function" then pcall(PanelTemplates_SetNumTabs,self.frame,#self.tabIds) end
    if selected and type(PanelTemplates_SetTab)=="function" then
        pcall(PanelTemplates_SetTab,self.frame,selected)
    elseif not selected and type(PanelTemplates_DeselectTab)=="function" then
        for _,tab in ipairs(self.frame.Tabs or {}) do pcall(PanelTemplates_DeselectTab,tab) end
    end
end
function UI:AddNavButton(id,title)
    if not NAV_ORDER[id] or self.sidebarButtons[id] then return end
    local ok,tab
    if self.sidebar then ok,tab=pcall(self.SideButton,self,id,title)
    else ok,tab=pcall(CreateFrame,"Button","ProjectONEMainWindowTab"..id,self.frame,"PanelTabButtonTemplate") end
    if not ok or not tab then
        tab=ONE.Widgets:Button(self.frame,NAV_LABEL[id] or title,96,26,"TOPLEFT",0,0)
    end
    tab:SetText(T(NAV_LABEL[id] or title))
    tab:SetScript("OnClick",function() self:Navigate(id) end)
    if not self.sidebar and type(PanelTemplates_TabResize)=="function" then pcall(PanelTemplates_TabResize,tab,0) end
    self.sidebarButtons[id]=tab
    self:RelayoutNavigation()
    return tab
end
function UI:AddTab(id,title,builder)
    -- 10 Reiter: 9 + Klassisch (09.12.2026); Quests und Leveln sind nie beide da
    if self.tabs[id] or #self.order>=10 then return false end
    local panel=CreateFrame("Frame",nil,self.frame)
    panel:SetPoint("TOPLEFT",WINDOW.contentX,-WINDOW.contentY)
    panel:SetSize(ONE.Geometry.tokens.contentWidth,ONE.Geometry.tokens.contentHeight)
    panel:Hide()
    panel.__oneTopPanel=true
    local button=self:AddNavButton(id,title)
    self.tabs[id]={button=button,panel=panel,refresh=builder(panel) or function() end}
    self.order[#self.order+1]=id
    return true
end
function UI:RegisterView(id,builder)
    if type(id)~="string" or type(builder)~="function" then return false end
    if self.tabs[id] or self.views[id] then return false end
    local panel=CreateFrame("Frame",nil,self.frame)
    panel:SetPoint("TOPLEFT",WINDOW.contentX,-WINDOW.contentY)
    panel:SetSize(ONE.Geometry.tokens.contentWidth,ONE.Geometry.tokens.contentHeight)
    panel:Hide()
    panel.__oneTopPanel=true
    self.views[id]={panel=panel,refresh=builder(panel) or function() end}
    self:AddNavButton(id,id)
    return true
end
-- Alles, was an die Gilde geteilt wird, als Haekchen gesammelt unter
-- Optionen -> "Teilen". Module melden ihre Schalter hier an:
-- {id, label, tooltip, get, set, order, visible}
function UI:AddShareOption(opts)
    if type(opts)~="table" or type(opts.id)~="string" or type(opts.get)~="function" or type(opts.set)~="function" then return false end
    for _,o in ipairs(self.shareOptions) do if o.id==opts.id then return false end end
    self.shareOptions[#self.shareOptions+1]=opts
    table.sort(self.shareOptions,function(a,b) return (a.order or 50)<(b.order or 50) end)
    return true
end
-- "Was steht an": Module liefern kurze Eintraege fuer die Gilde-Seite.
-- fn() -> {{icon=, text=, link=, sort=}, ...}; kleiner sort = weiter oben.
function UI:AddFeed(id,fn)
    if type(id)~="string" or type(fn)~="function" then return false end
    self.feeds[id]=fn
    return true
end
function UI:FeedItems()
    local out={}
    for _,fn in pairs(self.feeds) do
        local ok,items=pcall(fn)
        if ok and type(items)=="table" then for _,it in ipairs(items) do if type(it.text)=="string" then out[#out+1]=it end end end
    end
    table.sort(out,function(a,b) if (a.sort or 50)~=(b.sort or 50) then return (a.sort or 50)<(b.sort or 50) end return a.text<b.text end)
    return out
end
function UI:SelectTab(id) return self:Navigate(id) end
function UI:RegisterBackHandler(id,canBack,goBack)
    if type(id)~="string" or type(canBack)~="function" or type(goBack)~="function" then return false end
    self.backHandlers[id]={canBack=canBack,goBack=goBack}
    self:UpdateBackButton()
    return true
end
function UI:CanGoBack()
    local handler=self.backHandlers[self.activeTab]
    if handler and handler.canBack() then return true end
    for i=#self.history,1,-1 do
        local id=self.history[i]
        if id~=self.activeTab and (self.tabs[id] or self.views[id]) then return true end
    end
    return false
end
function UI:UpdateBackButton()
    if self.backButton then
        local can=self:CanGoBack()
        self.backButton:SetEnabled(can)
        if can then self.backButton:Show() else self.backButton:Hide() end
    end
    self:FitContext()
    if self.forwardButton then self.forwardButton:SetEnabled(#self.forwardHistory>0) end
end
function UI:GoBack()
    local handler=self.backHandlers[self.activeTab]
    if handler and handler.canBack() then
        handler.goBack()
        self:UpdateBackButton()
        return true
    end
    while #self.history>0 do
        local previous=table.remove(self.history)
        if previous~=self.activeTab and (self.tabs[previous] or self.views[previous]) then
            table.insert(self.forwardHistory,self.activeTab)
            return self:Navigate(previous,"history")
        end
    end
    self:UpdateBackButton()
    return false
end
function UI:GoForward()
    while #self.forwardHistory>0 do
        local nextId=table.remove(self.forwardHistory)
        if nextId~=self.activeTab and (self.tabs[nextId] or self.views[nextId]) then
            table.insert(self.history,self.activeTab)
            return self:Navigate(nextId,"history")
        end
    end
    self:UpdateBackButton()
    return false
end
function UI:OpenLink(id) return self:Navigate(id) end
-- Weiterleitung: ein frueherer Reiter (z. B. "groups") oeffnet jetzt eine
-- Ansicht in einem anderen Reiter. onOpen stellt die Ansicht ein.
function UI:AddAlias(id,target,onOpen)
    self.aliases=self.aliases or {}
    self.aliases[id]={target=target,onOpen=onOpen}
    return true
end
function UI:Navigate(id,origin)
    local alias=self.aliases and self.aliases[id]
    if alias and not self.tabs[id] and not self.views[id] then
        if alias.onOpen then pcall(alias.onOpen) end
        if ONE.MinimapButton and ONE.MinimapButton.ClearAlert then ONE.MinimapButton:ClearAlert(id) end
        if self.activeTab==alias.target and self.tabs[alias.target] then
            self.tabs[alias.target].refresh()
            return true
        end
        return self:Navigate(alias.target,origin)
    end
    if not self.tabs[id] and not self.views[id] then return false end
    if self.activeTab and self.activeTab~=id and origin~="history" then
        table.insert(self.history,self.activeTab)
        if #self.history>40 then table.remove(self.history,1) end
        self.forwardHistory={}
    end
    self.activeTab=id
    -- Wer den Reiter oeffnet, hat die Neuigkeit gesehen: "!" an der Minimap weg.
    if ONE.MinimapButton and ONE.MinimapButton.ClearAlert then ONE.MinimapButton:ClearAlert(id) end
    for key,tab in pairs(self.tabs) do
        if key==id then tab.panel:Show() else tab.panel:Hide() end
    end
    for key,view in pairs(self.views) do
        if key==id then view.panel:Show() else view.panel:Hide() end
    end
    if self.pathLabel then self.pathLabel:SetText(T(NAV_LABEL[id] or (self.sidebar and NAV_LABEL[VIEW_PARENT[id] or ""]) or "")) end
    self:UpdateContext()
    self:UpdateViews()
    for key,btn in pairs(self.sidebarButtons) do btn.__oneSelected=(key==id) end
    self:SelectNativeTab()
    self:Show()
    if ONE.Themes then
        ONE.Themes:StyleTree(self.frame)
        if self.frame:IsShown() and self.__hasNavigated then ONE.Themes:PlaySound("open") end
    end
    self.__hasNavigated=true
    self:UpdateBackButton()
    return true
end
-- Seiten mit eigenem Titel (PageHeader): mit Symbolleiste steht der Seitenname schon
-- gross in der Kopfzeile. Der eigene Titel entfaellt, die Seite rueckt um dy nach oben
-- (der freie Titelbereich liegt dann unter der Kopfzeile). Unten wird es entsprechend frei.
UI.LIFT=54
function UI:LiftPage(panel,dy)
    if not (self.sidebar and panel and panel.__oneTopPanel) or panel.__oneLifted then return false end
    panel.__oneLifted=dy or self.LIFT
    panel:ClearAllPoints()
    panel:SetPoint("TOPLEFT",self.frame,"TOPLEFT",WINDOW.contentX,-(WINDOW.contentY-panel.__oneLifted))
    -- die Seite reicht weiter nach unten bis zur alten Unterkante
    panel:SetSize(ONE.Geometry.tokens.contentWidth,ONE.Geometry.tokens.contentHeight+panel.__oneLifted)
    return true
end
-- Ansichten-Umschalter oben rechts in der Kopfzeile (gleiche Stelle auf jeder Seite).
-- items = {{key=, label=, onClick=function(key) end}, ...}; active = key der aktiven Ansicht.
-- Liefert false ohne Symbolleiste (Buch): dann behaelt die Seite ihre eigenen Knoepfe.
function UI:SetViews(id,items,active)
    if not self.sidebar then return false end
    self.viewSets=self.viewSets or {}
    self.viewSets[id]=items and {items=items,active=active} or nil
    if id==self.activeTab or (VIEW_PARENT[self.activeTab]==id) then self:UpdateViews() end
    return true
end
-- Alte Seitenknoepfe, die durch die Kopfzeile ersetzt sind: ausblenden (bleiben als
-- Objekte erhalten, damit Seiten sie weiter beschriften/markieren duerfen)
function UI:RetireButtons(...)
    for i=1,select("#",...) do
        local b=select(i,...)
        if b then b:Hide() b.Show=function() end end
    end
end
function UI:SetActiveView(id,active)
    local set=self.viewSets and self.viewSets[id]
    if not set then return end
    set.active=active
    self:UpdateViews()
end
function UI:UpdateViews()
    if not self.sidebar then return end
    self.viewButtons=self.viewButtons or {}
    local set=self.viewSets and (self.viewSets[self.activeTab] or self.viewSets[VIEW_PARENT[self.activeTab] or ""])
    local items=set and set.items or {}
    -- Ansichten, die eigene Seiten sind, folgen der offenen Seite
    -- (nur fuer echte Unterseiten: heisst eine Ansicht wie ihr Reiter, z. B. "dungeons", blieb sonst
    -- immer diese markiert – Spieltest 18.11.2026)
    if set and not self.viewSets[self.activeTab] then for _,it in ipairs(items) do if it.key==self.activeTab then set.active=it.key end end end
    if GlassActive() then
        -- Glas: Unterseiten als Liste in der mittleren Spalte, rechts oben ihr Name
        local parent=VIEW_PARENT[self.activeTab] or self.activeTab
        local title=T(NAV_LABEL[parent] or "")
        local activeLabel
        if set then for _,it in ipairs(items) do if it.key==set.active then activeLabel=T(it.label) end end end
        ONE.Glass:ShowViews(self,set,title,self.contexts and self.contexts[self.activeTab])
        if self.pathLabel then self.pathLabel:SetText(activeLabel or T(NAV_LABEL[self.activeTab] or title)) end
        self:UpdateContext()
        return
    end
    local right=-118
    for i=#items,1,-1 do
        local it=items[i]
        local b=self.viewButtons[i]
        if not b then
            b=ONE.Widgets:Button(self.frame,"",90,22,"TOPRIGHT",0,0)
            self.viewButtons[i]=b
        end
        local label=T(it.label)
        b:SetText(label)
        local w=math.max(64,math.floor(#label*6.2+26))
        b:SetSize(w,22)
        b:ClearAllPoints()
        b:SetPoint("TOPRIGHT",self.frame,"TOPRIGHT",right,-(WINDOW.insetTop-27))
        right=right-w-2
        local on=(it.key==set.active)
        if on then
            if b.LockHighlight then b:LockHighlight() end
            local fs=b.GetFontString and b:GetFontString()
            if fs and fs.SetTextColor then fs:SetTextColor(1,1,1) end
        else
            if b.UnlockHighlight then b:UnlockHighlight() end
            local fs=b.GetFontString and b:GetFontString()
            if fs and fs.SetTextColor then fs:SetTextColor(1,.82,0) end
        end
        b.__oneViewOn=on
        b:SetScript("OnClick",function()
            set.active=it.key
            if it.onClick then it.onClick(it.key) end
            self:UpdateViews()
        end)
        b:Show()
    end
    for i=#items+1,#self.viewButtons do self.viewButtons[i]:Hide() end
end
-- Kurze Zusatzangabe in der Kopfzeile neben dem Seitennamen (z. B. "5 von 23 online").
-- Module rufen UI:SetContext(id, text) in ihrer Aktualisierung auf; nil loescht.
function UI:SetContext(id,text)
    self.contexts=self.contexts or {}
    self.contexts[id]=text
    if id==self.activeTab then self:UpdateContext() end
end
-- Zusatzangabe oben endet vor "Zurück" (bzw. vor dem Schliessen-Knopf), bricht notfalls in eine 2. Zeile um
-- (Spieltest 18.11.2026: Gildenzeile lief unter "Zurück")
function UI:FitContext()
    local c,p=self.contextLabel,self.pathLabel
    if not (c and p and c.SetWidth and p.GetRight and self.frame and self.frame.GetRight) then return end
    -- bis zu zwei Zeilen (Nutzer 18.11.2026: lieber umbrechen als kuerzen); oben buendig, damit die
    -- zweite Zeile nach unten waechst
    if c.SetWordWrap then c:SetWordWrap(true) end
    if c.SetMaxLines then c:SetMaxLines(2) end
    if c.ClearAllPoints and not c.__oneTopAnchored then
        c.__oneTopAnchored=true
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT",p,"TOPRIGHT",10,-4)
    end
    local b=self.backButton
    local right=(b and b.IsShown and b:IsShown() and b.GetLeft and b:GetLeft()) or nil
    if not right then
        local fr=self.frame:GetRight()
        right=fr and (fr-(GlassActive() and 48 or 12)) or nil
    end
    local left=p:GetRight()
    if type(right)=="number" and type(left)=="number" then c:SetWidth(math.max(40,right-left-24)) end
end
-- Zu lang fuer eine Zeile? Dann an einem " · " umbrechen statt mitten in einer Angabe
-- (22.11.2026: "~67 min" stand sonst mit "min" allein in der zweiten Zeile)
function UI.BreakAtSeparator(fs,text)
    local w=fs.GetWidth and fs:GetWidth() or 0
    if type(text)~="string" or w<=0 or not fs.GetStringWidth or text:find("\n",1,true) then return text end
    local function Width(t) fs:SetText(t) return fs:GetStringWidth() or 0 end
    if Width(text)<=w then return text end
    local cuts,from={},1
    while true do
        local a,b=text:find("%s+·%s+",from)
        if not a then break end
        cuts[#cuts+1]={a,b}
        from=b+1
    end
    for i=#cuts,1,-1 do
        local head=text:sub(1,cuts[i][1]-1)
        if Width(head)<=w then return head.."\n"..text:sub(cuts[i][2]+1) end
    end
    return text
end
function UI:UpdateContext()
    if not self.contextLabel then return end
    local text=self.contexts and self.contexts[self.activeTab]
    -- nie dasselbe zweimal (Spielbild 23.11.2026: "Darstellung  Darstellung"): Zusatz = Seitenname -> weg
    local path=self.pathLabel and self.pathLabel.GetText and self.pathLabel:GetText()
    if type(text)=="string" and type(path)=="string" and text:lower():match("^%s*(.-)%s*$")==path:lower():match("^%s*(.-)%s*$") then text=nil end
    self.contextLabel:SetText(text or "")
    self:FitContext()
    self.contextLabel:SetText(UI.BreakAtSeparator(self.contextLabel,text or ""))
    -- Glas: der Zusatz steht schon rechts oben neben dem Seitennamen – unter dem Spaltentitel nicht noch einmal
    if GlassActive() and ONE.Glass.colSub then ONE.Glass.colSub:SetText("") end
end
function UI:Refresh()
    local active=self.tabs[self.activeTab] or self.views[self.activeTab]
    if active and active.refresh then active.refresh() end
    -- Angabe der tatsaechlich aktiven gespeicherten Farbpalette.
    if self.themeStatus then self.themeStatus:SetText("v" .. ONE.version) end
    if ONE.Themes and self.frame then ONE.Themes:StyleTree(self.frame) end
end
function UI:Show()
    if not self.frame then return end
    self.frame:Show()
    if GlassActive() then self:UpdateViews() end
    self:Refresh()
end
function UI:Toggle()
    if self.frame:IsShown() then self.frame:Hide() else self:Show() end
end

-- Freche Sprueche (Quips.lua): jeden Tag ein neuer; jeder Charakter hat einen eigenen
-- Startpunkt in der Liste, so sieht jeder einen anderen und 100 Tage wiederholt sich nichts.
-- Als Geist gibt es immer den Geist-Spruch.
function UI:Quip()
    if type(UnitIsDeadOrGhost)=="function" and UnitIsDeadOrGhost("player") and ONE.QUIP_GHOST then return ONE.QUIP_GHOST end
    local list=ONE.QUIPS
    if type(list)~="table" or #list==0 then return "" end
    local now=(type(time)=="function" and time()) or 0
    -- Tag nach Ortszeit (Wechsel um Mitternacht)
    local offset=0
    if type(date)=="function" then
        local u, l = date("!*t", now), date("*t", now)
        if type(u)=="table" and type(l)=="table" and type(time)=="function" then
            l.isdst=false offset=time(l)-time(u)
        end
    end
    local day=math.floor((now+offset)/86400)
    local name=UnitName and UnitName("player") or ""
    local realm=type(GetRealmName)=="function" and GetRealmName() or ""
    return list[ONE.QuipIndex(day, (name or "").."-"..(realm or ""), #list)]
end

local function BuildHome(panel)
    local W=UI.Layout.width
    local lifted=UI:LiftPage(panel)
    if not lifted then
        Label(panel,T("Deine Zentrale"),"GTFont_GameFontNormalLarge",0,-4,W)
        Label(panel,T("Dein Gildenalltag. Ein klarer Überblick."),"GTFont_GameFontHighlight",0,-34,W,"soft")
    end
    -- Aufteilung (06.12.2026): Begruessung oben, darunter die Modul-Kacheln im Raster.
    -- Ab vier Kacheln zwei Reihen (2x2 bzw. 3x2), damit keine Kachel zu schmal wird;
    -- die Begruessung wird dann flacher, ihr Knopf rueckt nach rechts unten.
    local lift=panel.__oneLifted or 0
    -- Inhalt beginnt auf Hoehe der ersten Ansicht in Spalte 2 (wie alle Seiten); ohne Anhebung unter dem Titel
    local TOP,GAP=(lifted and lift>0) and lift or 62,12
    local BOTTOM=ONE.Geometry.tokens.contentHeight+lift-4
    local PAD=ONE.Kit.card.pad
    local hero=Panel(panel,0,-TOP,W,190+lift)
    -- Reiseroute (eigene Zeichnung, scripts/build_textures.py, 1024x256) als reine Dekoration;
    -- Ausschnitt so gewaehlt, dass das Bild nicht verzerrt wird
    local art=hero:CreateTexture(nil,"ARTWORK",nil,-7)
    art:SetPoint("TOPLEFT",hero,"TOPLEFT",4,-4)
    art:SetPoint("BOTTOMRIGHT",hero,"BOTTOMRIGHT",-4,4)
    art:SetTexture("Interface\\AddOns\\ONE_Core\\Textures\\Hero\\TripHero.tga")
    local textW=430
    Label(hero,"DEIN TAG IN AZEROTH","GTFont_GameFontNormalSmall",PAD,-12,textW)
    -- Begruessung mit Namen und einem frechen Spruch (wechselt je Sitzung, manche passen zur Lage)
    local heading=Label(hero,T("Willkommen zurück!"),"GTFont_GameFontNormalHuge",PAD,-30,textW)
    local quip=Label(hero,"","GTFont_GameFontHighlight",PAD,-62,textW,"soft")
    if quip.SetWordWrap then quip:SetWordWrap(true) end
    if quip.SetMaxLines then quip:SetMaxLines(2) end
    local todayButton=Action(hero,T("Heutige Termine ansehen"),{x=PAD,y=-100,width=W-2*PAD},
        function() ONE.UI:OpenLink("today") end,"primary","primary","left")
    local function PlaceHero(h,compact)
        hero:SetHeight(h)
        -- Bild 4:1: flache Flaeche -> oben Himmel abschneiden (Huegel und Sonne bleiben),
        -- hohe Flaeche -> links/rechts gleich viel abschneiden
        local iw,ih=W-8,h-8
        local top=math.max(0,1-4*ih/iw)
        local side=math.max(0,(1-iw/(4*ih))/2)
        art:SetTexCoord(side,1-side,top,1)
        local bh=ONE.Geometry.tokens.buttonHeight
        local y=-(h-12-bh)
        todayButton:ClearAllPoints()
        if compact then
            local bw=math.min(ONE.Geometry.tokens.actionWidths.primary,W-2*PAD)
            todayButton:SetPoint("TOPLEFT",hero,"TOPLEFT",W-PAD-bw,y)
        else
            todayButton:SetPoint("TOPLEFT",hero,"TOPLEFT",PAD,y)
        end
    end
    PlaceHero(190+lift,false)

    -- Kacheln: jedes installierte Modul steuert eine bei (Kit:RegisterTile)
    local tileCards,builtVersion={},nil
    local function Grid(n)
        local cols=n<=3 and n or (n==4 and 2 or 3)
        -- ohne angehobene Seite reicht der Platz nur fuer eine Reihe
        if not lifted then cols=math.min(n,4) end
        return cols,math.ceil(n/cols)
    end
    local function BuildTiles()
        if ONE.Kit==nil or builtVersion==ONE.Kit.tilesVersion then return end
        for _,card in ipairs(tileCards) do card.frame:Hide() end
        tileCards={}
        local defs={}
        local most=lifted and 6 or 4
        for i,def in ipairs(ONE.Kit:Tiles()) do if i<=most then defs[i]=def end end
        builtVersion=ONE.Kit.tilesVersion
        if #defs==0 then PlaceHero(190+lift,false) return end
        local cols,rows=Grid(#defs)
        local heroH=rows>1 and 130 or 190+lift
        PlaceHero(heroH,rows>1)
        local y0=TOP+heroH+GAP
        local tileH=math.floor((BOTTOM-y0-(rows-1)*GAP)/rows)
        for i,def in ipairs(defs) do
            local col,row=(i-1)%cols,math.floor((i-1)/cols)
            -- unvollstaendige letzte Reihe (5 Kacheln: 3 + 2): ihre Kacheln teilen sich die ganze Breite,
            -- damit beide Reihen buendig abschliessen (09.12.2026, Kachel Klassisch)
            local inRow=math.min(cols,#defs-row*cols)
            local rowW=math.floor((W-(inRow-1)*GAP)/inRow)
            -- letzte Kachel einer Reihe nimmt den Rundungsrest, damit die rechte Kante buendig ist
            local w=(col==inRow-1) and (W-col*(rowW+GAP)) or rowW
            local frame=ONE.Kit:Card(panel,col*(rowW+GAP),-(y0+row*(tileH+GAP)),w,tileH,def.title or def.id)
            local body=frame.body
            body.Action=function(_,label,handler,variant) return ONE.Kit:CardAction(frame,label,handler,variant) end
            local ok,refresh=pcall(def.build,frame,body,w)
            tileCards[#tileCards+1]={frame=frame,refresh=ok and refresh or nil}
            if not ok then ONE:Print(T("Kachel '%s' fehlerhaft: %s", def.id, tostring(refresh))) end
        end
    end

    return function()
        local name=UnitName and UnitName("player") or nil
        heading:SetText(name and T("Na %s!",name) or T("Willkommen zurück!"))
        quip:SetText(UI:Quip())
        BuildTiles()
        for _,card in ipairs(tileCards) do
            if card.refresh then
                local ok,err=pcall(card.refresh)
                if not ok then ONE:Print(T("Kachel-Aktualisierung fehlgeschlagen: %s", tostring(err))) end
            end
        end
    end
end

-- Kachel "Termine" (Core): naechste Termine aus allen Kalender-Anbietern.
local function TermineTile(card,body)
    local first=body:Text("","body","text")
    local second=body:Text("","small","soft")
    body:Action(T("Kalender öffnen"),function()
        if not ONE.UI:OpenLink("calendar") then ONE:Print(T("Das Gildenmodul ist nicht installiert.")) end
    end)
    return function()
        local events,loading={},false
        if ONE.Welcome and ONE.Welcome.GetEvents then
            events,loading=ONE.Welcome:GetEvents()
        end
        local function Line(ev) return string.format("|cffffd100%02d:%02d|r  %s",ev.hour,ev.minute,ev.title) end
        first:SetText(events[1] and Line(events[1]) or (loading and T("Kalender wird geladen ...") or T("Heute keine weiteren Termine")))
        if events[2] then second:SetText(Line(events[2]))
        else second:SetText(#events==0 and (loading and T("Termine werden eingelesen.") or T("Dein Kalender ist für heute frei."))
            or T("Weitere Informationen im Kalender.")) end
    end
end

local function OptionSlider(parent,x,y,width)
    local ok,slider=pcall(CreateFrame,"Slider",nil,parent,"OptionsSliderTemplate")
    if not ok or not slider then
        slider=CreateFrame("Slider",nil,parent)
        slider:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
        local rail=slider:CreateTexture(nil,"BACKGROUND")
        rail:SetPoint("LEFT",slider,"LEFT",0,0)
        rail:SetPoint("RIGHT",slider,"RIGHT",0,0)
        rail:SetHeight(4)
        if ONE.Themes and ONE.Themes.RegisterRule then ONE.Themes:RegisterRule(rail,"border") end
    end
    slider:SetPoint("TOPLEFT",parent,"TOPLEFT",x,y)
    slider:SetSize(width,17)
    slider:SetOrientation("HORIZONTAL")
    if slider.SetObeyStepOnDrag then slider:SetObeyStepOnDrag(true) end
    -- Beschriftungen der Vorlage (Low/High/Text) leeren; ONE setzt eigene.
    for _,key in ipairs({"Low","High","Text"}) do
        local fs=slider[key]
        if type(fs)=="table" and fs.SetText then fs:SetText("") end
    end
    return slider
end

UI.OptionSlider,UI.OptionLabel=OptionSlider,Label

-- Sprachwechsel greift erst nach dem Neuladen der Oberflaeche (alle Texte
-- werden beim Aufbau gesetzt). Blizzard-Dialog mit Rueckfrage.
function UI:AskReload(look)
    local text=look=="modules" and T("Guild Trip: Module geändert. Oberfläche jetzt neu laden?")
        or look and T("Guild Trip: Aussehen geändert. Oberfläche jetzt neu laden?")
        or T("Guild Trip: Sprache geändert. Oberfläche jetzt neu laden?")
    if type(StaticPopupDialogs)~="table" or type(StaticPopup_Show)~="function" then
        ONE:Print(look and T("Aussehen geändert – bitte /reload eingeben.") or T("Sprache geändert – bitte /reload eingeben."))
        return
    end
    StaticPopupDialogs.GUILDTRIP_RELOAD={text=text,button1=T("Neu laden"),button2=T("Später"),
        OnAccept=function() if type(ReloadUI)=="function" then ReloadUI() end end,
        timeout=0,whileDead=1,hideOnEscape=1,preferredIndex=3}
    StaticPopup_Show("GUILDTRIP_RELOAD")
end

-- ===== Optionen: ALLE Einstellungen an einem Ort (0.6.9, Nutzer-OK 17.11.2026) =====
-- Links die Bereiche (wie Blizzards Einstellungen), rechts die Einstellungen des Bereichs
-- mit Zwischenueberschriften (scrollbar). Module melden ihre Bedienelemente hier an und
-- haben selbst keine Einstellungsfenster mehr; jeden Schalter gibt es genau einmal.
--   UI:AddCategory(id, {title=, order=})
--   UI:AddSetting{id=, category=, section=, kind="check"|"dropdown"|"button"|"radio"|"text"|"custom",
--       label=, tooltip=, note=, get=, set=, options=, onClick=, width=, indent=, order=,
--       module=, visible=function, enabled=function, onChange=, build=function(row, width) -> refresh, height}
--   UI:OpenOptions(categoryId)   -- Zahnraeder der Module springen direkt in ihren Bereich
-- Einzelfunktionen (ONE:RegisterFeature) erscheinen als Haken im Bereich ihres Moduls
-- (Kern-Funktionen unter "Allgemein"; def.category/def.section/def.indent/def.order lenken um).
-- Teilen-Schalter (UI:AddShareOption) stehen gesammelt unter "Teilen".
UI.categories={}
UI.settingList={}
local CORE_CATEGORIES={
    {id="general",title="Allgemein",order=1},
    {id="look",title="Darstellung",order=2},
    {id="reminders",title="Erinnerungen",order=3},
    {id="sharing",title="Teilen",order=4},
}
-- Module: Name im Bereich (kurz, wie die Leiste) und Reihenfolge
local MODULE_CATEGORY={guild={"Gilde",10},dungeons={"Dungeons",20},crafting={"Berufe",30},
    classes={"Klasse",40},leveling={"Leveln",50},nav={"Navi",60},chat={"Chat",70}}
UI.MODULE_CATEGORY=MODULE_CATEGORY
for _,c in ipairs(CORE_CATEGORIES) do UI.categories[c.id]={id=c.id,title=c.title,order=c.order,core=true} end

function UI:AddCategory(id,def)
    if type(id)~="string" or type(def)~="table" then return false end
    local c=self.categories[id] or {id=id}
    c.title=def.title or c.title or id
    c.order=def.order or c.order or 80
    c.module=def.module or c.module
    self.categories[id]=c
    return true
end
function UI:AddSetting(opts)
    if type(opts)~="table" or type(opts.id)~="string" or type(opts.category)~="string" then return false end
    local kind=opts.kind or "check"
    if (kind=="check" or kind=="dropdown" or kind=="radio") and (type(opts.get)~="function" or type(opts.set)~="function") then return false end
    if kind=="custom" and type(opts.build)~="function" then return false end
    for _,o in ipairs(self.settingList) do if o.id==opts.id then return false end end
    opts.kind=kind
    opts.seq=#self.settingList+1
    self.settingList[#self.settingList+1]=opts
    return true
end
-- Frueher Optionen › Spielhilfen; bleibt als Weiterleitung fuer aeltere Aufrufe
local LEGACY_SECTION={Navi="nav",Klasse="classes",Gruppen="dungeons"}
function UI:AddOption(opts)
    if type(opts)~="table" or type(opts.id)~="string" then return false end
    opts.category=opts.category or LEGACY_SECTION[opts.section or ""] or "general"
    if LEGACY_SECTION[opts.section or ""] then opts.section=nil end
    return self:AddSetting(opts)
end

-- Bereiche in Reihenfolge: Kern-Bereiche, dann je geladenem Modul einer
function UI:CategoryList()
    local list,seen={},{}
    for id,c in pairs(self.categories) do list[#list+1]=c seen[id]=true end
    for _,mid in ipairs(ONE.moduleOrder or {}) do
        if not seen[mid] then
            local def=ONE.modules[mid] or {}
            local m=MODULE_CATEGORY[mid]
            local c={id=mid,title=m and m[1] or def.title or mid,order=m and m[2] or 80,module=mid}
            self.categories[mid]=c
            list[#list+1]=c
        else
            self.categories[mid].module=mid
        end
    end
    table.sort(list,function(a,b) if a.order~=b.order then return a.order<b.order end return a.id<b.id end)
    return list
end

local function ModuleOn(mid) return not mid or not ONE.IsEnabled or ONE:IsEnabled(mid) end
-- Alles, was im Bereich steht: Modul-Hauptschalter, Einstellungen, Funktionen, Teilen
function UI:CategoryEntries(cat)
    local out={}
    self:PlaceFeatures()
    local c=self.categories[cat]
    if c and c.module and ONE.modules then
        local title=c.title
        out[#out+1]={id="m:"..c.module,kind="check",order=-100,seq=0,master=true,
            label=T("Modul „%s“ eingeschaltet",T((ONE.modules[c.module] or {}).title or title)),
            tooltip=T("Ganzes Modul an oder aus. Wirkt nach dem Neuladen."),
            get=function() return ONE:IsEnabled(c.module) end,
            set=function(on) ONE.db.modules[c.module]=on and true or false UI.moduleReload=true UI:AskReload("modules") end}
        if not ONE:IsEnabled(c.module) then
            out[#out+1]={id="m:"..c.module..":off",kind="text",order=-99,seq=0,
                label=T("Das Modul ist aus. Nach dem Einschalten und Neuladen stehen hier seine Einstellungen.")}
            return out
        end
    end
    for _,o in ipairs(self.settingList) do
        if o.category==cat and ModuleOn(o.module) then out[#out+1]=o end
    end
    for i,fid in ipairs(ONE.featureOrder or {}) do
        local f=ONE.features and ONE.features[fid]
        if not f then break end
        local fcat=f.category or f.module or "general"
        if fcat==cat and ModuleOn(f.module) then
            f.__entry=f.__entry or {id="f:"..fid,kind="check",label=f.label,tooltip=f.tooltip,
                section=f.section or (f.module and "Funktionen" or "Weiteres"),indent=f.indent,order=f.order or 60,seq=1000+i,
                get=function() return ONE:FeatureOn(fid) end,
                set=function(on) ONE:SetFeature(fid,on) if f.reload then UI.moduleReload=true UI:AskReload("modules") end end}
            out[#out+1]=f.__entry
        end
    end
    if cat=="sharing" then
        for i,s in ipairs(self.shareOptions) do
            if ModuleOn(s.module) then
                s.__entry=s.__entry or {id="s:"..s.id,kind="check",label=s.label,note=s.tooltip,
                    order=s.order or 50,seq=2000+i,get=s.get,set=s.set,visible=s.visible}
                out[#out+1]=s.__entry
            end
        end
    end
    -- Abschnitte in der Reihenfolge ihres ersten Eintrags, darin nach order
    local first={}
    for _,o in ipairs(out) do
        local key=o.section or ""
        local rank=(o.order or 50)*10000+(o.seq or 0)
        if not first[key] or rank<first[key] then first[key]=rank end
    end
    table.sort(out,function(a,b)
        local sa,sb=first[a.section or ""],first[b.section or ""]
        if sa~=sb then return sa<sb end
        local oa,ob=a.order or 50,b.order or 50
        if oa~=ob then return oa<ob end
        return (a.seq or 0)<(b.seq or 0)
    end)
    return out
end

function UI:ClearOptionsSearch()
    self.optionsSearch=""
    local box=self.optionsSearchBox
    if box and box.SetText and box.GetText and box:GetText()~="" then box:SetText("") end
end
function UI:OpenOptions(cat)
    if type(cat)=="string" then self:ClearOptionsSearch() end
    if type(cat)=="string" then
        self:CategoryList()
        if self.categories[cat] then self.optionsCategory=cat end
    end
    if self.frame and self.frame.Show and not self.frame:IsShown() then self.frame:Show() end
    self:Navigate("options")
    self:Refresh()
    return true
end

-- Optionen-Raster (06.12.2026, „funktional, hübsch und aufgeräumt“): jede Einstellung in einer
-- eigenen Zeile (Frame). Beschriftung links (bricht um, die Zeile waechst mit), Bedienelement
-- rechts in einer festen Spalte – Haken, Auswahl, Regler und Knoepfe stehen buendig untereinander.
local OPT={labelY=5,checkH=24,dropH=26,sliderH=26,buttonH=ONE.Geometry.tokens.actionHeights.compact or 26,
    gap=8,buttonGap=12,masterGap=16,sectionGap=20,sectionH=30,indent=20,valueW=48,radioStep=26}
UI.OPTION_GRID=OPT
-- Spalten einer Zeile der Breite W: Beschriftung ab labelX (eingerueckt je Stufe), Bedienelement ab controlX
local function OptionColumns(W,indent)
    local lx=4+(indent or 0)*OPT.indent
    local cx=math.max(200,math.floor(W*.5))
    return {labelX=lx,labelW=math.max(80,cx-16-lx),controlX=cx,controlW=math.max(120,W-cx-4)}
end
UI.OptionColumns=OptionColumns
local function RowLabel(row,text,c)
    return ONE.Kit:Text(row,text or "","body","text",c.labelX,-OPT.labelY,c.labelW,"wrap")
end
-- Schieberegler-Zeile im Raster: Beschriftung links, Regler und Wert rechts (auch fuer Module nutzbar,
-- dann waechst die Zeile wie alle anderen mit der Beschriftung). Liefert slider, value.
function UI.OptionSliderRow(row,w,label)
    local c=OptionColumns(w)
    row.cols,row.controlH=c,OPT.sliderH
    row.label=RowLabel(row,label,c)
    local value=ONE.Kit:Text(row,"","body","text",c.controlX+c.controlW-OPT.valueW,-OPT.labelY,OPT.valueW,"line")
    if value.SetJustifyH then value:SetJustifyH("RIGHT") end
    local slider=OptionSlider(row,c.controlX,-4,c.controlW-OPT.valueW-8)
    return slider,value
end
local function BuildRow(child,o,W)
    local row=CreateFrame("Frame",nil,child)
    row:SetSize(W,OPT.checkH)
    local c=OptionColumns(W,o.indent)
    row.cols=c
    local function Changed() if o.onChange then o.onChange() end UI:Refresh() end
    if o.kind=="check" then
        row.box=ONE.Kit:Check(row,{point="TOPLEFT",x=c.controlX,y=0,label=o.label,tooltip=o.tooltip,get=o.get,set=o.set,onChange=Changed})
        row.controlH=OPT.checkH
        -- Beschriftung in die linke Spalte (bricht um); Klick auf die Beschriftung schaltet mit
        local lab=row.box.label
        if lab then
            if lab.ClearAllPoints then lab:ClearAllPoints() end
            lab:SetPoint("TOPLEFT",row,"TOPLEFT",c.labelX,-OPT.labelY)
            if lab.SetWidth then lab:SetWidth(c.labelW) end
            if lab.SetJustifyH then lab:SetJustifyH("LEFT") end
            if ONE.Fit then ONE.Fit:Wrap(lab) elseif lab.SetWordWrap then lab:SetWordWrap(true) end
            row.label=lab
            -- Modul-Hauptschalter: Beschriftung in Akzentfarbe (Rolle statt fester Farbe)
            if o.master and ONE.Themes and ONE.Themes.RegisterText then ONE.Themes:RegisterText(lab,"accent") end
        end
        if row.box.SetHitRectInsets then row.box:SetHitRectInsets(-(c.controlX-c.labelX),0,0,0) end
        if o.note then row.note=ONE.Kit:Text(row,o.note,"small","soft",c.labelX,-OPT.checkH,c.labelW,"wrap") end
        row.refresh=function()
            row.box:Refresh()
            if row.box.SetEnabled then row.box:SetEnabled(not o.enabled or o.enabled() and true or false) end
        end
    elseif o.kind=="dropdown" then
        if o.label then row.label=RowLabel(row,o.label,c) end
        row.dd=ONE.Kit:Dropdown(row,{point="TOPLEFT",x=c.controlX,y=0,width=math.min(o.width or 240,c.controlW),tooltip=o.tooltip and T(o.tooltip),
            options=o.options,get=o.get,set=o.set,onChange=Changed})
        row.controlH=OPT.dropH
        row.refresh=function() if row.dd.Refresh then row.dd:Refresh() end end
    elseif o.kind=="button" then
        -- Knopf in der Bedienspalte (unter dem Regler/Haken, zu dem er gehoert), einheitlich hoch
        row.button=ONE.Widgets:Button(row,T(o.label),math.min(o.width or 220,c.controlW),OPT.buttonH,"TOPLEFT",c.controlX,0,
            function() if o.onClick then o.onClick() end UI:Refresh() end)
        row.controlH=OPT.buttonH
        if o.tooltip and row.button.HookScript then
            row.button:HookScript("OnEnter",function(self)
                if not GameTooltip then return end
                GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
                GameTooltip:AddLine(T(o.tooltip),1,1,1,true)
                GameTooltip:Show()
            end)
            row.button:HookScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
        end
    elseif o.kind=="radio" then
        if o.label then row.label=RowLabel(row,o.label,c) end
        row.checks={}
        local list=o.options()
        for i,opt in ipairs(list) do
            local b=ONE.Kit:Check(row,{point="TOPLEFT",x=c.controlX,y=-(i-1)*OPT.radioStep,label=opt.text,tooltip=opt.tooltip,
                get=function() return o.get()==opt.value end,
                set=function() o.set(opt.value) end,onChange=Changed})
            if b.label and b.label.SetWidth then b.label:SetWidth(c.controlW-28) end
            row.checks[i]=b
        end
        row.controlH=math.max(OPT.checkH,#list*OPT.radioStep-2)
        row.refresh=function() for _,b in ipairs(row.checks) do b:Refresh() end end
    elseif o.kind=="text" then
        row.text=ONE.Kit:Text(row,"","small","soft",c.labelX,-2,W-c.labelX-4,"wrap")
        row.refresh=function()
            local t=type(o.label)=="function" and o.label() or o.label or ""
            row.text:SetText(T(t))
        end
    elseif o.kind=="custom" then
        -- eigener Aufbau des Moduls; nutzt er UI.OptionSliderRow, gilt das Raster
        row.cols=nil
        local refresh,height=o.build(row,W-(o.indent or 0)*OPT.indent)
        row.refresh=refresh
        row.height=height or o.height
    end
    if row.controlH then row:SetSize(W,row.controlH) end
    return row
end
local function StringHeight(fs,fallback)
    local sh=fs and fs.GetStringHeight and fs:GetStringHeight()
    if type(sh)~="number" or sh<=0 then sh=fallback end
    return sh
end
-- Hoehe einer Zeile: hoeher als ihr Bedienelement, sobald Beschriftung oder Erklaerung umbrechen
local function RowHeight(row,o)
    if o.kind=="text" then return math.ceil(StringHeight(row.text,14))+4 end
    local c=row.cols
    if not c then return row.height or OPT.checkH end
    local bottom=row.label and OPT.labelY+StringHeight(row.label,16) or 0
    if row.note then
        local top=math.max(bottom,OPT.labelY+16)+2
        row.note:ClearAllPoints()
        row.note:SetPoint("TOPLEFT",row,"TOPLEFT",c.labelX,-top)
        bottom=top+StringHeight(row.note,14)
    end
    return math.max(row.controlH or OPT.checkH,math.ceil(bottom)+3,row.height or 0)
end
-- Abstand vor einer Zeile: Knoepfe 12, nach dem Modul-Hauptschalter etwas mehr, sonst 8
local function RowGap(prev,o)
    if not prev then return 0 end
    if prev.master then return OPT.masterGap end
    if prev.kind=="button" or o.kind=="button" then return OPT.buttonGap end
    return OPT.gap
end
UI.OptionRowHeight=RowHeight

-- Suche in den Optionen (Gesamtpruefung 23.11.2026, Idee wie Leatrix Plus): Treffer aus allen Bereichen,
-- gesucht wird in Beschriftung, Erklaerung, Abschnitt und Bereich (deutsch und englisch).
local function Fold(text)
    text=tostring(text or ""):lower()
    return (text:gsub("Ä","ä"):gsub("Ö","ö"):gsub("Ü","ü"))
end
local function EntryText(o,cat)
    local parts={}
    local function Add(v)
        if type(v)=="function" then local ok,r=pcall(v) v=ok and r or nil end
        if type(v)=="string" and v~="" then parts[#parts+1]=v parts[#parts+1]=T(v) end
    end
    Add(o.label) Add(o.tooltip) Add(o.note) Add(o.section)
    if cat then Add(cat.title) end
    if type(o.searchText)=="table" then for _,v in ipairs(o.searchText) do Add(v) end end
    if type(o.options)=="function" and o.kind~="custom" then
        local ok,list=pcall(o.options)
        if ok and type(list)=="table" then for _,opt in ipairs(list) do if type(opt)=="table" then Add(opt.text) end end end
    end
    return Fold(table.concat(parts," "))
end
function UI:SearchOptions(text)
    local words=Fold(text)
    local out={}
    if words:match("^%s*$") then return out end
    for _,c in ipairs(self:CategoryList()) do
        for _,o in ipairs(self:CategoryEntries(c.id)) do
            if (not o.visible or o.visible()) and o.kind~="text" then
                local hay=EntryText(o,c)
                local all=true
                for w in words:gmatch("%S+") do if not hay:find(w,1,true) then all=false break end end
                if all then out[#out+1]={entry=o,cat=c} end
            end
        end
    end
    return out
end

local function BuildOptions(panel)
    -- Aufbau (06.12.2026): Werkzeugzeile mit Suche oben (26 hoch), darunter ab y=-38 links die
    -- Bereiche als Karte, rechts die Einstellungen als Karte (gleiche Oberkante, 12 Abstand).
    -- Glas: die Bereiche stehen in der mittleren Spalte, rechts nur die Einstellungen.
    local W=UI.Layout.width
    local H=ONE.Geometry.tokens.contentHeight or 437
    local page=ONE.Kit.page
    local GAP=page.gap
    local TOP=page.toolbarH+GAP
    local glass=GlassActive()
    local listW=160
    local paneX=glass and 0 or listW+GAP
    local paneW,paneH=W-paneX,H-TOP
    local list
    if glass then
        list=CreateFrame("Frame",nil,panel)
        list:Hide()
    else
        list=ONE.Kit:Card(panel,0,-TOP,listW,paneH)
    end
    local pane=ONE.Kit:Card(panel,paneX,-TOP,paneW,paneH)
    -- Suchfeld in der Werkzeugzeile (Blizzard-Suchfeld; sein Rahmen ragt 5 nach links)
    local okSearch,search=pcall(CreateFrame,"EditBox",nil,panel,"SearchBoxTemplate")
    if not okSearch or not search then
        search=CreateFrame("EditBox",nil,panel)
        if search.SetFontObject and GameFontHighlight then search:SetFontObject(GTFont_GameFontHighlight) end
    end
    search:SetSize(260,20)
    search:SetPoint("TOPLEFT",panel,"TOPLEFT",6,-math.floor((page.toolbarH-20)/2))
    if search.SetAutoFocus then search:SetAutoFocus(false) end
    if search.HookScript then
        search:HookScript("OnTextChanged",function(box)
            local text=box.GetText and box:GetText() or ""
            if text~=(UI.optionsSearch or "") then UI.optionsSearch=text UI:Refresh() end
        end)
        search:HookScript("OnEnter",function(box)
            if not GameTooltip then return end
            GameTooltip:SetOwner(box,"ANCHOR_BOTTOM")
            GameTooltip:AddLine(T("Einstellung suchen, z. B. „Ton“, „Minimap“ oder „Pfeil“ – Treffer aus allen Bereichen."),1,1,1,true)
            GameTooltip:Show()
        end)
        search:HookScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
    end
    UI.optionsSearchBox=search
    -- Einstellungen scrollen (Mausrad); die Leiste der Vorlage sitzt rechts innen in der Karte
    local PAD,SCROLLBAR=12,30
    local innerW=paneW-PAD-SCROLLBAR
    local ok,scroll=pcall(CreateFrame,"ScrollFrame",nil,pane,"UIPanelScrollFrameTemplate")
    if not ok or not scroll then scroll=CreateFrame("ScrollFrame",nil,pane) end
    scroll:SetPoint("TOPLEFT",pane,"TOPLEFT",PAD,-PAD)
    scroll:SetSize(innerW,paneH-2*PAD)
    if scroll.EnableMouseWheel and not scroll.ScrollBar then
        scroll:EnableMouseWheel(true)
        scroll:SetScript("OnMouseWheel",function(self,delta)
            local cur=self.GetVerticalScroll and self:GetVerticalScroll() or 0
            local max=self.GetVerticalScrollRange and self:GetVerticalScrollRange() or 0
            self:SetVerticalScroll(math.max(0,math.min(max,cur-delta*40)))
        end)
    end
    local child=CreateFrame("Frame",nil,scroll)
    child:SetSize(innerW,10)
    scroll:SetScrollChild(child)
    UI.optionsScroll,UI.optionsChild,UI.optionsPane=scroll,child,pane
    local catButtons,rows,heads={},{},{}
    UI.optionsRows,UI.optionsHeads=rows,heads
    local shownCat
    -- Bereichsliste: Trennlinie zwischen Kern-Bereichen und Modulen
    local listRule=list:CreateTexture(nil,"ARTWORK")
    listRule:SetSize(math.max(1,listW-16),1)
    if ONE.Themes and ONE.Themes.RegisterRule then ONE.Themes:RegisterRule(listRule,"border") end
    listRule:Hide()
    local function Tint(fs,role)
        if not (fs and fs.SetTextColor and ONE.Themes and ONE.Themes.Current and ONE.Kit) then return end
        local col=ONE.Kit:TextColor(ONE.Themes:Current(),role)
        if col then fs:SetTextColor(col[1],col[2],col[3]) end
    end
    local function CatButton(i)
        local b=catButtons[i]
        if b then return b end
        b=CreateFrame("Button",nil,list)
        b:SetSize(listW-16,24)
        b.sel=ONE.Kit:Selection(b)
        local hover=b:CreateTexture(nil,"HIGHLIGHT")
        hover:SetAllPoints(b)
        hover:SetColorTexture(1,1,1,.07)
        local text=ONE.Kit:Text(b,"","body","accent",10,0,listW-36,"line")
        text:ClearAllPoints()
        text:SetPoint("LEFT",b,"LEFT",10,0)
        b.caption=text
        b.SetText=function(_,t) text:SetText(t) end
        b.GetText=function() return text:GetText() end
        catButtons[i]=b
        return b
    end
    -- Abschnittskopf wie ein Kartentitel: Ueberschrift in Akzentfarbe mit feiner Linie
    local function Head(key,title)
        local h=heads[key]
        if not h then
            local fs,rule=ONE.Kit:Section(child,title,4,0,innerW-4)
            h={fs=fs,rule=rule}
            heads[key]=h
        end
        return h
    end
    local function PlaceHead(h,y,used)
        h.fs:ClearAllPoints() h.fs:SetPoint("TOPLEFT",child,"TOPLEFT",4,y) h.fs:Show()
        h.rule:ClearAllPoints() h.rule:SetPoint("TOPLEFT",child,"TOPLEFT",4,y-21) h.rule:Show()
        h.y=y
        used[h]=true
        return y-OPT.sectionH
    end
    local noHit=ONE.Kit:Text(child,"","body","soft",4,-4,innerW-8,"wrap")
    local function Place(o,y,used)
        local row=rows[o.id]
        if not row then row=BuildRow(child,o,innerW) rows[o.id]=row end
        if row.refresh then row.refresh() end
        local h=RowHeight(row,o)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT",child,"TOPLEFT",0,y)
        row:SetHeight(h)
        row:Show()
        row.y,row.h=y,h
        used[row]=true
        return y-h
    end
    local function Finish(y,used,key)
        for _,row in pairs(rows) do if not used[row] then row:Hide() end end
        for _,h in pairs(heads) do if not used[h] then h.fs:Hide() h.rule:Hide() end end
        child:SetHeight(math.max(10,-y+8))
        if shownCat~=key then
            shownCat=key
            if scroll.SetVerticalScroll then scroll:SetVerticalScroll(0) end
            if scroll.UpdateScrollChildRect then scroll:UpdateScrollChildRect() end
        end
    end
    -- Suchergebnis: je Bereich und Abschnitt eine Ueberschrift "Bereich › Abschnitt"
    local function LayoutSearch(text)
        local y,used,last,prev=0,{},nil,nil
        local hits=UI:SearchOptions(text)
        for _,hit in ipairs(hits) do
            local o,c=hit.entry,hit.cat
            local key=c.id.."|"..(o.section or "")
            if key~=last then
                last=key
                if y<0 then y=y-OPT.sectionGap end
                local title=T(c.title)..((o.section and o.section~="") and ("  ›  "..T(o.section)) or "")
                local h=Head("search|"..key,"")
                h.fs:SetText(title)
                y=PlaceHead(h,y,used)
                prev=nil
            end
            y=y-RowGap(prev,o)
            y=Place(o,y,used)
            prev=o
        end
        if #hits==0 then
            noHit:SetText(T("Nichts gefunden zu „%s“. Anders schreiben oder links einen Bereich wählen.",text))
            noHit:Show()
            y=-math.ceil(StringHeight(noHit,16))-8
        else noHit:Hide() end
        Finish(y,used,"search:"..Fold(text))
        return #hits
    end
    local function Layout(cat)
        noHit:Hide()
        local y,used,prev=0,{},nil
        local lastSection
        for _,o in ipairs(UI:CategoryEntries(cat)) do
            if not o.visible or o.visible() then
                local sec=o.section or ""
                if sec~=lastSection then
                    lastSection=sec
                    if sec~="" then
                        if y<0 then y=y-OPT.sectionGap end
                        y=PlaceHead(Head(cat.."|"..sec,sec),y,used)
                        prev=nil
                    end
                end
                y=y-RowGap(prev,o)
                y=Place(o,y,used)
                prev=o
            end
        end
        Finish(y,used,cat)
    end
    return function()
        local cats=UI:CategoryList()
        local cat=UI.optionsCategory
        if not (cat and UI.categories[cat]) then cat="general" UI.optionsCategory=cat end
        local y,title=-8,""
        listRule:Hide()
        for i,c in ipairs(cats) do
            local b=CatButton(i)
            if i>1 and c.core~=cats[i-1].core then
                listRule:ClearAllPoints()
                listRule:SetPoint("TOPLEFT",list,"TOPLEFT",8,y-5)
                listRule:Show()
                y=y-10
            end
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT",list,"TOPLEFT",8,y)
            b:SetText(T(c.title))
            b.categoryId=c.id
            b:SetScript("OnClick",function()
                UI.optionsCategory=c.id
                UI:ClearOptionsSearch()
                UI:Refresh()
            end)
            b.sel:Set(c.id==cat)
            Tint(b.caption,c.id==cat and "text" or "accent")
            b:Show()
            y=y-26
            if c.id==cat then title=c.title end
        end
        for i=#cats+1,#catButtons do catButtons[i]:Hide() end
        if glass then
            local items={}
            for _,c in ipairs(cats) do
                items[#items+1]={key=c.id,label=c.title,onClick=function(id) UI.optionsCategory=id UI:ClearOptionsSearch() UI:Refresh() end}
            end
            UI:SetViews("options",items,cat)
        end
        local text=UI.optionsSearch or ""
        if not text:match("^%s*$") then
            local hits=LayoutSearch(text)
            UI:SetContext("options",hits==1 and T("Suche: 1 Treffer") or T("Suche: %d Treffer",hits))
        else
            -- Glas: der Bereich steht schon gross als Seitenname
            UI:SetContext("options",not glass and T(title) or nil)
            Layout(cat)
        end
    end
end

-- Kern-Einstellungen (Allgemein, Darstellung)
local function RegisterCoreSettings()
    local function Set(cat,section,o) o.category,o.section=cat,section UI:AddSetting(o) end
    -- Allgemein › Hinweise
    Set("general","Hinweise",{id="toast",label="Hinweisfenster anzeigen",order=10,
        tooltip="Ein kleines Fenster zusätzlich zur Chatzeile.",
        get=function() return ONE.db.toastEnabled end,
        set=function(v) ONE.db.toastEnabled=v ONE.Notifications:SettingsChanged() end})
    -- Gesamtpruefung 23.11.2026: alle Klaenge zusammen unter Darstellung › Klaenge
    Set("look","Klänge",{id="noticeSound",label="Ton bei Benachrichtigungen",order=41,
        tooltip="Ein kurzer Ton bei Erinnerungen und Hinweisen von Guild Trip.",
        get=function() return ONE.db.soundEnabled end,set=function(v) ONE.db.soundEnabled=v end})
    Set("general","Hinweise",{id="noticeTest",kind="button",label="Benachrichtigung testen",order=19,
        onClick=function() ONE:Notify(T("Guild Trip: Dies ist eine Testbenachrichtigung."),{source=T("Guild Trip Test")}) end})
    -- Teilen: kurzer Satz oben (Gesamtpruefung 23.11.2026)
    Set("sharing",nil,{id="shareHint",kind="text",order=1,
        label="Alles ist am Anfang aus. Geteilt wird nur mit Gildenmitgliedern, die auch Guild Trip haben – jeder Haken einzeln."})
    -- Allgemein ganz oben (ohne Ueberschrift): Sprache und Minimap-Knopf
    Set("general",nil,{id="minimapButton",label="Knopf an der Minimap",order=2,
        tooltip="Der runde GT-Knopf am Rand der Minimap: Klick öffnet Guild Trip, Rechtsklick ein kleines Menü. Auch mit /trip minimap.",
        get=function() return not (ONE.db.minimap and ONE.db.minimap.hidden) end,
        set=function(v) if ONE.MinimapButton then ONE.MinimapButton:SetVisible(v) end end})
    -- Darstellung
    Set("look","Fenster",{id="windowScale",kind="custom",order=10,searchText={"Fenstergröße"},build=function(row,w)
        local slider,value=UI.OptionSliderRow(row,w,"Fenstergröße")
        slider:SetValueStep(.05)
        ONE.WindowScale:AttachControls(slider,value)
        return nil
    end})
    Set("look","Fenster",{id="windowReset",kind="button",label="Fenstergröße zurücksetzen",order=11,
        onClick=function() ONE.WindowScale:Reset() end})
    local scales=ONE.Kit and ONE.Kit.scales or {1}
    Set("look","Schrift",{id="fontScale",kind="custom",order=20,searchText={"Schriftgröße"},build=function(row,w)
        local slider,value=UI.OptionSliderRow(row,w,"Schriftgröße")
        slider:SetMinMaxValues(1,#scales)
        slider:SetValueStep(1)
        slider:SetScript("OnValueChanged",function(_,v)
            local scale=scales[math.floor((v or 1)+.5)]
            if ONE.Kit and scale and math.abs(ONE.Kit.Settings().fontScale-scale)>.001 then ONE.Kit:SetFontScale(scale) end
        end)
        return function()
            if not ONE.Kit then return end
            local kit=ONE.Kit.Settings()
            value:SetText(math.floor(kit.fontScale*100+.5).." %")
            for i,s in ipairs(scales) do if math.abs(s-kit.fontScale)<.001 and slider.SetValue then slider:SetValue(i) end end
        end
    end})
    Set("look","Schrift",{id="contrast",label="Hoher Kontrast",order=21,
        tooltip="Nebentexte werden so hell wie normaler Text.",
        get=function() return ONE.Kit and ONE.Kit.Settings().contrast=="high" end,
        set=function() if ONE.Kit then ONE.Kit:ToggleContrast() end end})
    Set("general",nil,{id="language",kind="dropdown",label="Sprache / Language",order=1,width=220,
        options=function() return {{value=nil,text="Automatisch (Spielsprache)"},{value="de",text="Deutsch"},{value="en",text="English"}} end,
        get=function() return ONE.db.language end,set=function(v) ONE.db.language=v end,
        onChange=function() UI:AskReload() end})
end
-- Kern-Funktionen in ihre Bereiche lenken (stehen in Core.lua/Vendor.lua/Book.lua)
local CORE_FEATURE_PLACE={
    ["core.loginSummary"]={"general","Hinweise",12},
    ["core.updateCheck"]={"general","Hinweise",13},
    ["core.sounds"]={"look","Klänge",40},
    ["core.questSounds"]={"look","Klänge",42},
    ["core.greeting"]={"look","Klänge",43},
    ["core.autoRepair"]={"general","Händler",30},
    ["core.autoRepairGuild"]={"general","Händler",31,1},
    ["core.sellJunk"]={"general","Händler",32},
    ["core.ahCompare"]={"general","Händler",33},
    ["core.ahAuto"]={"general","Händler",34},
    ["core.ahShare"]={"general","Händler",35},
    ["core.bagsFull"]={"general","Händler",36},
    ["core.sellPrice"]={"general","Händler",29},
    ["core.declineDuels"]={"general","Anfragen",40},
    ["core.declineInvites"]={"general","Anfragen",41},
    ["core.acceptRes"]={"general","Anfragen",42},
    ["core.acceptSummon"]={"general","Anfragen",43},
}
UI.CORE_FEATURE_PLACE=CORE_FEATURE_PLACE
function UI:PlaceFeatures()
    for fid,p in pairs(CORE_FEATURE_PLACE) do
        local f=ONE.features and ONE.features[fid]
        if f and not f.category then f.category,f.section,f.order,f.indent=p[1],p[2],p[3],p[4] end
    end
end

function UI:Initialize()
    local glass=GlassActive()
    local ok,frame
    if glass then ok,frame=pcall(CreateFrame,"Frame","ProjectONEMainWindow",UIParent)
    else ok,frame=pcall(CreateFrame,"Frame","ProjectONEMainWindow",UIParent,"PortraitFrameTemplate") end
    if not ok or not frame then frame=CreateFrame("Frame","ProjectONEMainWindow",UIParent) end
    self.frame=frame
    if glass then
        for k,v in pairs(ONE.Glass.WINDOW) do WINDOW[k]=v end
        ONE.WindowScale.WIDTH,ONE.WindowScale.HEIGHT=WINDOW.width,WINDOW.height
        -- das Glasfenster ist breiter (drei Spalten): ohne gespeicherte Groesse etwas kleiner starten
        ONE.WindowScale.DEFAULT=.85
    elseif not BookActive() then
        for k,v in pairs(NATIVE_WINDOW) do WINDOW[k]=v end
        ONE.WindowScale.WIDTH,ONE.WindowScale.HEIGHT=WINDOW.width,WINDOW.height
    end
    frame:SetSize(WINDOW.width,WINDOW.height)
    ONE.WindowScale:Initialize(frame)
    frame:SetFrameStrata("DIALOG")
    frame:SetToplevel(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart",function(self) self:StartMoving() end)
    frame:SetScript("OnDragStop",function(self)
        self:StopMovingOrSizing()
        ONE.WindowScale:SavePosition(self)
    end)
    frame:SetClampedToScreen(true)
    -- An jeder Kante/Ecke ziehen = Fenster samt Inhalt groesser/kleiner (Nutzer 18.11.2026); Groesse/Lage
    -- verwaltet weiter WindowScale (Grenzen, Speichern, Einrasten auf Bildpunkte)
    -- Groesse nur ueber Optionen › Darstellung (Prozent), nicht per Ziehen an den Kanten (Nutzer 19.11.2026:
    -- Ziehen aenderte immer beide Richtungen, das Hauptfenster hat ein festes Seitenverhaeltnis)
    -- Titel und rundes Portrait (ONE-Logo) wie bei Blizzard-Fenstern.
    -- Titel: "Guild Trip" plus der Name der eigenen Gilde (fuer jede Gilde passend).
    local function TitleText()
        local guildName=type(GetGuildInfo)=="function" and GetGuildInfo("player")
        if type(guildName)=="string" and guildName~="" then return "Guild Trip  ·  "..guildName end
        return T("Guild Trip")
    end
    local fallbackTitle
    local function ApplyTitle()
        if glass then return end
        local text=TitleText()
        if type(frame.SetTitle)=="function" and pcall(frame.SetTitle,frame,text) then return end
        if not fallbackTitle then
            fallbackTitle=frame:CreateFontString(nil,"OVERLAY","GTFont_GameFontNormal")
            fallbackTitle:SetPoint("TOP",frame,"TOP",0,-6)
        end
        fallbackTitle:SetText(text)
    end
    ApplyTitle()
    if frame.HookScript then frame:HookScript("OnShow",ApplyTitle) end
    self.ApplyTitle=ApplyTitle
    if glass then return self:InitializeGlass(frame) end
    local logo="Interface\\AddOns\\ONE_Core\\Textures\\Common\\Emblem.tga"
    local portrait=false
    for _,method in ipairs({"SetPortraitToAsset","SetPortraitTextureRaw"}) do
        if not portrait and type(frame[method])=="function" then portrait=pcall(frame[method],frame,logo) end
    end
    if not portrait then
        local icon=frame:CreateTexture(nil,"ARTWORK")
        icon:SetTexture(logo)
        icon:SetSize(54,54)
        icon:SetPoint("TOPLEFT",frame,"TOPLEFT",-6,8)
        self.portraitIcon=icon
    end
    -- Eingelassene Innenflaeche wie im Charakterfenster.
    local insetOk,inset=pcall(CreateFrame,"Frame",nil,frame,"InsetFrameTemplate")
    if not insetOk or not inset then
        inset=CreateFrame("Frame",nil,frame)
        ONE.Themes:RegisterPanel(inset)
    end
    inset:SetPoint("TOPLEFT",frame,"TOPLEFT",WINDOW.insetX,-WINDOW.insetTop)
    inset:SetPoint("BOTTOMRIGHT",frame,"BOTTOMRIGHT",-(WINDOW.insetRight or WINDOW.insetX),WINDOW.insetBottom)
    self.inset=inset
    if WINDOW.sideWidth then
        -- Symbolleiste links: eigene eingelassene Flaeche wie die Innenflaeche
        local sok,side=pcall(CreateFrame,"Frame",nil,frame,"InsetFrameTemplate")
        if not sok or not side then side=CreateFrame("Frame",nil,frame) ONE.Themes:RegisterPanel(side) end
        side:SetPoint("TOPLEFT",frame,"TOPLEFT",WINDOW.sideX,-WINDOW.insetTop)
        side:SetPoint("BOTTOMLEFT",frame,"BOTTOMLEFT",WINDOW.sideX,WINDOW.insetBottom)
        side:SetWidth(WINDOW.sideWidth)
        self.sidebar=side
    end
    -- Blizzard-Aussehen: beim Oeffnen alle Textfarben (Gold/Weiss/Grau) neu setzen,
    -- falls das Spiel Schriften inzwischen aufgefrischt hat
    if frame.HookScript then
        frame:HookScript("OnShow",function()
            if ONE.Themes and ONE.Themes.IsNative and ONE.Themes:IsNative() then ONE.Themes:ApplyAll() end
        end)
    end
    self.closeButton=frame.CloseButton
    if not self.closeButton then
        self.closeButton=ONE.Widgets:CloseButton(frame,"TOPRIGHT",-2,-2,function() frame:Hide() end)
    end
    -- Kopfleiste ueber der Innenflaeche: Seitenname links, Zurueck rechts.
    if self.sidebar then
        -- Kopfzeile: Seitenname gross, daneben grau die Zusatzangabe
        self.pathLabel=Label(frame,T("Startseite"),"GTFont_GameFontNormalLarge",WINDOW.insetX+4,-(WINDOW.insetTop-29),360)
        self.pathLabel:SetWidth(0)
        if ONE.Fit then ONE.Fit:Line(self.pathLabel,false) end
        self.contextLabel=frame:CreateFontString(nil,"OVERLAY","GTFont_GameFontHighlightSmall")
        self.contextLabel:SetPoint("BOTTOMLEFT",self.pathLabel,"BOTTOMRIGHT",10,1)
        self.contextLabel:SetJustifyH("LEFT")
        if ONE.Themes and ONE.Themes.RegisterText then ONE.Themes:RegisterText(self.contextLabel,"soft") end
    else
        self.pathLabel=Label(frame,T("Startseite"),"GTFont_GameFontNormal",WINDOW.insetX+58,-(WINDOW.insetTop-24),300)
    end
    self.backButton=ONE.Widgets:Button(frame,T("Zurück"),96,22,"TOPRIGHT",-12,-(WINDOW.insetTop-27),function() self:GoBack() end)
    self.forwardButton=ONE.Widgets:Button(frame,T("Weiter"),96,22,"TOPRIGHT",-112,-(WINDOW.insetTop-27),function() self:GoForward() end)
    self.forwardButton:Hide()
    -- Fussleiste: Version
    -- endet links neben dem Groessen-Griff unten rechts (26 px)
    if self.sidebar then
        -- Version klein unten in der Symbolleiste
        self.themeStatus=self.sidebar:CreateFontString(nil,"OVERLAY","GTFont_GameFontDisableSmall")
        self.themeStatus:SetPoint("BOTTOM",self.sidebar,"BOTTOM",0,7)
        self.themeStatus:SetWidth(WINDOW.sideWidth-6)
        self.themeStatus:SetJustifyH("CENTER")
    else
        self.themeStatus=Label(frame,"","GTFont_GameFontDisableSmall",WINDOW.width-262,-(WINDOW.height-WINDOW.insetBottom+7),220)
        if self.themeStatus.SetJustifyH then self.themeStatus:SetJustifyH("RIGHT") end
    end
    self:FinishInitialize(frame)
end
function UI:FinishInitialize(frame)
    if UISpecialFrames then table.insert(UISpecialFrames,"ProjectONEMainWindow") end
    if ONE.Kit then
        ONE.Kit:RegisterTile("termine",{title="TERMINE",order=10,build=TermineTile})
    end
    self:AddTab("home",T("Startseite"),BuildHome)
    -- Alle Einstellungen in Optionen (Bereiche links); fruehere Unterseiten leiten dorthin
    RegisterCoreSettings()
    for old,cat in pairs({modules="general",assists="general",sharing="sharing",["guild-reminder-settings"]="reminders"}) do
        self:AddAlias(old,"options",function() UI.optionsCategory=cat end)
    end
    if ONE.Glass then ONE.Glass:RegisterSettings(self) end
    if ONE.Graphics then ONE.Graphics:RegisterSettings(self) end
    self:AddTab("options",T("Optionen"),BuildOptions)
    self:SelectTab("home")
    self:UpdateBackButton()
    frame:Hide()
end
-- Glas-Fenster: Rahmen und Spalten aus Glass.lua, Kopfzeile rechts ueber dem Inhalt
function UI:InitializeGlass(frame)
    local col1,col2=ONE.Glass:BuildWindow(self,frame)
    self.sidebar=col1
    self.viewColumn=col2
    self.closeButton=ONE.Widgets:CloseButton(frame,"TOPRIGHT",-12,-12,function() frame:Hide() end)
    self.pathLabel=Label(frame,T("Startseite"),"GTFont_GameFontNormalLarge",WINDOW.contentX,-24,360)
    self.pathLabel:SetWidth(0)
    if ONE.Fit then ONE.Fit:Line(self.pathLabel,false) end
    self.contextLabel=frame:CreateFontString(nil,"OVERLAY","GTFont_GameFontHighlightSmall")
    self.contextLabel:SetPoint("BOTTOMLEFT",self.pathLabel,"BOTTOMRIGHT",10,1)
    self.contextLabel:SetJustifyH("LEFT")
    if ONE.Themes and ONE.Themes.RegisterText then ONE.Themes:RegisterText(self.contextLabel,"soft") end
    ONE.Glass:PaintTitles()
    self.backButton=ONE.Widgets:Button(frame,T("Zurück"),90,24,"TOPRIGHT",-48,-14,function() self:GoBack() end)
    self.forwardButton=ONE.Widgets:Button(frame,T("Weiter"),90,24,"TOPRIGHT",-142,-14,function() self:GoForward() end)
    self.forwardButton:Hide()
    self.themeStatus=col1:CreateFontString(nil,"OVERLAY","GTFont_GameFontDisableSmall")
    self.themeStatus:SetPoint("BOTTOM",col1,"BOTTOM",0,8)
    self.themeStatus:SetWidth(WINDOW.col1W-6)
    self.themeStatus:SetJustifyH("CENTER")
    if frame.RegisterEvent then
        pcall(frame.RegisterEvent,frame,"GUILD_ROSTER_UPDATE")
        frame:SetScript("OnEvent",function() if frame:IsShown() then UI:UpdateViews() end end)
    end
    if frame.HookScript then
        frame:HookScript("OnShow",function() if type(C_GuildInfo)=="table" and C_GuildInfo.GuildRoster then pcall(C_GuildInfo.GuildRoster) end end)
    end
    self:FinishInitialize(frame)
end
