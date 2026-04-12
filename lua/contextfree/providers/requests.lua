local requests = {}

---Allows `f` to use `requests.next_chunk`
---@param pending_request contextfree.provider.pending_request
---@param f fun(...: unknown): unknown
---@param ... unknown
---@return thread
function requests.coro_over(pending_request, f, ...)
  local co = coroutine.create(function(...)
    f(...)
  end)

  coroutine.resume(co, ...)

  pending_request:on_chunk(function(chunk)
    -- fixme(jiramide): is it an issue that we're ignoring the return values of
    -- this resume? is it better form to explicitly check coroutine liveness
    -- before trying to invoke?
    coroutine.resume(co, chunk)
  end)

  pending_request:on_finish(function()
    -- fixme(jiramide): should this keep on resuming with nil in case it calls
    -- `requests.next_chunk` more times than there is chunks (and also enables
    -- `requests.next_chunk` in generator position to perform `requests.to_gen`
    -- in a `coro_over`)?
    coroutine.resume(co, nil)
  end)

  return co
end

---Yields coroutine until next chunk and returns it
---@async
---@return contextfree.provider.chunk
function requests.next_chunk()
  local this_coro = coroutine.running()
  assert(this_coro ~= nil, "requests.next_chunk cannot be called outside a coroutine/asynchronous context")

  return coroutine.yield()
end

---Converts a `contextfree.provider.pending_request` into an iterator (for use in generic for loops). Must be called in a coroutine.
---Do not invoke on `requests.coro_over`; they provide two convenient (independent) views for dealing with asynchronity.
---@param pending_request contextfree.provider.pending_request
---@return fun(req: contextfree.provider.pending_request): contextfree.provider.chunk?
function requests.to_gen(pending_request)
  -- todo(jiramide): confirm that this actually works; testing an analogous function (i.e. `coroutine.yield`
  -- as returned iterator) errored in Lua 5.1 due to "attempt to yield across metamethod/c-call boundary" but
  -- works in Neovim. maybe something to do with the event loop?

  local this_coro = coroutine.running()
  assert(this_coro ~= nil, "requests.to_gen cannot be called outside a coroutine/asynchronous context")

  pending_request:on_chunk(function(chunk)
    coroutine.resume(this_coro, chunk)
  end)

  pending_request:on_finish(function()
    coroutine.resume(this_coro, nil)
  end)

  return coroutine.yield
end

return requests
