class Ovsx < Formula
  desc "Command-line interface for Eclipse Open VSX"
  homepage "https://www.npmjs.com/package/ovsx"
  url "https://registry.npmjs.org/ovsx/-/ovsx-1.5.0.tgz"
  sha256 "497bff2acc58b430660b95d7bd0d6c545fff76d0c71f488921f88c5d0e786860"
  license "EPL-2.0"

  bottle do
    manifest_sha256 "62cb828948fed36f5736e9dce7609773205dc0dfa7168d94b81a05c10003148f"
    sha256 cellar: :any, arm64_golden_gate: "49322d118b873d4b950b319122594f814eae8400314c99b10f2a5ac8565b2bc2"
    sha256 cellar: :any, arm64_tahoe:       "49322d118b873d4b950b319122594f814eae8400314c99b10f2a5ac8565b2bc2"
    sha256 cellar: :any, arm64_sequoia:     "49322d118b873d4b950b319122594f814eae8400314c99b10f2a5ac8565b2bc2"
    sha256 cellar: :any, arm64_linux:       "0b323c33fe001753d550eefe9a63b7252ab43da251ca0173ed58fccfea1219a8"
    sha256 cellar: :any, x86_64_linux:      "42d697c66c0fe3627466813cb8f0bbc51ea3a87353ab717734da9b2504ef12e7"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink Dir[libexec/"bin/*"]
  end

  test do
    error = shell_output("#{bin}/ovsx verify-pat 2>&1", 1)
    assert_match "Unable to read the namespace's name", error
  end
end
