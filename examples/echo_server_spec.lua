-- example test file
-- Run with: busted examples/echo_server_spec.lua

local copas  = require "copas"
local socket = require "socket"
local bc     = require "busted-copas"

local PORT = 19876

describe("echo server", function()
  local server

  -- Code on this level (describe-level) will run at 'file-load-time'. Do not create resources
  -- here. Since this is global stuff.

  before_each(function()
    -- Create resources in the `setup` or `before_each` hooks. This ensures creating them at
    -- the appropriate time in the test lifecycle.

    -- Start a trivial TCP echo server as a Copas thread.
    server = assert(socket.bind("127.0.0.1", PORT))
    copas.addserver(server, function(skt)
      skt = copas.wrap(skt)
      local line = skt:receive("*l")
      skt:send(line .. "\n")
    end)
  end)


  after_each(function()
    -- Ensure to balance resource creation and destruction!
    -- Use matching `teardown` or `after_each` hooks.
    copas.removeserver(server)
  end)


  it("echoes a line back to the client", bc.timeout(5, function()
    local client = copas.wrap(assert(socket.tcp()))
    -- when the lifecycle is inside a single test (creating and destroying a resource)
    -- we can use `finally` to ensure cleanup happens even if the test fails.
    -- Make sure to call `finally` before any potential early return or assertion failure.
    finally(function() copas.close(client) end)

    -- From here on start doing the actual test logic that risks failures or timeouts. Knowing
    -- that `finally` will always run to ensure proper cleanup.
    assert(client:connect("127.0.0.1", PORT))

    client:send("hello\n")
    local received = client:receive("*l")

    assert.equals("hello", received)
  end))

end)
