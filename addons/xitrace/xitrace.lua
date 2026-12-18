-- XI: Trace - passive incoming text diagnostics for Echo. No filtering or UI.
addon.name = 'xitrace';
addon.author = 'Matt and Asher';
addon.version = '0.1.3';
addon.desc = 'Records targeted chat leakage to a diagnostic file.';

local path = addon.path .. 'XI-Trace.log';
-- addon.path normally has a trailing slash; tolerate either form.
if not addon.path:match('[\\/]$') then path = addon.path .. '/XI-Trace.log' end
local file, size = nil, 0;
local limit = 8 * 1024 * 1024;
local sequence = 0;
local last_flush = 0;
local damage_sample={};
local chains = {'light','darkness','gravitation','fragmentation','distortion','fusion','compression','liquefaction','induration','reverberation','transfixion','scission','detonation','impaction','radiance','umbra','cosmic elucidation'};
local function close_file()
    if file then pcall(function() file:close() end); file=nil end
end
local function open_file()
    file=io.open(path,'ab');
    if not file then return false end
    file:setvbuf('full', 16384);
    size=file:seek('end') or 0;
    return true;
end
local function write_line(s)
    if not file then return end
    if size+#s+1>limit then
        close_file();
        os.remove(path..'.previous');
        if not os.rename(path,path..'.previous') then return end
        if not open_file() then return end
    end
    local ok=file:write(s,'\n');
    if not ok then close_file(); return end
    size=size+#s+1;

end
local function escape(s)
    if type(s)~='string' then return '<unavailable>' end
    return (s:gsub('[\\%z\001-\031\127-\255]',function(c) return ('\\x%02X'):format(c:byte()) end));
end
local function plain(s)
    if type(s)~='string' then return '' end
    return (s:gsub('[\030\031\127].',''):gsub('[%z\001-\031\127-\255]',' '):gsub('%s+',' '):lower());
end
local function player_channel(m)
    m=(tonumber(m) or -1)%256;
    return m>=1 and m<=15 or m>=210 and m<=214;
end
-- Categories collected from Matt's screenshots. Match observations, not
-- presumed message modes; this addon NEVER changes an event.
local function detect(s)
    if s:find('skillchain',1,true) or s:find('skill chain',1,true) then return 'chain' end
    if s:find('interrupt',1,true) and (s:find('spell',1,true) or s:find('casting',1,true)) then return 'interrupt' end
    local trimmed=s:match('^%s*(.-)%s*$');
    if trimmed:match('^you throw away ') or trimmed:match('^you do not meet the requirements to obtain ')
        or trimmed:match(' lost[%.!]$') then return 'inventory' end
    if s:find('experience point',1,true) or s:find('limit point',1,true) or s:find('attains level',1,true)
        or s:find('reaches level',1,true) or s:find('levels up',1,true) or s:find(' learns ',1,true)
        or s:find('you learn ',1,true) then return 'progress' end
    if s:find(' was defeated by ',1,true) then return 'defeat' end
    for _,name in ipairs(chains) do
        if trimmed==name or trimmed==name..'.' or trimmed==name..'!' then return 'chain' end
    end
    if s:find('shadow',1,true) and (s:find('absorbs',1,true) or s:find('disappears',1,true) or s:find('absorb',1,true)) then return 'shadow' end
    if s:find('attack is countered',1,true) or s:find('parries',1,true) then return 'reaction' end
    if s:match(' evades[%.!]?$') or s:match(' evades ') or s:match(' is asleep[%.!]?$')
        or s:match(' falls asleep[%.!]?$') or s:find('no effect',1,true) then return 'status' end
    if s:find('wears off',1,true) or s:find('is no longer ',1,true) or s:find('afflicted with',1,true)
        or s:find('gains the effect of',1,true) or s:find('receives the effect of',1,true)
        or s:find('additional effect:',1,true) then return 'status' end
    if s:find('starts casting ',1,true) or s:find('begins casting ',1,true) or s:find(' casts ',1,true)
        or s:find(' readies ',1,true) or s:find(' uses ',1,true) then
        if not s:find('points of damage',1,true) and not s:find('point of damage',1,true) then return 'action' end
    end
    if trimmed:match('^you sell ') or trimmed:match('^you sold ') or trimmed:match('^you buy ')
        or trimmed:match('^you bought ') or s:find('auction house',1,true) or s:find('successful sale',1,true)
        or trimmed:match('^you purchase') or trimmed:match('^you paid ') or trimmed:match('^you pay ') then return 'shop' end
    if s:find('page exp for your squad',1,true) then return 'squad-reward' end
    if s:find('systemmessage',1,true) or s:find('camp set here',1,true) or s:find('camp lifted',1,true)
        or s:find('your squad',1,true) or s:find('your puller',1,true) or s:find('pulls paused',1,true)
        or s:find('pulls resume',1,true) or s:find(' pulls. monsters level',1,true)
        or s:find('squad mates',1,true) or s:find('already with you',1,true) or s:find('comes back at level',1,true)
        or s:find('[followme]',1,true) or s:find('target level range',1,true) then return 'squad' end
    if s:find('falls to the ground',1,true) or s:find(' defeats ',1,true) or trimmed:match('^you defeat ') then return 'defeat' end
    if s:find('time left:',1,true) then return 'timer' end
    if s:find('regional influence:',1,true) or trimmed:match("^san d'oria%s*%-%s*%a+")
        or trimmed:match('^bastok%s*%-%s*%a+') or trimmed:match('^windurst%s*%-%s*%a+') then return 'region' end
    if trimmed:match('^[=%- ]*area%s*:') or trimmed:match('^[=%- ]*zone%s*:') then return 'zone' end
    if s:find('you obtain ',1,true) or s:find('you receive ',1,true) or s:find(' obtains ',1,true)
        or s:find('quiver',1,true) or s:find('tetra master:',1,true) or s:find('obtain this item?',1,true)
        or s:find('casket',1,true) then return 'item' end
    if s:find('points of damage',1,true) or s:find('point of damage',1,true) or s:find(' takes ',1,true) and s:find('damage',1,true) then return 'damage' end
end
local function player_status()
    local ok,p=pcall(function() return GetPlayerEntity() end);
    if ok and p then local ok2,v=pcall(function() return p.Status end); if ok2 then return tostring(v) end end
    return '?';
end
local function on_text(e)
    if not file then return end
    local a,b=e.message,e.message_modified;
    if type(a)~='string' and type(b)~='string' then return end
    -- Skip ordinary player conversation channels; do not collect private chat.
    if player_channel(e.mode) or player_channel(e.mode_modified) then return end
    -- Internal panel transport is not gameplay chat.
    if (type(a)=='string' and a:find('squadpanel:',1,true)) or (type(b)=='string' and b:find('squadpanel:',1,true)) then return end
    local p=plain(a);
    local q=(a==b) and p or plain(b);
    local kind=detect(p) or detect(q);
    if not kind then return end
    -- Limit already-filtered routine damage to one sample per mode per minute.
    -- All unblocked damage and every other targeted category are retained.
    if kind=='damage' and e.blocked==true then
        local m=(tonumber(e.mode) or -1)%256; local t=os.time();
        if damage_sample[m] and t-damage_sample[m]<60 then return end
        damage_sample[m]=t;
    end
    sequence=sequence+1;
    write_line(('%s #%d %s mode=%s mode_low=%s modified_mode=%s blocked_at_callback=%s injected=%s player_status=%s original=%s modified=%s'):format(
        os.date('%Y-%m-%d %H:%M:%S'),sequence,kind,tostring(e.mode),tostring((tonumber(e.mode) or -1)%256),tostring(e.mode_modified),tostring(e.blocked),tostring(e.injected),player_status(),escape(a),escape(b)));
end
ashita.events.register('load','xitrace_load',function()
    pcall(function() if open_file() then write_line('=== XI: Trace 0.1.3 loaded '..os.date('%Y-%m-%d %H:%M:%S')..' ===') end end);
end);
ashita.events.register('text_in','xitrace_text',function(e)
    local ok=pcall(on_text,e); if not ok then close_file() end
end);
ashita.events.register('d3d_present','xitrace_flush',function()
    if not file then return end
    local now=os.time();
    if now-last_flush>=3 then
        last_flush=now;
        local ok,result=pcall(function() return file:flush() end);
        if not ok or not result then close_file() end
    end
end);
ashita.events.register('unload','xitrace_unload',function()
    pcall(function() write_line('=== XI: Trace unloaded ===') end); close_file();
end);
