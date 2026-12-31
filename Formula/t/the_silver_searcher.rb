class TheSilverSearcher < Formula
  desc "Code-search similar to ack"
  homepage "https://geoff.greer.fm/ag/"
  url "https://github.com/ggreer/the_silver_searcher/archive/refs/tags/3.0.0.tar.gz"
  sha256 "50febb843ebba736713e040a928089223dca49999d6b7bbbc9fecb90babac6ec"
  license "Apache-2.0"
  head "https://github.com/ggreer/the_silver_searcher.git", branch: "master"

  bottle do
    manifest_sha256 "c0c82b94c4fa1632aa4bcd3fd7e06236b14c991a344a6bdadd90d0515030a367"
    sha256 cellar: :any, arm64_golden_gate: "6646ac5fa43ca63c185b8a5219b5a6597a96164be4168e3672f20a80d25a64b9"
    sha256 cellar: :any, arm64_tahoe:       "34d4f82ff23223d29f411080fa08d46d7939f96a6673c4e6cfe04a7f06662514"
    sha256 cellar: :any, arm64_sequoia:     "5da662ea429563fa0e32b970cc21b70cfdd9c40e9e0ff42201c4f7a977bb9d41"
    sha256 cellar: :any, arm64_linux:       "999123491327e6ad2aeedd834c37899e2c6493a94e1e2ae48c143775b5ff42cd"
    sha256 cellar: :any, x86_64_linux:      "1c6ebeb0af29cfe894dfba86f34b8dbf461a17ca825c7630d0020f4b2dfb7f6a"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "pkgconf" => :build
  depends_on "pcre2"
  depends_on "xz"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    ENV.append_to_cflags "-fcommon" if ENV.compiler.to_s.start_with?("gcc")
    # Stable tarball does not include pre-generated configure script
    system "./autogen.sh"
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make"
    system "make", "install", "bashcompdir=#{bash_completion}"
  end

  test do
    (testpath/"Hello.txt").write("Hello World!")
    system bin/"ag", "Hello World!", testpath
  end
end
