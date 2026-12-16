class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.102.tgz"
  sha256 "1bbb2492553d2d2d36b822b89ba3e59e0fa806d5ba39a6f6169703d79f6ffb4c"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "1ee9c638048f16f18f445b08c276337c23e832f73f9805e42b3bd02b896da994"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9a8fea4fab57211dadc46a5865189194c9f84eb514b891f63955dd82c6c68590"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9a8fea4fab57211dadc46a5865189194c9f84eb514b891f63955dd82c6c68590"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9a8fea4fab57211dadc46a5865189194c9f84eb514b891f63955dd82c6c68590"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c7d301fdf6796fb83ce5625e12324030afeb6eef6e37069e717458bba6c0636c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0aa4eda334876f3a0069c3581a31689b01c7aa0cf4c4fdcc34b76665a08dd1a6"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match '"status": "not connected"',
      shell_output("#{bin}/deepline auth status --auth-scope folder --json")
  end
end
