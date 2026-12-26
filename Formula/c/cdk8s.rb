class Cdk8s < Formula
  desc "Define k8s native apps and abstractions using object-oriented programming"
  homepage "https://cdk8s.io/"
  url "https://registry.npmjs.org/cdk8s-cli/-/cdk8s-cli-2.207.101.tgz"
  sha256 "6b74b6672126723a60819a08337b4e72411cfb1d0287caf1b90ae69b03ef6097"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "d9bc484de579f861a9f5fa7f81cbcd39b13092b1a5371e148d7e9f05dd42fc2a"
    sha256 cellar: :any_skip_relocation, all: "db1d0b6310e16680fb6ae420d35c9b63bf5904535738e044a1b1cd0d8495601c"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    output = shell_output("#{bin}/cdk8s init python-app 2>&1", 1)
    assert_match "Initializing a project from the python-app template", output
  end
end
