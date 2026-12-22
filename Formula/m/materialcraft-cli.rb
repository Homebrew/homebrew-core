class MaterialcraftCli < Formula
  desc "Headless MaterialCraft CLI and MCP server to cook, export and render materials"
  homepage "https://getartcraft.com/apps/materialcraft"
  url "https://github.com/storytold/materialcraft/archive/refs/tags/v0.5.1.tar.gz"
  sha256 "77ffbac54d1ecaea915d63ad6977f76d1cf4032e6046561d69ce981298266745"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/materialcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "6b8ae8d5f661c391309786d7c71cb7f89657675c1c85c0d0b4bcee611981d4b3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "458cef129be1c78681489c0e3d19fb07eb35b9bbabe11384a0108b4e81e30fcd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5ce9ece51506f5f8f26c14754bf71fb925504c744298baf23d8362bf99ee3380"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "eed659de0d2ccba21fe156cb1f97bf38796216c217ad6468138b75a9298457eb"
    sha256 cellar: :any,                 arm64_linux:       "92f368600109e19178e78f521d872851cc15627f33d44ba9042ccf0019c8829d"
    sha256 cellar: :any,                 x86_64_linux:      "b4689bb35013dd12148156765b692f069451b270d48e81be0ec384253a30e4d7"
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
