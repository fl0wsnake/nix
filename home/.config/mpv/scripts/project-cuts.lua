local utils = require "mp.utils"

local function report_error(message)
    mp.msg.error("project-cuts: " .. message)
    mp.osd_message("Project cuts: " .. message, 4)
end

local function media_project_path()
    local media_path = mp.get_property("path")
    if not media_path or media_path == "" then
        return nil, nil, "No video is currently loaded"
    end
    if media_path:find("://", 1, true) then
        return nil, nil, "Project cuts require a local video file"
    end

    local directory, filename = utils.split_path(media_path)
    local stem = filename:match("^(.*)%.[^.]+$")
    if stem and stem ~= "" then
        filename = stem
    end

    local project_path = utils.join_path(directory, filename .. ".tsv")
    return project_path, media_path
end

local function read_file(path)
    local info = utils.file_info(path)
    if not info then
        return nil
    end
    if not info.is_file then
        return nil, path .. " is not a regular file"
    end

    local file, err = io.open(path, "rb")
    if not file then
        return nil, "Cannot read " .. path .. ": " .. err
    end
    local contents, read_error = file:read("*a")
    local closed, close_error = file:close()
    if not contents then
        return nil, "Cannot read " .. path .. ": " .. read_error
    end
    if not closed then
        return nil, "Cannot close " .. path .. ": " .. close_error
    end
    return contents
end

local function validate_cuts(cuts)
    for index, cut in ipairs(cuts) do
        if not cut.finish and index < #cuts then
            return nil, "Only the final cut may be missing an end time"
        end
    end
    return cuts
end

local function parse_tsv(contents)
    local cuts = {}
    local line_number = 0
    for line in (contents .. "\n"):gmatch("(.-)\n") do
        line_number = line_number + 1
        line = line:gsub("\r$", "")
        if line ~= "" then
            local start_time, finish_time = line:match("^([^\t]+)\t([^\t]+)$")
            if start_time then
                cuts[#cuts + 1] = {start = start_time, finish = finish_time}
            elseif not line:find("\t", 1, true) and not line:find("%s") then
                cuts[#cuts + 1] = {start = line}
            else
                return nil, "Invalid TSV row " .. line_number
            end
        end
    end

    return validate_cuts(cuts)
end

local function serialize_cuts(cuts)
    local lines = {}
    for _, cut in ipairs(cuts) do
        if cut.finish then
            lines[#lines + 1] = cut.start .. "\t" .. cut.finish
        else
            lines[#lines + 1] = cut.start
        end
    end

    local contents = table.concat(lines, "\n")
    if #cuts > 0 and cuts[#cuts].finish then
        contents = contents .. "\n"
    end
    return contents
end

local function write_project(path, cuts)
    local temporary_path = path .. ".tmp"
    local file, err = io.open(temporary_path, "wb")
    if not file then
        return nil, "Cannot write " .. temporary_path .. ": " .. err
    end

    local written, write_error = file:write(serialize_cuts(cuts))
    local closed, close_error = file:close()
    if not written or not closed then
        os.remove(temporary_path)
        return nil, "Cannot write " .. path .. ": " .. (write_error or close_error)
    end

    local renamed, rename_error = os.rename(temporary_path, path)
    if not renamed then
        os.remove(temporary_path)
        return nil, "Cannot replace " .. path .. ": " .. rename_error
    end
    return true
end

local function load_project(project_path)
    local contents, err = read_file(project_path)
    if err then
        return nil, err
    end
    if not contents then
        return {}
    end
    return parse_tsv(contents)
end

local function current_project()
    local project_path, media_path, path_error = media_project_path()
    if not project_path then
        return nil, nil, nil, path_error
    end

    local cuts, load_error = load_project(project_path)
    if not cuts then
        return nil, nil, nil, load_error
    end
    return cuts, project_path, media_path
end

local function save_and_notify(cuts, project_path, message)
    local saved, err = write_project(project_path, cuts)
    if not saved then
        report_error(err)
        return false
    end

    mp.osd_message(message, 3)
    local notified, notify_error = mp.commandv("run", "notify-send", "mpv", message)
    if not notified then
        mp.msg.warn("project-cuts: notify-send failed: " .. tostring(notify_error))
    end
    return true
end

local function add_mark()
    local cuts, project_path, _, err = current_project()
    if not cuts then
        report_error(err)
        return
    end

    local timestamp = mp.get_property_osd("playback-time/full")
    if not timestamp or timestamp == "" or timestamp:find("[\t\r\n]") then
        report_error("Cannot read the current playback timestamp")
        return
    end

    local last_cut = cuts[#cuts]
    if not last_cut or last_cut.finish then
        cuts[#cuts + 1] = {start = timestamp}
        save_and_notify(cuts, project_path, "Start: " .. timestamp)
    else
        last_cut.finish = timestamp
        save_and_notify(cuts, project_path, "Cut: " .. last_cut.start .. "\t" .. timestamp)
    end
end

local function remove_mark()
    local cuts, project_path, _, err = current_project()
    if not cuts then
        report_error(err)
        return
    end
    if #cuts == 0 then
        report_error("No project cut to remove")
        return
    end

    local last_cut = cuts[#cuts]
    local message
    if last_cut.finish then
        message = "Removed end; start remains: " .. last_cut.start
        last_cut.finish = nil
    else
        message = "Removed start: " .. last_cut.start
        table.remove(cuts)
    end
    save_and_notify(cuts, project_path, message)
end

local function cut_video()
    local cuts, _, media_path, err = current_project()
    if not cuts then
        report_error(err)
        return
    end
    if #cuts == 0 then
        report_error("No project cuts to render")
        return
    end

    local scripts_dir = os.getenv("SCRIPTS")
    if not scripts_dir or scripts_dir == "" then
        report_error("SCRIPTS is not set")
        return
    end

    local args = {utils.join_path(scripts_dir, "vidcut"), media_path}
    for _, cut in ipairs(cuts) do
        if not cut.finish then
            report_error("The final cut is missing an end time")
            return
        end
        args[#args + 1] = cut.start
        args[#args + 1] = cut.finish
    end

    mp.osd_message("Rendering " .. #cuts .. " cut(s)", 3)
    local launched, launch_error = mp.commandv("run", unpack(args))
    if not launched then
        report_error("Could not start vidcut: " .. tostring(launch_error))
    end
end

mp.add_key_binding(nil, "add", add_mark)
mp.add_key_binding(nil, "remove", remove_mark)
mp.add_key_binding(nil, "cut", cut_video)
