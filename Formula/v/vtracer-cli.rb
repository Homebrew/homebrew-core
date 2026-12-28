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
