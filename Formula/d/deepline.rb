class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.226.tgz"
  sha256 "8713c58132ca8292c3976ae9f67b45121899e64a7750545469489affd5235ab9"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "784b85c7db37cd854e7a22c2be2f0e4514a8aada8e32dec1d13006c7a5e8328c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8f2b60f44c4fc86d234bd71ec3742ca8a77456b782baa8dace28aa75da415b6a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8f2b60f44c4fc86d234bd71ec3742ca8a77456b782baa8dace28aa75da415b6a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8f2b60f44c4fc86d234bd71ec3742ca8a77456b782baa8dace28aa75da415b6a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "311dedeb2d0cebc62e651ba795a4ece606b8bb6d9d3048fab37f7965fe962f6d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a5cdf95c32be9c0639bad041f42f7cd382e70b721547ac3d6682b3e519666fd6"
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
