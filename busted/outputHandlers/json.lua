local json = require 'dkjson'
local io_write = io.write
local io_flush = io.flush

-- The base handler strips runtime functions and environments from the
-- outer element, but attributes and registered children can contain them too.
-- Keep the report data without mutating the elements used by other handlers.
local function copyForJSON(value, ancestors)
  local kind = type(value)
  if kind == 'string' or kind == 'number' or kind == 'boolean' then
    return value
  end
  if kind ~= 'table' or ancestors[value] then
    return nil
  end

  local copy = {}
  ancestors[value] = true
  for key, child in next, value do
    if key ~= 'env' and (type(key) == 'string' or type(key) == 'number') then
      copy[key] = copyForJSON(child, ancestors)
    end
  end
  ancestors[value] = nil
  return copy
end

return function(options)
  local busted = require 'busted'
  local handler = require 'busted.outputHandlers.base'()

  handler.suiteEnd = function()
    local error_info = {
      pendings = handler.pendings,
      successes = handler.successes,
      failures = handler.failures,
      errors = handler.errors,
      duration = handler.getDuration()
    }
    local ok, result = pcall(function()
      return json.encode(copyForJSON(error_info, {}))
    end)

    if ok then
      io_write(result)
    else
      io_write("Failed to encode test results to json: " .. result)
    end

    io_write("\n")
    io_flush()

    return nil, true
  end

  busted.subscribe({ 'suite', 'end' }, handler.suiteEnd)

  return handler
end
