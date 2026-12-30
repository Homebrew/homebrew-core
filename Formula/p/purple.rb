class Purple < Formula
  desc "Terminal SSH manager and SSH config editor"
  homepage "https://getpurple.sh"
  url "https://github.com/erickochen/purple/archive/refs/tags/v4.6.1.tar.gz"
  sha256 "9fc0094e1254b197973a62442a7c94d7b7202c6dc6d2d5d40967b24405290e6a"
  license "MIT"
  head "https://github.com/erickochen/purple.git", branch: "master"

  bottle do
    manifest_sha256 "008505e5adfeb6fd4ab7054fc861b92775a5fb8401d2d5c285f0549b1c56c829"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fac528396de52813687cbdea2d4a67f79c0a748ebe9b008f65b9f94ba2c96651"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6d863c53daa515205bef72deb02467cb59590c0e41e0606c35048d3b288fb0f3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "412214472bd604dafb9b7b2179a141b5436fc8a33ebcaf588b6d18751e1f5f92"
    sha256 cellar: :any,                 arm64_linux:       "8d9d1ca96931cef2365f393e17cb3444b4bfc387175cdc19a9d912a927c2e956"
    sha256 cellar: :any,                 x86_64_linux:      "0eff8ece8cefc87de57fd271d137cda232a985f283a165574c6485b23a8d67af"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"purple", "--completions")
  end

  test do
    (testpath/".ssh").mkpath
    (testpath/".ssh/config").write <<~EOS
      Host brewtest
        HostName 192.0.2.1
        User tester
    EOS

    assert_match "tester@192.0.2.1", shell_output("#{bin}/purple --list")
  end
end
