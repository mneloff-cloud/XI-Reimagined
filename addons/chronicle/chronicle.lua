-- XI: Chronicle - standalone Ashita v4 story overlay.
-- Original implementation. No server changes or input interception.
addon.name = 'chronicle';
addon.author = 'Matt and Asher';
addon.version = '0.7.15';
addon.desc = 'Classic JRPG dialogue panels and session dialogue history.';
require('common');
local imgui = require('imgui');
local settings = require('settings');
local bit = require('bit');
local focus=assert(loadfile(AshitaCore:GetInstallPath()..'addons/aether/xi_focus.lua'))()

local story_load_error;
local story=(function()
-- Chronicle 0.7.0: independent, measured TV story renderer.
-- All coordinates are ImGui screen coordinates, not native FFXI menu units.
local M={}; local ui,bit; local regular,bold; local gdi,dc,face,oldface,ffi; local glyphs={}; local pixel_error;
local function clamp(x,a,b) return math.max(a,math.min(b,x)) end
local function xy(a,b) if type(a)=='number' then return a,tonumber(b) or 0 end; return tonumber(a.x or a[1]) or 0,tonumber(a.y or a[2]) or 0 end
local function measure(s) return xy(ui.CalcTextSize(s)) end
local function rgba(c,a) return {c[1],c[2],c[3],a or c[4] or 1} end
function M.init(imgui,bits)
    ui,bit=imgui,bits;
    -- Same font registration and real text-widget path as XI: Echo Sovereign.
    local dynamic=tostring(IMGUI_VERSION or ''):match('^1%.9[2-9]')~=nil;
    if dynamic and ui.AddFontFromFileTTF then
        local root=(os.getenv('WINDIR') or 'C:\\Windows')..'\\Fonts\\';
        local function load(name)
            local f=io.open(root..name,'rb'); if not f then return end; f:close();
            local ok,res=pcall(ui.AddFontFromFileTTF,root..name,48); if ok then return res end
        end
        regular=load('segoeui.ttf'); bold=load('segoeuib.ttf') or regular;
    end
end
local active_font;
local function font_end()
    local mode=active_font; active_font=nil;
    if mode=='push' then ui.PopFont() elseif mode=='scale' then ui.SetWindowFontScale(1) end
end
local function font_begin(px,heading)
    local f=heading and bold or regular;
    if ui.PushFont and ui.GetFont then
        if pcall(ui.PushFont,f or ui.GetFont(),px) then
            active_font='push'; local _,h=measure('Ag');
            if h>=px*.82 and h<=px*1.20 then return h end
            font_end();
        end
    end
    if ui.SetWindowFontScale then
        if pcall(ui.SetWindowFontScale,1) then
            local _,h=measure('Ag');
            if h>0 and pcall(ui.SetWindowFontScale,px/h) then
                active_font='scale'; local _,got=measure('Ag');
                if got>=px*.82 and got<=px*1.20 then return got end
                font_end();
            end
        end
    end
    error('Text widget did not reach requested '..tostring(px)..'px');
end
-- Independent fallback: ask Windows for antialiased system-font glyphs, then
-- draw cached horizontal runs as screen-space rectangles. No ImGui font
-- size, atlas, game DAT, texture upload, or external font file is involved.
local RES=28;
local function init_pixels()
    if dc then return end
    if pixel_error then error(pixel_error) end
    local ok,err=pcall(function()
        ffi=require('ffi');
        ffi.cdef[[
        typedef struct { unsigned short fract; short value; } chr_fixed;
        typedef struct { chr_fixed eM11,eM12,eM21,eM22; } chr_mat2;
        typedef struct { unsigned int w,h; long x,y; short dx,dy; } chr_metrics;
        void* __stdcall CreateCompatibleDC(void*);
        int __stdcall DeleteDC(void*);
        void* __stdcall CreateFontW(int,int,int,int,int,unsigned long,unsigned long,unsigned long,unsigned long,unsigned long,unsigned long,unsigned long,unsigned long,const wchar_t*);
        void* __stdcall SelectObject(void*,void*);
        int __stdcall DeleteObject(void*);
        unsigned long __stdcall GetGlyphOutlineW(void*,unsigned int,unsigned int,chr_metrics*,unsigned long,void*,const chr_mat2*);
        ]];
        gdi=ffi.load('gdi32'); dc=gdi.CreateCompatibleDC(nil); assert(dc~=nil,'GDI DC unavailable');
        local name=ffi.new('wchar_t[9]'); local family='Segoe UI'; for i=1,#family do name[i-1]=family:byte(i) end
        face=gdi.CreateFontW(-RES,0,0,0,500,0,0,0,1,4,0,4,0,name); assert(face~=nil,'GDI font unavailable');
        oldface=gdi.SelectObject(dc,face); assert(oldface~=nil and oldface~=ffi.cast('void*',-1),'GDI select font failed');
    end);
    if not ok then M.release(); pixel_error=tostring(err); error(pixel_error) end
end
function M.retry() pixel_error=nil end
function M.release()
    if dc and oldface and gdi then pcall(gdi.SelectObject,dc,oldface) end
    if face and gdi then pcall(gdi.DeleteObject,face) end
    if dc and gdi then pcall(gdi.DeleteDC,dc) end
    dc,face,oldface=nil,nil,nil; glyphs={};
end
local function glyph(cp)
    if cp>65535 then cp=63 end
    if glyphs[cp] then return glyphs[cp] end
    local metric=ffi.new('chr_metrics[1]'); local mat=ffi.new('chr_mat2[1]'); mat[0].eM11.value=1; mat[0].eM22.value=1;
    local n=tonumber(gdi.GetGlyphOutlineW(dc,cp,5,metric,0,nil,mat));
    if n==4294967295 then if cp~=63 then return glyph(63) end; error('System font glyph unavailable') end
    local m=metric[0]; local w,h=tonumber(m.w),tonumber(m.h); local entry={advance=math.max(1,tonumber(m.dx)),x=tonumber(m.x),y=tonumber(m.y),runs={}};
    if n>0 and w>0 and h>0 then
        assert(n<65536,'Invalid glyph bitmap'); local data=ffi.new('unsigned char[?]',n);
        assert(tonumber(gdi.GetGlyphOutlineW(dc,cp,5,metric,n,data,mat))~=4294967295,'GDI glyph read failed');
        local stride=math.floor((w+3)/4)*4; assert(stride*h<=n,'Invalid glyph stride');
        -- GGO_GRAY4_BITMAP uses 0..16 coverage, top to bottom. Merge equal
        -- coverage spans vertically; use four alpha levels to limit geometry.
        local prior={};
        for yy=0,h-1 do
            local nextrow={}; local xx=0;
            while xx<w do
                local a=math.floor(tonumber(data[yy*stride+xx])/4+.5); local start=xx; xx=xx+1;
                while xx<w and math.floor(tonumber(data[yy*stride+xx])/4+.5)==a do xx=xx+1 end
                if a>0 then
                    local k=start..':'..xx..':'..a; local r=prior[k];
                    if r then r[4]=yy+1 else r={start,yy,xx,yy+1,a/4}; entry.runs[#entry.runs+1]=r end
                    nextrow[k]=r;
                end
            end
            prior=nextrow;
        end
    end
    glyphs[cp]=entry; return entry;
end
local function codepoints(s)
    local out={};
    for ch in s:gmatch('[%z\1-\127\194-\244][\128-\191]*') do
        local b=ch:byte(); local cp=b;
        if #ch>1 then cp=b%(2^(7-#ch)); for i=2,#ch do cp=cp*64+ch:byte(i)-128 end end
        out[#out+1]=cp;
    end
    return out
end
local function pixel_measure(s,px)
    local w=0; for _,cp in ipairs(codepoints(s)) do w=w+glyph(cp).advance end; return w*px/RES;
end
local function pixel_put(d,s,x,y,px,c)
    local scale=px/RES; local cols={}; for a=1,4 do cols[a]=ui.GetColorU32(rgba(c,(c[4] or 1)*a/4)) end
    local cursor=x; local baseline=y+px*.91;
    for _,cp in ipairs(codepoints(s)) do
        local g=glyph(cp); local gx=cursor+g.x*scale; local gy=baseline-g.y*scale;
        for _,r in ipairs(g.runs) do
            d:AddRectFilled({gx+r[1]*scale,gy+r[2]*scale},{gx+r[3]*scale,gy+r[4]*scale},cols[math.floor(r[5]*4+.5)],0);
        end
        cursor=cursor+g.advance*scale;
    end
end
local function split_text(s,width,measure_fn)
    local rows={};
    for raw in (s..'\n'):gmatch('(.-)\n') do
        local line='';
        for word in raw:gmatch('%S+') do
            local candidate=line=='' and word or line..' '..word;
            if line~='' and measure_fn(candidate)>width then rows[#rows+1]=line; line=word else line=candidate end
            if measure_fn(line)>width then
                local part='';
                for ch in line:gmatch('[%z\1-\127\194-\244][\128-\191]*') do
                    if part~='' and measure_fn(part..ch)>width then rows[#rows+1]=part; part=ch else part=part..ch end
                end
                line=part;
            end
        end
        rows[#rows+1]=line;
    end
    return rows
end
M.wrap=split_text;
local function reveal(s,n)
    local out={}; for ch in s:gmatch('[%z\1-\127\194-\244][\128-\191]*') do if n<=0 then break end; out[#out+1]=ch; n=n-1 end; return table.concat(out)
end
local function length(s) local n=0; for _ in s:gmatch('[%z\1-\127\194-\244][\128-\191]*') do n=n+1 end; return n end
local function cursor(x,y) ui.SetCursorPosX(x); ui.SetCursorPosY(y) end
function M.draw(args,pixels)
    if pixels then local ok,err=pcall(init_pixels); if not ok then return false,tostring(err) end end
    local sw,sh=args.sw,args.sh; local sc=math.min(sw/1280,sh/720); local t=args.theme;
    local compact=args.compact==true; local width=args.width; local x=args.x; local bottom=args.y; local pad=math.max(12,(compact and 16 or 22)*sc); local maxw=width-2*pad;
    local requested=math.floor(args.px+.5); local fitted=requested; local min=math.max(16,math.floor(23*sc));
    local flags=bit.bor(ImGuiWindowFlags_NoTitleBar,ImGuiWindowFlags_NoResize,ImGuiWindowFlags_NoMove,ImGuiWindowFlags_NoSavedSettings,ImGuiWindowFlags_NoFocusOnAppearing,ImGuiWindowFlags_NoInputs,ImGuiWindowFlags_NoCollapse,ImGuiWindowFlags_NoScrollbar,ImGuiWindowFlags_NoBackground);
    ui.SetNextWindowPos({0,0},ImGuiCond_Always); ui.SetNextWindowSize({sw,sh},ImGuiCond_Always);
    ui.PushStyleVar(ImGuiStyleVar_WindowPadding,{0,0}); ui.PushStyleVar(ImGuiStyleVar_WindowBorderSize,0);
    local began=ui.Begin('##chronicle_story_canvas',nil,flags); local color_pushed=false;
    local ok,result=pcall(function()
        if not began then error('Story canvas not visible') end
        local d=ui.GetWindowDrawList(); local rows,total,body_height;
        local function layout(px,old)
            local out={}; local h=0;
            local function section(s,size,col,heading,revealcount)
                local fn,actual;
                if pixels then fn=function(v) return pixel_measure(v,size) end; actual=size;
                else actual=font_begin(size,heading); fn=function(v) return measure(v) end end
                local lines=split_text(s,heading and math.max(40,maxw-34*sc) or maxw,fn); if not pixels then font_end() end
                if not heading then body_height=actual end
                local step=math.max(size,actual)*(heading and 1.12 or (compact and 1.20 or 1.25));
                for _,line in ipairs(lines) do
                    local display=line;
                    if revealcount then display=reveal(line,revealcount); revealcount=math.max(0,revealcount-length(line)-1) end
                    out[#out+1]={text=display,px=size,col=col,heading=heading,dy=h}; h=h+step;
                end
            end
            local function entry(line,muted)
                section(line.name or 'Narration',math.max(14,math.floor(px*.80)),rgba(t.names[(line.side or 0)+1],muted and .76 or 1),true);
                h=h+4*sc; out[#out+1]={rule=true,dy=h}; h=h+(compact and 7 or 10)*sc;
                section(line.text,px,rgba(t.text,muted and .76 or 1),false,not muted and args.revealcount or nil);
            end
            if old then entry(old,true); h=h+13*sc end
            entry(args.current,false);
            return out,h+2*pad+(args.current.prompt and 22*sc or 10*sc);
        end
        local old=args.old;
        local available=bottom-22*sc;
        repeat
            rows,total=layout(fitted,old);
            if total<=available then break end
            if old then old=nil elseif fitted>min then fitted=math.max(min,math.floor(fitted*.90)) else break end
        until false;
        -- Exceptional dialogue may need smaller fitting size, but never silently clip.
        while total>available and fitted>12 do fitted=math.max(12,fitted-2); rows,total=layout(fitted,old) end
        if total>available then error('Dialogue too long for safe layout') end
        total=math.max(total,math.min(available,sh*(compact and .11 or .18)));
        local top=bottom-total;
        local function rect(x1,y1,x2,y2,c,r) if x2>x1 and y2>y1 then d:AddRectFilled({x1,y1},{x2,y2},ui.GetColorU32(c),r or 0) end end
        local gold=t.names[1]; local edge=t.edge; local bg=t.bg; local opacity=args.opacity;
        -- Layered JRPG frame; retain the working geometry text renderer.
        rect(x-4*sc,top+6*sc,x+width+4*sc,bottom+8*sc,{0,0,0,.50},7*sc);
        rect(x,top,x+width,bottom,rgba(edge,.82),5*sc);
        rect(x+2*sc,top+2*sc,x+width-2*sc,bottom-2*sc,rgba(bg,opacity),4*sc);
        -- Subdued inset border and warm corner fittings.
        rect(x+5*sc,top+5*sc,x+width-5*sc,top+6*sc,rgba(gold,.58));
        rect(x+5*sc,bottom-6*sc,x+width-5*sc,bottom-5*sc,rgba(gold,.42));
        rect(x+5*sc,top+6*sc,x+6*sc,bottom-6*sc,rgba(edge,.45));
        rect(x+width-6*sc,top+6*sc,x+width-5*sc,bottom-6*sc,rgba(edge,.45));
        for _,cx in ipairs({x+9*sc,x+width-9*sc}) do
            local dir=cx<x+width/2 and 1 or -1;
            local lx,rx=math.min(cx,cx+dir*25*sc),math.max(cx,cx+dir*25*sc);
            rect(lx,top+9*sc,rx,top+11*sc,rgba(gold,.95));
            rect(cx,top+9*sc,cx+2*sc,top+23*sc,rgba(gold,.86));
            rect(lx,bottom-11*sc,rx,bottom-9*sc,rgba(gold,.78));
        end
        -- Speaker band ends exactly at the first separator, even on wrapped names.
        local bandtop=top+pad;
        for _,r in ipairs(rows) do
            if r.rule then
                local yy=top+pad+r.dy;
                rect(x+pad-5*sc,bandtop-3*sc,x+width-pad+5*sc,yy,rgba(edge,.075),2*sc);
                local dx,dy=x+width-pad-13*sc,bandtop+math.min(12*sc,(yy-bandtop)/2);
                if d.AddTriangleFilled then
                    d:AddTriangleFilled({dx,dy-6*sc},{dx+5*sc,dy},{dx-5*sc,dy},ui.GetColorU32(rgba(gold,.94)));
                    d:AddTriangleFilled({dx-5*sc,dy},{dx+5*sc,dy},{dx,dy+6*sc},ui.GetColorU32(rgba(edge,.8)));
                else rect(dx-3*sc,dy-3*sc,dx+3*sc,dy+3*sc,rgba(gold,.94)) end
                break;
            end
        end
        for _,r in ipairs(rows) do
            local yy=top+pad+r.dy;
            if r.rule then rect(x+pad,yy,x+width-pad,yy+math.max(1,sc),rgba(edge,.55)); rect(x+pad,yy,x+pad+40*sc,yy+2*sc,rgba(gold,.86));
            elseif r.text~='' then
                if pixels then pixel_put(d,r.text,x+pad,yy,r.px,r.col);
                else
                    font_begin(r.px,r.heading); cursor(x+pad,yy); ui.PushStyleColor(ImGuiCol_Text,r.col); color_pushed=true; ui.TextUnformatted(r.text); ui.PopStyleColor(); color_pushed=false; font_end();
                end
            end
        end
        if args.current.prompt then
            local dx,dy=x+width-pad,bottom-14*sc; local cc=ui.GetColorU32(rgba(gold,1));
            if d.AddTriangleFilled then d:AddTriangleFilled({dx-12*sc,dy-5*sc},{dx,dy-5*sc},{dx-6*sc,dy+2*sc},cc) else rect(dx-10*sc,dy-4*sc,dx,dy,rgba(gold,1)) end
        end
        local report=string.format('Chronicle 0.7.15 | %s | requested %d | body %.0f | panel %.0f | screen %.0fx%.0f',(pixels and 'GDI geometry' or 'measured widgets')..(compact and ' / compact' or ' / story'),requested,body_height or fitted,total,sw,sh);
        if args.diagnostic then
        local mark='CHRONICLE / 0.7.15'; local msize=math.max(12,math.floor(15*sc));
        local mx,my=x+width-pad,bottom-20*sc;
        if pixels then pixel_put(d,mark,mx-pixel_measure(mark,msize)-24*sc,my,msize,rgba(gold,.80));
        else local mok=pcall(font_begin,msize,true); if mok then local mw=measure(mark); cursor(mx-mw-24*sc,my); ui.PushStyleColor(ImGuiCol_Text,rgba(gold,.80)); color_pushed=true; ui.TextUnformatted(mark); ui.PopStyleColor(); color_pushed=false; font_end() end end
            local size=math.max(14,math.floor(18*sc)); local tx,ty=14*sc,12*sc;
            rect(tx-5*sc,ty-4*sc,sw-9*sc,ty+size+8*sc,{.025,.05,.08,.98},4*sc);
            if pixels then pixel_put(d,report,tx,ty,size,{1,.88,.58,1}); else font_begin(size,true); cursor(tx,ty); ui.PushStyleColor(ImGuiCol_Text,{1,.88,.58,1}); color_pushed=true; ui.TextUnformatted(report); ui.PopStyleColor(); color_pushed=false; font_end() end
        end
        return report;
    end);
    if color_pushed then pcall(ui.PopStyleColor) end
    if active_font then pcall(font_end) end
    ui.End(); ui.PopStyleVar(2);
    if not ok then return false,tostring(result) end
    return true,result;
end
return M;

end)();

local defaults = T{
    enabled = true, layout = 'classic', theme = 'sovereign',
    font = 41, width = 0.88, bottom = 0.12, opacity = 1.00,
    tv_defaults_applied = true, tv_large_applied = true, tv_native_applied = true, tv_direct_applied = true, story_tv_applied = true, renderer = 'pixels',
    delay = 12, speed = 0, systems = true, extra = false,
    combat = false, dismiss = true, cinematic = true, npcquiet = true,
    lore_enabled=true, lore_voice=true, lore_voice_revision=0, lore_archive_voice=true, lore_seen='', lore_visits='', lore_people='', lore_notified_zones='',
};
local cfg = defaults;
local current, previous, last = nil, nil, nil;
local history, sides = {}, {};
local next_side, serial = 0, 0;
local history_open, options_open = {false}, {false};
local debug_mode = false;
local renderer_ready = false;
local player_event = false;
local clock = os.time;
-- Windows wall-clock timer and CP932 decoder, optional for portable tests.
local decode = function(s) return (s:gsub('[\128-\255]', '?')); end;
local okffi, ffi = pcall(require, 'ffi');
if okffi then
    local ok = pcall(function()
        ffi.cdef[[unsigned long __stdcall GetTickCount(void);
        int __stdcall MultiByteToWideChar(unsigned int, unsigned long, const char*, int, wchar_t*, int);
        int __stdcall WideCharToMultiByte(unsigned int, unsigned long, const wchar_t*, int, char*, int, const char*, int*);]];
        local kernel = ffi.load('kernel32');
        clock = function() return tonumber(kernel.GetTickCount()) / 1000; end;
        decode = function(s)
            if #s == 0 then return s; end
            local n = kernel.MultiByteToWideChar(932, 0, s, #s, nil, 0);
            if n <= 0 then return (s:gsub('[\128-\255]', '?')); end
            local wide = ffi.new('wchar_t[?]', n);
            kernel.MultiByteToWideChar(932, 0, s, #s, wide, n);
            local m = kernel.WideCharToMultiByte(65001, 0, wide, n, nil, 0, nil, nil);
            if m <= 0 then return (s:gsub('[\128-\255]', '?')); end
            local out = ffi.new('char[?]', m);
            kernel.WideCharToMultiByte(65001, 0, wide, n, out, m, nil, nil);
            return ffi.string(out, m);
        end;
    end);
end
local function elapsed(t)
    local d = clock() - t;
    if d < 0 then d = d + 4294967.296; end
    return d;
end
local function say(s) print('[Chronicle] ' .. s); end
local function trim(s) return (s:gsub('^%s+', ''):gsub('%s+$', '')); end
local function clamp(x, a, b) return math.max(a, math.min(b, x)); end
local themes = {
    sovereign = {bg={0.035,0.065,0.092}, edge={0.31,0.78,0.76,1}, text={0.97,0.97,0.94,1}, names={{0.91,0.79,0.53,1},{0.64,0.91,0.86,1}}},
    midnight = {bg={0.055,0.075,0.12}, edge={0.46,0.48,0.53,1}, text={0.86,0.83,0.76,1}, names={{0.83,0.72,0.49,1},{0.69,0.76,0.85,1}}},
    dusk = {bg={0.19,0.15,0.19}, edge={0.48,0.40,0.47,1}, text={0.85,0.81,0.80,1}, names={{0.81,0.68,0.57,1},{0.73,0.67,0.82,1}}},
    slate = {bg={0.13,0.17,0.17}, edge={0.40,0.49,0.47,1}, text={0.81,0.85,0.81,1}, names={{0.77,0.72,0.57,1},{0.60,0.77,0.72,1}}},
};
local function normalize()
    if cfg.npcquiet==nil then cfg.npcquiet=true; end
    cfg.font = clamp(tonumber(cfg.font) or 41, 18, 180);
    cfg.width = clamp(tonumber(cfg.width) or .82, .40, .94);
    cfg.bottom = clamp(tonumber(cfg.bottom) or .22, .02, .65);
    cfg.opacity = clamp(tonumber(cfg.opacity) or 1.00, .50, 1);
    cfg.delay = clamp(tonumber(cfg.delay) or 12, 3, 60);
    cfg.speed = clamp(tonumber(cfg.speed) or 0, 0, 150);
    if not themes[cfg.theme] then cfg.theme = 'midnight'; end
    if cfg.renderer ~= 'imgui' and cfg.renderer ~= 'native' and cfg.renderer ~= 'direct' and cfg.renderer ~= 'story' and cfg.renderer ~= 'pixels' then cfg.renderer='pixels'; end
    if cfg.layout ~= 'comic' and cfg.layout ~= 'compact' and cfg.layout ~= 'auto' then cfg.layout = 'classic'; end
end
local function migrate_theater()
    local voice_changed=false; if cfg.lore_voice_revision~=1 then cfg.lore_voice=true; cfg.lore_voice_revision=1; voice_changed=true end
    if cfg.theater_revision == 703 then return voice_changed end
    if cfg.theater_revision == 701 or cfg.theater_revision == 702 then
        if cfg.font==60 or cfg.font==44 then cfg.font=41 end
    else
        cfg.font=41; cfg.width=.88; cfg.bottom=.12;
        cfg.theme='sovereign'; cfg.renderer='pixels'; cfg.story_tv_applied=true;
    end
    cfg.theater_revision=703;
    return true;
end
local function save() normalize(); settings.save(); end

-- FFXI NPC text arrives as CP932 with embedded formatting and prompt bytes.
local function parse(raw)
    if type(raw) ~= 'string' then return nil; end
    local prompt = raw:find('\127[1234567]') ~= nil;
    local auto = raw:find('\127[456][\001-\006]') ~= nil;
    local s = raw:gsub('\127[456][\001-\006]', ''):gsub('\127[1234567]', '');
    -- Special FFXI characters not represented by standard CP932.
    s = s:gsub('\135\178', '"'):gsub('\135\179', '"'):gsub('\136\105', 'e');
    s = s:gsub(string.char(239)..'%%%$', '[Water]'):gsub(string.char(239)..'%%%%', '[Light]');
    local elements = {'Fire','Ice','Wind','Lightning'};
    for i, name in ipairs(elements) do s = s:gsub(string.char(239,30+i), '['..name..']'); end
    s = s:gsub('\239\038', '[Dark]');
    s = s:gsub('[\030\031].', ''):gsub('\007', '\n'):gsub('\r\n', '\n'):gsub('\r','\n');
    s = s:gsub('[%z\001-\008\011\012\014-\031\127]', '');
    s = trim(s);
    if s == '' then return nil, auto; end
    local name, text = s:match('^([^\n:]+):%s*(.*)$');
    if not name or #name > 48 then name, text = nil, s; end
    name = name and trim(decode(trim(name))) or nil;
    text = trim(decode(text));
    if text == '' then return nil, auto; end
    return {name=name, text=text, prompt=prompt and not auto}, auto;
end
-- Native interface visibility is optional and independent of the chat stream.
-- Signature references: onimitch/ffxi-balloon-ashitav4/helpers.lua.
-- No client files are patched. Only restore a flag we changed ourselves.
local native = {menu=0, visibility=0, owned=nil, disabled=false};
local function init_native()
    local ok = pcall(function()
        native.menu = ashita.memory.find('FFXiMain.dll',0,'8B480C85C974??8B510885D274??3B05',16,0);
        native.visibility = ashita.memory.find('FFXiMain.dll',0,'8B4424046A016A0050B9????????E8????????F6D81BC040C3',0,0);
    end);
    native.disabled = not ok or not native.menu or native.menu==0 or not native.visibility or native.visibility==0;
end
local function ptr(addr)
    if not addr or addr<0x10000 then return nil; end
    local v=ashita.memory.read_uint32(addr);
    if not v or v<0x10000 then return nil; end
    return v;
end
local function native_state()
    if native.disabled then return nil; end
    local ok,addr,menu = pcall(function()
        local base=ptr(native.visibility+10);
        local mp=ptr(native.menu);
        if not base or not mp then return nil; end
        local obj=ashita.memory.read_uint32(mp);
        if obj==0 then return base+0xB4,''; end
        local header=ptr(obj+4);
        if not header then return nil; end
        local name=ashita.memory.read_string(header+0x46,16);
        if type(name)~='string' then return nil; end
        return base+0xB4,trim(name:gsub('%z',''));
    end);
    if ok and addr then return addr,menu; end
    return nil;
end
local function restore_native()
    if not native.owned then return; end
    local old=native.owned;
    local ok,restored=pcall(function()
        -- Never write to a stale pointer after a client state transition.
        local base=ptr(native.visibility+10);
        if not base or base+0xB4~=old then return false; end
        local value=ashita.memory.read_uint8(old);
        if value==1 then ashita.memory.write_uint8(old,0); end
        return value==0 or value==1;
    end);
    if ok and restored then native.owned=nil; end
end
local function update_native(st)
    if not cfg.cinematic or not cfg.enabled or not current or current.demo or options_open[1] or history_open[1] or st~=4 then
        restore_native(); return;
    end
    local addr, menu=native_state();
    -- Fail open whenever any native menu is present, including choice and chat input.
    if not addr or menu~='' then restore_native(); return; end
    if native.owned then
        if native.owned~=addr then restore_native(); return; end
        -- If another UI system/player has restored the UI, don't fight it.
        local ok,v=pcall(ashita.memory.read_uint8,addr);
        if not ok or v~=1 then native.owned=nil; current.no_hide=true; end
        return;
    end
    if current.no_hide then return; end
    local ok,v=pcall(ashita.memory.read_uint8,addr);
    if ok and v==0 then
        local wrote=pcall(ashita.memory.write_uint8,addr,1);
        if wrote then native.owned=addr; end
    end
end
local function close(reset_scene)
    restore_native();
    current, previous = nil, nil;
    if reset_scene then sides, next_side, last = {}, 0, nil; end
end
local function show(line, demo)
    if not line then return; end
    if current and current.name == line.name and current.text == line.text and elapsed(current.at) < .25 then return; end
    if not current and (not last or elapsed(last.at) > 40) then sides, next_side = {}, 0; end
    serial = serial + 1;
    local key = line.name or '';
    if sides[key] == nil then sides[key] = next_side; next_side = 1-next_side; end
    line.side, line.at, line.id, line.demo = sides[key], clock(), serial, demo or false;
    previous = current or (last and elapsed(last.at) < 40 and last or nil);
    if previous and previous.demo ~= (demo or false) then previous = nil; end
    current, last = line, line;
    if not demo then
        history[#history+1] = {name=line.name, text=line.text, time=os.date('%H:%M'), side=line.side};
        if #history > 250 then table.remove(history,1); end
    end
end
local function status()
    local ok, ent = pcall(GetPlayerEntity);
    if ok and ent then return tonumber(ent.StatusServer); end
    return nil;
end
-- Read-only entity identity fallback. Use target and interaction target, not a global name list.
local lore;
do
    local ok,result=pcall(function()
        local root=addon.path:gsub('[/\\]+$','')..'/'
        return assert(loadfile(root..'lorekeeper.lua'))().new(assert(loadfile(root..'lore_data.lua'))())
    end)
    if ok then lore=result else say('Lorekeeper unavailable: '..tostring(result)) end
end
local function loreIdentity()
    local ok,id,z=pcall(function()
        local mm=AshitaCore:GetMemoryManager(); local p=mm:GetParty();
        if mm:GetPlayer():GetLoginStatus()~=2 then return end
        local id=tonumber(p:GetMemberServerId(0)); local zone=tonumber(p:GetMemberZone(0));
        if not id or id<=0 or not zone or zone<=0 then return end
        return tostring(math.floor(id)), AshitaCore:GetResourceManager():GetString('zones.names',zone)
    end)
    if ok and id and type(z)=='string' and z~='' then return id,z end
end
local loreBattleUntil=0
local loreCombatAt=-1000; local loreCombatKnown=false
local function loreSafe(st)
    if focus.other('lore') then return false end
    local manual=lore and lore.archive
    if (st~=0 and not (manual and st==1)) or current or options_open[1] or history_open[1] then return false end
    local chatOK,typing=pcall(function() return AshitaCore:GetChatManager():IsInputOpen() end); if not chatOK or typing==nil or typing==true or (tonumber(typing) or 0)~=0 then return false end
    if clock()-loreCombatAt>=.25 then
        loreCombatAt=clock()
        local ok,engaged=pcall(function()
            local mm=AshitaCore:GetMemoryManager(); local p=mm:GetParty(); local em=mm:GetEntity()
            local pe=GetPlayerEntity(); if not pe then error('No player') end
            if tonumber(pe.Status)==1 then return true end
            for i=1,5 do
                local sid=tonumber(p:GetMemberServerId(i)) or 0
                if sid>0 and tonumber(p:GetMemberIsActive(i))~=0 then
                    local idx=tonumber(p:GetMemberTargetIndex(i)) or 0
                    if idx<=0 or tonumber(em:GetServerId(idx))~=sid then idx=tonumber(em:GetEntityIndexById(sid)) or 0 end
                    if idx>0 and idx<2304 and tonumber(em:GetServerId(idx))==sid then
                        local e=GetEntity(idx); if e and (tonumber(e.Status)==1 or tonumber(e.StatusServer)==1) then return true end
                    end
                end
            end
            return false
        end)
        loreCombatKnown=ok; if ok and engaged then loreBattleUntil=clock()+4 end
    end
    if not manual and (not loreCombatKnown or clock()<loreBattleUntil) then return false end
    local addr,menu=native_state(); if not addr then return false end
    if menu~='' then
        local id=tostring(menu):lower():match('(%S+)%s*$');
        -- The explicit compendium may open over the main menu, but automatic lore never does.
        if not (lore and lore.archive and (id=='menuwind' or id=='socialme')) then return false end
    end
    local ok,hidden=pcall(ashita.memory.read_uint8,addr); return ok and hidden==0
end
local function drawLore(v,archive,index,count)
    if not story then return false end
    local screen=imgui.GetIO().DisplaySize; local sw,sh=screen.x,screen.y
    if sw<100 or sh<100 then return false end
    if archive then
        if not focus.hold('lore') then return false end
        local sc=math.min(sw/1280,sh/720); local w,h=sw*.94,sh*.88; local x,y=(sw-w)/2,(sh-h)/2
        imgui.SetNextWindowPos({x,y},ImGuiCond_Always); imgui.SetNextWindowSize({w,h},ImGuiCond_Always)
        local flags=bit.bor(ImGuiWindowFlags_NoTitleBar,ImGuiWindowFlags_NoResize,ImGuiWindowFlags_NoMove,ImGuiWindowFlags_NoSavedSettings,ImGuiWindowFlags_NoBackground,ImGuiWindowFlags_NoInputs,ImGuiWindowFlags_NoScrollbar)
        if imgui.Begin('##XI_LoreArchive',nil,flags) then
            local d=imgui.GetWindowDrawList(); local function c(v) return imgui.GetColorU32(v) end
            local gold=c({.90,.80,.58,1}); local teal=c({.40,.90,.83,1}); local fg=c({.94,.96,.94,1}); local muted=c({.64,.76,.81,1})
            local function rect(xx,yy,ww,hh,col) d:AddRectFilled({xx,yy},{xx+ww,yy+hh},c(col),4*sc) end
            local function text(xx,yy,vv,size,col) if not pcall(function() d:AddText(imgui.GetFont(),size*sc,{xx,yy},col,vv) end) then d:AddText({xx,yy},col,vv) end end
            rect(x,y,w,h,{.025,.05,.075,1}); rect(x+3*sc,y+3*sc,w-6*sc,3*sc,{.77,.66,.43,1})
            text(x+24*sc,y+14*sc,'CHRONICLE / VANA\'DIEL',17,teal); text(x+24*sc,y+39*sc,v.title,33,gold)
            rect(x+24*sc,y+79*sc,w-48*sc,2*sc,{.27,.48,.53,1})
            local yy=y+96*sc; local maxchars=math.max(20,math.floor((w-68*sc)/(26*sc*.58))); local bottom=y+h-54*sc
            for line in (v.text..'\n'):gmatch('(.-)\n') do
                local selected=line:match('^>%s+'); local item=selected or line:match('^    ')
                if item then if selected then rect(x+18*sc,yy-2*sc,w-36*sc,40*sc,{.15,.34,.37,1}) end; text(x+32*sc,yy,line:gsub('^>%s*','> '):gsub('^    ','  '),29,selected and gold or fg); yy=yy+48*sc
                else
                    local chunk=''; local function put() if yy<bottom-31*sc then text(x+32*sc,yy,chunk,26,fg) end; yy=yy+34*sc end
                    for word in line:gmatch('%S+') do if #chunk+#word+1>maxchars and chunk~='' then put(); chunk='' end; chunk=chunk..(chunk~='' and ' ' or '')..word end; put()
                end
                if yy>bottom-20*sc then break end
            end
            rect(x+24*sc,y+h-47*sc,w-48*sc,2*sc,{.27,.48,.53,1}); text(x+24*sc,y+h-37*sc,v.controls or 'B: Back',21,muted)
        end; imgui.End(); return true
    end
    local width=math.floor(sw*.84); local scale=math.min(sw/1280,sh/720)
    local heading=archive and v.title or ((v.zoneDiscovery and 'LOCATION DISCOVERED | ' or 'LORE DISCOVERED | ')..v.title)
    local text=v.text..'\n\n'..(archive and (v.controls or 'B: Back') or 'A / B: Dismiss  |  Recorded in lore compendium')
    local args={sw=sw,sh=sh,width=width,x=(sw-width)/2,y=sh*(archive and .90 or .86),theme=themes[cfg.theme],opacity=cfg.opacity,px=math.max(16,25*scale),current={name=heading,text=text,side=0},compact=false}
    local ok,result=pcall(story.draw,args,true)
    if ok and result then return true end
    ok,result=pcall(story.draw,args,false); return ok and result==true
end
local function loreVoice(id)
    AshitaCore:GetChatManager():QueueCommand(-1,id and ('/xiv lore '..id) or '/xiv lorezone')
end
local loreCaptured={}; local lorePov=nil
local function loreInput(e,action)
    if not lore or not cfg.enabled or e.injected or focus.other('lore') then return false end
    if lore.archive and action=='back' and not lore.ready then lore:closeArchive(); focus.release('lore'); e.blocked=true; return true end
    if (e.blocked and not lore.archive) or not loreSafe(status()) then return false end
    local before=lore.archive and lore.page=='detail' and lore:selectedEntry() or nil
    if lore:input(action) then
        local after=lore.archive and lore.page=='detail' and lore:selectedEntry() or nil
        if before and before.id and (not after or before.id~=after.id) and cfg.lore_archive_voice~=false then AshitaCore:GetChatManager():QueueCommand(-1,'/xiv stop') end
        if after and after.id and cfg.lore_archive_voice~=false and (not before or before.id~=after.id) then loreVoice(after.id) end
        if not lore.archive then focus.release('lore') end; e.blocked=true; return true
    end
    return false
end
local function target_matches(name)
    if type(name)~='string' or name=='' then return false end
    local ok, match=pcall(function()
        local mm=AshitaCore:GetMemoryManager(); local tm=mm:GetTarget(); local em=mm:GetEntity();
        local function matches(idx)
            idx=tonumber(idx); if not idx or idx<=0 or idx>=2304 then return false end
            local n=em:GetName(idx); local flags=tonumber(em:GetSpawnFlags(idx)) or 0;
            return type(n)=='string' and n:lower()==name:lower() and bit.band(flags,2)~=0 and bit.band(flags,1)==0;
        end
        if matches(tm:GetTargetIndex(0)) then return true end
        local subok,sub=pcall(function() return tm:GetTargetIndex(tm:GetIsSubTargetActive()) end);
        if subok and matches(sub) then return true end
        local p=GetPlayerEntity(); if p and matches(p.InteractionTargetIndex) then return true end
        return false;
    end);
    return ok and match==true;
end
local function npc_mode(mode,name,st,matched,injected)
    -- An exact live NPC identity can admit alternate modes, including injected offline dialogue.
    -- Never infer an NPC from a colon alone. Unmatched injected lines remain excluded.
    if matched then return true end
    if injected then return false end
    if mode==150 then return true end
    if mode==142 or mode==144 or mode==152 then return name~=nil end
    if mode==151 then return st==4 end
    return false;
end
-- UTF-8 safe text reveal; no split multi-byte character.
local function reveal(s, n)
    local i, count = 1, 0;
    while i <= #s and count < n do
        local b = s:byte(i);
        i = i + (b < 128 and 1 or b < 224 and 2 or b < 240 and 3 or 4);
        count = count + 1;
    end
    return s:sub(1, i-1);
end
-- Verify actual font size, not merely whether a Lua binding accepted arguments.
local dialogue_font, fallback_font, fallback_failed;
local native_error;
local font_report = 'No dialogue rendered yet.';
local function load_dialogue_font()
    -- The existing Ashita font is the safest option; do not register a new atlas at runtime.
end
local function font_end(mode)
    if mode=='push' then imgui.PopFont();
    elseif mode=='scale' then pcall(imgui.SetWindowFontScale,1); end
end
local function actual_size()
    local ok,n=pcall(imgui.GetFontSize);
    return ok and tonumber(n) or 0;
end
local function font_begin(px)
    if imgui.PushFont and imgui.GetFont then
        local font=imgui.GetFont();
        local request=px;
        for i=1,2 do
            local ok=pcall(imgui.PushFont,font,request);
            if not ok then break; end
            local got=actual_size();
            if got>=px*.90 and got<=px*1.15 then return 'push',got; end
            imgui.PopFont();
            if got<=0 then break; end
            request=math.min(200,request*px/got);
        end
    end
    if imgui.SetWindowFontScale then
        local ok=pcall(imgui.SetWindowFontScale,1);
        local before=actual_size();
        if ok and before>0 and pcall(imgui.SetWindowFontScale,px/before) then
            local got=actual_size();
            if got>=px*.90 and got<=px*1.15 then return 'scale',got; end
        end
        pcall(imgui.SetWindowFontScale,1);
    end
    return nil,actual_size();
end
local function hide_fallback()
    if fallback_font then pcall(function() fallback_font.visible=false; end); end
end
local function release_fallback()
    if fallback_font then pcall(function() fallback_font:destroy(); end); fallback_font=nil; end
end
local function argb(c,a)
    return math.floor((a or c[4] or 1)*255+.5)*16777216 + math.floor(c[1]*255+.5)*65536 + math.floor(c[2]*255+.5)*256 + math.floor(c[3]*255+.5);
end
local function wrap_for_font(f,text,maxw)
    local out={};
    for raw in (text..'\n'):gmatch('(.-)\n') do
        local line='';
        for word in raw:gmatch('%S+') do
            local candidate=line=='' and word or line..' '..word;
            f.text=candidate;
            local w=f:get_text_size();
            if (tonumber(w) or 0)>maxw and line~='' then out[#out+1]=line; line=word;
            else line=candidate; end
        end
        out[#out+1]=line;
    end
    return table.concat(out,'\n');
end
local fallback_key, fallback_ok;
local function native_font_panel(px,sw,sh,width,x,y,comic,scale)
    if fallback_failed then return false; end
    local key=table.concat({current.id,comic and previous and previous.id or 0,px,sw,sh,width,x,y,cfg.theme,cfg.opacity,cfg.speed,cfg.speed>0 and math.floor(elapsed(current.at)*cfg.speed) or 0},':');
    if key==fallback_key and fallback_font and fallback_ok then fallback_font.visible=true; return true; end
    local ok,err=pcall(function()
        if not fallback_font then
            local fonts=require('fonts');
            fallback_font=fonts.new({visible=false,can_focus=false,locked=true,lockedz=true,font_family='Arial',bold=true,font_height=math.floor(px),padding=0.15,auto_resize=true,color=0xFFF0E8D8,color_outline=0xFF101624,background={visible=true,can_focus=false,locked=true,lockedz=true,color=0xFF101624}});
        end
        local f=fallback_font; local t=themes[cfg.theme];
        local size=math.floor(px);
        local text=current.text;
        if cfg.speed>0 then text=reveal(text,math.floor(elapsed(current.at)*cfg.speed)); end
        local full=(current.name and current.name..'\n' or '')..text..(current.prompt and '\n>' or '');
        if current.demo and current.diagnostic then full=full..'\n[NATIVE FONT TEST]'; end
        if comic and previous and previous.name~=current.name and previous.id~=current.id then full=(previous.name and previous.name..'\n' or '')..previous.text..'\n\n'..full; end
        f.visible=false; f.color=argb(t.text); f.background.color=argb(t.bg,cfg.opacity);
        local w,h;
        f.font_height=size; f.text='Ag';
        local _,sampleh=f:get_text_size(); sampleh=tonumber(sampleh) or 0;
        if sampleh<=0 then error('Native font measurement returned zero height'); end;
        -- Some builds interpret font heights in different coordinate units.
        if sampleh>0 and sampleh<size*.65 then size=math.min(math.floor(180*scale),math.floor(size*size/sampleh)); end
        repeat
            f.font_height=size;
            f.text=wrap_for_font(f,full,math.max(100,width-70*scale));
            w,h=f:get_text_size(); w=tonumber(w) or width; h=tonumber(h) or size*4;
            if h<=y-48*scale and w<=width+20*scale or size<=18 then break; end
            size=math.max(18,math.floor(size*.87));
        until false;
        f.position_x=math.floor(math.max(12*scale,math.min(sw-w-40*scale,comic and x or (sw-w)/2)));
        f.position_y=math.floor(math.max(12*scale,y-h-32*scale));
        f.visible=true;
        font_report=string.format('Native Arial Bold: height setting %d, requested %.0f, measured block %.0fx%.0f, screen %.0fx%.0f.',size,px,w,h,sw,sh);
    end);
    if not ok then fallback_failed=true; native_error=tostring(err); hide_fallback(); font_report='Native font unavailable: '..native_error; return false; end
    fallback_key=key; fallback_ok=true; return true;
end
local function color(c, alpha) return {c[1],c[2],c[3],alpha or c[4] or 1}; end
local function text_wrapped(s)
    imgui.PushTextWrapPos(0);
    imgui.TextUnformatted(s);
    imgui.PopTextWrapPos();
end
local function panel(line, old)
    local t = themes[cfg.theme];
    if line.name then
        imgui.PushStyleColor(ImGuiCol_Text, color(t.names[line.side+1],old and .73 or 1));
        imgui.TextUnformatted(line.name);
        imgui.PopStyleColor();
        imgui.Separator();
    end
    imgui.PushStyleColor(ImGuiCol_Text, color(t.text,old and .72 or 1));
    local text = line.text;
    if not old and cfg.speed > 0 then text = reveal(text, math.floor(elapsed(line.at)*cfg.speed)); end
    text_wrapped(text);
    imgui.PopStyleColor();
    if not old and line.prompt then
        imgui.PushStyleColor(ImGuiCol_Text, color(t.edge,1));
        local arrow='>';
        local aw=imgui.CalcTextSize(arrow);
        if type(aw)~='number' then local ok,v=pcall(function() return aw.x or aw[1]; end); aw=ok and tonumber(v) or 16; end
        imgui.SetCursorPosX(math.max(imgui.GetCursorPosX(),imgui.GetWindowWidth()-24-aw));
        imgui.TextUnformatted(arrow);
        imgui.PopStyleColor();
    end
end
-- Direct-sized renderer: use the current ImGui binding in the actual dialogue window.
-- Do not probe a different window or reject the font based on a stale GetFontSize.
local direct_error;
local function text_measure(s)
    local a,b=imgui.CalcTextSize(s);
    if type(a)=='number' then return a,tonumber(b) or 0; end
    local ok,x,y=pcall(function() return a.x or a[1],a.y or a[2]; end);
    if ok then return tonumber(x) or 0,tonumber(y) or 0; end
    return 0,0;
end
local function draw_sized_dialogue(sw,sh,width,x,y,comic,scale)
    local t=themes[cfg.theme];
    local flags=bit.bor(ImGuiWindowFlags_NoTitleBar,ImGuiWindowFlags_NoResize,ImGuiWindowFlags_NoMove,
        ImGuiWindowFlags_NoSavedSettings,ImGuiWindowFlags_NoFocusOnAppearing,ImGuiWindowFlags_NoInputs,
        ImGuiWindowFlags_NoCollapse,ImGuiWindowFlags_NoScrollbar,ImGuiWindowFlags_NoBackground);
    -- Fixed full-screen canvas; no auto-size feedback loop or text clipping from old panel.
    imgui.SetNextWindowPos({0,0},ImGuiCond_Always);
    imgui.SetNextWindowSize({sw,sh},ImGuiCond_Always);
    imgui.PushStyleVar(ImGuiStyleVar_WindowPadding,{0,0});
    imgui.PushStyleVar(ImGuiStyleVar_WindowBorderSize,0);
    local began=imgui.Begin('##chronicle_direct_canvas',nil,flags);
    local pushed=false; local scale_style, old_main;
    local function restore_scale()
        if scale_style and old_main then pcall(function() scale_style.FontScaleMain=old_main; end); scale_style=nil; old_main=nil; end
    end
    local ok,err=pcall(function()
        if not began then return; end
        local draw=imgui.GetWindowDrawList();
        local font=imgui.GetFont();
        local base=math.max(1,tonumber(imgui.GetFontSize()) or 16);
        local pad=math.floor(28*scale);
        local maxw=width-pad*2;
        local has_old=comic and previous and previous.name~=current.name and previous.id~=current.id;
        local entries={};
        if has_old then entries[#entries+1]={line=previous,old=true}; end
        entries[#entries+1]={line=current,old=false};
        local requested=math.floor(cfg.font*scale+.5);
        local px=requested;
        local function measure(s,size)
            local w=text_measure(s);
            if w<=0 then w=#s*base*.62; end
            return w*size/base;
        end
        local function split_text(s,size)
            local lines={};
            for raw in (s..'\n'):gmatch('(.-)\n') do
                local line='';
                for word in raw:gmatch('%S+') do
                    local candidate=line=='' and word or line..' '..word;
                    if line~='' and measure(candidate,size)>maxw then lines[#lines+1]=line; line=word;
                    else line=candidate; end
                    -- Split exceptionally long tokens on UTF-8 character boundaries.
                    if measure(line,size)>maxw then
                        local rest=line; local part='';
                        for ch in rest:gmatch('[%z\1-\127\194-\244][\128-\191]*') do
                            if part~='' and measure(part..ch,size)>maxw then lines[#lines+1]=part; part=ch; else part=part..ch; end
                        end
                        line=part;
                    end
                end
                lines[#lines+1]=line;
            end
            return lines;
        end
        local rows,total;
        local function layout(size)
            local r={}; local h=pad*2;
            for _,entry in ipairs(entries) do
                if entry.line.name then
                    local nsize=math.floor(size*.76);
                    for _,line in ipairs(split_text(entry.line.name,nsize)) do r[#r+1]={text=line,size=nsize,step=nsize*1.20,col=t.names[entry.line.side+1]}; h=h+nsize*1.20; end
                    h=h+8*scale; r[#r+1]={step=8*scale,rule=true};
                end
                local full=entry.line.text;
                local showtext=full;
                if not entry.old and cfg.speed>0 then showtext=reveal(full,math.floor(elapsed(entry.line.at)*cfg.speed)); end
                local shown=split_text(showtext,size); local all=split_text(full,size);
                for i=1,#all do r[#r+1]={text=shown[i] or '',size=size,step=size*1.20,col=t.text,alpha=entry.old and .72 or 1}; h=h+size*1.20; end
                if entry.old then r[#r+1]={step=18*scale,rule=true}; h=h+18*scale; end
            end
            if current.prompt then h=h+size*.58; r[#r+1]={text='>',size=size*.55,step=size*.58,col=t.edge,right=true}; end
            return r,h;
        end
        repeat
            rows,total=layout(px);
            if total<=y-18*scale or px<=math.max(16,math.floor(18*scale)) then break; end
            px=math.max(math.max(16,math.floor(18*scale)),math.floor(px*.90));
        until false;
        local top=math.max(10*scale,y-total);
        local function u32(c,a) return imgui.GetColorU32({c[1],c[2],c[3],a or c[4] or 1}); end
        -- Test the explicit-size draw-list overload with transparent text before drawing.
        local function sized(s,size,tx,ty,col)
            draw:AddText(font,size,{tx,ty},col,s);
        end
        local mode='explicit-size draw list';
        local explicit=pcall(sized,'Ag',px,0,0,0);
        local function put(row,tx,ty)
            if explicit then sized(row.text,row.size,tx,ty,u32(row.col,row.alpha)); return; end
            -- Use exactly the PushFont path that Echo uses, in this real canvas.
            -- No size validation rejection; on modern clients compensate for DPI/style scaling.
            local function push(size)
                local good=pcall(imgui.PushFont,font,size);
                if not good then error('PushFont(font,size) not supported'); end
                pushed=true;
                local got=tonumber(imgui.GetFontSize()) or 0;
                if got>0 and math.abs(got-size)>size*.12 then
                    imgui.PopFont(); pushed=false;
                    local corrected=size*size/got;
                    imgui.PushFont(font,corrected); pushed=true;
                end
                return tonumber(imgui.GetFontSize()) or 0;
            end
            local got=push(row.size);
            if got<row.size*.70 then
                imgui.PopFont(); pushed=false;
                -- Modern ImGui's style scaling is the alternative when the binding ignores size.
                local style=imgui.GetStyle and imgui.GetStyle();
                local main=style and tonumber(style.FontScaleMain);
                if main and main>0 and got>0 then
                    scale_style=style; old_main=main;
                    style.FontScaleMain=main*row.size/got;
                    imgui.PushFont(font,row.size); pushed=true;
                    got=tonumber(imgui.GetFontSize()) or 0;
                end
                if got<row.size*.70 or got>row.size*1.4 then error(string.format('Requested %.0f but returned %.0f',row.size,got)); end
            end
            draw:AddText({tx,ty},u32(row.col,row.alpha),row.text);
            restore_scale(); imgui.PopFont(); pushed=false;
            mode=string.format('PushFont draw list (%.0fpx actual for %.0fpx row)',got,row.size);
        end
        draw:AddRectFilled({x,top},{x+width,math.min(sh-8,y)},u32(t.edge),6*scale);
        draw:AddRectFilled({x+3*scale,top+3*scale},{x+width-3*scale,math.min(sh-8,y)-3*scale},u32(t.bg,cfg.opacity),4*scale);
        local yy=top+pad;
        for _,r in ipairs(rows) do
            if r.rule then draw:AddRectFilled({x+pad,yy+2*scale},{x+width-pad,yy+4*scale},u32(t.edge,.60));
            elseif r.text~='' then local tx=r.right and x+width-pad-measure(r.text,r.size) or x+pad; put(r,tx,yy); end
            yy=yy+r.step;
        end
        font_report=string.format('Direct: %s; requested %dpx; fitted %dpx; base %.0fpx; screen %.0fx%.0f.',mode,requested,px,base,sw,sh);
        if current.demo and current.diagnostic then
            -- Put the diagnostic on screen as well, so Echo cannot hide it.
            local txt=string.format('Chronicle 0.6.0 | requested %d | fitted %d | base %.0f | %s',requested,px,base,explicit and 'direct' or 'push');
            draw:AddRectFilled({12,12},{sw-12,52*scale},u32(t.bg,1));
            put({text=txt,size=math.floor(24*scale),col=t.text},20,16);
        end
    end);
    restore_scale();
    if pushed then pcall(imgui.PopFont); end
    imgui.End(); imgui.PopStyleVar(2);
    if not ok then direct_error=tostring(err); return false; end
    return began;
end
local story_error, pixel_error; local last_story_good=false; local story_route;
local last_logged_report;
local function diagnostic_log(report)
    if last_logged_report==report then return end
    last_logged_report=report;
    pcall(function()
        local f=assert(io.open(addon.path..'\\Chronicle-Renderer.log','w'));
        f:write('Chronicle '..addon.version..'\nLoaded from: '..tostring(addon.path)..'\nConfigured renderer: '..tostring(cfg.renderer)..'\n'..tostring(report)..'\n'); f:close();
    end);
end
local function draw_dialogue(shop_dialogue)
    if not current then hide_fallback(); return; end
    local screen=imgui.GetIO().DisplaySize;
    local sw,sh=screen.x,screen.y;
    if sw<100 or sh<100 then return; end
    local scale=clamp(math.min(sh/1080,sw/1920),.35,2.0);
    local comic=cfg.layout=='comic'; local t=themes[cfg.theme];
    local compact=cfg.layout=='compact' or (cfg.layout=='auto' and not current.prompt and status()~=4);
    local width=math.floor(sw*cfg.width*(comic and .83 or (compact and .72 or 1)));
    local x=comic and (current.side==0 and sw*.06 or sw*.94-width) or (sw-width)/2;
    local y=sh*(1-cfg.bottom);
    -- Shop choices occupy the lower screen. Render dialogue above them without taking input.
    if shop_dialogue then
        comic=false; compact=true;
        width=math.floor(sw*.66); x=(sw-width)/2; y=sh*.43;
    end
    if cfg.renderer=='story' or cfg.renderer=='pixels' then
        hide_fallback(); last_story_good=false;
        if story then
            local args={sw=sw,sh=sh,width=width,x=x,y=y,theme=t,opacity=cfg.opacity,px=math.max(16,cfg.font*scale*(compact and .83 or 1)),current=current,compact=compact,
                old=comic and previous and previous.id~=current.id and previous.name~=current.name and previous or nil,
                revealcount=cfg.speed>0 and math.floor(elapsed(current.at)*cfg.speed) or nil,diagnostic=current.demo and current.diagnostic};
            local function attempt(pixels)
                local ok,a,b=pcall(story.draw,args,pixels);
                if ok and a then font_report=b; last_story_good=true; story_route=pixels and 'pixels' or 'widgets'; diagnostic_log(b..(pixel_error and (" | GDI failure: "..pixel_error) or "")..(story_error and (" | Widget failure: "..story_error) or "")); return true end
                if pixels then pixel_error=tostring(ok and b or a) else story_error=tostring(ok and b or a) end
                return false;
            end
            -- Do not silently treat an unscaled default-size draw-list call as success.
            if cfg.renderer=='story' and not story_error and attempt(false) then return true end
            if not pixel_error and attempt(true) then return true end
            if cfg.renderer=='pixels' and not story_error and attempt(false) then return true end
        end
        -- Fail open: never hide native dialogue when the TV renderer cannot run.
        if not story_error then story_error=story_load_error or 'TV renderer unavailable' end
        font_report='TV renderer unavailable: '..tostring(story_error)..' | pixel fallback: '..tostring(pixel_error or 'not available');
        if last_logged_report~=font_report then say(font_report) end
        diagnostic_log(font_report);
        -- Do not substitute a tiny legacy overlay and call it a successful render.
        return false;
    end
    if cfg.renderer=='direct' and not direct_error then
        hide_fallback();
        if draw_sized_dialogue(sw,sh,width,x,y,comic,scale) then return true; end
    end
    if cfg.renderer~='imgui' and native_font_panel(cfg.font*scale,sw,sh,width,x,y,comic,scale) then return true; end
    hide_fallback();
    -- Last-resort dialogue renderer: keep the text available even if scaling fails.
    local flags=bit.bor(ImGuiWindowFlags_NoTitleBar,ImGuiWindowFlags_NoResize,ImGuiWindowFlags_NoMove,
        ImGuiWindowFlags_NoSavedSettings,ImGuiWindowFlags_NoFocusOnAppearing,ImGuiWindowFlags_NoInputs,
        ImGuiWindowFlags_AlwaysAutoResize,ImGuiWindowFlags_NoCollapse,ImGuiWindowFlags_NoScrollbar);
    imgui.SetNextWindowPos({x,y},ImGuiCond_Always,{0,1}); imgui.SetNextWindowSize({width,0},ImGuiCond_Always);
    imgui.PushStyleVar(ImGuiStyleVar_WindowPadding,{30*scale,22*scale});
    imgui.PushStyleVar(ImGuiStyleVar_WindowRounding,6*scale); imgui.PushStyleVar(ImGuiStyleVar_WindowBorderSize,3*scale);
    imgui.PushStyleColor(ImGuiCol_WindowBg,color(t.bg,cfg.opacity)); imgui.PushStyleColor(ImGuiCol_Border,t.edge);
    local began=imgui.Begin('##chronicle_dialogue',nil,flags);
    if began then
        local pushed=pcall(imgui.PushFont,imgui.GetFont(),cfg.font*scale);
        local actual=actual_size();
        if comic and previous and previous.name~=current.name and previous.id~=current.id then panel(previous,true); imgui.Separator(); end
        panel(current,false);
        if pushed then imgui.PopFont(); end
        font_report=string.format('Legacy ImGui: %.0fpx reported, %.0fpx requested.',actual,cfg.font*scale);
        if current.demo and current.diagnostic then imgui.TextUnformatted(font_report..' | '..(direct_error or native_error or '')); end
    end
    imgui.End(); imgui.PopStyleColor(2); imgui.PopStyleVar(3);
    return began;
end
local function draw_history()
    if not history_open[1] then return; end
    imgui.SetNextWindowSize({760,480},ImGuiCond_FirstUseEver);
    if imgui.Begin('Chronicle - dialogue history',history_open) then
        imgui.TextUnformatted('Session history | last 250 lines');
        if imgui.Button('Clear history') then history = {}; end
        imgui.SameLine();
        if imgui.Button('Close') then history_open[1] = false; end
        imgui.Separator();
        -- Newest first; standard ImGui window scrolling, no child API dependency.
        for i=#history,1,-1 do
            local h=history[i];
            imgui.PushStyleColor(ImGuiCol_Text,themes[cfg.theme].names[h.side+1]);
            imgui.TextUnformatted(h.time..'  '..(h.name or 'Narration')); imgui.PopStyleColor();
            text_wrapped(h.text); imgui.Separator();
        end
    end
    imgui.End();
end
local function draw_options()
    if not options_open[1] then return; end
    imgui.SetNextWindowSize({440,420},ImGuiCond_FirstUseEver);
    if imgui.Begin('XI: Chronicle - settings',options_open) then
        imgui.TextUnformatted('Classic story dialogue');
        if imgui.Button(cfg.enabled and 'Enabled' or 'Disabled') then cfg.enabled=not cfg.enabled; close(true); save(); end
        imgui.SameLine(); if imgui.Button('Preview') then
            show({name='Lion',text='The road ahead is ours to discover.',prompt=true},true);
        end
        imgui.Separator();
        if imgui.Button('Classic') then cfg.layout='classic'; save(); end
        imgui.SameLine(); if imgui.Button('Comic') then cfg.layout='comic'; save(); end
        imgui.SameLine(); if imgui.Button('Compact') then cfg.layout='compact'; save(); end
        imgui.SameLine(); if imgui.Button('Auto') then cfg.layout='auto'; save(); end
        imgui.TextUnformatted('Layout: '..cfg.layout);
        imgui.TextUnformatted('Auto: compact NPC lines; full story for events/prompts.');
        for i,name in ipairs({'sovereign','midnight','dusk','slate'}) do
            if i>1 then imgui.SameLine(); end
            if imgui.Button(name) then cfg.theme=name; save(); end
        end
        local function adjust(label,key,step,fmt)
            imgui.TextUnformatted(label..': '..string.format(fmt,cfg[key]));
            imgui.SameLine(); if imgui.Button('-##'..key) then cfg[key]=cfg[key]-step; save(); end
            imgui.SameLine(); if imgui.Button('+##'..key) then cfg[key]=cfg[key]+step; save(); end
        end
        imgui.TextUnformatted('TV text size (1080p reference)');
        for i,preset in ipairs({{'Small text',36},{'Balanced',41},{'Theater',60}}) do
            if i>1 then imgui.SameLine(); end
            if imgui.Button(preset[1]) then cfg.font=preset[2]; save(); end
        end
        if imgui.Button('Measured text (alternate)') then cfg.renderer='story'; story_error=nil; pixel_error=nil; save(); end
        imgui.SameLine(); if imgui.Button('Independent pixels') then cfg.renderer='pixels'; story_error=nil; pixel_error=nil; save(); end
        adjust('Font','font',2,'%.0f'); adjust('Width','width',.05,'%.2f');
        adjust('Bottom margin','bottom',.05,'%.2f'); adjust('Opacity','opacity',.05,'%.2f');
        adjust('Timed dialogue seconds','delay',2,'%.0f'); adjust('Reveal chars/sec','speed',10,'%.0f');
        if imgui.Button(cfg.npcquiet and 'Quiet NPC log: ON' or 'Quiet NPC log: OFF') then cfg.npcquiet=not cfg.npcquiet; save(); end
        if imgui.Button(cfg.cinematic and 'Cinematic UI: ON' or 'Cinematic UI: OFF') then cfg.cinematic=not cfg.cinematic; restore_native(); save(); end
        if imgui.Button(cfg.lore_enabled~=false and 'Lore discoveries: ON' or 'Lore discoveries: OFF') then cfg.lore_enabled=not (cfg.lore_enabled~=false); if lore then lore:resetZone() end; save(); end
        if imgui.Button('History') then history_open[1]=true; end
        imgui.SameLine(); if imgui.Button('Close settings') then options_open[1]=false; end
    end
    imgui.End();
end
ashita.events.register('load','chronicle_load',function()
    cfg=settings.load(defaults); normalize();
    init_native();
    load_dialogue_font();
    if story then local ok,err=pcall(story.init,imgui,bit); if not ok then story_load_error=tostring(err); story=nil end end
    settings.register('settings','chronicle_settings',function(s) if s then cfg=s; normalize(); renderer_ready=false; story_error=nil; pixel_error=nil; end end);
    say('Loaded v0.7.15 Lorekeeper | '..tostring(addon.path)..' | renderer '..cfg.renderer..' | /chronicle test');
    diagnostic_log('Loaded; no dialogue rendered yet.');
    if native.disabled then say('Native UI signatures unavailable; cinematic hiding disabled.'); end
end);
ashita.events.register('unload','chronicle_unload',function() restore_native(); release_fallback(); if story then pcall(story.release) end; settings.save(); end);
ashita.events.register('text_in','chronicle_text',function(e)
    if not cfg.enabled then return; end
    local rawStory=type(e.message)=='string' and e.message:gsub('[\030\031].',''):gsub('%z+$',''):match('^%[XICSTORY%]%s*(.+)');
    if rawStory and not e.injected then
        local line=parse(rawStory); if line then line.name=line.name or 'Coliseum Herald'; line.no_hide=true; show(line,false); restore_native(); e.blocked=true; return end
    end
    local mode=bit.band(tonumber(e.mode) or 0,255);
    local st=status();
    local line, auto=parse(e.message);
    if not line then if auto and mode==150 and not e.injected then close(false); end; return; end
    local matched=target_matches(line.name);
    local accepted=npc_mode(mode,line.name,st,matched,e.injected);
    if not accepted then return; end
    if not matched and ((not cfg.combat and st==1) or (mode==151 and not cfg.systems)) then return; end
    -- Preserve recent named context for plain, unnamed NPC continuation lines.
    local continuation=not line.name and not e.injected and mode==150 and current and not current.demo
        and current.name~=nil and target_matches(current.name) and elapsed(current.at)<20;
    if continuation then
        local t=line.text:lower();
        if t:match('^you obtain ') or t:match('^you receive ') or t:match('^you have received ')
            or t:match("^you've received ") or t:match('^you are now taking part in ') then continuation=false; end
    end
    if debug_mode then say('mode '..mode..' / '..(line.name or 'narration')); end
    -- Mode 142 is already recognized by Voices. Display it without any new native UI hiding or blocking.
    if mode==142 then line.no_hide=true; end
    if lore and cfg.lore_enabled~=false and not e.injected and line.name and (matched or (st==4 and lore:knownPerson(line.name))) then
        local id,z=loreIdentity(); if id and z then lore:bind(id,cfg); lore:encounter(line.name,z,cfg,save); lore:context(line.text) end
    end
    line.live_npc=matched;
    show(line,false);
    if mode==142 then restore_native(); return; end
    -- Only suppress text already admitted to Chronicle; never suppress prompt/control frames.
    -- Color tags, line breaks and trailing NUL are formatting, not interactive controls.
    local raw=e.message:gsub('[\030\031].',''):gsub('%z+$',''):gsub('[\007\010\013]','');
    local plain=not raw:find('[%z\001-\031\127]');
    local safe_mode=matched or (not e.injected and (mode==144 or mode==150 or mode==152));
    local safe_state=st==0;
    if st==4 then
        -- Only plain dialogue in a known menu-free event; fail open if memory lookup fails.
        local _, menu=native_state(); safe_state=menu=='';
    end
    if cfg.npcquiet and renderer_ready and not e.blocked and safe_mode and safe_state
        and (line.name or continuation) and not line.prompt and not auto and plain
        and not options_open[1] and not history_open[1] then
        e.blocked=true;
    end
end);
ashita.events.register('packet_in','chronicle_zone',function(e)
    if e.id==0x00A or e.id==0x00B then close(true); last=nil; if lore then lore:resetZone() end;
    elseif e.id==0x052 then close(true); last=nil; end
end);
local function merchant_context(menu)
    local id=(menu or ''):lower():match('(%S+)%s*$') or '';
    return id:find('shop',1,true)~=nil or id=='query' or id=='guildsho' or id=='money' or id=='moneyctr';
end
local function dismiss(e, cancel)
    if not e.blocked and not e.injected and current then
        -- Restore before the game's normal confirm/cancel handler. No simulated input.
        restore_native(); current.no_hide=true;
        local _, menu=native_state(); local id=menu and menu:lower():match('(%S+)%s*$');
        local merchant=merchant_context(menu);
        if cfg.dismiss and (cancel or (not merchant and not (current.name and (current.live_npc or status()==4)))) then close(false); end
    end
end
ashita.events.register('key_data','chronicle_key',function(e)
    if e.down then local actions={[0x01]='back',[0x1C]='confirm',[0x9C]='confirm',[0xCB]='left',[0xCD]='right',[0xC8]='up',[0xD0]='down'}; if actions[e.key] and loreInput(e,actions[e.key]) then return end end
    if e.down and (e.key==0x01 or e.key==0x1C or e.key==0x9C or e.key==0x35) then dismiss(e,e.key==0x01); end
end);
ashita.events.register('xinput_button','chronicle_xinput',function(e)
    local key='x:'..tostring(e.button); if e.state==0 and loreCaptured[key] then loreCaptured[key]=nil; e.blocked=true; return end
    if e.state==1 then local a={[0]='up',[1]='down',[2]='left',[3]='right',[8]='left',[9]='right',[12]='confirm',[13]='back'}; if loreCaptured[key] then e.blocked=true; return end; if a[e.button] and loreInput(e,a[e.button]) then loreCaptured[key]=true; return end; if lore and lore.archive and not focus.other('lore') then loreCaptured[key]=true; e.blocked=true; return end end
    if e.state==1 and (e.button==12 or e.button==13) then dismiss(e,e.button==13); end
end);
ashita.events.register('dinput_button','chronicle_dinput',function(e)
    if e.button==32 then
        local a=({[0]='up',[9000]='right',[18000]='down',[27000]='left'})[e.state]
        if not a then if loreCaptured.pov then e.blocked=true end; loreCaptured.pov=nil; lorePov=nil; return end
        if a~=lorePov and loreInput(e,a) then loreCaptured.pov=true end
        lorePov=a; if loreCaptured.pov then e.blocked=true end; return
    end
    local key='d:'..tostring(e.button); if e.state~=128 and loreCaptured[key] then loreCaptured[key]=nil; e.blocked=true; return end
    if e.state==128 then if loreCaptured[key] then e.blocked=true; return end; local a=({[49]='confirm',[50]='back',[52]='left',[53]='right'})[e.button]; if a and loreInput(e,a) then loreCaptured[key]=true; return end; if lore and lore.archive and not focus.other('lore') then loreCaptured[key]=true; e.blocked=true; return end; if e.button==49 or e.button==50 then dismiss(e,e.button==50) end end
end);

ashita.events.register('d3d_present','chronicle_render',function()
    local st=status();
    local menu;
    if current and not current.demo then local _, name=native_state(); menu=name; end
    local id=(menu or ''):lower():match('(%S+)%s*$') or '';
    local merchant=merchant_context(menu);
    local choice = merchant or id=='subwindo' or id=='comyn' or id=='yesno' or id=='evitem' or id=='evitem01';
    -- Only show the greeting at the Buy/Sell prompt. Never cover a live item list.
    local greeting=id=='shopmain' and current and current.name and not current.demo
        and not current.shop_transaction_seen
    if current and merchant and id~="shopmain" then current.shop_transaction_seen=true; end
    local transaction = (merchant and not greeting) or id=='delivery' or id=='stringdl' or id=='post' or id=='post1' or id=='post2' or id=='mogpost' or id=='inventor' or id=='bank' or id=='trade' or id=='handover' or id=='iteminfo' or id=='itemctrl' or id=='menuwind' or id:match('^auc')~=nil or id=='shopbuy' or id=='shopsell';
    local shop_dialogue=current and not current.demo and current.name and not transaction and choice;
    local live_dialogue=current and not current.demo and current.name and current.live_npc and target_matches(current.name) and (st==4 or current.prompt);
    if player_event and st~=4 and current and not current.demo and not shop_dialogue and not live_dialogue then close(true); last=nil; end
    player_event=(st==4);
    if current and not shop_dialogue and not live_dialogue and (not current.prompt or st~=4 or current.demo) and elapsed(current.at)>(current.demo and math.max(30,cfg.delay) or cfg.delay) then close(false); end
    local choosing=choice or transaction or shop_dialogue;
    if choosing and current then current.no_hide=true; restore_native(); end
    local ok,err=pcall(function()
        if cfg.enabled and (not choosing or (shop_dialogue and not transaction)) then local drawn=draw_dialogue(shop_dialogue); if current then renderer_ready=(drawn==true); end else renderer_ready=false; hide_fallback(); restore_native(); end
        if lore and cfg.enabled then
            local id,z=loreIdentity(); lore:tick(clock(),id,z,loreSafe(st),cfg,save,drawLore,loreVoice); if not lore.archive then focus.release('lore') elseif not focus.hold('lore') then lore:closeArchive() end
        elseif lore then lore:resetZone() end
        draw_history(); draw_options();
    end);
    if not ok then renderer_ready=false; hide_fallback(); restore_native(); if not story_error then story_error=tostring(err); say('Render failed; native dialogue retained. '..story_error) end; diagnostic_log('Render failed: '..tostring(err)); return; end
    -- Hide only after rendering succeeds. Menus and all non-dialogue states restore it.
    if (cfg.renderer=='story' or cfg.renderer=='pixels') then
        if renderer_ready and last_story_good and not choosing then update_native(st) else restore_native() end
    elseif choosing or fallback_failed or direct_error or not renderer_ready then restore_native(); else update_native(st); end;
end);
ashita.events.register('command','chronicle_command',function(e)
    local a=e.command:args();
    if #a==0 or (a[1]:lower()~='/chronicle' and a[1]:lower()~='/chr') then return; end
    e.blocked=true;
    local cmd=(a[2] or 'settings'):lower(); local arg=(a[3] or ''):lower();
    if cmd=='lore' then
        if not lore then say('Lorekeeper files are missing.'); return end
        if arg=='on' or arg=='off' then cfg.lore_enabled=arg=='on'; lore:resetZone(); save(); say('Lore discoveries '..arg); return end
        if arg=='voice' then local v=(a[4] or ''):lower(); if v=='on' or v=='off' then cfg.lore_voice=v=='on'; save(); say('Lore narration '..v..''); end; return end
        if arg=='archivevoice' then local v=(a[4] or ''):lower(); if v=='on' or v=='off' then cfg.lore_archive_voice=v=='on'; save(); say('Archive narration '..v); if v=='off' then AshitaCore:GetChatManager():QueueCommand(-1,'/xiv stop') end end; return end
        if arg=='close' then if lore.archive and lore.page=='detail' and cfg.lore_archive_voice~=false then AshitaCore:GetChatManager():QueueCommand(-1,'/xiv stop') end; lore:closeArchive(); focus.release('lore'); return end
        if arg=='source' then local v=lore:selectedEntry(); if v then say(v.title..' | '..v.source) end; return end
        if arg=='archive' or arg=='compendium' or arg=='' then
            local id,z=loreIdentity(); if not id then say('Log in before opening lore.'); return end
            if not focus.hold('lore') then say('Close the other custom menu first.'); return end; lore:bind(id,cfg); lore:openArchive(); say('Lore Compendium opened (wait until safe if another menu is active).'); return
        end
        say('/chronicle lore compendium | archive | close | on | off | source | voice on/off | archivevoice on/off'); return
    elseif cmd=='settings' then options_open[1]=not options_open[1]; restore_native(); return;
    elseif cmd=='history' then history_open[1]=not history_open[1]; restore_native(); return;
    elseif cmd=='clear' then history={}; close(true); last=nil; say('History cleared.'); return;
    elseif cmd=='hide' then close(true); return;
    elseif cmd=='test' or cmd=='verify' then
        if cmd=='verify' then cfg.renderer='pixels'; cfg.font=41; cfg.width=.88; cfg.bottom=.12; cfg.theme='sovereign'; cfg.layout='classic'; cfg.theater_revision=703; story_error=nil; pixel_error=nil; story.retry(); renderer_ready=false; last_logged_report=nil; save(); arg='size'; say('VERIFY 0.7.15: '..tostring(addon.path)); end
        cfg.enabled=true;
        if arg=='comic' or arg=='compact' or arg=='classic' or arg=='auto' then cfg.layout=arg; end
        close(true); last=nil;
        show({name='Zeid',text='There is more to this world than what lies before your eyes. The road ahead will take us beyond the mountains, to places few have ever seen.',prompt=true},true);
        if cfg.layout=='comic' then show({name='Lion',text='Then let us see where this journey takes us.',prompt=true},true); end
        if arg=='size' then current.text='CHRONICLE 0.7.15. Gilded story dialogue. The same working renderer, with refined proportions.'; current.diagnostic=true; end
        return;
    elseif cmd=='renderer' and (arg=='native' or arg=='imgui' or arg=='direct' or arg=='story' or arg=='pixels') then cfg.renderer=arg; story.retry(); renderer_ready=false; fallback_failed=false; direct_error=nil; native_error=nil; fallback_key=nil; story_error=nil; pixel_error=nil; hide_fallback();
    elseif cmd=='fontinfo' then say(font_report..(direct_error and (' | direct error: '..direct_error) or '')..(native_error and (' | native error: '..native_error) or '')..(story_error and (' | story error: '..story_error) or '')..(pixel_error and (' | pixel error: '..pixel_error) or '')); return;
    elseif cmd=='debug' then debug_mode=not debug_mode; say('Debug '..tostring(debug_mode)); return;
    elseif cmd=='on' or cmd=='off' then cfg.enabled=cmd=='on'; if not cfg.enabled then close(true); end;
    elseif cmd=='classic' or cmd=='comic' or cmd=='compact' or cmd=='auto' then cfg.layout=cmd;
    elseif cmd=='theme' and themes[arg] then cfg.theme=arg;
    elseif (cmd=='font' or cmd=='width' or cmd=='bottom' or cmd=='opacity' or cmd=='delay' or cmd=='speed') and tonumber(arg) then cfg[cmd]=tonumber(arg);
    elseif (cmd=='systems' or cmd=='extra' or cmd=='combat' or cmd=='dismiss') and (arg=='on' or arg=='off') then cfg[cmd]=arg=='on';
    elseif cmd=='npcquiet' and (arg=='on' or arg=='off') then cfg.npcquiet=arg=='on';
    elseif cmd=='cinematic' and (arg=='on' or arg=='off') then cfg.cinematic=arg=='on'; restore_native();
    elseif cmd=='reset' then local discovered,visits,people,notified=cfg.lore_seen,cfg.lore_visits,cfg.lore_people,cfg.lore_notified_zones; settings.reset(); cfg=settings.load(defaults); cfg.lore_seen=discovered or ''; cfg.lore_visits=visits or ''; cfg.lore_people=people or ''; cfg.lore_notified_zones=notified or ''; migrate_theater(); close(true);
    else say('Commands: verify, settings, test [comic/compact/classic/auto/size], classic, comic, compact, auto, history, hide, on/off, theme sovereign/midnight/dusk/slate, font 18-180, width .40-.94, bottom .02-.65, opacity .5-1, delay 3-60, speed 0-150, fontinfo, renderer story/pixels/direct/native/imgui, extra/systems/combat/dismiss/cinematic/npcquiet on/off, reset.'); return; end
    save(); say('Saved: '..cmd..(arg~='' and ' '..arg or ''));
end);
