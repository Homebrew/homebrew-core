class Purple < Formula
  desc "Terminal SSH manager and SSH config editor"
  homepage "https://getpurple.sh"
  url "https://github.com/erickochen/purple/archive/refs/tags/v4.7.0.tar.gz"
  sha256 "a94a14376b122c10ed9ac047773d1b55d3f833875e112ba87113874eb95d4506"
  license "MIT"
  head "https://github.com/erickochen/purple.git", branch: "master"

  bottle do
    manifest_sha256 "3939d6e0ceb37633719e74af60e2c45ae17556416d779eac5537de2663184b0c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ab593e6127de60479f45d2029c166cf23a60ba4c803cc33863c08f0fe4cf5268"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b4258015163b242cafea857df14f95c97de6a1e272fa885019621df4a4f7669d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "af6135b09048a39b88c1bce9efde5e57c584acb65d53304db1920d9d81912bd8"
    sha256 cellar: :any,                 arm64_linux:       "ad11da03e7a2e2be607b72532ae51ee4ed1b6dd8956fab9d7f6ad263e65a43d0"
    sha256 cellar: :any,                 x86_64_linux:      "a10ba727609f8a3c23579c2dc6d917c0d9960beb235d4858e04d83f2970d01fc"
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
