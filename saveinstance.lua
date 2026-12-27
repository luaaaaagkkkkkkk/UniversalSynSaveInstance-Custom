-- Launcher for UniversalSynSaveInstance.
local RepoURL = "https://raw.githubusercontent.com/luaaaaagkkkkkkk/UniversalSynSaveInstance-Custom/main/"
local BUILD_ID = "2026.12.27-asset-animation-scan-7"
local SourceURL = RepoURL .. "saveinstance.luau?build=" .. BUILD_ID

local ok, source = pcall(game.HttpGet, game, SourceURL, true)
if not ok or type(source) ~= "string" or source == "" then
	error("[USSI] Could not download the module. Check public GitHub access and the repository URL.", 2)
end

local marker = "-- USSI_BUILD_ID: " .. BUILD_ID
if not string.find(source, marker, 1, true) then
	error(
		"[USSI] The remote saveinstance.luau is outdated. Publish the files from this ZIP to the configured GitHub repository, then run this launcher again.",
		2
	)
end

local compiler = loadstring
if type(compiler) ~= "function" then
	error("[USSI] This environment does not provide loadstring.", 2)
end

local compileOk, chunk, compileError = pcall(compiler, source, "saveinstance")
if not compileOk or type(chunk) ~= "function" then
	-- Some mobile executors reject the optional chunk-name argument.
	local fallbackOk, fallbackChunk, fallbackError = pcall(compiler, source)
	if fallbackOk and type(fallbackChunk) == "function" then
		chunk = fallbackChunk
		compileError = nil
	else
		compileError = fallbackError or compileError or "unknown compilation error"
	end
end

if type(chunk) ~= "function" then
	error("[USSI] Failed to compile saveinstance.luau: " .. tostring(compileError), 2)
end

local okRun, moduleOrError = pcall(chunk)
if not okRun then
	error("[USSI] Failed to initialize saveinstance.luau: " .. tostring(moduleOrError), 2)
end
if type(moduleOrError) ~= "function" then
	error("[USSI] saveinstance.luau initialized without returning a callable function.", 2)
end

return function(...)
	return moduleOrError(...)
end
