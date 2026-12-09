class PhotocraftCli < Formula
  desc "Headless PhotoCraft engine to convert, inspect and batch-edit images"
  homepage "https://getartcraft.com/apps/photocraft"
  url "https://github.com/storytold/photocraft/archive/refs/tags/v0.24.4.tar.gz"
  sha256 "36cb40591d333d432527cff6ce46dc7063f8014b120dac4f1b54dd111d91bae6"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/photocraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7cccffd7ade0823332dd2cfc4e54c5de27fa08f88771a49f3cc4330a62ef346c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "18f37af88240331756438038f6142cb53863d3028e8e43ca02fdcc10b0e45a04"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a1252c11df199ed9d71b05933c5f8eb01ee9d06a3d886703f63d9a8d0e791af5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bdecc752f4a5fc2a659baffd02a5f58d52eccd8e171585726f27986673133378"
    sha256 cellar: :any,                 arm64_linux:       "f6730e7a386ce1b95f39f12bc3f64872d81749146dda0f5cbe0ecce93a83c069"
    sha256 cellar: :any,                 x86_64_linux:      "af368f5f1805131471f61c5b6cddd91c76c199f37d3fd50459ed67d47e4720c7"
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
