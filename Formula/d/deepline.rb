class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.3.567.tgz"
  sha256 "9fa53ab686e4cc6cdeaea81ef9a883fbe4977abae27077508594440b17d81591"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "221fc221c906e8540c63f56d1d8d653c032861e45a19a215b5b8133c7eb07562"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0ec3315799a7fe4451e8cfa24e4deea5e2a879338dc39d25d329fe6089ecdc11"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0ec3315799a7fe4451e8cfa24e4deea5e2a879338dc39d25d329fe6089ecdc11"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0ec3315799a7fe4451e8cfa24e4deea5e2a879338dc39d25d329fe6089ecdc11"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "327c2f7fe0994ac214f56f2eb8dc9d8fae42c67688b68eee277c821e6bbe533e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "52bc6693c5031a0bfbfdf0c1a79e497c242ee270dfc7097334f187176f5ec7f5"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match '"status": "not connected"',
      shell_output("#{bin}/deepline auth status --auth-scope folder --json")
  end
end
