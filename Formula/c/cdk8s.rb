class Cdk8s < Formula
  desc "Define k8s native apps and abstractions using object-oriented programming"
  homepage "https://cdk8s.io/"
  url "https://registry.npmjs.org/cdk8s-cli/-/cdk8s-cli-2.207.100.tgz"
  sha256 "0a169fc441332caf77e5c48170a2ae9e5e6b37223f9c99c9c8b7ca73b4e8d83b"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "924276712964b87b505a4f499cd3271b84323158069c63f8f3ced419292c0313"
    sha256 cellar: :any_skip_relocation, all: "a6f1a0f65d5f6da02067012b3e04c25664afa7f434483885339d7e5f0a64e10e"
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
