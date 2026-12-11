class AddonsLinter < Formula
  desc "Firefox Add-ons linter, written in JavaScript"
  homepage "https://github.com/mozilla/addons-linter"
  url "https://registry.npmjs.org/addons-linter/-/addons-linter-10.18.0.tgz"
  sha256 "7686a7a2948f8bcd5a659ea6cab0b19cbdb28aa04d79f091d7e53ef628a8a7ce"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "5e17efb75feb21e2892cd57a642c1b49ac12206e81ff371726fbc38f953b3345"
    sha256 cellar: :any_skip_relocation, all: "9e320ee7e3acbe7befbc3103c395c55ad870b7de4d74f3f56359a845b1d21e12"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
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
