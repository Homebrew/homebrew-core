class MaterialcraftCli < Formula
  desc "Headless MaterialCraft CLI and MCP server to cook, export and render materials"
  homepage "https://getartcraft.com/apps/materialcraft"
  url "https://github.com/storytold/materialcraft/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "0b3f0c69b11eb904e3b611ece4f5ca1f6a7e0a143057b86646af98d2d0634a92"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/materialcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d5d7aa0841dad7f07d9005af235fe101081c0c43c8360909769cc96a78402267"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0dab5778b888d71a2a628cd4499708712af1810ae00ae361e339008044bdcda8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e0f45300640292b9c37b3b83de84526bcd810036f9f30f867798d6ac829d6da4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "078140904d2c50731fac6e326a3d9d193d4be1085c5b522abf928a576ee67e4c"
    sha256 cellar: :any,                 arm64_linux:       "32616c998b39ac391ab0324865b30e4274ec6b481dd4b7c214c0e17ca21d6054"
    sha256 cellar: :any,                 x86_64_linux:      "b581e706c8636b7f45d137a8deeda9426002b8ed045061e0121a43b2a2a37827"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/materialcraft-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/materialcraft-cli --version")

    system bin/"materialcraft-cli", "new", "pbr", "test.sbs", "--size", "256", "--name", "Brew"
    graph = JSON.parse(shell_output("#{bin}/materialcraft-cli info test.sbs"))["graphs"].first
    assert_equal ["material", "Brew"], graph.values_at("kind", "name")

    files = JSON.parse(shell_output("#{bin}/materialcraft-cli export test.sbs out --format png"))["files"]
    assert_includes files, "out/Brew_basecolor.png"
    png = (testpath/"out/Brew_basecolor.png").binread
    assert_equal "\x89PNG".b, png[0, 4]
    assert_equal [256, 256], png[16, 8].unpack("NN")
  end
end
