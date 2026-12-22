class Cdk8s < Formula
  desc "Define k8s native apps and abstractions using object-oriented programming"
  homepage "https://cdk8s.io/"
  url "https://registry.npmjs.org/cdk8s-cli/-/cdk8s-cli-2.207.99.tgz"
  sha256 "f196fe7683149b8f1d9fcafe591ba1c69bc87ac7c1d65603edbb8c3d93ddf753"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "2767a75ddee3f8c572aae5b6bcb6021edc664d5a4826cff0a2eb3f4eed8d92c2"
    sha256 cellar: :any_skip_relocation, all: "a0e9f37b55fffdebcff0000c7e85a19883c1d596d2aed0c9eaf37bdc8518cbf5"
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
