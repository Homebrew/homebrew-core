class Wireshark < Formula
  desc "Network analyzer and capture tool - without graphical user interface"
  homepage "https://www.wireshark.org"
  url "https://www.wireshark.org/download/src/all-versions/wireshark-5.0.0.tar.xz"
  mirror "https://1.eu.dl.wireshark.org/src/all-versions/wireshark-5.0.0.tar.xz"
  sha256 "59d896be406d75f1d2e43d461f9804ffcba6218242a8a1fd4bb2cfda3f1e2b8a"
  license "GPL-2.0-or-later"
  compatibility_version 1
  head "https://gitlab.com/wireshark/wireshark.git", branch: "master"

  # Upstream indicates stable releases with an even-numbered minor (see:
  # https://wiki.wireshark.org/Development/ReleaseNumbers).
  livecheck do
    url "https://www.wireshark.org/download.html"
    regex(/href=.*?wireshark[._-]v?(\d+\.\d*[02468](?:\.\d+)*)\.t/i)
  end

  bottle do
    manifest_sha256 "9f765d67f033492321b5a60aa1ad613d56cf7e575ac6bff5c1686d9a16995b15"
    sha256               arm64_golden_gate: "234c138a55829380e515afe9a56b78f3223bf4ced7a8552afeb44b212074b97f"
    sha256               arm64_tahoe:       "eed571819be6897b7c75fc79e4ff595eedac577ff6d3e7e95db861d2bf4e16b3"
    sha256               arm64_sequoia:     "c1de54e6121544345a49f76f259a949e213129dc4842930e5fbea12a19cecf99"
    sha256               arm64_linux:       "1a570beb1466cfe6f78d5e3ff9f6a9567d0dc8b7098a64538ded1d57aea1faab"
    sha256 cellar: :any, x86_64_linux:      "b4166ca36da849345f57177be1ddfc6dfd5b7c333257afdec90b1bc9c8e9a39d"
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
