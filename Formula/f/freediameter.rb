class Freediameter < Formula
  desc "Open source Diameter (Authentication) protocol implementation"
  homepage "https://github.com/freeDiameter/freeDiameter"
  url "https://github.com/freeDiameter/freeDiameter/archive/refs/tags/2.0.1.tar.gz"
  sha256 "e979393ace2601552f1f479d85b17105dd0103d56f40eff92fe075881eaf424d"
  license "BSD-3-Clause"
  head "https://github.com/freeDiameter/freeDiameter.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "f317666c4a5f7ac82d500f8ba8eae83d892856c8ed67dc2c988d2dc31cba6975"
    sha256 cellar: :any, arm64_golden_gate: "3a97170d4266bad65136d5f7388cad5742eacdc0b7743706f7f9d9d31037bf9f"
    sha256 cellar: :any, arm64_tahoe:       "501c29fcf63a4fa80e9f751ce7295dddda35f8e119886c6c4d8b765663a0777b"
    sha256 cellar: :any, arm64_sequoia:     "5a4a8f4893cceb431be7f1558be6182747825669d1524b653f46eb57383c6bb3"
    sha256 cellar: :any, arm64_linux:       "c52f1f154ff2e5cd9edbd67069a1dbe92920c6b02242a5d9caaaa5b2e02bec6d"
    sha256 cellar: :any, x86_64_linux:      "f73b2e1e7d355d3e0c915326f199f73bbf485d7725bbb8aad91baf807f564f62"
  end

  depends_on "bison" => :build # needs bison 3.x
  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "gnutls"
  depends_on "libgcrypt"
  depends_on "libidn2"

  uses_from_macos "flex" => :build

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
