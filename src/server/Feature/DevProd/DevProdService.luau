local DataStoreService = game:GetService("DataStoreService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local DevProd = require(ServerScriptService.Module.DevProd)

local PurchaseLogStore = DataStoreService:GetDataStore(RunService:IsStudio() and "LogTest" or "PurchaseLog")

type ReceiptInfo = {
	PlayerId: number,
	ProductId: number,
	PurchaseId: string,
	PlaceIdWherePurchased: number,
	CurrencySpent: number,
	CurrencyType: Enum.CurrencyType,
}

local DevProdService = {}

function DevProdService.Init()
	MarketplaceService.ProcessReceipt = function(ReceiptInfo: ReceiptInfo): Enum.ProductPurchaseDecision
		local player = Players:GetPlayerByUserId(ReceiptInfo.PlayerId)
        
		if not player then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
        
		local handler = DevProd[ReceiptInfo.ProductId]
        
		if not handler then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
        
		local getOk, result = pcall(function()
			return PurchaseLogStore:GetAsync(tostring(ReceiptInfo.PurchaseId))
		end)
        
        if not getOk then 
            return Enum.ProductPurchaseDecision.NotProcessedYet
        end
        
        if result then 
            return Enum.ProductPurchaseDecision.PurchaseGranted
        end
        
		local ok, success = pcall(function()
			return handler(player)
		end)
        
		if not success or not ok then
			warn(success)
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
        
		local saveOk = pcall(function()
			PurchaseLogStore:SetAsync(tostring(ReceiptInfo.PurchaseId), os.time())
		end)
        
        if not saveOk then 
            return Enum.ProductPurchaseDecision.NotProcessedYet
        end
        
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
end

return DevProdService
