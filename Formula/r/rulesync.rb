class Rulesync < Formula
  desc "Unified AI rules management CLI tool"
  homepage "https://github.com/dyoshikawa/rulesync"
  url "https://registry.npmjs.org/rulesync/-/rulesync-59.0.0.tgz"
  sha256 "576e23f04b44b9fae7e2e169e94df48e5022b756e0025769368e2509c1bd214a"
  license "MIT"

  bottle do
    manifest_sha256 "19e22a30908b354e916fdb1ad647ae8870087c213cea39c052859146f520e0fc"
    sha256 cellar: :any_skip_relocation, all: "962fc049aae1850d96db11d371659ac2286454d4aa328d114132956134587291"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rulesync --version")

    output = shell_output("#{bin}/rulesync init")
    assert_match "rulesync initialized successfully", output
    assert_match "Project overview and general development guidelines", (testpath/".rulesync/rules/overview.md").read
  end
end
