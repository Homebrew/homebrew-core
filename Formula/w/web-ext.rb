class WebExt < Formula
  desc "Command-line tool to help build, run, and test web extensions"
  homepage "https://github.com/mozilla/web-ext"
  url "https://registry.npmjs.org/web-ext/-/web-ext-10.10.0.tgz"
  sha256 "8efaa5062bebed6fdc65f3065b08f7c13fe7bb2f0d7898eaa9bbc06fb9556358"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "38e8030faeabb3f18e81b91ede3f5df53a49ad7a1951487482162d941c1da23f"
    sha256 cellar: :any_skip_relocation, all: "5f4630a6600eac8c6cd0ba0524c9f657e07bfc8f44f12f4e5303d7476e48e861"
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
