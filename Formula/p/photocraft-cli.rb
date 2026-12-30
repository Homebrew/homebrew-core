class PhotocraftCli < Formula
  desc "Headless PhotoCraft engine to convert, inspect and batch-edit images"
  homepage "https://getartcraft.com/apps/photocraft"
  url "https://github.com/storytold/photocraft/archive/refs/tags/v0.24.6.tar.gz"
  sha256 "d07697ebbc992b8a2bb6dc7d02c5e58aa898812ceef686131c1ecb1db519c34d"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/photocraft.git", branch: "main"

  # Upstream marks stable tags as "pre-release" on GitHub before the release
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c483c7aa3d5d88fb4380fce7385e3d96bf8522518cbe466aa350d4d956964624"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a485f9472eba644b33925432da50542292d0e0efaa3acee2a8e2293b3dcc270d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "440f8751afac663bc5131d08bca99e9aa0db4f6aff12bf3979dac17058062e7a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "59daa502ac79f0b505a46dc87d744cb23d54bae6103d0e5285ee97106bd61aaa"
    sha256 cellar: :any,                 arm64_linux:       "a9aba27bd35013e2f3db09efcbb781e89dcd102bbd70df0e85fc3b9f28829aa2"
    sha256 cellar: :any,                 x86_64_linux:      "d83697080bf6fb74169d06e75ff9f2ed37e8cecfb06d2050bc6bcb59681ed81a"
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
