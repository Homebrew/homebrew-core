class Purple < Formula
  desc "Terminal SSH manager and SSH config editor"
  homepage "https://getpurple.sh"
  url "https://github.com/erickochen/purple/archive/refs/tags/v4.8.0.tar.gz"
  sha256 "5e26aed5c64da79f3174ddd13a87b951e347478980cb143b908532176e8c9748"
  license "MIT"
  head "https://github.com/erickochen/purple.git", branch: "master"

  bottle do
    manifest_sha256 "e44cb1e701b165b0f369f8b378c7e35b5cd5b88254225d0ba474301f26d012b0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ef29045c10934d971ae173ecd3ecc8a844196e23cee195a858307e6626cc8b90"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "251bbe8140e0aba8749658a455e450b567ecdd400a54473cee9dd1e1d892fffe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7c42966bce3ce829a0eccc9eebe650f3720910d8d4b750430ecb4940a604ad7d"
    sha256 cellar: :any,                 arm64_linux:       "2e9d3857ec80716fd4767f9189758c7f9a45460eaa48e8c152bf6da85451cd8b"
    sha256 cellar: :any,                 x86_64_linux:      "73abb8c81b4402ee474e41be5f302d363b848a31c0d3481bf1ef41653f743801"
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
