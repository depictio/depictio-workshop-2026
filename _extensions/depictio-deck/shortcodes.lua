-- {{< icon mdi-dna >}}
local lib = dofile(quarto.utils.resolve_path("lib.lua"))

return {
  icon = function(args)
    return pandoc.RawInline("html", lib.icon(pandoc.utils.stringify(args[1])))
  end,
}
