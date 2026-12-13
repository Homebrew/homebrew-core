class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.93.tgz"
  sha256 "09f292d872a40dee8820a59997426a3dcb6984d3c2df6a117f6e1928a18b5d5b"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "1a835bdaa971c0f7176aa2b50034f4c431d2c0005f7133762a35ab388f612e1c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "deec2e8b6cf80983358f72cadaa1c5410518bff6de5885f07fafb12c27686a37"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "deec2e8b6cf80983358f72cadaa1c5410518bff6de5885f07fafb12c27686a37"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "deec2e8b6cf80983358f72cadaa1c5410518bff6de5885f07fafb12c27686a37"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9b487483ee435017f21cb8e418c8c168535695e7a02932114dc132ae2ba73765"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "df8c7b7380270b3c47c5fb4496b205a40e60f49f41bb16e50ddc68f6a3462e31"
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
