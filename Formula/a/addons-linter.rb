class AddonsLinter < Formula
  desc "Firefox Add-ons linter, written in JavaScript"
  homepage "https://github.com/mozilla/addons-linter"
  url "https://registry.npmjs.org/addons-linter/-/addons-linter-10.17.0.tgz"
  sha256 "dd321b349bfdad28a7a8062baa398c77bacdc3dcf1ecd9f63f0e728e2365aec2"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "ca632938e8e5d6ace94e3580f4e2a6332561fa86f15b09a20a8697b6bb40de6c"
    sha256 cellar: :any_skip_relocation, all: "9e320ee7e3acbe7befbc3103c395c55ad870b7de4d74f3f56359a845b1d21e12"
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
