class WebExt < Formula
  desc "Command-line tool to help build, run, and test web extensions"
  homepage "https://github.com/mozilla/web-ext"
  url "https://registry.npmjs.org/web-ext/-/web-ext-10.10.0.tgz"
  sha256 "8efaa5062bebed6fdc65f3065b08f7c13fe7bb2f0d7898eaa9bbc06fb9556358"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "bd79c95c2c3d79352879d37ec8bc68ac0c1fb251d1ed9a8c5d4d44334116d9a2"
    sha256 cellar: :any_skip_relocation, all: "aea09c7adf7ddbb0e0a73efa458a24557a490a98212b6621f6444e6f611667ac"
  end

  depends_on "node"

  on_macos do
    depends_on "terminal-notifier"
  end

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    (testpath/"manifest.json").write <<~JSON
      {
        "manifest_version": 2,
        "name": "minimal web extension",
        "version": "0.0.1"
      }
    JSON
    assert_match <<~EOF, shell_output("#{bin}/web-ext lint").gsub(/ +$/, "")
      Validation Summary:

      errors          0
      notices         0
      warnings        2

    EOF

    assert_match version.to_s, shell_output("#{bin}/web-ext --version")
  end
end
