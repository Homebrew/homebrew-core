class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.136.tgz"
  sha256 "e50b6a30b3228d8552eb5814c7c419a804e88f4fecdbe6e4b2f5b6c3b9504c1d"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "f595cdb50ae908f131d173a25441db9de52014343ecade3a2195e694fd1266c1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "18888e8883fa4c2285901b5c551e8aa385f081041e5609523461e2001c3212f0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "18888e8883fa4c2285901b5c551e8aa385f081041e5609523461e2001c3212f0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "18888e8883fa4c2285901b5c551e8aa385f081041e5609523461e2001c3212f0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d1f38a60e82719de16ea70bb48b685fd963644a59c99ad0ad0e92ff1939413a8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6baa7049d809fb4eb0e8a6c6432706b9888e40bc7ff9e37d38aad068892a70e8"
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
