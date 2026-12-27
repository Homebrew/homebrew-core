class Osslsigncode < Formula
  desc "OpenSSL based Authenticode signing for PE/MSI/Java CAB files"
  homepage "https://github.com/mtrojnar/osslsigncode"
  url "https://github.com/mtrojnar/osslsigncode/archive/refs/tags/2.17.tar.gz"
  sha256 "f7cac329d3bf1330ddc47f4ecea1ba5179757b5cf86663f4d27cd0d9253c1fcf"
  license "GPL-3.0-or-later"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d915212626300f846b7e1966ecf1a1c2451bf6fe6e3030ce480599b0bfd43b7d"
    sha256 cellar: :any, arm64_golden_gate: "ff42e84dcab25454c061b808787f745bd104db425c60dbc1761ec7e1031cfa36"
    sha256 cellar: :any, arm64_tahoe:       "f75abf4a5c7ecf3a65cfd238a8369470fe6dac9212d2454152cba276ebba932c"
    sha256 cellar: :any, arm64_sequoia:     "6d6ad2f4b09b2f2f58cc33bb53bfd75dfd30e497773d7a2dd748a9246d08dc94"
    sha256 cellar: :any, arm64_linux:       "e2958e7cfa1dc37ad4b6e3ffd70c2579e0224360a83353f364195231e766ff6f"
    sha256 cellar: :any, x86_64_linux:      "e4d7d57e0da04d31b03b8c936f1b70c503cd39d849248f87bf0fe77d035386fd"
  end

  depends_on "cmake" => :build
  depends_on "openssl@4"

  uses_from_macos "curl"
  uses_from_macos "python"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DBASH_COMPLETION_USER_DIR=#{share}", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    bash_completion.install share/"bash-completion/completions/osslsigncode.bash" => "osslsigncode"
  end

  test do
    # Requires Windows PE executable as input, so we're just showing the version
    assert_match "osslsigncode", shell_output("#{bin}/osslsigncode --version")
  end
end
