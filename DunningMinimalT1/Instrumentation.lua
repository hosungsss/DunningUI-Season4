local _,C=...
function C.run(_,fn,...) return pcall(fn,...) end
function C.closeExport() end

function C.summary() if C.options("diagnostics") then return C.summary() end;return "N/A" end
