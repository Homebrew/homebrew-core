class Riff < Formula
  desc "Diff filter highlighting which line parts have changed"
  homepage "https://github.com/walles/riff"
  url "https://github.com/walles/riff/archive/refs/tags/3.7.1.tar.gz"
  sha256 "9e3ed3eb02d39d677ed5e5871ce3dc3ba865f2f961dba532d8cfbe9862c9bf60"
  license "MIT"

  bottle do
    manifest_sha256 "b699ad39fee720118fbd5913be87fd042ba4b408b3804e6dc1fb4d719c2f7bfa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "aba6fbf40fd961e1434c906a31da34c3dba13596b9c08a8b6d51a632b41e53f0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ec33dcc47074da79f558c15b82d744e1533e432183079a05bd54b887bcc2ea04"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e5c035175f2cda05bffdd50bf9d15a7df2bb075c565fca494201a99a375ae3f2"
    sha256 cellar: :any,                 arm64_linux:       "be1be3efdc945e99a2c172eca3350b68cab151b20455e72c851dfb2504ab1bd2"
    sha256 cellar: :any,                 x86_64_linux:      "4105dd6353dbbbc7dbf7f9a56df45deadc4d951eb8026954f55acb87646d999f"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_empty shell_output("#{bin}/riff /etc/passwd /etc/passwd")
    assert_match version.to_s, shell_output("#{bin}/riff --version")
  end
end
