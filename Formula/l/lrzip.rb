class Lrzip < Formula
  desc "Compression program with a very high compression ratio"
  homepage "https://github.com/ckolivas/lrzip"
  url "https://github.com/ckolivas/lrzip/releases/download/v0.7.4/lrzip-0.7.4.tar.xz"
  sha256 "296b0987bfbb5060bc4dd5ca13f90ebe9ff38bb7a36fb42cccbe889dbc57b762"
  license "GPL-2.0-or-later"
  version_scheme 1
  head "https://github.com/ckolivas/lrzip.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "4423f5f4b4014ca50d1cdb23785b133fc643993d1013f275db505b1f790b9a12"
    sha256 cellar: :any, arm64_golden_gate: "9a35d79507baadb2cb8b88211b27835b08b56f5c59209102a9fd7e0bd8589fa4"
    sha256 cellar: :any, arm64_tahoe:       "fe9c3cc332864bc28ec5c767e33e07fb1a4ca7e6a3f8b9c32afb365fe43d5dec"
    sha256 cellar: :any, arm64_sequoia:     "969365b9d25df3f8898d4f13db4053e2dfec6641b952e3f8c5c43a781d50a62f"
    sha256 cellar: :any, arm64_linux:       "6e66551070c7bd5103e5cc53fff0819cf65607a43858a3ad88b810af00e00c9e"
    sha256 cellar: :any, x86_64_linux:      "58eda3f5f3067dbe37dfc2a01a145a9e55c408d534fde9d9c77b0b3225c6db47"
  end

  depends_on "lz4"
  depends_on "lzo"

  uses_from_macos "bzip2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  conflicts_with "lrzsz", because: "both install `lrz` binaries"

  deny_network_access!

  def install
    system "./configure", *std_configure_args
    system "make", "SHELL=bash"
    system "make", "install"
  end

  test do
    path = testpath/"data.txt"
    original_contents = "." * 1000
    path.write original_contents

    # compress: data.txt -> data.txt.lrz
    system bin/"lrzip", "-o", "#{path}.lrz", path
    path.unlink

    # decompress: data.txt.lrz -> data.txt
    system bin/"lrzip", "-d", "#{path}.lrz"
    assert_equal original_contents, path.read
  end
end
