class FigcraftCli < Formula
  desc "Headless FigCraft design tool to inspect, export and script files, with MCP"
  homepage "https://getartcraft.com/apps/figcraft"
  url "https://github.com/storytold/figcraft/archive/refs/tags/v0.20.0.tar.gz"
  sha256 "2bb36bcc17080dc6a7bf6f1a252cdbcdb8a992960bd022157566f10d62d35585"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/figcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c527a3bbe8cf6a318ba7e670fe0d535f9db9bea907b103330401393cf19e6ec4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9419ed9052fa0c6aa44772bcd04a5b4b7566b5b66eb678ead8fbef80eff5d8d5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bfc8446b7a2108a479ad55915e90f23b28731b77a6044b1f1af6f5265750354c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0fabe23f3fe863811937cdd69d6e42ebf780f99196aea846967bb4db57544d20"
    sha256 cellar: :any,                 arm64_linux:       "bb11aea0c1742a9735e7cab4628f3d0d4e1683fda18bb5261e5b4342b6015ebc"
    sha256 cellar: :any,                 x86_64_linux:      "153c63bb8103c74f788fc2a7450882f732500375b51b736ab97d7a8a3257218a"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/figcraft-cli")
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
