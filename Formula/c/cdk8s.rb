class Cdk8s < Formula
  desc "Define k8s native apps and abstractions using object-oriented programming"
  homepage "https://cdk8s.io/"
  url "https://registry.npmjs.org/cdk8s-cli/-/cdk8s-cli-2.207.101.tgz"
  sha256 "6b74b6672126723a60819a08337b4e72411cfb1d0287caf1b90ae69b03ef6097"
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
