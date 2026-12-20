class FigcraftCli < Formula
  desc "Headless FigCraft design tool to inspect, export and script files, with MCP"
  homepage "https://getartcraft.com/apps/figcraft"
  url "https://github.com/storytold/figcraft/archive/refs/tags/v0.21.0.tar.gz"
  sha256 "1a83289567de6ec860426f3020d9d572a42180b6744894024b0dc6466a112527"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/figcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "658451ba14f16d303d7251f91a65d5f88b59bc3c604c6b9d82d0b75517d41279"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "153c624610c6d5a96c0668cf06d1e8d16f08d37ea2f0e6c098ab345e655b98d7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "989baec58a06243a78f77a7ae6130968ef8f2d370f3b97dd26b93a163332156b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aee2f9727751d8596ecf03fa580761975faee8b32280711e9be070e396a24cd1"
    sha256 cellar: :any,                 arm64_linux:       "31f2f78a9b59c5347da07a95dccd13bc9c90bd1abf6546a71558da8f82c9dff4"
    sha256 cellar: :any,                 x86_64_linux:      "d4cb9e0f36d4b956f8e3b284f3cc16bdac8ca371f3da9b78f0d46351afb5975e"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/figcraft-cli")

    # Shell completions and man pages, generated from the CLI's clap definition by the
    # project's own example.
    system "cargo", "run", "--locked", "--release", "--package", "figcraft-cli",
           "--example", "man-and-completions", "--", buildpath/"cli-docs"
    bash_completion.install "cli-docs/figcraft-cli.bash" => "figcraft-cli"
    zsh_completion.install "cli-docs/_figcraft-cli"
    fish_completion.install "cli-docs/figcraft-cli.fish"
    man1.install Dir["cli-docs/*.1"]
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/figcraft-cli --version")

    (testpath/"script.jsonl").write <<~JSONL
      {"command":"frame.create","params":{"x":0,"y":0,"width":100,"height":50,"name":"A","props":{"fill":"#ff0000"}}}
      {"command":"frame.create","params":{"x":200,"y":0,"width":30,"height":30,"name":"B"}}
    JSONL
    output = shell_output("#{bin}/figcraft-cli run script.jsonl --out doc.figcraft --no-system-fonts")
    assert_equal [true, true], output.lines.map { |line| JSON.parse(line)["ok"] }

    info = JSON.parse(shell_output("#{bin}/figcraft-cli info doc.figcraft --json --no-system-fonts"))
    frames = info["pages"].first["frames"]
    assert_equal %w[A B], frames.map { |frame| frame["name"] }.sort

    system bin/"figcraft-cli", "export", "doc.figcraft", "-o", "out", "--no-system-fonts"
    png = (testpath/"out/A.png").binread
    assert_equal "\x89PNG".b, png[0, 4]
    assert_equal [100, 50], png[16, 8].unpack("NN")
  end
end
