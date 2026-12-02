class DesigncraftCli < Formula
  desc "Headless DesignCraft CLI and MCP server to script, export and validate layouts"
  homepage "https://getartcraft.com/apps/designcraft"
  url "https://github.com/storytold/designcraft/archive/refs/tags/v0.22.0.tar.gz"
  sha256 "3898b5d7c6dfcedbf49a314514992aa04f294f5ad6fd8eeead8f66b0ca7e7db8"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/designcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "423d8f6409e6407fcee413fe59b5f06dc0a0dc21b3e20b73b2641923b53e9070"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dd2dddcecd31cef740f5971e4b250405799942f4e96a9d5a15dba62af9cc75a7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9a1247af15f7e613918267a3cf4395eb9418990c7a580709e0ab5ea39090cb5a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4d7a330743234ccd727033839bed75c9abc00fb6863b7650bac1e80aff808466"
    sha256 cellar: :any,                 arm64_linux:       "deeabec6d76c0f21ee165a5b15ba11c52e8ef4814a4377b81441e4db10e4879a"
    sha256 cellar: :any,                 x86_64_linux:      "fd011880ced1f5fc52a2e98788c630c146768d09d1c1beb729a0fcefe2383056"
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
