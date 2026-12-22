class LuaLanguageServer < Formula
  desc "Language Server for the Lua language"
  homepage "https://luals.github.io"
  # pull from git tag to get submodules
  url "https://github.com/LuaLS/lua-language-server.git",
      tag:      "3.19.4",
      revision: "3118a3da0a6758930aa8586552dec61b4129132e"
  license "MIT"
  head "https://github.com/LuaLS/lua-language-server.git", branch: "master"

  bottle do
    manifest_sha256 "a69ad6e5ab83ba2c626ad4d865d8d43bc8187245277a602e4f8f0bc878d613e2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c259e4c25490742cac8d8070f4ce2a5b770c8ee70f0c514cbd53883320a88e87"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c16556ed4f30914e6bfa4241ac7f3abfca0c5a3b9341c87cc0eb34c8f4a1d2e0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "47952ac2a2b0cdf17df9ac86a7cc5e531717102c98735370dd2432c5392947d6"
    sha256 cellar: :any,                 arm64_linux:       "a5ee1854927b2c1591fb9c83c5f270ef56cfd6dcb2609e1a7afd83a2aa541c0a"
    sha256 cellar: :any,                 x86_64_linux:      "5f220d27593d6242f475ba8257a57bdb27e96186d0030313ac1af04a3e629d68"
  end

  depends_on "ninja" => :build

  deny_network_access!

  def install
    # Workaround until upstream can update bee.lua submodule
    color_h = ["3rd/bee.lua/3rd/fmt/fmt/color.h", "3rd/luamake/bee.lua/3rd/fmt/fmt/color.h"]
    inreplace color_h, '#include "format.h"', "\\0\n#include <algorithm>"

    # disable all tests by build script (fail in build environment)
    inreplace buildpath.glob("**/bee.lua/test/test.lua"),
      "os.exit(lt.run(), true)",
      "os.exit(true, true)"

    # remove git metadata from submodules
    rm_r Dir["meta/3rd/*/.git"]

    chdir "3rd/luamake" do
      system "compile/install.sh"
    end
    system "3rd/luamake/luamake", "rebuild"

    (libexec/"bin").install "bin/lua-language-server", "bin/main.lua"
    libexec.install "main.lua", "debugger.lua", "locale", "meta", "script"

    # Make sure `lua-language-server` does not need to write into the Cellar.
    (bin/"lua-language-server").write <<~BASH
      #!/bin/bash
      exec -a lua-language-server #{libexec}/bin/lua-language-server \
        --logpath="${XDG_CACHE_HOME:-${HOME}/.cache}/lua-language-server/log" \
        --metapath="${XDG_CACHE_HOME:-${HOME}/.cache}/lua-language-server/meta" \
        "$@"
    BASH
    libexec.install_symlink prefix/"changelog.md"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lua-language-server --version")
    with_test_process(bin/"lua-language-server", "--logpath=.") do
      sleep 5
      assert_path_exists testpath/"service.log"
      refute_predicate testpath/"service.log", :empty?
    end
  end
end
