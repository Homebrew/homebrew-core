class Lc0 < Formula
  desc "Open source neural network based chess engine"
  homepage "https://lczero.org/"
  url "https://github.com/LeelaChessZero/lc0.git",
      tag:      "v0.32.1",
      revision: "fd71a2d921b689c5f479d3227c3806c8e272d9c5"
  license "GPL-3.0-or-later"

  bottle do
    rebuild 3
    manifest_sha256 "a18323d08b430990bd24b55667240c58d651cb9ec2c39035891ebc30e4c24869"
    sha256 cellar: :any, arm64_golden_gate: "456e619ec26252405dedbe7c52f66c28041d475c8173a5a5383335e2f08edefc"
    sha256 cellar: :any, arm64_tahoe:       "dfcf8d16915ecb78df02f9e6a15cabb0801ca06f6f9a50d6215d6e888c0cfdbb"
    sha256 cellar: :any, arm64_sequoia:     "768e77df598501dc4a9e5101e1257af280581ae125f88d013cda854a45c7ca2a"
    sha256 cellar: :any, arm64_linux:       "b1648ad8f0c1d89f0c6096ad7c073c7a42c7cd76b1a9f86a62a27dabef2e0c01"
    sha256 cellar: :any, x86_64_linux:      "1a93866bbecf3dc8dedea5c51bc9028e0743bbb0a68648a40a72930da9d2b221"
  end

  depends_on "eigen" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "abseil"

  uses_from_macos "python" => :build # required to compile .pb files

  on_linux do
    depends_on "openblas"
    depends_on "zlib-ng-compat"
  end

  # We use "753723" network with 15 blocks x 192 filters (from release notes)
  # Downloaded from https://training.lczero.org/networks/?show_all=0
  resource "network" do
    url "https://storage.lczero.org/files/networks/3e3444370b9fe413244fdc79671a490e19b93d3cca1669710ffeac890493d198", using: :nounzip
    sha256 "ca9a751e614cc753cb38aee247972558cf4dc9d82c5d9e13f2f1f464e350ec23"
  end

  # Cherry-pick commit to unbundle Abseil
  patch do
    file "Patches/lc0/system-abseil.diff"
    type :cherry_pick
    resolves "https://github.com/LeelaChessZero/lc0/pull/2248"
  end

  deny_network_access!

  def install
    ENV.append_to_cflags "-I#{formula_opt_include("eigen")}/eigen3"

    args = ["-Dgtest=false", "-Dbindir=libexec"]

    if OS.mac?
      # Disable metal backend for older macOS
      # Ref https://github.com/LeelaChessZero/lc0/issues/1814
      args << "-Dmetal=disabled" if MacOS.version <= :big_sur
    else
      args << "-Dopenblas_include=#{formula_opt_include("openblas")}"
      args << "-Dopenblas_libdirs=#{formula_opt_lib("openblas")}"
    end

    system "meson", "setup", "build", *args, *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"

    bin.write_exec_script libexec/"lc0"
    resource("network").stage { libexec.install Dir["*"].first => "42850.pb.gz" }
  end

  test do
    assert_match "BLAS vendor:",
      shell_output("#{bin}/lc0 benchmark --backend=blas --nodes=1 --num-positions=1 2>&1")
    assert_match "Using Eigen",
      shell_output("#{bin}/lc0 benchmark --backend=eigen --nodes=1 --num-positions=1 2>&1")
  end
end
