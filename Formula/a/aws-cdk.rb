class AwsCdk < Formula
  desc "AWS Cloud Development Kit - framework for defining AWS infra as code"
  homepage "https://github.com/aws/aws-cdk"
  url "https://registry.npmjs.org/aws-cdk/-/aws-cdk-2.1153.0.tgz"
  sha256 "9f9788b59b9f0915502f4a863ef7e1acff3734b7e2b3e40b11c6de64aac2fcba"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "64fbd852d10718de7441a5052e27d34e7ae503e8df36bc539afa7dc88ccdb5fa"
    sha256 cellar: :any_skip_relocation, all: "5aed30ae362e486d4cbb44d4e4dc12814e3029a67f2f51af05b317967228facf"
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
