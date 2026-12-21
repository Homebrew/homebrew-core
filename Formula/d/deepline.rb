class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.139.tgz"
  sha256 "7090a9c43dc4fe592528559ac84e036c01eee2b00f79b4621fa6d936cd38022e"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "aac8ac8b4d28a4e4db1918239c5d868a7c1f32556942d53f6db4debbeb200b1c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e3772200b7d289f0a4502863144dcc6ea66c586fc3e39ad7e265f5b3c0fbdf79"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e3772200b7d289f0a4502863144dcc6ea66c586fc3e39ad7e265f5b3c0fbdf79"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e3772200b7d289f0a4502863144dcc6ea66c586fc3e39ad7e265f5b3c0fbdf79"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "67974c8657ebdc3e2c41e3a5ff523d6f9a40f0853a32421cba8e016d55af3ae0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "680ee983a9e0af2a3dabdc79cfee2d97814ad8c1ef05492cc7ed55a12ec90f35"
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
