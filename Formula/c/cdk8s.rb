class Cdk8s < Formula
  desc "Define k8s native apps and abstractions using object-oriented programming"
  homepage "https://cdk8s.io/"
  url "https://registry.npmjs.org/cdk8s-cli/-/cdk8s-cli-2.207.104.tgz"
  sha256 "5dd95d909b46516aa3fd175f310b5adc3f6d26eb28680eb93f5e06f810d51930"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "86fd769415c511fe52a34ba0ac19638d1737c8a05b7b89e17f312df18fbeccf7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "80b496f89ee51f6a445f7d75dcbd2b0ed200f1a169b4118f812a32c30f83ac96"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "80b496f89ee51f6a445f7d75dcbd2b0ed200f1a169b4118f812a32c30f83ac96"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "80b496f89ee51f6a445f7d75dcbd2b0ed200f1a169b4118f812a32c30f83ac96"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "895e95cd4258701796adc7cce9d10aa104fa3e6caddd9795d829ee56176ed150"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "895e95cd4258701796adc7cce9d10aa104fa3e6caddd9795d829ee56176ed150"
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
