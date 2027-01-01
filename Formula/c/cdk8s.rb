class Cdk8s < Formula
  desc "Define k8s native apps and abstractions using object-oriented programming"
  homepage "https://cdk8s.io/"
  url "https://registry.npmjs.org/cdk8s-cli/-/cdk8s-cli-2.207.108.tgz"
  sha256 "8557c3790e91127cee84ef056f6b590073bbf3912c6293fa2c96854e5931fafd"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "e916a096a5b3a30359153d7bef537044f4692c9e903b6ea648b7259a7788cbfb"
    sha256 cellar: :any_skip_relocation, all: "2e2929f3a48dfe1ccffcdc42a3fc502b497550ef799086219bbc668045e8ff3e"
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
