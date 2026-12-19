class SnykCli < Formula
  desc "Scans and monitors projects for security vulnerabilities"
  homepage "https://snyk.io"
  url "https://registry.npmjs.org/snyk/-/snyk-1.1310.0.tgz"
  sha256 "03704ce8eab401df2229d1ebcf2c0aa60c9f6af48e3a0c1df1ac1bf253dd50b4"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "ddd07af1817a02be0fe0230a4950a5dca141e1efed7d7451adcf6e1024ac042d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fdf8cd8bc4130e2dc500d67d9dbaedaf90009ee8eeaff7a75303beb14bc193bc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fdf8cd8bc4130e2dc500d67d9dbaedaf90009ee8eeaff7a75303beb14bc193bc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fdf8cd8bc4130e2dc500d67d9dbaedaf90009ee8eeaff7a75303beb14bc193bc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d7b47ff947789a9595b81a10f621731e5820dcf220243670bba01c973d538aa2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "17434a81ee30c5c606ed12a620c89f353059c39bdcef41b43e525ca9dee93cd5"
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
