class AddonsLinter < Formula
  desc "Firefox Add-ons linter, written in JavaScript"
  homepage "https://github.com/mozilla/addons-linter"
  url "https://registry.npmjs.org/addons-linter/-/addons-linter-10.18.0.tgz"
  sha256 "7686a7a2948f8bcd5a659ea6cab0b19cbdb28aa04d79f091d7e53ef628a8a7ce"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "ee4271ff2ddad8170d4a7cb079b19eed24838fe685713a3febf5a95ae1ea7908"
    sha256 cellar: :any_skip_relocation, all: "9a667d7b7644ef126d74617186d65cf1eb716f019a401fe3b10f1aa3a9a2d763"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

  def install
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/addons-linter --version")

    (testpath/"manifest.json").write <<~JSON
      {
        "manifest_version": 2,
        "name": "Test Addon",
        "version": "1.0",
        "description": "A test addon",
        "applications": {
          "gecko": {
            "id": "test-addon@example.com"
          }
        }
      }
    JSON
    output = shell_output("#{bin}/addons-linter #{testpath}/manifest.json 2>&1")
    assert_match "BAD_ZIPFILE   Corrupt ZIP", output
  end
end
