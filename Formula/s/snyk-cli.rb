class SnykCli < Formula
  desc "Scans and monitors projects for security vulnerabilities"
  homepage "https://snyk.io"
  url "https://registry.npmjs.org/snyk/-/snyk-1.1309.1.tgz"
  sha256 "a58bd6a71bd4c3b759752933d3bee1c4c8b2c12f0206d8668a1ebb1dfb4e8c56"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "3d6f2d971e4cc8ff125bccce9f71260ecbc3963c3c1619718d5593d97933da28"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b640c0b7c7abe6bdaf23f831fa76e193020d3104e8e1480e7ad4824b46f840a0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b640c0b7c7abe6bdaf23f831fa76e193020d3104e8e1480e7ad4824b46f840a0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b640c0b7c7abe6bdaf23f831fa76e193020d3104e8e1480e7ad4824b46f840a0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fe28b58686a9f7bc7cbfd4c9acc0a89eeabf45adf2193e81c450b6f962d86951"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "63c4a9c0263fad1c2868ca5b12e18ba069574fa9dde1633bd9431130859abe36"
  end

  depends_on "node"

  allow_network_access! [:build, :test]

  def install
    # Highly dependents on npm scripts to install wrapper bin files
    system "npm", "install", *std_npm_args(ignore_scripts: false)
    bin.install_symlink libexec.glob("bin/*")

    # Remove x86-64 ELF binaries on incompatible platforms
    # TODO: Check if these should be built from source
    rm(libexec.glob("lib/node_modules/snyk/dist/cli/*.node")) if !OS.linux? || !Hardware::CPU.intel?
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/snyk version")

    output = shell_output("#{bin}/snyk auth homebrew", 2)
    assert_match "authentication failed (timeout)", output
  end
end
