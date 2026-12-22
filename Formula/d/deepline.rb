class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.151.tgz"
  sha256 "06c3d5d5cde4c133bc3775e59d579d689ee6a475cfcd7fc7590eed7a2de5ac3e"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "b7fc76543e18e37e40eea2b4ad00449766c8b81c9fdfbeca1d45696d351abbde"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "054a49b8337ad44762a2d11994db8ca59c7bb41c76bb05cc45126a31a618be21"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "054a49b8337ad44762a2d11994db8ca59c7bb41c76bb05cc45126a31a618be21"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "054a49b8337ad44762a2d11994db8ca59c7bb41c76bb05cc45126a31a618be21"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c1bd5464db973a0187c40270a29cb09e73cf003f37a89acf6fbef91992a4d686"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "95729ea056cb2770f448351120f969d62dea5cff90e0cd74ffce173d75c499fc"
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
