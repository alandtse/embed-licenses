// SPDX-License-Identifier: 0BSD
#pragma once

// Optional page for SKSE Menu Framework. Include SKSEMenuFramework.h before this file.

#include "Notices.h"

#include <utility>

namespace EmbedLicenses
{
	namespace detail
	{
		inline std::vector<std::string> credits;

		inline void __stdcall RenderMenuPage()
		{
			static const auto notices = Read();
			for (const auto& line : credits) {
				ImGuiMCP::TextWrapped("%s", line.c_str());
			}
			ImGuiMCP::SeparatorText("Built with");
			for (const auto& notice : notices) {
				if (ImGuiMCP::CollapsingHeader(notice.title.c_str())) {
					if (!notice.link.empty()) {
						ImGuiMCP::TextUnformatted(notice.link.c_str());
					}
					ImGuiMCP::PushTextWrapPos(0.0f);
					ImGuiMCP::TextUnformatted(notice.text.c_str());
					ImGuiMCP::PopTextWrapPos();
				}
			}
		}
	}

	/// Adds a "Licenses" page to the section set with SKSEMenuFramework::SetSection. Each credit is a line at its top.
	inline void AddMenuPage(std::vector<std::string> a_credits)
	{
		detail::credits = std::move(a_credits);
		SKSEMenuFramework::AddSectionItem("Licenses", detail::RenderMenuPage);
	}
}
