class Ngt < Formula
  desc "Neighborhood graph and tree for indexing high-dimensional data"
  homepage "https://github.com/NGT-labs/NGT"
  url "https://github.com/NGT-labs/NGT/archive/refs/tags/v2.9.1.tar.gz"
  sha256 "495654743e56a33ac7fa4adb2708cfb732ad5ecbcb468ca66ccb675828d43f42"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "674701ab7a605072130d90b99bf1e3c022f66e6f137ea6b957b35c27d82e6c0a"
    sha256 cellar: :any, arm64_golden_gate: "91bb5d6199778818f009874131ed0aa7b242aaecc93e548284b01e3f2424fb7c"
    sha256 cellar: :any, arm64_tahoe:       "3c20223ebcd4114db895961f12cf8d9752f17100b94bcb7bf706600695535586"
    sha256 cellar: :any, arm64_sequoia:     "610a84f6557c27b1827f91784b0d13ebcec986fcb27ab1035e252bea343983fb"
    sha256 cellar: :any, arm64_linux:       "4c6d9decde927ab61d01181c262ca68745b25f31e1111217a95ae8ca7d92c7af"
    sha256 cellar: :any, x86_64_linux:      "e40739efd22ef5de3f1d5dd4646dd154dd8a31551c5af5d6d1081f8ce0c097a9"
  end

  depends_on "cmake" => :build

  on_macos do
    depends_on "libomp"
  end

  on_linux do
    depends_on "openblas"
  end

  deny_network_access!

  def install
    args = %W[
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DNGT_BFLOAT_DISABLED=ON
      -DNGT_MARCH_NATIVE_DISABLED=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "data"
  end

  test do
    cp_r (pkgshare/"data"), testpath
    system bin/"ngt", "-d", "128", "-o", "c", "create", "index", "data/sift-dataset-5k.tsv"
  end
end
