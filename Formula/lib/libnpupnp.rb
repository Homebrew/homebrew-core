class Libnpupnp < Formula
  desc "C++ base UPnP library, derived from Portable UPnP, a.k.a libupnp"
  homepage "https://www.lesbonscomptes.com/upmpdcli/npupnp-doc/libnpupnp.html"
  url "https://www.lesbonscomptes.com/upmpdcli/downloads/libnpupnp-6.3.3.tar.gz"
  sha256 "4cbe4fcb1c4e44c3d1124ed75ec0c201adb4c332fd79a969f2eef94c109bfa8e"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://framagit.org/medoc92/npupnp.git", branch: "master"

  livecheck do
    url "https://www.lesbonscomptes.com/upmpdcli/downloads/"
    regex(/href=.*?libnpupnp[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "a90b020942dfecf6fabc7bdd42a7d7b35ef9d75cb8fd662d6d34ab2d3227d98c"
    sha256 cellar: :any, arm64_golden_gate: "c60bf5f6444b74166b642d12dbd06b1d0f7ad79af9bccdb09e7fd40970d9753f"
    sha256 cellar: :any, arm64_tahoe:       "4eb1f20ba29b2e295cf18f607c51950866edeb1602e156915a4e75c46ee801e7"
    sha256 cellar: :any, arm64_sequoia:     "a7b1e0c18b128dd9c54168cbc8a7c4563469310b194c5c05cb34192dbc0b6def"
    sha256 cellar: :any, arm64_linux:       "b8f64db2afc7eb78e56c7f365858bddcb7fe5c4a328b74feaa09a81cbfd28117"
    sha256 cellar: :any, x86_64_linux:      "9c23dfe6905791db0dbcf38866fae53cf908c3e4bddbcad6b94dc3107d3bd9e7"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "libmicrohttpd"

  uses_from_macos "curl"
  uses_from_macos "expat"

  allow_network_access! :test

  def install
    system "meson", "setup", "build", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
    pkgshare.install "test/test_init.cpp"
  end

  test do
    system ENV.cxx, "-std=c++17", pkgshare/"test_init.cpp", "-o", "test",
                    "-I#{include}/npupnp", "-L#{lib}", "-lnpupnp"
    output = shell_output("./test")
    assert_match "NPUPNP_VERSION_STRING = \"#{version}\"", output
    assert_match "UPnP Initialized OK", output
  end
end
