class Purple < Formula
  desc "Terminal SSH manager and SSH config editor"
  homepage "https://getpurple.sh"
  url "https://github.com/erickochen/purple/archive/refs/tags/v4.6.1.tar.gz"
  sha256 "9fc0094e1254b197973a62442a7c94d7b7202c6dc6d2d5d40967b24405290e6a"
  license "MIT"
  head "https://github.com/erickochen/purple.git", branch: "master"

  bottle do
    manifest_sha256 "e2bf15404f2b746a3dfd4488cf433e496a89b32aaa3950bc8bfb86c91b654df3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e6f03a503fb42ccc22e79ec4ba04dbbf093725a7bdfc5121e9c3f4d2d6a5e050"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0d5ce107bc892217927bc77262012f7e60804cedf3e830af90cd80dd9e700eee"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "93d22f2c8dff08e4ffaa5b35f7065be7c237dfe72dde2f56303aa0b7fbb025b4"
    sha256 cellar: :any,                 arm64_linux:       "7d36e4c19e45638c889728bb7aab8b6e9d52ad7a2bc8a222af3664dcf3c5273f"
    sha256 cellar: :any,                 x86_64_linux:      "41f9eb884065363d42a68249c947c3603fa40ca1ad170e12944aea9575e2e346"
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
