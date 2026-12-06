class PhotocraftCli < Formula
  desc "Headless PhotoCraft engine to convert, inspect and batch-edit images"
  homepage "https://getartcraft.com/apps/photocraft"
  url "https://github.com/storytold/photocraft/archive/refs/tags/v0.24.1.tar.gz"
  sha256 "025da6a95a42e464fbe6807ed94c6d3787a738d1e44f46176bd8b5e3542295c8"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/photocraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "128cc540e47cc480aaa062c0e6d78228ee44fd15ea2e472e2600fccb1101ca2e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3a648207e35cc9b034fe6b983914d4115a4e6e2b32d187cff18b031e5aa3e89c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "97e6ed068bce856621240a1a4645625ca5b32424deefadbae690f3b59418e80e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d2278da65bcaf99691576533dbdee4d0de002e3aa14af30803219e7504bd2ef8"
    sha256 cellar: :any,                 arm64_linux:       "763ae0a9dd977dd2fd2e169b431912e5ecaab36b3f330b271c41f788ec9b1a47"
    sha256 cellar: :any,                 x86_64_linux:      "046896085fb95279aa033d956a3e4ca3f08910ad99170c51fe0d9dfabcabf62b"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/photocraft-cli", features: "heif")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/photocraft-cli --version")

    system bin/"photocraft-cli", "run", "--new", '{"width":16,"height":12}',
           "--cmd", "layer.new.layer", "--out", "test.pcraft"
    info = JSON.parse(shell_output("#{bin}/photocraft-cli info test.pcraft --compact"))
    assert_equal [16, 12], [info["width"], info["height"]]
    assert_equal ["Layer 1", "Background"], info["layers"].map { |layer| layer["name"] }

    system bin/"photocraft-cli", "convert", "test.pcraft", "test.png"
    assert_equal "\x89PNG".b, (testpath/"test.png").binread(4)
  end
end
