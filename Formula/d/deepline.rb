class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.194.tgz"
  sha256 "55464a3b79bdd20fc05e17a29950ff7707f4a535a0ce5c7579a7b53c54f3d5dd"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "2617a4dc89d1167a08ff63679ac5d87c1403fdfacbfdc999061c1f1dd49e5f76"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3d889f4b7b098028511f948c76c791f3671d43008ca23c8b1093184d9c325eee"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3d889f4b7b098028511f948c76c791f3671d43008ca23c8b1093184d9c325eee"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3d889f4b7b098028511f948c76c791f3671d43008ca23c8b1093184d9c325eee"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1436c7bfb500de6eb980e2246a957e02b746010c183163158c913159e8bdf946"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1a0d23e449586cacad3a775d113e194af460b78a88fcc972c8a8605d633c5d93"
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
