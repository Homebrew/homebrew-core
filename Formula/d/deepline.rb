class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.167.tgz"
  sha256 "9a08a99853f3df63de00d19a2a02f889b575895c1990b50699b4cb789ee2308a"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "54337c3028f76ec6a01035eeabeb25a8deb9d3d3934d9ea4a7773e2282bb3677"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "10541a70cca210f268bd58717f834be98d0bc2a056463fb9c65b888c34745f0d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "10541a70cca210f268bd58717f834be98d0bc2a056463fb9c65b888c34745f0d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "10541a70cca210f268bd58717f834be98d0bc2a056463fb9c65b888c34745f0d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c39ee3ab469ccd62d17a0d37b1325b99fc6a5f02103eaffbf1f0b6a9abbb3115"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5829fc5992b56d1b5fd25d01386d03c105be3ccd20b6977d465eb0637dec948d"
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
