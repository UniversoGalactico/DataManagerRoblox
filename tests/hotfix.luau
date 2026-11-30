local passed=0
local function check(name,fn)
    fn(); passed+=1; print('PASS '..name)
end
local function eq(a,b) assert(a==b,tostring(a)..' ~= '..tostring(b)) end
local function store()
    local s={data={}}
    function s:UpdateAsync(key,fn)
        local nextValue=fn(self.data[key])
        if nextValue~=nil then self.data[key]=nextValue end
        return nextValue
    end
    return s
end
local function manager(s,schema,migrate)
    return DataManager.new({Store=s,Template={Coins=0},SchemaVersion=schema,Migrate=migrate,Attempts=1})
end
check('GUID failure during load clears admission',function()
    local s=store(); local m=manager(s,1)
    guidFailures=1
    local ok,p,err=pcall(m.Load,m,'player')
    eq(ok,true);eq(p,nil);eq(err,'STORE_FAILED');eq(s.data.player,nil)
    p=assert(m:Load('player'));eq(p:Set('Coins',8),true);eq(p:Release(),true);eq(m:Close(0),true)
end)
check('GUID failure during save preserves data and allows retry',function()
    local s=store(); local m=manager(s,1); local p=assert(m:Load('player'));assert(p:Set('Coins',9))
    guidFailures=1;local ok,err=p:Save();eq(ok,false);eq(err,'STORE_FAILED');eq(p:Get('Coins'),9);eq(s.data.player.Data.Coins,0)
    eq(p:Save(),true);eq(s.data.player.Data.Coins,9);eq(p:Release(),true)
end)
check('migration uses only first return value',function()
    local s=store();local p=assert(manager(s,1):Load('player'));assert(p:Set('Coins',7));assert(p:Release())
    local many=table.create(7999,true);many[1]={Coins=8}
    local q=assert(manager(s,2,function()return table.unpack(many)end):Load('player'))
    eq(q:Get('Coins'),8);eq(q:Release(),true);eq(s.data.player.Schema,2)
end)
check('failed migration closes coroutine and preserves record',function()
    local s=store();local p=assert(manager(s,1):Load('player'));assert(p:Set('Coins',7));assert(p:Release())
    local thread;local m=manager(s,2,function()thread=coroutine.running();error('fault')end)
    local q,err=m:Load('player');eq(q,nil);eq(err,'MIGRATION_FAILED');eq(coroutine.close(thread),true);eq(s.data.player.Schema,1);eq(s.data.player.Data.Coins,7)
    q=assert(manager(s,2,function(data)return data end):Load('player'));eq(q:Get('Coins'),7);eq(q:Release(),true)
end)
check('terminal release and ownership loss invalidate old handles',function()
    local s=store();local m=manager(s,1);local p=assert(m:Load('player'));assert(p:Set('Coins',10));assert(p:Release());eq(p:Snapshot(),nil);eq(p:Get('Coins'),nil);eq(p:Set('Coins',11),false)
    local q=assert(m:Load('player'));eq(q:Get('Coins'),10);s.data.player.Lease.Token='other';s.data.player.Data.Coins=99
    local ok,err=q:Save();eq(ok,false);eq(err,'SESSION_LOST');eq(q:Snapshot(),nil);eq(q:Release(),false);eq(s.data.player.Data.Coins,99)
end)
print('PASS '..passed..' hotfix suites')
