class Wireshark < Formula
  desc "Network analyzer and capture tool - without graphical user interface"
  homepage "https://www.wireshark.org"
  url "https://www.wireshark.org/download/src/all-versions/wireshark-5.0.1.tar.xz"
  mirror "https://1.eu.dl.wireshark.org/src/all-versions/wireshark-5.0.1.tar.xz"
  sha256 "5be0b0432a0d9db9a178d71ac3f58b7fc6b53471bfcbdd18be93d4caf79aa251"
  license "GPL-2.0-or-later"
  revision 1
  compatibility_version 1
  head "https://gitlab.com/wireshark/wireshark.git", branch: "master"

  # Upstream indicates stable releases with an even-numbered minor (see:
  # https://wiki.wireshark.org/Development/ReleaseNumbers).
  livecheck do
    url "https://www.wireshark.org/download.html"
    regex(/href=.*?wireshark[._-]v?(\d+\.\d*[02468](?:\.\d+)*)\.t/i)
  end

  bottle do
    manifest_sha256 "2248974cc48a3c98048c54cebc8e793dd90b8c11b9210a5dce85653dcb0c05f2"
    sha256               arm64_golden_gate: "1cb2dd13ed09e9e0507a49eeec0621e56f6b037ef3318991e5b7749f3cf945f8"
    sha256               arm64_tahoe:       "809c00ae7252a3fe5314c5b71a971144fa3c16b55285f1b3e0c207b478eb4167"
    sha256               arm64_sequoia:     "4ff4415db85a5688adeca13c40c7d59ae4402b1dbdf4ad3994cec7cc13fae4e5"
    sha256               arm64_linux:       "04bb603833fa8d7d64e8e104512fd5390ae3f166eb57c0ce28736130fdc4b4ad"
    sha256 cellar: :any, x86_64_linux:      "a9d74aed46c19b44f70dbe516fc7bdf14444cc298096dc30f2308f914c710ca0"
  end

  depends_on "cmake" => :build
  depends_on "c-ares"
  depends_on "glib"
  depends_on "gnutls"
  depends_on "libgcrypt"
  depends_on "libmaxminddb"
  depends_on "libnghttp2"
  depends_on "libnghttp3"
  depends_on "libsmi"
  depends_on "libssh"
  depends_on "lua"
  depends_on "lz4"
  depends_on "pcre2"
  depends_on "speexdsp"
  depends_on "zstd"

  uses_from_macos "bison" => :build
  uses_from_macos "flex" => :build
  uses_from_macos "python" => :build
  uses_from_macos "krb5"
  uses_from_macos "libpcap"
  uses_from_macos "libxml2"

  on_macos do
    depends_on "libgpg-error"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    lua = dep("lua")
    plugindir = lib/"wireshark/plugins/#{version.major}-#{version.minor}"
    extcap_rpath = rpath(source: libexec/"wireshark/extcap")
    codecs_rpath = rpath(source: plugindir/"codecs")
    args = %W[
      -DENABLE_BROTLI=OFF
      -DENABLE_SNAPPY=OFF
      -DLUA_INCLUDE_DIR=#{lua.opt_include}/lua
      -DLUA_LIBRARY=#{lua.opt_lib}/#{shared_library("liblua")}
      -DCARES_INCLUDE_DIR=#{formula_opt_include("c-ares")}
      -DGCRYPT_INCLUDE_DIR=#{formula_opt_include("libgcrypt")}
      -DGNUTLS_INCLUDE_DIR=#{formula_opt_include("gnutls")}
      -DMAXMINDDB_INCLUDE_DIR=#{formula_opt_include("libmaxminddb")}
      -DBUILD_wireshark=OFF
      -DBUILD_logray=OFF
      -DENABLE_APPLICATION_BUNDLE=OFF
      -DENABLE_SEPARATE_PROJECT_NAME=ON
      -DCMAKE_INSTALL_RPATH=#{rpath};#{extcap_rpath}
      -DCMAKE_MODULE_LINKER_FLAGS=-Wl,-rpath,#{codecs_rpath}
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    system "cmake", "--install", "build", "--component", "Development"
  end

  def caveats
    <<~EOS
      This formula only installs the command-line utilities by default.

      Install Wireshark.app with Homebrew Cask:
        brew install wireshark-app

      If your list of available capture interfaces is empty
      (default macOS behavior), install ChmodBPF:
        brew install --cask wireshark-chmodbpf
    EOS
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <stdio.h>
      #include <ws_version.h>

      int main() {
        printf("%d.%d.%d", WIRESHARK_VERSION_MAJOR, WIRESHARK_VERSION_MINOR,
               WIRESHARK_VERSION_MICRO);
        return 0;
      }
    CPP
    system ENV.cxx, "-std=c++11", "test.cpp", "-I#{include}/wireshark", "-o", "test"
    output = shell_output("./test")
    assert_equal version.to_s, output
    system bin/"randpkt", "-b", "100", "-c", "2", "capture.pcap"
    output = shell_output("#{bin}/capinfos -Tmc capture.pcap")
    assert_equal "File name,Number of packets\ncapture.pcap,2\n", output
  end
end
