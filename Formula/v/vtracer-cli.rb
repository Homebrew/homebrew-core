class VtracerCli < Formula
  desc "Convert raster images to vector graphics"
  homepage "https://github.com/visioncortex/vtracer"
  url "https://github.com/visioncortex/vtracer/archive/refs/tags/1.1.0.tar.gz"
  sha256 "cfc6963ac3dd1c4060d2d6a1e19421aa1ebae22e4b5babdc00a3fe0cdfe14d6e"
  license "MIT"
  head "https://github.com/visioncortex/vtracer.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "5227c09a3f02caac3ac6543421a9f7d7043b3d1892b8c4eff498e99ea5774b7d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a9c9687f379c4f9f884f73373f12bdf5313cfbba910a532b9d620f772e72964a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e280f25b4ec00d127a4909cf206a616029c0ff107f1f322484ddfcdfcceb9bb5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bc42a6b2082ef49b2233f6cf3cb75c69a1544a026bb3379a053014fc8d23a2d2"
    sha256 cellar: :any,                 arm64_linux:       "c3c781aee5afe3a1faeda0898310b1d0f34de21788e6d81e4db5b9b6636dca72"
    sha256 cellar: :any,                 x86_64_linux:      "8d1a2608a76ad48603967f156ab4f111c3ade80e3061846a916951474d864608"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/vtracer-cli")
  end

  test do
    red = [255, 0, 0].pack("C*")
    blue = [0, 0, 255].pack("C*")
    pixels = ((red * 16) + (blue * 16)) * 32
    (testpath/"input.ppm").binwrite("P6\n32 32\n255\n" + pixels)

    system bin/"vtracer", "--input", "input.ppm",
                         "--output", "output.svg",
                         "--optimize", "0"

    svg = (testpath/"output.svg").read
    assert_match "<svg", svg
    assert_match "<path", svg
    assert_match(/#ff0000/i, svg)
    assert_match(/#0000ff/i, svg)
  end
end
