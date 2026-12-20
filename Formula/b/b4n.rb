class B4n < Formula
  desc "Terminal user interface (TUI) for Kubernetes API written in Rust"
  homepage "https://github.com/fioletoven/b4n"
  url "https://github.com/fioletoven/b4n/archive/refs/tags/v1.6.0.tar.gz"
  sha256 "71b156e3cc42f0f07804e7ba956805e0fda0e92b6b5e2ccade9bbb37100e6916"
  license "MIT"
  head "https://github.com/fioletoven/b4n.git", branch: "main"

  bottle do
    manifest_sha256 "38002fb5aa876ac40c8399da16e406ec14388efcff8a2044a5f90d3113826049"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f26be3e67de54ba88208997a18cdd3df66aa7bc5e94e9bcebc01cb8ced08d0cc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4635dc831031fb8ef436a129248ad88edad69a57e7b45518be908081afe6c6f8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "18c2f4aeb9ba21c4c1d6fb0329b2646b5db4955e25ed9fb938532c1670577ad2"
    sha256 cellar: :any,                 arm64_linux:       "c61d2aa9a7a3938f82d83c28f2eea249d57e0ba540f5d8561590ab4b567a8204"
    sha256 cellar: :any,                 x86_64_linux:      "c6fed1b8e00f17ef06448a7ed0bfed63b52ddbe87b5e80e5c1e5c7c493078f64"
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
    # a cli will complain on incorrectly configured kube context or config file passed
    assert_match "Error: Kube context 'none' not found in configuration.",
                 shell_output("#{bin}/b4n --kube-config=/dev/null --context=none 2>&1", 1)
  end
end
