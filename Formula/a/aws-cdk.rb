class AwsCdk < Formula
  desc "AWS Cloud Development Kit - framework for defining AWS infra as code"
  homepage "https://github.com/aws/aws-cdk"
  url "https://registry.npmjs.org/aws-cdk/-/aws-cdk-2.1150.0.tgz"
  sha256 "50c137d368a35c5877765e1c78345baaf0587f0331d47e2847ed8cebcbb43e61"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "563590349950324fe21994b5d9970229a3e3cd30dda5eee2dae72fdd25c4f52e"
    sha256 cellar: :any_skip_relocation, all: "a05d2ba524240a823626a60df36a8380d7bf4644de0f5735cef4f0c66fe177c7"
  end

  depends_on "node"

  allow_network_access! :test

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    # `cdk init` cannot be run in a non-empty directory
    mkdir "testapp" do
      shell_output("#{bin}/cdk init app --language=javascript")
      list = shell_output("#{bin}/cdk list")
      cdkversion = shell_output("#{bin}/cdk --version")
      assert_match "TestappStack", list
      assert_match version.to_s, cdkversion
    end
  end
end
