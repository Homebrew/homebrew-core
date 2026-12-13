class VaultCli < Formula
  desc "Subversion-like utility to work with Jackrabbit FileVault"
  homepage "https://jackrabbit.apache.org/filevault/index.html"
  url "https://search.maven.org/remotecontent?filepath=org/apache/jackrabbit/vault/vault-cli/4.3.1/vault-cli-4.3.1-bin.tar.gz"
  sha256 "b2a5f6f2e2888fa912ab90c0007935a7ae638ed55b46ce34734a56bcc6434611"
  license "Apache-2.0"
  head "https://github.com/apache/jackrabbit-filevault.git", branch: "master"

  livecheck do
    url "https://search.maven.org/remotecontent?filepath=org/apache/jackrabbit/vault/vault-cli/"
    regex(%r{href=["']?v?(\d+(?:\.\d+)+)/?["' >]}i)
  end

  bottle do
    manifest_sha256 "54d2560e1ab2285c121710ef7b524031eaf999d7b20e270224c97ef3afe37ac2"
    sha256 cellar: :any_skip_relocation, all: "30a950bd446c101ee8ae30ac8b205d79d27c177c313395b3e035c0d094c9db9f"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    # Remove windows files
    rm(Dir["bin/*.bat"])

    libexec.install Dir["*"]
    bin.install libexec.glob("bin/*")
    bin.env_script_all_files(libexec/"bin", JAVA_HOME: dep("openjdk").opt_prefix)
  end

  test do
    # Bad test, but we're limited without a Jackrabbit repo to speak to...
    system bin/"vlt", "--version"
  end
end
