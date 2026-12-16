class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-50.0.0.tgz"
  sha256 "b5665761d1fe2bc3c8db2a7a7fa7fd571e3cd5f8196bbd9de5f2807cdc84b72e"
  license "MIT"

  bottle do
    manifest_sha256 "be4510cb62244c704465339601071fc233486ac21a352b29e1aa0ac4b9614b52"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "50bb183e228a0d9ff52896535034665f75ebfab726068618d4f5d223ce292c19"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "50bb183e228a0d9ff52896535034665f75ebfab726068618d4f5d223ce292c19"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "50bb183e228a0d9ff52896535034665f75ebfab726068618d4f5d223ce292c19"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1656a52c25e00fc6d1977951fee8edf4e71aa10720f4665c5cda3f3a2811fea2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1656a52c25e00fc6d1977951fee8edf4e71aa10720f4665c5cda3f3a2811fea2"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rulesync --version")

    output = shell_output("#{bin}/rulesync init")
    assert_match "rulesync initialized successfully", output
    assert_match "Project overview and general development guidelines", (testpath/".rulesync/rules/overview.md").read
  end
end
