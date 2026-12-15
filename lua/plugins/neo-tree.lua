return {
  "nvim-neo-tree/neo-tree.nvim",
  opts = {
    window = {
      mappings = {
        ["-"] = {
          function(state)
            if state.commands.navigate_up then state.commands.navigate_up(state) end
          end,
          desc = "Navigate up",
        },
      },
    },
    filesystem = {
      hijack_netrw_behavior = "disabled",
    },
  },
}
