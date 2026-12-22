class DeckcraftCli < Formula
  desc "Headless DeckCraft CLI and MCP server to convert and script presentations"
  homepage "https://getartcraft.com/apps/deckcraft"
  url "https://github.com/storytold/deckcraft/archive/refs/tags/v0.20.0.tar.gz"
  sha256 "3eeca5e71c3ee75d050a4e6f9017921bcb59e1a643c775eabc7e33b3b54f2436"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/deckcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "fce14c88868beadbc9fa8e3e6a451c133923c0562663b5ec2b0b3e92a0a3a582"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e2b2c2eda9daead99bf5016b577c153dc5b546d1dff7be74d0bb16e25934bfe6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4e68c095a3ab92fb17977663ad4243407ea7c020e75508d139b9435a616b63b3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e182a3008b95e9ce6590dcae4e3782834c1f63e67ee5c922227d5386f0f5212b"
    sha256 cellar: :any,                 arm64_linux:       "1d6cc6b225956f21106dd76c9b2b00d621f7c73b1a680671a638dafae5abde17"
    sha256 cellar: :any,                 x86_64_linux:      "2c16ba1c7836ff56434a8aa5a8dbe5ed2a947f8e177eab4098448a4b19e11701"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/deckcraft-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/deckcraft-cli --version")

    system bin/"deckcraft-cli", "run", "--cmd", 'slide.new={"title":"Hello Homebrew"}', "--save", "test.pptx"
    titles = JSON.parse(shell_output("#{bin}/deckcraft-cli info test.pptx"))["slides"].map { |s| s["title"] }
    assert_includes titles, "Hello Homebrew"

    system bin/"deckcraft-cli", "convert", "test.pptx", "test.pdf"
    assert_equal "%PDF", (testpath/"test.pdf").binread(4)
  end
end
