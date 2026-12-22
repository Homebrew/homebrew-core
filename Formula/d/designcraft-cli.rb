class DesigncraftCli < Formula
  desc "Headless DesignCraft CLI and MCP server to script, export and validate layouts"
  homepage "https://getartcraft.com/apps/designcraft"
  url "https://github.com/storytold/designcraft/archive/refs/tags/v0.23.0.tar.gz"
  sha256 "030f485826b2ffcdd15af65e1d956899cdc60f546a506e4d1467a55c7e183a21"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/designcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "df41a2f9a98e873f35c8f8b6b0fb141ff86acfad1a83789ce6e8fb5aac1900fa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "972e08ec55c2e2b89be7d5311a4f332286e0e61b8b199b26b612745a1c23b63a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c41236475e9b1dd9c1ad1e02a4bc6a6a640fe634012e28536867d69743e9c56b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3f03836270788cd43087ec92d2e2d5f87472f975fadd50e3b14e3b3f31dda195"
    sha256 cellar: :any,                 arm64_linux:       "18773c48caea005707d5792ac2b615d9535db727cc12e95d55bf4e4076ab7627"
    sha256 cellar: :any,                 x86_64_linux:      "8afe83bf1640013c882a867862623175531d01d815a9c2cbc5fa2750c19408fd"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/designcraft-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/designcraft-cli --version")

    (testpath/"page.dcs").write <<~EOS
      frame.create {"rect": [72, 72, 360, 200], "content": "text", "text": "Hello Homebrew"}
      frame.create {"rect": [72, 240, 200, 400], "shape": "ellipse"}
    EOS
    result = JSON.parse(shell_output("#{bin}/designcraft-cli script page.dcs --save test.designcraft"))
    assert_equal 2, result["completed"]

    doc = JSON.parse(shell_output("#{bin}/designcraft-cli run --in test.designcraft --cmd document.inspect"))
    assert_equal ["<text frame>", "<ellipse>"], doc["spreads"].first["items"].map { |item| item["kind"] }
    assert_equal "Hello Homebrew", doc["stories"].first["preview"]

    system bin/"designcraft-cli", "run", "--in", "test.designcraft", "--pdf-options", '{"standard":"x4"}',
           "--export", "test.pdf"
    assert JSON.parse(shell_output("#{bin}/designcraft-cli validate-pdf test.pdf"))["valid"]
  end
end
