-- supporting testfile; belongs to 'cl_spec.lua'

describe('JSON report', function()
  it('passes', function() end)

  it('fails', function()
    assert.is_true(false)
  end)

  it('raises a custom table error', function()
    error(setmetatable({
      callback = function() end,
    }, {
      __tostring = function() return 'custom table error' end
    }))
  end)

  describe('throws after registering a child', function()
    it('does not run', function() end)
    error('describe error')
  end)
end)
