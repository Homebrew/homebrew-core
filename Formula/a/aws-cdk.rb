class AwsCdk < Formula
  desc "AWS Cloud Development Kit - framework for defining AWS infra as code"
  homepage "https://github.com/aws/aws-cdk"
  url "https://registry.npmjs.org/aws-cdk/-/aws-cdk-2.1152.0.tgz"
  sha256 "1a70dbbb0a9a5a3b6285d4e431376290caa6998181ff566b1cb44ebd1c7fd9d3"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "67730764064b91b48aea6b126b4b6ac330e688c14fbfe722632d33fe75831b14"
    sha256 cellar: :any_skip_relocation, all: "175cab222b565b325fd6673c0f4bc341a1542a8305b5dfb394fc074cceb81b16"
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
