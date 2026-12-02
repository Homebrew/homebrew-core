class Freediameter < Formula
  desc "Open source Diameter (Authentication) protocol implementation"
  homepage "https://github.com/freeDiameter/freeDiameter"
  url "https://github.com/freeDiameter/freeDiameter/archive/refs/tags/2.0.0.tar.gz"
  sha256 "2aa4d757101d7ef0ffb6d07e890efd96897d5ce58873b2dbbe1e90542260c1ed"
  license "BSD-3-Clause"
  head "https://github.com/freeDiameter/freeDiameter.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c757c180e03799d03f973e34895a9800ff4e40ddcd573a62ab5192f96c30fb28"
    sha256 cellar: :any, arm64_golden_gate: "1b172ce20b521351bca77d434bd880a96790b369a00d734b654641effff7b1a0"
    sha256 cellar: :any, arm64_tahoe:       "349378836b642aab9d4b4d5fc2341482e4a16750f8009c4e4ea258c022a6a833"
    sha256 cellar: :any, arm64_sequoia:     "c67fa43d4264d7afb2524f36244bcb55a89c8e31ffeec223e49754e33cbeba58"
    sha256 cellar: :any, arm64_linux:       "ca200a45b16fef9b04883c2b41db43d5182806009600d42932d73c41313fe1d8"
    sha256 cellar: :any, x86_64_linux:      "f7cec74750cdf60bc213a3e19ae46a36e909c22d24e5df80ba141c71167fe6cd"
  end

  depends_on "bison" => :build # needs bison 3.x
  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "gnutls"
  depends_on "libgcrypt"
  depends_on "libidn2"

  uses_from_macos "flex" => :build

  # cmake rpath patch
  patch do
    url "https://github.com/freeDiameter/freeDiameter/commit/3037ee7735b969d106b197818c1a5bcdb4586d77.patch?full_index=1"
    sha256 "146a8e6586b1a1146f06771129609583d43a792bbd94eea7a3c0348f02eb26b2"
    type :unofficial
    resolves "https://github.com/freeDiameter/freeDiameter/pull/84"
  end

  deny_network_access!

  def install
    args = %W[
      -DDEFAULT_CONF_PATH=#{etc}
      -DDISABLE_SCTP=ON
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    cp "doc/freediameter.conf.sample", "freeDiameter.conf"
    etc.install "freeDiameter.conf"
    doc.install Dir["doc/*"]
    pkgshare.install "contrib"
  end

  def caveats
    <<~EOS
      To configure freeDiameter, edit #{etc}/freeDiameter.conf to taste.

      Sample configuration files can be found in #{doc}.

      For more information about freeDiameter configuration options, read:
        http://www.freediameter.net/trac/wiki/Configuration

      Other potentially useful files can be found in #{opt_pkgshare}/contrib.
    EOS
  end

  service do
    run opt_bin/"freeDiameterd"
    keep_alive true
    require_root true
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/freeDiameterd --version")
  end
end
