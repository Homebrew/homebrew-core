class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-56.0.0.tgz"
  sha256 "bc7a7d7546e5f942b74adb8fe4fbbccb23ddf9ecb74cc913eb301b3444183c51"
  license "MIT"

  bottle do
    manifest_sha256 "f8c8c9574f43c2fbbad4148043eb8caf7fb96550b4cfc2a0f1c0d19692c3850f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c361da7a68896144cf46013bb93c16ca2a40bb12e9cb99360ef3ad39f6638a42"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c361da7a68896144cf46013bb93c16ca2a40bb12e9cb99360ef3ad39f6638a42"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c361da7a68896144cf46013bb93c16ca2a40bb12e9cb99360ef3ad39f6638a42"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0fd03976db7a1ba85e97eb82e36d4cf08db8bdb77f370410484ea9f2477ae4e5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0fd03976db7a1ba85e97eb82e36d4cf08db8bdb77f370410484ea9f2477ae4e5"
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
