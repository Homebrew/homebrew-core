class PhotocraftCli < Formula
  desc "Headless PhotoCraft engine to convert, inspect and batch-edit images"
  homepage "https://getartcraft.com/apps/photocraft"
  url "https://github.com/storytold/photocraft/archive/refs/tags/v0.24.5.tar.gz"
  sha256 "d0a6d1a4774d4b1d878531538e6dcb4db36a57ec866d77ec4ecab440a78e8d94"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/photocraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "41a4a052dc21f58515c1e61167995c45a08b4d75e61b4dac7d4b5232c7d35cf1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "10252d9afc1a0ec625a95e5189490dce0257efb522c0b81ff10a2732eea83cbd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2ddb5d33fec9957fb504875de287e05dcc3f8dd27a0f3670b5a19e66b8742f17"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "804bf73a49d89411986aab35220c8ff52256205523bdcda697771a35e38315c3"
    sha256 cellar: :any,                 arm64_linux:       "28768ad4525694bb637140b2c6f3f2c7d1d018b8a3b32d9ad0ce5a20d9cd2d0d"
    sha256 cellar: :any,                 x86_64_linux:      "4dccb4cf9e451f42bd07b274a526cebbd65b0435e51dccb11f3e1ad6f5ea3bd2"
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
