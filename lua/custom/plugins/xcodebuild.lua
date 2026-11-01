-- iOS/macOS development: build, run, test, debug, and logs via xcodebuild.
-- Docs: https://github.com/wojciech-kulik/xcodebuild.nvim/wiki
--
-- External tools (see README for the menu-unifier project):
--   brew install xcode-build-server xcbeautify jq coreutils ripgrep
--   pipx install pymobiledevice3   -- only needed for physical-device debugging
-- First time in a project: open a Swift file and run :XcodebuildSetup
return {
  'wojciech-kulik/xcodebuild.nvim',
  ft = { 'swift', 'objc', 'objcpp' },
  cmd = { 'XcodebuildSetup', 'XcodebuildPicker' },
  -- Defined here (not in config) so it works, and loads the plugin, before any Swift file is open.
  keys = {
    { '<leader>xs', '<cmd>XcodebuildSetup<cr>', desc = 'Xcode: Setup project' },
  },
  dependencies = {
    'folke/snacks.nvim', -- picker (and SwiftUI previews)
    'MunifTanjim/nui.nvim', -- code coverage report
    'mfussenegger/nvim-dap', -- debugging (configured in kickstart/plugins/debug.lua)
  },
  config = function()
    require('xcodebuild').setup {
      commands = {
        -- Let xcodebuild create/refresh the development provisioning profile when building for a device
        -- (otherwise device builds fail with "No profiles for '<bundle id>' were found").
        extra_build_args = { '-parallelizeTargets', '-allowProvisioningUpdates' },
      },
      integrations = {
        -- Use your snacks picker even though telescope.nvim is still on disk.
        telescope_nvim = { enabled = false },
        fzf_lua = { enabled = false },
        snacks_nvim = { enabled = true },
        -- Regenerate buildServer.json for sourcekit-lsp when the scheme changes.
        xcode_build_server = { enabled = true },
      },
    }

    -- Debugging via lldb-dap (ships with Xcode). Breakpoints: your existing <leader>b.
    local dap = require 'xcodebuild.integrations.dap'
    dap.setup()

    local map = function(lhs, rhs, desc, mode)
      vim.keymap.set(mode or 'n', lhs, rhs, { desc = 'Xcode: ' .. desc })
    end

    map('<leader>X', '<cmd>XcodebuildPicker<cr>', 'All actions')
    map('<leader>xb', '<cmd>XcodebuildBuild<cr>', 'Build')
    map('<leader>xr', '<cmd>XcodebuildBuildRun<cr>', 'Build & run')
    map('<leader>xd', '<cmd>XcodebuildSelectDevice<cr>', 'Select device')
    map('<leader>xl', '<cmd>XcodebuildToggleLogs<cr>', 'Toggle logs')
    map('<leader>xt', '<cmd>XcodebuildTest<cr>', 'Run tests')
    map('<leader>xt', '<cmd>XcodebuildTestSelected<cr>', 'Run selected tests', 'v')
    map('<leader>xT', '<cmd>XcodebuildTestClass<cr>', 'Run test class')
    map('<leader>xe', '<cmd>XcodebuildTestExplorerToggle<cr>', 'Test explorer')
    map('<leader>xc', '<cmd>XcodebuildToggleCodeCoverage<cr>', 'Toggle coverage')
    map('<leader>xC', '<cmd>XcodebuildShowCodeCoverageReport<cr>', 'Coverage report')
    map('<leader>xx', '<cmd>XcodebuildQuickfixLine<cr>', 'Quickfix line')
    map('<leader>xa', '<cmd>XcodebuildCodeActions<cr>', 'Code actions')
    map('<leader>xq', function() Snacks.picker.qflist() end, 'Quickfix list')

    map('<leader>xD', dap.build_and_debug, 'Build & debug')
    map('<leader>xR', dap.debug_without_build, 'Debug without building')
    map('<leader>xk', dap.terminate_session, 'Stop debugger')
  end,
}
