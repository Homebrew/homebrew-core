class Decker < Formula
  desc "HyperCard-like multimedia sketchpad"
  homepage "https://beyondloom.com/decker/"
  url "https://github.com/JohnEarnest/Decker/archive/refs/tags/v1.74.tar.gz"
  sha256 "3100898629867ba6ec194a1284af8f50f09e2112e333e8a6662aac6025425897"
  license "MIT"

  bottle do
    manifest_sha256 "45fd065817aa11d1460345a6f6079009f7fa7332114c25b9589dcb3c6035b6a3"
    sha256 cellar: :any, arm64_golden_gate: "7b505191cde81dd3c61a1c111f6add493838c2be3705eba51fc9fe305661a06e"
    sha256 cellar: :any, arm64_tahoe:       "27ca12e616b855bde58a86dc3faaf6e545a5f1801b6290018b5b6a91e7497d16"
    sha256 cellar: :any, arm64_sequoia:     "709f0c0544397e887045f500ced33c5ba593dcbed606d3ce42a601d558421c6c"
    sha256 cellar: :any, arm64_linux:       "8374bca0512ac1cf770548bd5be1b48b5474586e2a8f0e1d9991eb37e4a76748"
    sha256 cellar: :any, x86_64_linux:      "d3d8ea9cc859fe9c6a2ded111daa7d22b42623a7427bb714fa5e1926db8f15ea"
  end

  depends_on "sdl2-compat"
  depends_on "sdl2_image"

  on_linux do
    depends_on "vim" => :build # uses xxd
  end

  deny_network_access!

  def install
    extra_flags = "-I#{HOMEBREW_PREFIX}/include/SDL2"
    system "make", "EXTRA_FLAGS=#{extra_flags}", "lilt"
    system "make", "EXTRA_FLAGS=#{extra_flags}", "decker"
    system "make", "PREFIX=#{prefix}", "install"
    pkgshare.install "examples"
  end

  test do
    assert_match '"depth":', shell_output("#{bin}/lilt #{pkgshare}/examples/lilt/mandel.lil")
  end
end
