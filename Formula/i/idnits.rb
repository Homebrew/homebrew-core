class Idnits < Formula
  desc "Looks for problems in internet draft formatting"
  homepage "https://author-tools.ietf.org/idnits3/"
  url "https://registry.npmjs.org/@ietf-tools/idnits/-/idnits-3.4.0.tgz"
  sha256 "5af29c0cef971e99ff036b96b5bdf101abe9ad6409c128f0e88d8767dd8ecc33"
  license "BSD-3-Clause"

  livecheck do
    url "https://registry.npmjs.org/@ietf-tools/idnits/latest"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "af094f394908d2c6ee8c22b089963e3feb4e6eb628860f7d032e9f9cc39fe5e8"
    sha256 cellar: :any_skip_relocation, all: "72ef94654596063ded69b40e77a8acaa487409b27355257d03d090e3c36bd08d"
  end

  depends_on "node"

  resource "homebrew-test", :test do
    url "https://datatracker.ietf.org/doc/id/draft-tian-frr-alt-shortest-path-01.txt"
    sha256 "dd20ac54e5e864cfd426c7fbbbd7a1c200eeff5b7b4538ba3a929d9895f01b76"
  end

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink Dir["#{libexec}/bin/*"]
  end

  test do
    testpath.install resource("homebrew-test")
    output = shell_output("#{bin}/idnits draft-tian-frr-alt-shortest-path-01.txt")
    assert_match(/\d+ errors?/, output)

    assert_match version.to_s, shell_output("#{bin}/idnits --version")
  end
end
