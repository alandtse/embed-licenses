// SPDX-License-Identifier: 0BSD
#pragma once

#include <Windows.h>

#include <sstream>
#include <string>
#include <vector>

namespace EmbedLicenses
{
	struct Notice
	{
		std::string title;
		std::string link;  // may be empty
		std::string text;
	};

	inline std::vector<Notice> Parse(const std::string& a_text)
	{
		const std::string separator(80, '=');
		std::istringstream input(a_text);
		std::vector<Notice> notices;
		std::string line;
		const auto next = [&](std::string& a_line) {
			if (!std::getline(input, a_line)) {
				return false;
			}
			if (!a_line.empty() && a_line.back() == '\r') {
				a_line.pop_back();
			}
			return true;
		};
		while (next(line)) {
			if (line == separator) {
				auto& notice = notices.emplace_back();
				next(notice.title);
				next(notice.link);
				next(line);
			} else if (!notices.empty()) {
				notices.back().text += line + '\n';
			}
		}
		return notices;
	}

	/// The notices embedded in the DLL or EXE this is compiled into; empty when it has none.
	inline std::vector<Notice> Read()
	{
		HMODULE module = nullptr;
		GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,
			reinterpret_cast<LPCWSTR>(&Read), &module);
		const auto found = FindResourceW(module, L"THIRD_PARTY_NOTICES", MAKEINTRESOURCEW(10));
		const auto loaded = found ? LoadResource(module, found) : nullptr;
		const auto data = loaded ? static_cast<const char*>(LockResource(loaded)) : nullptr;
		return data ? Parse(std::string(data, SizeofResource(module, found))) : std::vector<Notice>{};
	}
}
