class ApibuilderCli < Formula
  desc "Command-line interface to generate clients for api builder"
  homepage "https://www.apibuilder.io"
  url "https://github.com/apicollective/apibuilder-cli/archive/refs/tags/0.2.4.tar.gz"
  sha256 "80291a48e1637c24ac691b5e56061264b31342d35a560a05a6fcabfb847a46fd"
  license "MIT"

  bottle do
    manifest_sha256 "12034a6e02215255e9412168e0b57624a3702921963970804d2aad6d03dce70f"
    sha256 cellar: :any_skip_relocation, all: "37089a9067afbb17f49925411efa1abfb9c00773976eeabe881562bb9b249084"
  end

  depends_on "ruby"

  deny_network_access!

  def install
    system "./install.sh", prefix
  end

  test do
    (testpath/"config").write <<~INI
      [default]
      token = abcd1234
    INI

    assert_match "Profile default:",
                 shell_output("#{bin}/read-config --path config")
    assert_match "Could not find apibuilder configuration directory",
                 shell_output("#{bin}/apibuilder", 1)
  end
end
