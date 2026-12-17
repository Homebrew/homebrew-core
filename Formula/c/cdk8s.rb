class Cdk8s < Formula
  desc "Define k8s native apps and abstractions using object-oriented programming"
  homepage "https://cdk8s.io/"
  url "https://registry.npmjs.org/cdk8s-cli/-/cdk8s-cli-2.207.96.tgz"
  sha256 "20df864f28e72f8264794c32da0ef6b4b6acb3c209488f82195247acf411d107"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "f4ea71a74103fb074e6056e317fff67087c6fdc9a5939893f268d8626a20c47a"
    sha256 cellar: :any_skip_relocation, all: "3a331402d23e4e6ce504f5507698cbb4fcbd760694c2d18a0098350fd72458ae"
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
