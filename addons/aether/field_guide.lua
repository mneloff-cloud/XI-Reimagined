-- Optional read-only browser for the locally installed ThornyFFXI/mobdb zone data.
-- No mobdb code, assets, or database are bundled. Only normal Lua table files are accepted.
local M={}
function M.load(root,zone)
    if type(zone)~='number' or zone<1 or zone>65535 or zone%1~=0 then return nil,'Zone not available' end
    local file=io.open(root..'/addons/mobdb/data/'..zone..'.lua','rb')
    if not file then return nil,'MobDB zone data is not installed' end
    local src=file:read(4*1024*1024+1); file:close()
    if not src or #src>4*1024*1024 or src:byte(1)==27 then return nil,'Unsupported data file' end
    local chunk,err=loadstring(src,'MobDB local zone data'); if not chunk then return nil,'Unreadable MobDB data' end
    setfenv(chunk,{}) -- data tables only; no game, filesystem or OS APIs
    local ok,d=pcall(chunk); if not ok or type(d)~='table' or type(d.Names)~='table' then return nil,'Unsupported MobDB data format' end
    local rows={}; for name,r in pairs(d.Names) do if type(name)=='string' and type(r)=='table' then rows[#rows+1]={name=name,data=r} end end
    table.sort(rows,function(a,b) return a.name:lower()<b.name:lower() end)
    return rows
end
function M.level(d)
    local lo,hi=tonumber(d.MinLevel),tonumber(d.MaxLevel)
    if lo and hi then return 'Lv. '..lo..(hi~=lo and ('-'..hi) or '') end
    return 'Level unknown'
end
function M.details(d,itemName)
    local a={}; local function add(label,value) a[#a+1]={label=label,detail=value} end
    local function yes(v) if v==true then return 'Yes' elseif v==false then return 'No' else return 'Unknown' end end
    add('Level range',M.level(d)); add('Notorious monster',yes(d.Notorious)); add('Aggressive',yes(d.Aggro)); add('Links with allies',yes(d.Link))
    local detect={}; for _,k in ipairs({'Sight','Sound','Blood','Magic','JA','Scent','TrueSight'}) do if d[k]==true then detect[#detect+1]=k end end
    add('Detection',#detect>0 and table.concat(detect,', ') or 'None listed')
    if type(d.Modifiers)=='table' then
        for _,k in ipairs({'Slashing','Piercing','H2H','Impact','Fire','Ice','Wind','Earth','Lightning','Water','Light','Dark'}) do
            local v=tonumber(d.Modifiers[k]); if v and v~=1 then add(k..' damage',string.format('%.1f%% of normal (database)',v*100)) end
        end
    end
    if type(d.Drops)=='table' and #d.Drops>0 then
        for _,id in ipairs(d.Drops) do if type(id)=='number' then add('Possible drop',itemName(id) or ('Item #'..id)) end end
    else add('Possible drops','None listed / unknown') end
    return a
end
return M
