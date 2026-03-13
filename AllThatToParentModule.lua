--!strict
--!native
--!optimize 2

local TableInsert = table.insert
local TableRemove = table.remove
local TableFine = table.find
local maxn = table.maxn
local CoroCreate = coroutine.create
local CoroWrap = coroutine.wrap
local CoroResume = coroutine.resume
local CoroStatus = coroutine.status
local OsDifftime = os.difftime
local OsClock = os.clock
local min = math.min

local RunService = game:GetService("RunService")
local module = {}

local Pack:{{["part"]:Part,["parent"]:any}}={}
local BulkPack:{{["parts"]:{Part},["parent"]:any}}={}

module.BatchSize = 32*16
--[[Inserts an Part, & parent to be handled]]
module.Insert = function(part:Part,parent:any):()
	TableInsert(Pack,{["part"]=part,["parent"]=parent})
end
module.BulkInsert = function(part:{Part},parent:any):()
	TableInsert(BulkPack,{["parts"]=part,["parent"]=parent})
end
local function Batch(LIST:{{["part"]:Part, ["parent"]:any}}):()
	for i,v in pairs(LIST) do
		v.part.Parent=v.parent
	end
end
local function BulkBatch(Parents_:{[number]:any}, Blocks_:{[number]:{Part}}):()
	for i:number, v:any in pairs(Parents_) do
		for _:number, u:Part in pairs(Blocks_[i]) do
			TableInsert(Pack,{["part"]=u,["parent"]=v})
		end
	end
end

local function HeatBeatFunction():()
	if #Pack>0 then
		local DATA = {}
		local c:number = 1
		for i,v in pairs(Pack) do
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
		for i:number,v:{["parts"]:{Part},["parent"]:any} in pairs(BulkPack) do
			if not TableFine(Parents_, v.parent) then
				TableInsert(Parents_,v.parent)
			end
			CurrentI = TableFine(Parents_, v.parent)::number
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
end

RunService.Heartbeat:Connect(HeatBeatFunction)
RunService.Stepped:Connect(HeatBeatFunction)

return module
