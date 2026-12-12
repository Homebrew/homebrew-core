class Mongosh < Formula
  desc "MongoDB Shell to connect, configure, query, and work with your MongoDB database"
  homepage "https://www.mongodb.com/try/download/shell"
  url "https://registry.npmjs.org/@mongosh/cli-repl/-/cli-repl-2.14.4.tgz"
  sha256 "dc3be9ae51c4346644261ddfd4c2339b540a132e7006bb6f14e0cb3f61ddb00e"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "653f02354341861edcbf7332f4bcdabe8002fa044dc00f00ac90d6d778f8ff10"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "af92d8968a86b772839e1c42a1bb176719d8e49fdd3a0226ceb93889f23222ef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "af92d8968a86b772839e1c42a1bb176719d8e49fdd3a0226ceb93889f23222ef"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "af92d8968a86b772839e1c42a1bb176719d8e49fdd3a0226ceb93889f23222ef"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3b9d8e1ca981caf6eb888a9a5832274e6f86e1f16b695495678750690321cf0f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3b9d8e1ca981caf6eb888a9a5832274e6f86e1f16b695495678750690321cf0f"
  end

  depends_on "node"

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match "ECONNREFUSED 0.0.0.0:1", shell_output("#{bin}/mongosh \"mongodb://0.0.0.0:1\" 2>&1", 1)
    assert_match "#ok#", shell_output("#{bin}/mongosh --nodb --eval \"print('#ok#')\"")
    assert_match "all tests passed", shell_output("#{bin}/mongosh --smokeTests 2>&1")
  end
end
