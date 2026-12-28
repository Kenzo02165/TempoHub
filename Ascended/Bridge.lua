-- VELYCH // Ascended/Bridge.lua
-- Importa os modulos do hub Ascended (repo Kenzo02165/Ascended) para dentro
-- do shell TempoHub, sem tocar no UI dele. Fornece um shim de UI/Library
-- (Gui/Notify/Refresh) para os modulos que desenham overlays.

local ASC_RAW = "https://raw.githubusercontent.com/Kenzo02165/Ascended/main"

local FILES = {
	"Core/Config",
	"Core/Utils",
	"Core/Visuals",
	"Core/SmartNav",
	"Core/GhostRecorder",
	"Games/Universal",
	"Games/Combat",
	"UI/Radar2D",
}

return function()
	-- ============================================================ SHIM LIBRARY

	local player = game:GetService("Players").LocalPlayer

	local overlayGui = Instance.new("ScreenGui")
	overlayGui.Name = "AscendedOverlays"
	overlayGui.ResetOnSpawn = false
	overlayGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	overlayGui.DisplayOrder = 999999998
	overlayGui.Parent = player:WaitForChild("PlayerGui")

	local notifyFn = function(title, message)
		print(string.format("[Ascended] %s: %s", tostring(title), tostring(message)))
	end

	local LibraryShim = {
		Gui = overlayGui,
		Notify = function(title, message, kind) notifyFn(title, message, kind) end,
		Refresh = function() end,
		Window = { Visible = true },
		SetHUDKey = function() end,
		SetHUDVisible = function() end,
	}

	-- Utils.Notify le getgenv().Ascended.UI.Notify em runtime
	local env = (getgenv and getgenv()) or _G
	local exportTable = {
		UI = { Notify = function(t, m, k) notifyFn(t, m, k) end },
	}
	pcall(function() env.Ascended = exportTable end)

	-- ============================================================ FAKE SCRIPT TREE

	local registry = {}

	local fake
	fake = function(path)
		local entry = registry[path]
		if entry then return entry.obj end

		local obj = { __path = path }
		registry[path] = { obj = obj, loaded = false, module = nil }

		setmetatable(obj, {
			__index = function(_, key)
				if key == "Parent" then
					if path == "" then return nil end
					local parentPath = path:match("^(.*)/[^/]+$")
					return fake(parentPath or "")
				elseif key == "Name" then
					return path:match("([^/]+)$") or "Ascended"
				else
					local childPath = (path ~= "" and (path .. "/") or "") .. tostring(key)
					return fake(childPath)
				end
			end,
		})

		return obj
	end

	-- ============================================================ CUSTOM REQUIRE

	local function customRequire(obj)
		local path = type(obj) == "string" and obj or (obj and obj.__path)
		if not path then
			error("[Ascended] require: referencia de modulo invalida")
		end

		if path == "UI/Library" then
			return LibraryShim
		end

		local entry = registry[path]
		if not entry then
			entry = { obj = fake(path), loaded = false, module = nil }
			registry[path] = entry
		end

		if entry.loaded then
			return entry.module
		end

		local url = ASC_RAW .. "/" .. path .. ".lua?t=" .. tostring(math.floor(os.time() / 60))
		local ok, src = pcall(function() return game:HttpGet(url) end)
		if not ok or type(src) ~= "string" or src == "" then
			error("[Ascended] falha ao baixar modulo: " .. path)
		end

		local wrapped = loadstring("return function(script, require)\n" .. src .. "\nend", "@Ascended/" .. path .. ".lua")
		if not wrapped then
			error("[Ascended] erro de sintaxe em " .. path)
		end

		local factory = wrapped()
		entry.loaded = true

		local okRun, result = pcall(factory, entry.obj, customRequire)
		if not okRun then
			entry.loaded = false
			error("[Ascended] falha ao carregar " .. path .. ": " .. tostring(result))
		end

		entry.module = result
		return result
	end

	-- ============================================================ LOAD + START

	local loaded = {}
	for _, path in ipairs(FILES) do
		loaded[path] = customRequire(path)
	end

	local Config = loaded["Core/Config"]
	local Utils = loaded["Core/Utils"]
	local Visuals = loaded["Core/Visuals"]
	local SmartNav = loaded["Core/SmartNav"]
	local GhostRecorder = loaded["Core/GhostRecorder"]
	local Universal = loaded["Games/Universal"]
	local Combat = loaded["Games/Combat"]
	local Radar2D = loaded["UI/Radar2D"]

	pcall(function() Visuals.Start() end)
	pcall(function() Radar2D.Start() end)
	pcall(function() Universal.Start() end)
	pcall(function() Combat.Start() end)
	if Config.Nav.SmartNav then pcall(function() SmartNav.Start() end) end

	print("[Ascended] bridge: " .. #FILES .. " modulos carregados no shell TempoHub")

	return {
		Config = Config,
		Utils = Utils,
		Visuals = Visuals,
		SmartNav = SmartNav,
		GhostRecorder = GhostRecorder,
		Universal = Universal,
		Combat = Combat,
		Radar2D = Radar2D,
		setNotify = function(fn)
			if type(fn) ~= "function" then return end
			notifyFn = fn
			if exportTable.UI then
				exportTable.UI.Notify = fn
			end
		end,
	}
end
