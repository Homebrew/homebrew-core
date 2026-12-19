class Cdk8s < Formula
  desc "Define k8s native apps and abstractions using object-oriented programming"
  homepage "https://cdk8s.io/"
  url "https://registry.npmjs.org/cdk8s-cli/-/cdk8s-cli-2.207.96.tgz"
  sha256 "20df864f28e72f8264794c32da0ef6b4b6acb3c209488f82195247acf411d107"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "796c676929cead217e9a2dca26ba7688b2493cbd7289e7367038d5c45b006ec0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3d4bea6e4e594cfe937d0a5a18e6f091acef35a438a27bd67356d0e66c683d93"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3d4bea6e4e594cfe937d0a5a18e6f091acef35a438a27bd67356d0e66c683d93"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3d4bea6e4e594cfe937d0a5a18e6f091acef35a438a27bd67356d0e66c683d93"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "af779d832db233d416122b51155fc908eed05f4788af496ca45ebf710e1b3637"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "af779d832db233d416122b51155fc908eed05f4788af496ca45ebf710e1b3637"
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
