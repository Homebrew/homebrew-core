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
    manifest_sha256 "dff787a784fdafc7a7884dd6e36a3fa7258eecbcb18ce06a412feed286855775"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "49b61c1a8b0b68112d12eda4ce356b2db099e9c6f075a9fdbe743d514feeea65"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a66257688e6c4ca6ff08f0d9a57288a31f22c5cbc4ed2092ca54fbb174953458"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c3960202d6499d5f447a0f6837ce18c4d9bffcd8c17de7e3b65b58398495b37a"
    sha256 cellar: :any,                 arm64_linux:       "87664398b6a451eba291678acaf4fb405c8036eb7f9f0e12504518de0edc4a16"
    sha256 cellar: :any,                 x86_64_linux:      "d6a9916b29fc60570d604247e5a4fca45b529419b98227721826c076b7ba23c6"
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
