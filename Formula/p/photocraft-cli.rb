class PhotocraftCli < Formula
  desc "Headless PhotoCraft engine to convert, inspect and batch-edit images"
  homepage "https://getartcraft.com/apps/photocraft"
  url "https://github.com/storytold/photocraft/archive/refs/tags/v0.24.2.tar.gz"
  sha256 "80049bb557843d9bc0b14ffefec55c0e4438c3d0739e9c7857344d28f5ff4fc2"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/photocraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "bada4bb8c8c6d91717fcad10434ff29778cf0778902f695257b12a91c4c9ddf4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2114cdb96300cfa12c1b363a73d2df860ff88857e0db8229ce7af0bb20f83ff8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "16a0296625f3039485cfb7ee9e47a14f724fbc92b63560a1acb84f6430e44715"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f3836ad386375c70581cf7f9d304e96da5cd3a0db82422e23f54caf44cefcd2c"
    sha256 cellar: :any,                 arm64_linux:       "aa681e5a0ab4c5e39cd5deb465b7c9a271d69f1cac49b3398d326605c7a1b22b"
    sha256 cellar: :any,                 x86_64_linux:      "61c383e5cb602423329bac58ebc5763018dd4975d7399a22d7a4a965225a18b2"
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
