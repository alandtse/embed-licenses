-- Embeds the license notices of everything built into a target and writes them to a file for the download.
--
--   add_packages("embed-licenses")
--   add_rules("@embed-licenses/embed", {bundled = {"lib/commonlibsse-ng"}, exclude = {"some-package"}})
--
-- The packages of the target and of its deps are included, with their own library dependencies. bundled lists
-- submodules and vendored folders (patterns work). A package or folder without a license stops the build.
-- output is relative to the target's folder and defaults to Docs/<target>/THIRD-PARTY-NOTICES.txt.
--
-- xmake packages rarely install their license text. The rule then downloads the package's pinned source once, using
-- xmake's own checksum-verified download, and keeps the license files in xmake's global cache.
rule("embed")
on_config("windows", function(target)
    import("core.base.global")
    import("core.base.hashset")
    import("private.action.require.impl.actions.download")
    import("private.action.require.impl.package", { alias = "require_package" })
    import("private.action.require.impl.utils.get_requires")

    local function find_licenses(dir)
        local files = {}
        for _, pattern in ipairs({
            "*LICENSE*",
            "*LICENCE*",
            "COPYING*",
            "COPYRIGHT*",
            "NOTICE*",
            "EXCEPTIONS*",
            "licenses/LICENSE*",
            "licenses/LICENCE*",
        }) do
            table.join2(files, os.files(path.join(dir, pattern)))
            table.join2(files, os.files(path.join(dir, pattern:lower())))
        end
        local seen, licenses = hashset.new(), {}
        for _, file in ipairs(files) do
            if seen:insert(path.filename(file):lower()) then
                table.insert(licenses, file)
            end
        end
        table.sort(licenses)
        return licenses
    end

    -- A prebuilt archive has no license text, so switch the package back to its source URL.
    local function use_source(package)
        if not package:is_precompiled() then
            return
        end
        if package.schemes_orderlist then
            for _, scheme in ipairs(package:schemes_orderlist()) do
                if not scheme:is_precompiled() then
                    package:current_scheme_set(scheme)
                    return
                end
            end
        else
            -- Older xmake forgets to reset the version list, which would keep the archive's checksum.
            package:fallback_build()
            package._VERSIONS_LIST = nil
        end
    end

    local function package_licenses(package)
        local installed = package:installdir({ readonly = true })
        local licenses = installed and find_licenses(installed) or {}
        if #licenses > 0 or #package:urls() == 0 then
            return licenses
        end
        local cache = path.join(global.cachedir(), "embed-licenses", package:name(), package:version_str())
        licenses = find_licenses(cache)
        if #licenses == 0 then
            use_source(package)
            local work = os.tmpfile() .. ".dir"
            download(package, { outputdir = work })
            local source = path.join(work, "source")
            licenses = find_licenses(source)
            if #licenses == 0 then
                licenses = find_licenses(path.join(source, package:name()))
            end
            for _, file in ipairs(licenses) do
                os.cp(file, path.join(cache, path.filename(file)))
            end
            os.tryrm(work)
            licenses = find_licenses(cache)
        end
        return licenses
    end

    -- cmake/EmbedLicenses.cmake writes the same format.
    local line = string.rep("=", 80)
    local notices = {}
    local function add(title, link, file)
        table.insert(notices, table.concat({ line, title, link or "", line, io.readfile(file), "" }, "\n"))
    end

    local excluded = hashset.from(table.wrap(target:extraconf("rules", "@embed-licenses/embed", "exclude")))
    excluded:insert("embed-licenses")
    local used = hashset.new()
    for _, item in ipairs(table.join({ target }, target:orderdeps())) do
        for name in pairs(item:pkgs()) do
            used:insert(name)
        end
    end
    local requires, extra = get_requires()
    local packages = {}
    local function collect(package)
        if not excluded:has(package:name()) and not packages[package:name()] and not package:is_binary() then
            packages[package:name()] = package
            for _, dep in ipairs(table.wrap(package:librarydeps())) do
                collect(dep)
            end
        end
    end
    for _, package in ipairs(require_package.load_packages(requires, { requires_extra = extra })) do
        if used:has(package:displayname() or package:name()) or used:has(package:name()) then
            collect(package)
        end
    end
    for name, package in table.orderpairs(packages) do
        local licenses = package_licenses(package)
        if #licenses == 0 then
            raise("package %s has no license notice", name)
        end
        local title = name .. " " .. (package:version_str() or "")
        if package:license() then
            title = title .. " (" .. table.concat(table.wrap(package:license()), ", ") .. ")"
        end
        for _, file in ipairs(licenses) do
            add(#licenses > 1 and title .. ": " .. path.filename(file) or title, package:get("homepage"), file)
        end
    end

    for _, pattern in ipairs(table.wrap(target:extraconf("rules", "@embed-licenses/embed", "bundled"))) do
        local folders = os.dirs(path.absolute(pattern, os.projectdir()))
        if #folders == 0 then
            raise("no folder matches %s", pattern)
        end
        table.sort(folders)
        for _, folder in ipairs(folders) do
            local licenses = find_licenses(folder)
            if #licenses == 0 then
                raise("%s has no license notice", folder)
            end
            for _, file in ipairs(licenses) do
                add(path.filename(folder) .. ": " .. path.filename(file), nil, file)
            end
        end
    end

    local text = table.concat(notices):gsub("\r", "")
    local output = target:extraconf("rules", "@embed-licenses/embed", "output")
        or path.join("Docs", target:name(), "THIRD-PARTY-NOTICES.txt")
    output = path.absolute(output, path.absolute(target:targetdir()))
    if not os.isfile(output) or io.readfile(output, { encoding = "binary" }) ~= text then
        io.writefile(output, text, { encoding = "binary" })
    end
    -- xmake compares file times in whole seconds and can miss a quick change, so a new text gets a new file name.
    -- xmake fails at random to create the object folder of a file directly in autogendir, so use a subfolder.
    local folder = path.join(target:autogendir(), "embed-licenses")
    local resource = path.join(folder, "notices-" .. hash.sha256(output):sub(1, 16) .. ".rc")
    local content = format('THIRD_PARTY_NOTICES RCDATA "%s"\n', (output:gsub("\\", "/")))
    if not os.isfile(resource) or io.readfile(resource) ~= content then
        os.tryrm(path.join(folder, "*.rc"))
        io.writefile(resource, content)
    end
    target:add("files", resource)
end)
rule_end()
