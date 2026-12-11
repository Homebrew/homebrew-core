class AwsCdk < Formula
  desc "AWS Cloud Development Kit - framework for defining AWS infra as code"
  homepage "https://github.com/aws/aws-cdk"
  url "https://registry.npmjs.org/aws-cdk/-/aws-cdk-2.1150.0.tgz"
  sha256 "50c137d368a35c5877765e1c78345baaf0587f0331d47e2847ed8cebcbb43e61"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "2a989d68275e40246d57cf5a275c621159786f44fec76893daa75971bf105dda"
    sha256 cellar: :any_skip_relocation, all: "c87badabdbdc6df2ffd1b0f7546d2b32345f03ee1346615267ad160ee3943fc4"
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
