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
    manifest_sha256 "dbfbcc44e5d7f699ac98bd2a99a30bf77ffbb06cf4df947d4bb5a3709e74606a"
    sha256 cellar: :any, arm64_golden_gate: "2d9d1bcd279a494195c38dce1c3c2585cb8239f5da38a49cb2aa2fc35569e788"
    sha256 cellar: :any, arm64_tahoe:       "91c6620c876665a0b56a703181e8abf1bd71dc882eae6a03bb893162b34b78df"
    sha256 cellar: :any, arm64_sequoia:     "4f2440ddd206b5965ac9966a005049ea7fc26b720b8db344bd2a22fd892d77f8"
    sha256 cellar: :any, arm64_linux:       "f1054b19cc4adaad8a2810c782709440bba87065fee999466266bd4e357b2689"
    sha256 cellar: :any, x86_64_linux:      "afedd659d3f917faa012a5e4cab22cd732d3cbff29cc20921c8bd4a7beb62f3e"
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
