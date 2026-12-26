class CraftAnythingCli < Formula
  desc "Headless Craft Anything CLI and MCP server for reverse engineering apps"
  homepage "https://getartcraft.com/apps/craft-anything"
  url "https://github.com/storytold/craft-anything/archive/refs/tags/v0.7.0.tar.gz"
  sha256 "b44b1f4dc113a765877a6f35859487f42d4c38a13ebfe2bbeaab64eaee8f613f"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/craft-anything.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/craft-anything-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/craft-anything-cli --version")

    tools = JSON.parse(shell_output("#{bin}/craft-anything-cli commands")).map { |tool| tool["command"] }
    assert_includes tools, "core-target-triage"

    # Deep mode lets triage read the file's contents; it reads them and runs nothing.
    triage = JSON.parse(shell_output("#{bin}/craft-anything-cli --deep triage #{bin}/craft-anything-cli"))
    assert_equal "executable", triage["result"]["kind"]
    assert_equal OS.mac? ? "mach-o" : "elf", triage["result"]["format"]
    assert_equal 64, triage["result"]["bits"]
  end
end
