local M = {}

local function write_file(path, lines)
	if vim.fn.filereadable(path) == 1 then
		vim.notify(path .. " already exists", vim.log.levels.WARN)
		return false
	end

	vim.fn.writefile(lines, path)
	vim.cmd("edit " .. vim.fn.fnameescape(path))
	return true
end

local function prompt(title, callback)
	vim.ui.input({ prompt = title .. ": " }, function(input)
		if input and input ~= "" then
			callback(input)
		end
	end)
end

function M.cpp(name)
	local function create(n)
		write_file(n .. ".cpp", {
			'#include "' .. n .. '.hpp"',
			"",
			n .. "::" .. n .. "() = default;",
			"",
			n .. "::~" .. n .. "() = default;",
			"",
		})
	end

	if name then
		create(name)
	else
		prompt("CPP filename", create)
	end
end

function M.hpp(name)
	local function create(n)
		write_file(n .. ".hpp", {
			"#pragma once",
			"",
			"class " .. n .. " {",
			"public:",
			"    " .. n .. "();",
			"    ~" .. n .. "();",
			"",
			"private:",
			"",
			"};",
		})
	end

	if name then
		create(name)
	else
		prompt("Header filename", create)
	end
end

function M.main()
	write_file("main.cpp", {
		'#include "App.hpp"',
		"",
		"int main() {",
		"    App app;",
		"    return app.run();",
		"}",
	})
end

function M.class(name)
	local function create(n)
		M.hpp(n)
		M.cpp(n)
	end

	if name then
		create(name)
	else
		prompt("Class name", create)
	end
end

return M
