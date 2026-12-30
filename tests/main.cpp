#include <EmbedLicenses/Notices.h>

#include <cstdio>
#include <fstream>
#include <iterator>

// Usage: test <THIRD-PARTY-NOTICES.txt> <title start>...
int main(int argc, char** argv)
{
	std::ifstream file(argv[1], std::ios::binary);
	const auto fromFile = EmbedLicenses::Parse({ std::istreambuf_iterator<char>(file), {} });
	const auto notices = EmbedLicenses::Read();
	bool ok = !notices.empty() && notices.size() == fromFile.size();
	for (std::size_t i = 0; ok && i < notices.size(); ++i) {
		ok = notices[i].title == fromFile[i].title && notices[i].text == fromFile[i].text;
	}
	if (!ok) {
		std::puts("embedded notices differ from the file");
	}
	for (int i = 2; i < argc; ++i) {
		bool found = false;
		for (const auto& notice : notices) {
			found |= notice.title.starts_with(argv[i]) && notice.text.size() > 20;
		}
		if (!found) {
			std::printf("missing: %s\n", argv[i]);
			ok = false;
		}
	}
	for (const auto& notice : notices) {
		std::printf("%s | %s | %zu\n", notice.title.c_str(), notice.link.c_str(), notice.text.size());
	}
	return ok ? 0 : 1;
}
