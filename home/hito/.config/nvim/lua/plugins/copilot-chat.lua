return {
  {
    "CopilotC-Nvim/CopilotChat.nvim",
    dependencies = {
      {
        "nvim-lua/plenary.nvim",
        branch = "master",
      },
    },
    build = "make tiktoken",
    opts = {
      model = "auto",
      temperature = 0.1,
      window = {
        layout = "vertical",
        width = 0.45,
        border = "rounded",
      },
      trusted_tools = nil,
    },
  },
}
