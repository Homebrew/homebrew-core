class Havn < Formula
  desc "Fast configurable port scanner with reasonable defaults"
  homepage "https://github.com/mrjackwills/havn"
  url "https://github.com/mrjackwills/havn/archive/refs/tags/v0.3.12.tar.gz"
  sha256 "58c354ad8d766296f310ea7df93ea22f73bdd59d7d1b2ff12ecaf44b6244c3c3"
  license "MIT"

  bottle do
    manifest_sha256 "1e24c089c3b0b1805acc55cafe5f1a02c06ab520b53e699698d996c01e9171fd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9490d051ba470b721e8d2eedeb97769f2aa378e6d23873e96eb1819b2056b975"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "022ba6ce92d1977e20c4fb3c1920a8c406bb62a04803e236070de6324ddd6414"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "190bcdf37e2264595691a01352340e5726931ac8d4af73df11d45865a9fae609"
    sha256 cellar: :any,                 arm64_linux:       "fb59a87c31ec036695317e5a0eb0e67f08e2cb1ef805f898567ac4922f0b2689"
    sha256 cellar: :any,                 x86_64_linux:      "18021050dd4f343975e1d88d7c4bc6c2dcb8eba7ae04168d45611de1e1581a6c"
  end

  depends_on "rust" => :build

  # `test do` block connects to example.com.
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    output = shell_output("#{bin}/havn example.com -p 443 -r 6")
    assert_match "1 open\e[0m, \e[31m0 closed", output

    assert_match version.to_s, shell_output("#{bin}/havn --version")
  end
end
