class PhotocraftCli < Formula
  desc "Headless PhotoCraft engine to convert, inspect and batch-edit images"
  homepage "https://getartcraft.com/apps/photocraft"
  url "https://github.com/storytold/photocraft/archive/refs/tags/v0.24.3.tar.gz"
  sha256 "e5b106d539f606484940c3450fffa1d0290c3a68298a2234b1aabc5d216d08cc"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/photocraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "57ee565e5552027387dd3213d4a18c73f5e93d8329771ecb65400a038d65682c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "55057416cb1f15190f24c9ab5604b45bbf49385ae6dc1b2b82ec39fdd0be334f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cd7e3aad493a3f8cd7d3ce79e9b79270b2792dceb45996627419f49bb2b18614"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0e5cd337a03f6c2949b0282e0c9f68d88e65386c603e04c870b83669440b32fb"
    sha256 cellar: :any,                 arm64_linux:       "774ea3f7f916cc34727516810e309ba17f96eeba6e6e723f247bbfad75ee258e"
    sha256 cellar: :any,                 x86_64_linux:      "f6c8dddc07dcee8e1d4b59d1a0d076dc2c0c8d4392074e5f2f135aac6280ddc8"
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
