--!strict
--!native
--!optimize 2

local TableInsert = table.insert
local TableFind = table.find
local CoroWrap = coroutine.wrap

local module = {}

local Pack:{{["part"]:Part,["parent"]:any}}={}
local BulkPack:{{["parts"]:{Part},["parent"]:any}}={}

module.BatchSize = 32*32*2

module.Insert = function(part:Part,parent:any):()
	TableInsert(Pack,{["part"]=part,["parent"]=parent})
end
module.BulkInsert = function(part:{Part},parent:any):()
	TableInsert(BulkPack,{["parts"]=part,["parent"]=parent})
end

local function Batch(LIST:{{["part"]:Part, ["parent"]:any}}):()
	for i,v in ipairs(LIST) do
		v.part.Parent=v.parent
	end
end
local function BulkBatch(Parents_:{[number]:any}, Blocks_:{[number]:{Part}}):()
	for i:number, v:any in ipairs(Parents_) do
		for _:number, u:Part in ipairs(Blocks_[i]) do
			module.Insert(u,v)
		end
	end
end

game:GetService("RunService").Heartbeat:Connect(function()
	if #Pack>0 then
		local DATA = {}
		local c:number = 1
		for i,v in ipairs(Pack) do
			DATA[i]=v
			Pack[i], Pack[#Pack] = Pack[#Pack], nil
			c+=1
			if c>=module.BatchSize then break end
		end
		CoroWrap(Batch)(DATA)
	elseif #BulkPack>0 then
		local Parents_:{[number]:any} = {}
		local Blocks_:{[number]:{Part}} = {}
		local CurrentI:number
		local c:number = 1
		for i:number,v:{["parts"]:{Part},["parent"]:any} in ipairs(BulkPack) do
			if not TableFind(Parents_, v.parent) then
				TableInsert(Parents_,v.parent)
			end
			CurrentI = TableFind(Parents_, v.parent)::number
			Blocks_[CurrentI] = {}
			for j:number, u:Part in pairs(v.parts) do
				TableInsert(Blocks_[CurrentI], u)
			end

			BulkPack[i], BulkPack[#BulkPack] = BulkPack[#BulkPack], nil
			c+=1
			if c>=module.BatchSize then break end
		end
		CoroWrap(BulkBatch)(Parents_, Blocks_)
	end
end)

return module
