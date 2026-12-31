class Cdk8s < Formula
  desc "Define k8s native apps and abstractions using object-oriented programming"
  homepage "https://cdk8s.io/"
  url "https://registry.npmjs.org/cdk8s-cli/-/cdk8s-cli-2.207.107.tgz"
  sha256 "618f70c65b8ffe575c0a3ea827dd62c613389576e5414b408e663f001a874ced"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "d35c64d8f68852f16ca7d2be815b79b3b40ed22ecb57456a48440449913430ad"
    sha256 cellar: :any_skip_relocation, all: "8983b166ef389f0743b60a068896e365961b70cd4b6c5057d16621f05c9665eb"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    output = shell_output("#{bin}/cdk8s init python-app 2>&1", 1)
    assert_match "Initializing a project from the python-app template", output
  end
end
