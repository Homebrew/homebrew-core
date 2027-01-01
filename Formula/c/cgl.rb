class Cgl < Formula
  desc "Cut Generation Library"
  homepage "https://github.com/coin-or/Cgl"
  url "https://github.com/coin-or/Cgl/archive/refs/tags/releases/0.60.11.tar.gz"
  sha256 "2d57d139c6b777724d7ce7022f58274a8ea7deac8c68973f0ca10a2c78b537c0"
  license "EPL-2.0"
  compatibility_version 1

  livecheck do
    url :stable
    regex(%r{^releases/v?(\d+(?:\.\d+)+)$}i)
  end

  bottle do
    manifest_sha256 "89f40a7d30341c4945dc795915a2cbea58bcf13991b430ee387f4ec6db0becbf"
    sha256 cellar: :any, arm64_golden_gate: "2789a5d8fb428f02de10516fa5526e747cbe6b8ff2c99546fe9a52fdbd3fb913"
    sha256 cellar: :any, arm64_tahoe:       "73418eaaba23209a24443324cdcd6b12c42bb28db9f99bcfc76aee10c894d5b8"
    sha256 cellar: :any, arm64_sequoia:     "0308bdaaf8e37309b15f32552f92fb4875aad63e421d3d3b5ccf80669a26d73d"
    sha256 cellar: :any, arm64_linux:       "fc60108af9d98ef59557bc4a1361ba64aed1c572f77f928716afcc4080cedae0"
    sha256 cellar: :any, x86_64_linux:      "bc2b0d6045bfa89e11e12816194dcafd460779fe75e8c0065d67625956ab609d"
  end

  depends_on "pkgconf" => [:build, :test]

  depends_on "clp"
  depends_on "coinutils"
  depends_on "osi"

  on_macos do
    depends_on "openblas"
  end

  resource "homebrew-coin-or-tools-data-sample-p0033-mps", :test do
    url "https://raw.githubusercontent.com/coin-or-tools/Data-Sample/releases/1.2.12/p0033.mps"
    sha256 "8ccff819023237c79ef32e238a5da9348725ce9a4425d48888baf3a0b3b42628"
  end

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules", "--includedir=#{include}/cgl", *std_configure_args
    system "make", "install"

    pkgshare.install "Cgl/examples"
  end

  test do
    resource("homebrew-coin-or-tools-data-sample-p0033-mps").stage testpath
    cp pkgshare/"examples/cgl1.cpp", testpath

    pkg_config_flags = shell_output("pkg-config --cflags --libs cgl").chomp.split
    system ENV.cxx, "-std=c++11", "cgl1.cpp", *pkg_config_flags, "-o", "test"
    output = shell_output("./test p0033 min")
    assert_match "Cut generation phase completed", output
  end
end
