class PhotocraftCli < Formula
  desc "Headless PhotoCraft engine to convert, inspect and batch-edit images"
  homepage "https://getartcraft.com/apps/photocraft"
  url "https://github.com/storytold/photocraft/archive/refs/tags/v0.24.0.tar.gz"
  sha256 "273c6b5ca1323f9f3637edd5e4321c60dc9c480fb86b50756bf82de5660793a7"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/photocraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "031172be58b052b1443f12439d99ab65986f1d6ec1a03802f6f14aeb51c2aa58"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "977459b5e1cb7dc4c4d3a84f38e90f1ba4ae89f9ca83caba6b99a7c62381b53c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a315f6da6daa9a9fe5d4258b8b06594eac0e973760b66306f07d4a82f3d1c645"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "379053a42dcc6c74ac92f945f49220b8927628b1d405fc605c80d0c5fb997075"
    sha256 cellar: :any,                 arm64_linux:       "38e31477aba8d74c74ff6f8e09b108a7fffdfc8c85b2ae88bbb6bfb79923aa61"
    sha256 cellar: :any,                 x86_64_linux:      "008c588ef176fbe92271225e2c0e1eb4238b3891be7ff3110144d1d7f660b173"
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
