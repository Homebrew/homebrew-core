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
