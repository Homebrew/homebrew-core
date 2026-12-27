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

  bottle do
    manifest_sha256 "69b91bc62e5d538d54d73f3cd87e5ff73be51ecc990159cb49d1c1bf6e331a45"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "df54e105db5b06923fc9c60a1cd4f506bd8282e2103dad6d94c704acacedc31c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "52276976c8aa067d3c5d72fd3ee92cafa816dc669a7f30912edf3f0af8e54f22"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ac68cb7731554cbb67bebb2fb10db368f460218aa66d51ee620a60b37d0d9aed"
    sha256 cellar: :any,                 arm64_linux:       "dc2ad6acc20c6e37fb3985482b74daf39ab8c3e770cfebaefe142fceb4de2b2e"
    sha256 cellar: :any,                 x86_64_linux:      "d2eae02c7911c0ad333c609a2edfe7fe5402fa2f64c150051f40bd246b3ab0ba"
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
